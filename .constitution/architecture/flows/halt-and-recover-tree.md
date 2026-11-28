---
job: JOB-07
capabilities: [CAP-027, CAP-028, CAP-060]
boundaries: [BND-02, BND-03, BND-04, BND-05, BND-06]
view: state
certainty: assumed
assumption: "The target design is unbuilt. Behavior verification through real interfaces has yet to exercise this flow."
---

# Halt a tree and recover interrupted work

The operator halts everything a root owns by ending the root, brings it back by reopening the root, and learns which work a crash interrupted.

```mermaid
stateDiagram-v2
    [*] --> Open: root starts
    Open --> Closed: operator ends the root
    Open --> Crashed: root process dies
    Closed --> Open: operator reopens the root
    Crashed --> Open: operator reopens the root
    state Open {
        [*] --> Restoring
        Restoring --> Running: tree restored
    }
```

## Rules

- Every dependent child lives in the root's process. Ending the root ends every live turn in the tree, and the tree record keeps each session's membership, parent, name, directory, profile, and state.
- While the root is closed or crashed, the peer gateway is down. Nothing in the tree is listed or reachable, and a send to the root fails.
- On reopen after an orderly end, sessions that were active come back paused. On reopen after a crash, sessions that were active come back interrupted.
- After a crash, retain a labeled notice for each parent of an interrupted child. Deliver it with the recipient's next message from its owner. A root's owner is the human operator. A dependent session's owner is its immediate parent. This rule applies in interactive and headless runs.
- Reopening restores state and waits for input. A steer from its parent wakes a restored child in the same conversation, subject to admission.
- To stop work for good, the operator tells the root to stop its children.

## Failure path

- **The root runs without a persisted conversation.** No tree record exists, and the tree is lost when the root ends. Pig Litter states this limitation when such a root first launches a child.
- **The root crashes before writing an admission.** Recover the admissions in the tree record. An acknowledged launch has a record even if the crash precedes the child's first turn.
- **A child's stored conversation can't be reopened.** The child is restored as interrupted, and a steer to it fails with the reason.
- **A steer accepted before the crash wasn't delivered.** It is lost. The sender was told only that it was accepted.
