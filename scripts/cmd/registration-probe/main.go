package main

import (
	"encoding/json"
	"fmt"
	"os"

	"github.com/MichaelKinsy/PiG/extensions/sdk"
)

func main() {
	path := os.Getenv("PIG_LITTER_TOOLS_FILE")
	if path == "" {
		fmt.Fprintln(os.Stderr, "PIG_LITTER_TOOLS_FILE is required")
		os.Exit(1)
	}

	ext := sdk.New("registration-probe")
	ext.OnSessionStart(func(ctx sdk.Context, _ map[string]any) (any, error) {
		tools, err := ctx.GetAllTools()
		if err != nil {
			return nil, err
		}
		data, err := json.Marshal(tools)
		if err != nil {
			return nil, err
		}
		return nil, os.WriteFile(path, data, 0o600)
	})
	if err := ext.Run(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
