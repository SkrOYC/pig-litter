# Agent operations contract

Use the Go SDK's tool registration and JSON input schemas. Each call binds the actual agent session to the operation before validating the target. The caller's relationship to a target determines the result. Carry request identifiers and statuses through the Go declarations in the `operations.go` file.

The table defines the shared inputs and results. Identities and addresses are opaque strings. Launch inputs are strings. `timeoutMs` is a positive integer and `cascade` is a boolean. Inputs are required unless marked optional. Every result has a string `status`. A failed operation returns `failed` with a string `reason`.

| Operation | Inputs | Other statuses and fields |
| --- | --- | --- |
| `litter_spawn` | `brief`, `name`, `cwd`. Optional `model`, `reasoningEffort`, and `profile`. | `admitted` with `childId` before the first turn. A later failure reaches the parent as a failure handback. |
| `litter_message` | `text` and a `target` object. The `kind` is `child`, `parent`, or `peer`. A child target requires `childId`, and a peer target requires `address`. | `accepted` or `sent_unconfirmed`. A peer handoff includes `messageId` for later notices. |
| `litter_wait` | `childId` and `timeoutMs` in milliseconds. | `message`, `handback`, `inactive`, `interrupted`, `stopped`, or `timeout`. Content follows the steer path. A queued eligible message satisfies the wait immediately. |
| `litter_state` | `childId`. | `ok` with lifecycle `state`. |
| `litter_pause` | `childId`. | `paused`. |
| `litter_stop` | `childId` and optional `cascade`. | `stopped` or `confirmation_required` with integer `affectedCount`. |
| `litter_peers` | Root caller. | `ok` with a `peers` list. Each item has `name`, `address`, and optional `activity` of `busy` or `idle`. |
| `litter_spawn_detached` | Root caller. The same launch inputs as `litter_spawn`. | `admitted` with `launchId`, conversation `address`, and `form` of `pane` or `background`. |
| `litter_stop_detached` | Launching root, `launchId`, and optional `cascade`. | `stopped`, `already_ended`, or `confirmation_required`. Report `stopped` after confirming original-process exit. |

Tool results carry state and outcome metadata. Use the lifecycle states `active`, `paused`, `finished`, `interrupted`, and `stopped`. Count a session with an active descendant toward the active-session limit. The parent receives explicit messages and final responses through steer delivery. The pending steer limit applies to ordinary messages. Handbacks are exempt. [Delegation flow](../../architecture/flows/delegate-work.md) [Child lifecycle flow](../../architecture/flows/control-child-lifecycle.md)

Name the failure reason, such as an unavailable target, a denied operation, invalid launch input, or an exceeded limit. A wait uses the configured maximum, which defaults to 30 minutes. The waiting parent holds its slot. Canceling the wait leaves the selected child's work running. [Nested work flow](../../architecture/flows/coordinate-nested-work.md)
