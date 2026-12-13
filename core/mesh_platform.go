//go:build !android

package main

func meshServiceReady() bool { return isRunning }
