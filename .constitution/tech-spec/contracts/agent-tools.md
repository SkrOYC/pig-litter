# Agent operations contract

Use the Go SDK's tool registration and JSON input schemas. Each call binds the actual agent session to the operation before validating the target. The caller's relationship to a target determines the result. Carry request identifiers and statuses through the Go declarations in the `operations.go` file.

| Operation | Shared fields and meaning |
| --- | --- |
| `litter_spawn` | Accept `brief`, `name`, `cwd`, and optional `model`, `reasoningEffort`, and `profile`. Successful admission returns `childId` before the first turn. A later failure reaches the parent as a failure handback. |
| `litter_message` | Accept `target` and `text`. Target kind is `child`, `parent`, or `peer`. A child target carries `childId` and a peer target carries `address`. Return the known handoff outcome and a reason for failure. |
| `litter_wait` | Accept `childId` and required `timeoutMs` in milliseconds. Report `message`, `handback`, `inactive`, `interrupted`, `stopped`, or `timeout`. Route the content through steer delivery. A pending eligible message satisfies the wait immediately. |
| `litter_state`, `litter_pause`, and `litter_stop` | Accept `childId`. Return state or the outcome. The stop request accepts `cascade` as an explicit acknowledgement when descendants would end. |
| `litter_peers` | Return eligible local peers with a `name`, `address`, and coarse `activity` when available. Only roots can call this operation. |
| `litter_spawn_detached` | Accept the launch inputs and return `launchId`, the conversation `address`, and `form` of `pane` or `background`. The caller must be a root. |
| `litter_stop_detached` | Accept `launchId` from the caller's launch record and `cascade` acknowledgement. Report confirmed exit, an already ended process, or the observed failure. The caller's authority is scoped to the original launch. |

Tool results carry state and outcome metadata. Use the lifecycle states `active`, `paused`, `finished`, `interrupted`, and `stopped`. Count a session with an active descendant toward the active-session limit. The parent receives explicit messages and final responses through steer delivery. The pending steer limit applies to ordinary messages. Handbacks are exempt. [Delegation flow](../../architecture/flows/delegate-work.md) [Child lifecycle flow](../../architecture/flows/control-child-lifecycle.md)

Name the failure reason, such as an unavailable target, a denied operation, invalid launch input, or an exceeded limit. A wait uses the configured maximum, which defaults to 30 minutes. The waiting parent holds its slot. Canceling the wait leaves the selected child's work running. [Nested work flow](../../architecture/flows/coordinate-nested-work.md)
