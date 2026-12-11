package provider

import (
	"strings"
	"testing"
	"time"

	mihomolog "github.com/metacubex/mihomo/log"
)

func TestNewSubscriptionInfoLogsMalformedValueAsReadableError(t *testing.T) {
	subscription := mihomolog.Subscribe()
	t.Cleanup(func() { mihomolog.UnSubscribe(subscription) })

	NewSubscriptionInfo("upload=not-a-number")

	select {
	case event := <-subscription:
		if strings.Contains(event.Payload, "%!") || !strings.Contains(event.Payload, "failed to parse value 'not-a-number'") {
			t.Fatalf("malformed subscription value log = %q, want a readable parse error", event.Payload)
		}
	case <-time.After(time.Second):
		t.Fatal("timed out waiting for subscription parse warning")
	}
}
