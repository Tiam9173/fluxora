package core

import (
	"reflect"
	"testing"
)

func Test_fragUDPMessage(t *testing.T) {
	type args struct {
		m       udpMessage
		maxSize int
	}
	tests := []struct {
		name string
		args args
		want []udpMessage
	}{
		{
			"no frag",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    0,
					FragCount: 1,
					Data:      []byte("hello"),
				},
				100,
			},
			[]udpMessage{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    0,
					FragCount: 1,
					Data:      []byte("hello"),
				},
			},
		},
		{
			"2 frags",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    0,
					FragCount: 1,
					Data:      []byte("hello"),
				},
				22,
			},
			[]udpMessage{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    0,
					FragCount: 2,
					Data:      []byte("hell"),
				},
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    1,
					FragCount: 2,
					Data:      []byte("o"),
				},
			},
		},
		{
			"4 frags",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    0,
					FragCount: 1,
					Data:      []byte("wow wow wow lol lmao"),
				},
				23,
			},
			[]udpMessage{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    0,
					FragCount: 4,
					Data:      []byte("wow w"),
				},
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    1,
					FragCount: 4,
					Data:      []byte("ow wo"),
				},
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    2,
					FragCount: 4,
					Data:      []byte("w lol"),
				},
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    3,
					FragCount: 4,
					Data:      []byte(" lmao"),
				},
			},
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := fragUDPMessage(tt.args.m, tt.args.maxSize); !reflect.DeepEqual(got, tt.want) {
				t.Errorf("fragUDPMessage() = %v, want %v", got, tt.want)
			}
		})
	}
}

func Test_defragger_Feed(t *testing.T) {
	d := &defragger{}
	type args struct {
		m udpMessage
	}
	tests := []struct {
		name string
		args args
		want *udpMessage
	}{
		{
			"no frag",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     123,
					FragID:    0,
					FragCount: 1,
					Data:      []byte("hello"),
				},
			},
			&udpMessage{
				SessionID: 123,
				Host:      "test",
				Port:      123,
				MsgID:     123,
				FragID:    0,
				FragCount: 1,
				Data:      []byte("hello"),
			},
		},
		{
			"frag 1 - 1/3",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     666,
					FragID:    0,
					FragCount: 3,
					Data:      []byte("hello"),
				},
			},
			nil,
		},
		{
			"frag 1 - 2/3",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     666,
					FragID:    1,
					FragCount: 3,
					Data:      []byte(" shitty "),
				},
			},
			nil,
		},
		{
			"frag 1 - 3/3",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     666,
					FragID:    2,
					FragCount: 3,
					Data:      []byte("world!!"),
				},
			},
			&udpMessage{
				SessionID: 123,
				Host:      "test",
				Port:      123,
				MsgID:     666,
				FragID:    0,
				FragCount: 1,
				Data:      []byte("hello shitty world!!"),
			},
		},
		{
			"frag 2 - 1/2",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     777,
					FragID:    0,
					FragCount: 2,
					Data:      []byte("hello"),
				},
			},
			nil,
		},
		{
			"frag 3 - 2/2",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     778,
					FragID:    1,
					FragCount: 2,
					Data:      []byte(" moto"),
				},
			},
			nil,
		},
		{
			"frag 2 - 2/2",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     777,
					FragID:    1,
					FragCount: 2,
					Data:      []byte(" moto"),
				},
			},
			nil,
		},
		{
			"frag 2 - 1/2 re",
			args{
				udpMessage{
					SessionID: 123,
					Host:      "test",
					Port:      123,
					MsgID:     777,
					FragID:    0,
					FragCount: 2,
					Data:      []byte("hello"),
				},
			},
			&udpMessage{
				SessionID: 123,
				Host:      "test",
				Port:      123,
				MsgID:     777,
				FragID:    0,
				FragCount: 1,
				Data:      []byte("hello moto"),
			},
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := d.Feed(tt.args.m); !reflect.DeepEqual(got, tt.want) {
				t.Errorf("Feed() = %v, want %v", got, tt.want)
			}
		})
	}
}

func Test_defragger_FeedResetsWhenFragmentCountChanges(t *testing.T) {
	d := &defragger{}
	base := udpMessage{SessionID: 1, Host: "test", Port: 53, MsgID: 9}

	first := base
	first.FragID = 0
	first.FragCount = 3
	first.Data = []byte("old")
	if got := d.Feed(first); got != nil {
		t.Fatalf("first incomplete fragment = %#v, want nil", got)
	}

	last := base
	last.FragID = 1
	last.FragCount = 2
	last.Data = []byte("world")
	if got := d.Feed(last); got != nil {
		t.Fatalf("first fragment after count change = %#v, want nil", got)
	}

	first.FragCount = 2
	first.Data = []byte("hello ")
	got := d.Feed(first)
	if got == nil {
		t.Fatal("fragments with the new count did not assemble")
	}
	if string(got.Data) != "hello world" {
		t.Fatalf("assembled data = %q, want %q", got.Data, "hello world")
	}
}

func Test_defragger_FeedFragCountChange(t *testing.T) {
	var d defragger
	if got := d.Feed(udpMessage{MsgID: 0, FragID: 0, FragCount: 2, Data: []byte("ab")}); got != nil {
		t.Fatalf("unexpected early reassembly: %v", got)
	}
	got := d.Feed(udpMessage{MsgID: 0, FragID: 1, FragCount: 2, Data: []byte("cd")})
	if got == nil || string(got.Data) != "abcd" {
		t.Fatalf("got %v, want abcd", got)
	}
	d.Feed(udpMessage{MsgID: 7, FragID: 0, FragCount: 2, Data: []byte("1")})
	if got := d.Feed(udpMessage{MsgID: 7, FragID: 3, FragCount: 4, Data: []byte("4")}); got != nil {
		t.Fatalf("expected nil on mismatched FragCount reset, got %v", got)
	}
}
