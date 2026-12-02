package piglitter

import "encoding/json"

// treeEntry holds coordination metadata for a native root conversation entry.
type treeEntry struct {
	FormatVersion int             `json:"formatVersion"`
	RootID        string          `json:"rootId"`
	Kind          string          `json:"kind"`
	Payload       json.RawMessage `json:"payload"`
}
