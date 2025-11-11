package memory

import (
	"context"
	"sync"
	"time"

	"github.com/thavlik/alignmentanalyzer/base/pkg/cache"
)

type cachedItem struct {
	data       []byte
	lastServed time.Time
}

type memoryCache struct {
	cap  int
	data map[string]*cachedItem
	l    sync.Mutex
}

func NewMemoryCache(capacity int) cache.Cache {
	return &memoryCache{
		cap:  capacity,
		data: make(map[string]*cachedItem),
	}
}

func (m *memoryCache) Get(
	ctx context.Context,
	id string,
) ([]byte, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}
	m.l.Lock()
	defer m.l.Unlock()
	el, ok := m.data[id]
	if !ok {
		return nil, cache.ErrNotCached
	}
	el.lastServed = time.Now()
	return el.data, nil
}

func (m *memoryCache) getLRU() string {
	var lru *time.Time
	var key string
	for k, v := range m.data {
		if lru == nil || v.lastServed.Before(*lru) {
			key = k
			lru = &v.lastServed
		}
	}
	return key
}

func (m *memoryCache) Set(
	ctx context.Context,
	id string,
	t time.Duration,
	value []byte,
) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	m.l.Lock()
	defer m.l.Unlock()
	if len(m.data) >= m.cap {
		delete(m.data, m.getLRU())
	}
	m.data[id] = &cachedItem{
		data:       value,
		lastServed: time.Now(),
	}
	return nil
}
func (m *memoryCache) Clear(ctx context.Context) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	m.l.Lock()
	defer m.l.Unlock()
	m.data = make(map[string]*cachedItem)
	return nil
}
