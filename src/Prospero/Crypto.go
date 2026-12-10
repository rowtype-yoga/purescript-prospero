package ffi

import (
	"crypto/sha256"
	"encoding/hex"

	"github.com/i-am-the-slime/iris-go/prim"
)

// Sha256 is the hex SHA-256 of the string's UTF-8, as node:crypto's createHash("sha256") writes
// it: a lone surrogate counts as U+FFFD.
func Sha256(text string) string {
	sum := sha256.Sum256([]byte(prim.ToUTF8(text)))
	return hex.EncodeToString(sum[:])
}
