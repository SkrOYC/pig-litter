# Root tree data

Store Pig Litter coordination metadata in native custom entries in the root conversation. Use the Go definitions in the `persistence.go` file as the versioned format. Each child uses a PiG session log for its own conversation. An ephemeral root keeps coordination state in memory and reports the recovery limit at launch. [Native conversation storage decision](../adrs/ADR-0003-native-conversation-storage.md)

Each custom entry carries integer `formatVersion`, string `rootId`, a string `kind`, and its payload. The table defines the fields shared by admission, recovery, and detached stop.

| Kind | Shared payload fields |
| --- | --- |
| `root` | `state` is `open` or `closed`. A persisted `closed` state marks orderly close. |
| `child` | String `childId`, `parentId`, `name`, `cwd`, and lifecycle `state`. `sessionId` and `sessionFile` are strings when assigned. Optional string `profileName` holds the filename-derived name of the profile selected at launch. The `profile` object stores string `instructions`, `model`, and `reasoningEffort`, a list of string `tools`, and boolean `writes` as resolved at launch. |
| `detached` | The launch record defined by the [detached process contract](../contracts/detached-process.md), keyed by `launchId`. |
| `notice` | String `noticeId`, string `recipientId`, list of string `childIds`, and boolean `delivered`. The recipient's next owner input carries a pending notice. |

For a persistent root, the coordinator appends admission metadata before returning success to the parent. Recovery reads native PiG entries in order and applies the latest metadata for each identity in the root. Verify that a saved session locator refers to the intended PiG conversation. Use the saved profile name and resolved launch settings even if the profile file changes or disappears. [Settings and profile contract](../contracts/settings.md)

Restore cleanly halted work as paused and retain any persisted finished state. Pending steers and undelivered handbacks stay in memory. When a parent next receives a message from its owner, include the notice for its interrupted children. [Halt and recovery flow](../../architecture/flows/halt-and-recover-tree.md) [Architecture resilience](../../architecture/resilience.md)
