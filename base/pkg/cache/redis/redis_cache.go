package redis

import (
	"context"
	"fmt"
	"time"

	"github.com/pkg/errors"
	"github.com/redis/go-redis/v9"
	"github.com/thavlik/alignmentanalyzer/base/pkg/cache"
)

type redisCache struct {
	redis     *redis.Client
	keyPrefix string
}

func NewRedisCache(
	redis *redis.Client,
	keyPrefix string,
) cache.Cache {
	return &redisCache{redis, keyPrefix}
}

func (m *redisCache) Get(
	ctx context.Context,
	id string,
) ([]byte, error) {
	v, err := m.redis.Get(
		ctx,
		rk(m.keyPrefix, id),
	).Result()
	if err == redis.Nil {
		return nil, cache.ErrNotCached
	} else if err != nil {
		return nil, errors.Wrap(err, "redis.Get")
	}
	return []byte(v), nil
}

func (m *redisCache) Set(ctx context.Context, id string, t time.Duration, value []byte) error {
	if _, err := m.redis.Set(
		ctx,
		rk(m.keyPrefix, id),
		value,
		t,
	).Result(); err != nil {
		return errors.Wrap(err, "redis.Set")
	}
	return nil
}

func (m *redisCache) Clear(ctx context.Context) error {
	if err := m.redis.Del(
		ctx,
		rk(m.keyPrefix, "*"),
	).Err(); err != nil && err != redis.Nil {
		return errors.Wrap(err, "redis.Del")
	}
	return nil
}

func rk(prefix, id string) string {
	return fmt.Sprintf("%s:%s", prefix, id)
}
