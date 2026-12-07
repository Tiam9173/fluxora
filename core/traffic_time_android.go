//go:build android && cgo

package main

// #include <time.h>
import "C"
import "time"

// Go's Android time.Local defaults to UTC. Read the device calendar through
// libc for each sample without changing the Core's global timezone or routing.
func trafficNow() time.Time {
	now := time.Now()
	seconds := C.time_t(now.Unix())
	var local C.struct_tm
	if C.localtime_r(&seconds, &local) == nil {
		return now
	}
	return now.In(time.FixedZone("device", int(local.tm_gmtoff)))
}
