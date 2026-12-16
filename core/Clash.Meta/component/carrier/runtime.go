package carrier

import (
	"context"
	"errors"
	"fmt"
	"net"
	"os"
	"os/exec"
	"regexp"
	"strconv"
	"sync"
	"time"

	"github.com/metacubex/mihomo/common/contextutils"
	"github.com/metacubex/mihomo/component/mesh"
	C "github.com/metacubex/mihomo/constant"
	"golang.org/x/net/proxy"
)

// Failed bootstrap must not enter the tunnel's generic multi-attempt dial loop.
var ErrUnavailable = errors.New("carrier unavailable")

type backgroundCheck struct{}

// A provider may include a local node through include-all. Periodic checks
// must neither start an external client nor keep an idle one alive.
func BackgroundCheck(ctx context.Context) context.Context {
	return context.WithValue(ctx, backgroundCheck{}, true)
}

// Bound simultaneous cold starts, including those from a batch of URL tests.
var slots = make(chan struct{}, 3)

const (
	bootstrapLimit = 4 * time.Minute
	idleLimit      = 2 * time.Minute
)

// Runtime owns exactly one process tree per committed adapter. A short-lived
// URL test may stop waiting before bootstrap ends. Its next dial can reuse the
// same bootstrap, but service stop and config retirement always cancel it.
type Runtime struct {
	options         Options
	build           func(Options, string) (*exec.Cmd, error)
	mu              sync.Mutex
	enabled, closed bool
	current         *session
}

func New(o Options) *Runtime { return &Runtime{options: o, build: command} }

type session struct {
	ctx         context.Context
	cancel      context.CancelFunc
	ready, done chan struct{}
	address     string
	err         error
	users       int
	idle        *time.Timer
}

func (r *Runtime) SetRunning(ctx context.Context, enabled bool) error {
	r.mu.Lock()
	if enabled && r.closed {
		r.mu.Unlock()
		return errors.New("carrier has been retired")
	}
	r.enabled = enabled
	s := r.current
	if enabled || s == nil {
		r.mu.Unlock()
		return nil
	}
	s.cancel()
	r.mu.Unlock()
	select {
	case <-s.done:
		return nil
	case <-ctx.Done():
		return ctx.Err()
	}
}

func (r *Runtime) Close() error {
	r.mu.Lock()
	r.closed = true
	r.mu.Unlock()
	return r.SetRunning(context.Background(), false)
}

func (r *Runtime) acquire(ctx context.Context) (*session, error) {
	for {
		r.mu.Lock()
		if !r.enabled || r.closed {
			r.mu.Unlock()
			return nil, fmt.Errorf("%w: requires a running proxy service without TUN or VPN", ErrUnavailable)
		}
		if r.current == nil {
			select {
			case slots <- struct{}{}:
			default:
				r.mu.Unlock()
				return nil, fmt.Errorf("%w: concurrent transport limit reached", ErrUnavailable)
			}
			sessionCtx, cancel := context.WithCancel(context.Background())
			s := &session{ctx: sessionCtx, cancel: cancel, ready: make(chan struct{}), done: make(chan struct{})}
			r.current = s
			go r.run(s)
		}
		s := r.current
		if s.ctx.Err() != nil {
			done := s.done
			r.mu.Unlock()
			select {
			case <-ctx.Done():
				return nil, ctx.Err()
			case <-done:
				// The old process tree is fully reaped before another one starts.
				continue
			}
		}
		if s.idle != nil {
			s.idle.Stop()
			s.idle = nil
		}
		s.users++
		r.mu.Unlock()
		return s, nil
	}
}

func (r *Runtime) release(s *session) {
	r.mu.Lock()
	defer r.mu.Unlock()
	s.users--
	if s.users == 0 && s.address != "" && s.ctx.Err() == nil {
		r.scheduleIdle(s)
	}
}

func (r *Runtime) scheduleIdle(s *session) {
	var timer *time.Timer
	timer = time.AfterFunc(idleLimit, func() {
		r.mu.Lock()
		defer r.mu.Unlock()
		if s.idle == timer && s.users == 0 {
			s.cancel()
		}
	})
	s.idle = timer
}

func (r *Runtime) run(s *session) {
	err := r.serve(s)
	s.cancel()
	r.mu.Lock()
	defer r.mu.Unlock()
	if s.idle != nil {
		s.idle.Stop()
	}
	if s.address == "" {
		s.err = fmt.Errorf("%w: %w", ErrUnavailable, err)
		close(s.ready)
	}
	<-slots
	r.current = nil
	close(s.done)
}

func (r *Runtime) serve(s *session) error {
	if r.options.kind == "aether-wg" {
		identity, err := mesh.AcquireIdentity(C.Path.HomeDir(), r.options.identityID)
		if err != nil {
			return errors.New("Aether WireGuard identity is unavailable or already in use")
		}
		// Release the identity only after the child process has been reaped.
		defer identity.Close()
	}
	root, err := tempRoot()
	if err != nil {
		return err
	}
	work, err := os.MkdirTemp(root, "fluxora-carrier-")
	if err != nil {
		return errors.New("cannot create private carrier directory")
	}
	defer os.RemoveAll(work)
	cmd, err := r.build(r.options, work)
	if err != nil {
		return err
	}
	if s.ctx.Err() != nil {
		return s.ctx.Err()
	}
	log := &readyWriter{kind: r.options.kind, address: make(chan string, 1)}
	cmd.Stderr = log
	kill, err := startProcess(cmd)
	if err != nil {
		return errors.New("could not start bundled Aether")
	}
	exited := make(chan struct{})
	go func() { _ = cmd.Wait(); close(exited) }()
	defer func() {
		kill()
		<-exited
	}()
	timeout := time.NewTimer(bootstrapLimit)
	defer timeout.Stop()
	select {
	case addr := <-log.address:
		r.mu.Lock()
		s.address = addr
		if s.users == 0 {
			r.scheduleIdle(s)
		}
		close(s.ready)
		r.mu.Unlock()
	case <-timeout.C:
		return errors.New("Aether bootstrap timed out")
	case <-s.ctx.Done():
		return s.ctx.Err()
	case <-exited:
		return errors.New("Aether exited during bootstrap")
	}
	select {
	case <-s.ctx.Done():
		return s.ctx.Err()
	case <-exited:
		return errors.New("Aether stopped")
	}
}

func (r *Runtime) Dial(ctx context.Context, target string) (net.Conn, error) {
	if ctx.Value(backgroundCheck{}) != nil {
		// Proxy.URLTest deliberately excludes cancellations from health history.
		return nil, context.Canceled
	}
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	s, err := r.acquire(ctx)
	if err != nil {
		return nil, err
	}
	ok := false
	defer func() {
		if !ok {
			r.release(s)
		}
	}()
	select {
	case <-ctx.Done():
		return nil, ctx.Err()
	case <-s.ready:
		if s.err != nil {
			return nil, s.err
		}
	}
	if s.ctx.Err() != nil {
		return nil, ErrUnavailable
	}
	// x/net checks the SOCKS reply and sends a domain as a domain. Neither
	// resolution nor a retry on the direct network is performed here.
	d, err := proxy.SOCKS5("tcp4", s.address, nil, nil)
	if err != nil {
		return nil, ErrUnavailable
	}
	dialCtx, cancel := context.WithCancel(ctx)
	defer cancel()
	stop := contextutils.AfterFunc(s.ctx, cancel)
	defer stop()
	conn, err := d.(proxy.ContextDialer).DialContext(dialCtx, "tcp", target)
	if err != nil {
		if ctx.Err() != nil {
			return nil, ctx.Err()
		}
		return nil, fmt.Errorf("%w: SOCKS connection failed", ErrUnavailable)
	}
	if s.ctx.Err() != nil || ctx.Err() != nil {
		_ = conn.Close()
		return nil, ErrUnavailable
	}
	ok = true
	return &leasedConn{Conn: conn, release: func() { r.release(s) }}, nil
}

type leasedConn struct {
	net.Conn
	release func()
	once    sync.Once
}

func (c *leasedConn) Close() error {
	defer c.once.Do(c.release)
	return c.Conn.Close()
}

// Aether 2.5 reports the kernel-assigned port only after bootstrap. Discard
// everything else, including child diagnostics, which can contain secrets.
var readyLine = regexp.MustCompile("^(?:\\[[^\\]\\r\\n]* INFO +aether::(?:tor::with_tor|tor|psiphon) *\\] )?\\[\\+\\] (tor|psiphon) is ready; 127\\.0\\.0\\.1:([0-9]{1,5}) leaves through (tor|psiphon)\\r?$")
var wgReadyLine = regexp.MustCompile("^(?:\\[[^\\]\\r\\n]* INFO +aether::socks *\\] )?\\[\\+\\] socks5 server listening on 127\\.0\\.0\\.1:([0-9]{1,5})\\r?$")

type readyWriter struct {
	kind          string
	address       chan string
	line          []byte
	discard, seen bool
}

func (w *readyWriter) Write(p []byte) (int, error) {
	for _, b := range p {
		if w.seen {
			break
		}
		if b == '\n' {
			if !w.discard {
				var rawPort []byte
				if w.kind == "aether-wg" {
					if m := wgReadyLine.FindSubmatch(w.line); m != nil {
						rawPort = m[1]
					}
				} else if m := readyLine.FindSubmatch(w.line); m != nil &&
					string(m[1]) == w.kind && string(m[3]) == w.kind {
					rawPort = m[2]
				}
				if port, err := strconv.ParseUint(string(rawPort), 10, 16); len(rawPort) > 0 && err == nil && port != 0 {
					w.address <- net.JoinHostPort("127.0.0.1", strconv.Itoa(int(port)))
					w.seen = true
				}
			}
			w.line = w.line[:0]
			w.discard = false
		} else if len(w.line) < 512 {
			w.line = append(w.line, b)
		} else {
			w.discard = true
		}
	}
	return len(p), nil
}
