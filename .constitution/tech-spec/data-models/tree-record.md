# Root tree data

Store Pig Litter coordination metadata in native custom entries in the root conversation. Use the Go definitions in the `persistence.go` file as the versioned format. Each child uses a PiG session log for its own conversation. An ephemeral root keeps coordination state in memory and reports the recovery limit at launch. [Native conversation storage decision](../adrs/ADR-0003-native-conversation-storage.md)

| Record | Shared fields |
| --- | --- |
| Root identity | `formatVersion`, `rootId` from the PiG conversation, and information that distinguishes clean close from interrupted execution. |
| Dependent child | `childId`, PiG `sessionId` and locator when assigned, immediate `parentId`, `name`, `cwd`, lifecycle `state`, and launch profile. |
| Launch profile | Original system instructions, resolved tool permissions and writer declaration, model, and reasoning effort. |
| Detached launch | `launchId`, peer conversation ID, original process identity, and private stop grant. |
| Pending interruption notice | Notice ID, recipient identity, and interrupted child identities. Deliver the notice on the recipient's next owner input. |

Preserve an acknowledged launch before exposing its result. On reopen, verify that a saved conversation locator refers to the intended PiG session. Restore cleanly halted work as paused. Surface interrupted work with the owner-gated notice. Only the coordinator writes tree metadata. Pending steers and undelivered handbacks stay in memory. [Halt and recovery flow](../../architecture/flows/halt-and-recover-tree.md) [Architecture resilience](../../architecture/resilience.md)
