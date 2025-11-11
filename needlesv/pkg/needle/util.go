package needle

import (
	"crypto/rand"
	"fmt"
	"math/big"

	"github.com/pkg/errors"
)

func reverseString(s string) string {
	r := make([]byte, len(s))
	for i := 0; i < len(s); i++ {
		r[i] = s[len(s)-1-i]
	}
	return string(r)
}

// randString generates a random string to be used as a unique identifier for temporary files.
func randString() string {
	r, err := rand.Int(rand.Reader, big.NewInt(100000000))
	if err != nil {
		panic(errors.Wrap(err, "generate random number"))
	}
	return fmt.Sprintf("%08d", r.Int64())
}
