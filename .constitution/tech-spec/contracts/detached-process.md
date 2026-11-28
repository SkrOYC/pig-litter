# Detached process contract

Use native process and pane APIs through the Go implementation. Reject a detached launch if the launching root has turned peer messaging off. Pass the brief, name, working directory, launch model, reasoning effort, and profile to the new root as applicable. Give it the launcher's conversation address. Return its own address and pane or background form after it is ready and reachable. Bound startup and report failure if the new root fails to register. If pane creation fails, verify cleanup of that attempt before falling back to background. [Detached launch flow](../../architecture/flows/launch-detached-session.md)

| Field | Meaning |
| --- | --- |
| Launch identity | Unique identity of one process launch and its authority record. |
| Launcher and target conversation IDs | Identity for the owning root and peer discovery. The target conversation can reopen in another process. |
| Process identity | Information sufficient to distinguish the original process from a replacement and confirm its exit. |
| Private stop grant | Launch-specific authority available to the original detached extension and the launcher's persisted control path. |

Accept stop only from the launching root with cascade acknowledgement and valid original-process authority. Have the target invoke the host's `Shutdown` method. Report success after observing exit of that process. Treat a stale process locator or an unverified exit as an explicit outcome. Keep grants out of peer results, tool results, and model context. [Native detached shutdown decision](../adrs/ADR-0004-native-detached-shutdown.md)

Record a persistent launch before returning success. For an ephemeral launcher, state that the stop grant lasts for its process lifetime.
