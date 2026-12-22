package msg

import (
	"context"
	"errors"
	"net"
	"testing"
	"time"
)

func TestStalledControlWrite(t *testing.T) {
	a, b := net.Pipe()
	defer b.Close()
	d := NewControlDispatcher(NewConn(a, NewV1ReadWriter(a)), 50*time.Millisecond)
	d.Run()
	if err := d.Send(&Ping{}); err != nil {
		t.Fatal(err)
	}
	select {
	case <-d.Done():
	case <-time.After(time.Second):
		t.Fatal("blocked write did not close control")
	}
	if d.Send(&Ping{}) == nil {
		t.Fatal("send after close")
	}
}
func TestFullControlQueue(t *testing.T) {
	a, b := net.Pipe()
	defer b.Close()
	d := NewControlDispatcher(NewConn(a, NewV1ReadWriter(a)), 30*time.Millisecond)
	for i := 0; i < cap(d.sendCh); i++ {
		d.sendCh <- &Ping{}
	}
	if !errors.Is(d.Send(&Ping{}), context.DeadlineExceeded) {
		t.Fatal("queue not bounded")
	}
}

func TestWorkRequestTimeoutKeepsControlAlive(t *testing.T) {
	a, b := net.Pipe()
	defer b.Close()
	d := NewControlDispatcher(NewConn(a, NewV1ReadWriter(a)), time.Second)
	defer d.stop()
	for i := 0; i < cap(d.sendCh); i++ {
		d.sendCh <- &Ping{}
	}
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Millisecond)
	defer cancel()
	if !errors.Is(d.SendContext(ctx, &ReqWorkConn{}), context.DeadlineExceeded) {
		t.Fatal("missing timeout")
	}
	<-d.sendCh
	if err := d.Send(&Ping{}); err != nil {
		t.Fatal(err)
	}
}
