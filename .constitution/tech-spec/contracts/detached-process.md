# Detached process contract

Use native process and pane APIs through the Go implementation. Reject a detached launch if the launching root has turned peer messaging off. Pass the brief, name, working directory, launch model, reasoning effort, and profile to the new root as applicable. Give it the launcher's conversation address. Return its own address and pane or background form after it is ready and reachable. Bound startup and report failure if the new root fails to register. If pane creation fails, verify cleanup of that attempt before falling back to background. [Detached launch flow](../../architecture/flows/launch-detached-session.md)

The launcher and its recovery path share the ready launch record with the following fields.

| Field | Type and meaning |
| --- | --- |
| `launchId` | Opaque string for one launch attempt and its authority record. |
| `launcherId`, `conversationId` | String IDs for the owning root and the detached conversation. The detached conversation can reopen in another process. |
| `processIdentity` | Object with integer `pid` and opaque strings `birth` and `scope`. The tuple distinguishes the original process from a replacement. |
| `stopGrant` | Opaque string bound to this launch. Only the launcher's control path and original detached extension hold it. |
| `state` | `live` after readiness or `stopped` after confirmed exit. |

Accept stop only from the launching root with cascade acknowledgement. The private request carries `launchId` and `stopGrant`. The target matches both to its original launch before requesting PiG shutdown. The launcher reports `stopped` after observing exit of the recorded process. A stale locator or an unverified exit gets an explicit outcome. Keep grants out of peer results, tool results, and model context. [Native detached shutdown decision](../adrs/ADR-0004-native-detached-shutdown.md)

Record a persistent launch before returning success. For an ephemeral launcher, state that the stop grant lasts for its process lifetime.
