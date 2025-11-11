package base

import "context"

type Mutex chan struct{}

func NewMutex() Mutex {
	return make(chan struct{}, 1)
}

func (m Mutex) Lock(ctx context.Context) error {
	select {
	case <-ctx.Done():
		return ctx.Err()
	case m <- struct{}{}:
		return nil
	}
}

func (m Mutex) Unlock() {
	select {
	case <-m:
	default:
		panic("unlocking a mutex that was not locked")
	}
}
