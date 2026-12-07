//go:build !android || !cgo

package main

import "time"

func trafficNow() time.Time { return time.Now() }
