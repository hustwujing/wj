//go:build !noweb

package wjs

import (
	"embed"

	"github.com/hustwujing/wj/assets"
)

//go:embed dist
var EmbedFS embed.FS

func init() {
	assets.Register(EmbedFS)
}
