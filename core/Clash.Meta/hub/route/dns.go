package route

import (
	"context"
	"encoding/json"
	"errors"
	"strings"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	coreDNS "github.com/metacubex/mihomo/dns"

	"github.com/metacubex/chi"
	"github.com/metacubex/chi/render"
	"github.com/metacubex/http"
	"github.com/miekg/dns"
	"github.com/samber/lo"
)

func dnsRouter() http.Handler {
	r := chi.NewRouter()
	r.Get("/query", queryDNS)
	r.Get("/events", dnsEvents)
	r.Post("/events", recordDNSEvents)
	r.Delete("/events", clearDNSEvents)
	return r
}

func queryDNS(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "no-store")
	name := r.URL.Query().Get("name")
	qTypeStr, _ := lo.Coalesce(strings.ToUpper(r.URL.Query().Get("type")), "A")
	if _, valid := dns.IsDomainName(name); name == "" || !valid {
		render.Status(r, http.StatusBadRequest)
		render.JSON(w, r, newError("invalid query name"))
		return
	}

	qType, exist := dns.StringToType[qTypeStr]
	if !exist {
		render.Status(r, http.StatusBadRequest)
		render.JSON(w, r, newError("invalid query type"))
		return
	}

	ctx, cancel := context.WithTimeout(r.Context(), resolver.DefaultDNSTimeout)
	defer cancel()

	msg := dns.Msg{}
	msg.SetQuestion(dns.Fqdn(name), qType)
	source, _ := lo.Coalesce(r.URL.Query().Get("source"), "core")
	var resp *dns.Msg
	var err error
	started := time.Now()
	switch source {
	case "core":
		if resolver.DefaultResolver == nil {
			render.Status(r, http.StatusInternalServerError)
			render.JSON(w, r, newError("DNS section is disabled"))
			return
		}
		resp, err = resolver.DefaultResolver.ExchangeContext(ctx, &msg)
	case "system":
		resp, err = coreDNS.ExchangeDiagnostic(ctx, &msg, coreDNS.NameServer{Net: "system"})
	case "custom":
		server, parseErr := coreDNS.ParseDiagnosticServer(r.URL.Query().Get("server"))
		if parseErr != nil {
			render.Status(r, http.StatusBadRequest)
			render.JSON(w, r, newError("invalid query server"))
			return
		}
		resp, err = coreDNS.ExchangeDiagnostic(ctx, &msg, server)
	default:
		render.Status(r, http.StatusBadRequest)
		render.JSON(w, r, newError("invalid query source"))
		return
	}
	if err != nil {
		render.Status(r, http.StatusInternalServerError)
		message := "DNS query failed"
		if errors.Is(err, context.DeadlineExceeded) {
			message = "DNS query timeout"
		} else if errors.Is(err, context.Canceled) {
			message = "DNS query cancelled"
		}
		render.JSON(w, r, newError(message))
		return
	}
	if resp == nil {
		render.Status(r, http.StatusBadGateway)
		render.JSON(w, r, newError("empty DNS response"))
		return
	}

	responseData := render.M{
		"Source":     source,
		"DurationMs": float64(time.Since(started)) / float64(time.Millisecond),
		"Status":     resp.Rcode,
		"Question":   resp.Question,
		"TC":         resp.Truncated,
		"RD":         resp.RecursionDesired,
		"RA":         resp.RecursionAvailable,
		"AD":         resp.AuthenticatedData,
		"CD":         resp.CheckingDisabled,
	}

	rr2Json := func(rr dns.RR, _ int) render.M {
		header := rr.Header()
		return render.M{
			"name": header.Name,
			"type": header.Rrtype,
			"TTL":  header.Ttl,
			// OPT uses a pseudo-section rather than the regular RR header.
			"data": strings.TrimPrefix(rr.String(), header.String()),
		}
	}

	if len(resp.Answer) > 0 {
		responseData["Answer"] = lo.Map(resp.Answer, rr2Json)
	}
	if len(resp.Ns) > 0 {
		responseData["Authority"] = lo.Map(resp.Ns, rr2Json)
	}
	if len(resp.Extra) > 0 {
		responseData["Additional"] = lo.Map(resp.Extra, rr2Json)
	}

	render.JSON(w, r, responseData)
}

func dnsEvents(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Cache-Control", "no-store")
	render.JSON(w, r, coreDNS.QueryEvents())
}

func recordDNSEvents(w http.ResponseWriter, r *http.Request) {
	var body struct {
		Enabled *bool `json:"enabled"`
	}
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1024)).Decode(&body); err != nil || body.Enabled == nil {
		render.Status(r, http.StatusBadRequest)
		render.JSON(w, r, newError("enabled must be a boolean"))
		return
	}
	coreDNS.SetEventRecording(*body.Enabled)
	dnsEvents(w, r)
}

func clearDNSEvents(w http.ResponseWriter, r *http.Request) {
	coreDNS.ClearQueryEvents()
	dnsEvents(w, r)
}
