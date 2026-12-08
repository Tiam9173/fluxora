package main

import (
	"context"
	"sync"
)

var (
	delayContextMu                   sync.Mutex
	delayContext, cancelDelayContext = context.WithCancel(context.Background())
)

func currentDelayContext() context.Context {
	delayContextMu.Lock()
	defer delayContextMu.Unlock()
	return delayContext
}

func retireDelayProbes() {
	delayContextMu.Lock()
	defer delayContextMu.Unlock()
	cancelDelayContext()
	delayContext, cancelDelayContext = context.WithCancel(context.Background())
}
