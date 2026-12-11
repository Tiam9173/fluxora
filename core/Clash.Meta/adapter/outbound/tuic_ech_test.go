package outbound

import (
	"context"
	"sync/atomic"
	"testing"

	"github.com/metacubex/mihomo/component/ech"
	"github.com/metacubex/tls"
)

func TestTuicDialTLSConfigAppliesECHToPrivateCopy(t *testing.T) {
	var calls atomic.Int32
	outbound := &Tuic{
		tlsConfig: &tls.Config{ServerName: "tuic.example", MinVersion: tls.VersionTLS13},
		echConfig: &ech.Config{GetEncryptedClientHelloConfigList: func(_ context.Context, serverName string) ([]byte, error) {
			if serverName != "tuic.example" {
				t.Fatalf("ECH server name = %q, want tuic.example", serverName)
			}
			calls.Add(1)
			return []byte{1, 2, 3}, nil
		}},
	}

	first, err := outbound.dialTLSConfig(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	second, err := outbound.dialTLSConfig(context.Background())
	if err != nil {
		t.Fatal(err)
	}
	if first == second {
		t.Fatal("each TUIC dial must receive an independent TLS config")
	}
	if string(first.EncryptedClientHelloConfigList) != string([]byte{1, 2, 3}) ||
		string(second.EncryptedClientHelloConfigList) != string([]byte{1, 2, 3}) {
		t.Fatal("ECH config list was not applied to both dial configs")
	}
	if outbound.tlsConfig.EncryptedClientHelloConfigList != nil {
		t.Fatal("ECH mutated the shared base TLS config")
	}
	if calls.Load() != 2 {
		t.Fatalf("ECH config lookups = %d, want one lookup per dial", calls.Load())
	}
}
