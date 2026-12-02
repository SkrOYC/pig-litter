package piglitter

import "github.com/MichaelKinsy/PiG/extensions/sdk"

// Extension constructs Pig Litter for the PiG Go extension loader.
func Extension() *sdk.Extension {
	ext := sdk.New("pig-litter")
	ext.Command("pig-litter", "Show Pig Litter registration status", func(ctx sdk.Context, _ string) error {
		ctx.Notify("Pig Litter is loaded. This build provides stock PiG registration only.", "info")
		return nil
	})
	return ext
}

// Run serves the standalone executable over PiG's extension connection.
func Run() error {
	return Extension().Run()
}
