package main

import (
	"context"
	"encoding/json"
	"errors"
	"sync"
	"sync/atomic"
	"time"

	"github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
)

const (
	defaultDelayProbeTimeout = 10 * time.Second
	maxDelayBatchTargets     = 10000
)

// Bind the whole batch under the configuration lock. Never look up a queued
// target in a replacement configuration or hold the lock during a probe.
func snapshotDelayTargets(ctx context.Context, targets []DelayTarget) {
	runLock.Lock()
	defer runLock.Unlock()
	if ctx.Err() != nil {
		return
	}
	wanted := make(map[string]map[string]constant.Proxy)
	for i := range targets {
		target := &targets[i]
		target.proxy = nil
		if target.Url == "" {
			target.Url = constant.DefaultTestURL
		}
		if len(targets) == 1 {
			target.proxy = findDelayProxy(target.Name, target.GroupName)
			return
		}
		if target.GroupName == "" {
			target.proxy = tunnel.Proxies()[target.Name]
			if target.proxy != nil {
				continue
			}
		}
		if wanted[target.GroupName] == nil {
			// Proxy page batches normally contain a single group.
			size := 0
			if len(wanted) == 0 {
				size = len(targets)
			}
			wanted[target.GroupName] = make(map[string]constant.Proxy, size)
		}
		wanted[target.GroupName][target.Name] = nil
	}
	for group, names := range wanted {
		// Keep only requested names, taking the first matching member like
		// findDelayProxy. An explicit group must never fall through globally.
		index := func(members []constant.Proxy) {
			for _, member := range members {
				name := member.Name()
				if prev, ok := names[name]; ok && prev == nil {
					names[name] = member
				}
			}
		}
		if group != "" {
			index(delayGroupMembers(group))
		} else {
			for _, provider := range tunnel.Providers() {
				index(provider.Proxies())
			}
		}
	}
	for i := range targets {
		target := &targets[i]
		if target.proxy == nil {
			target.proxy = wanted[target.GroupName][target.Name]
		}
	}
}

func runDelayTargets(
	ctx context.Context,
	targets []DelayTarget,
	concurrency int,
	probe func(context.Context, DelayTarget) Delay,
	report func([][2]int32),
) []Delay {
	results := make([]Delay, len(targets))
	for i, target := range targets {
		results[i] = Delay{Name: target.Name, Url: target.Url, Value: -1}
	}
	if len(targets) == 0 || ctx.Err() != nil {
		return results
	}
	if concurrency < 1 {
		concurrency = 1
	} else if concurrency > cap(delayTestSlots) {
		concurrency = cap(delayTestSlots)
	}
	if concurrency > len(targets) {
		concurrency = len(targets)
	}

	var completed chan [2]int32
	if report != nil && len(targets) > 1 {
		completed = make(chan [2]int32, concurrency)
	}
	var next atomic.Int32
	var workers sync.WaitGroup
	workers.Add(concurrency)
	for i := 0; i < concurrency; i++ {
		go func() {
			defer workers.Done()
			for ctx.Err() == nil {
				index := next.Add(1) - 1
				if int(index) >= len(targets) {
					return
				}
				result := probe(ctx, targets[index])
				result.Name = targets[index].Name
				result.Url = targets[index].Url
				results[index] = result
				if completed != nil {
					completed <- [2]int32{index, result.Value}
				}
			}
		}()
	}

	if completed == nil {
		workers.Wait()
		return results
	}
	go func() {
		workers.Wait()
		close(completed)
	}()
	ticker := time.NewTicker(40 * time.Millisecond)
	defer ticker.Stop()
	var pending [][2]int32
	for {
		select {
		case value, ok := <-completed:
			if !ok {
				// The ordered final response includes the last partial frame.
				return results
			}
			pending = append(pending, value)
		case <-ticker.C:
			if len(pending) > 0 && ctx.Err() == nil {
				report(pending)
				pending = nil
			}
		}
	}
}

func probeDelayTarget(ctx context.Context, target DelayTarget, timeout time.Duration) Delay {
	result := Delay{Name: target.Name, Url: target.Url, Value: -1}
	if target.proxy == nil {
		return result
	}
	select {
	case delayTestSlots <- struct{}{}:
	case <-ctx.Done():
		return result
	}
	defer func() { <-delayTestSlots }()

	probeCtx, cancel := context.WithTimeout(ctx, timeout)
	defer cancel()

	if probeCtx.Err() != nil {
		return result
	}
	delay, err := target.proxy.URLTest(probeCtx, target.Url, nil)
	if err != nil || delay == 0 {
		result.TimedOut = errors.Is(err, context.DeadlineExceeded)
		return result
	}
	result.Value = int32(delay)
	return result
}

func handleAsyncTestDelays(paramsString string, fn func(string)) {
	parent := currentDelayContext()
	params := TestDelaysParams{}
	if err := json.Unmarshal([]byte(paramsString), &params); err != nil ||
		len(params.Targets) == 0 || len(params.Targets) > maxDelayBatchTargets ||
		len(params.BatchID) > 128 || params.Timeout > time.Minute.Milliseconds() {
		fn("[]")
		return
	}
	for _, target := range params.Targets {
		if target.Name == "" {
			fn("[]")
			return
		}
	}
	if params.Timeout <= 0 {
		params.Timeout = defaultDelayProbeTimeout.Milliseconds()
	}
	if params.Concurrency < 1 {
		params.Concurrency = 1
	} else if params.Concurrency > cap(delayTestSlots) {
		params.Concurrency = cap(delayTestSlots)
	}
	rounds := (len(params.Targets) + params.Concurrency - 1) / params.Concurrency
	batchTimeout := time.Duration(params.Timeout)*time.Millisecond*time.Duration(rounds) +
		10*time.Second
	batch, cancel := context.WithTimeout(parent, batchTimeout)

	go func() {
		defer cancel()
		snapshotDelayTargets(batch, params.Targets)
		var report func([][2]int32)
		if params.BatchID != "" {
			report = func(values [][2]int32) {
				sendMessage(Message{
					Type: DelayBatchMessage,
					Data: map[string]any{"batchId": params.BatchID, "values": values},
				})
			}
		}
		results := runDelayTargets(batch, params.Targets, params.Concurrency, func(
			ctx context.Context,
			target DelayTarget,
		) Delay {
			return probeDelayTarget(
				ctx,
				target,
				time.Duration(params.Timeout)*time.Millisecond,
			)
		}, report)
		data, err := json.Marshal(results)
		if err != nil {
			fn("[]")
			return
		}
		fn(string(data))
	}()
}
