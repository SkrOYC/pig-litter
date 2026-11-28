---
id: ADR-0003
status: accepted
date: 2026-11-28
certainty: settled
evidence:
  kind: ruling
  ref: reports/2026-11-27-interview-techspec.md
  date: 2026-11-28
---
# Store sessions in PiG

## Context

BND-05 ties the durable tree to the root conversation. Reopening a root must recover dependent identities and report interrupted launches. A profile edit applies to new children. Resumed children use their original profile instructions. [Halt and recovery flow](../../architecture/flows/halt-and-recover-tree.md) [TechSpec interview rulings](../../reports/2026-11-27-interview-techspec.md#phase-a-rulings)

## Decision

Use PiG's ordinary session manager for each child conversation. Store the minimum Pig Litter coordination metadata in standard custom entries in the root conversation. Save the child identity, parent, and original launch settings before returning successful admission. Use the recorded PiG session identity to reopen the same conversation. A launch interrupted before the first turn still has an admission to recover. [PiG 0.8.0 session manager](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/extensions/sdk/session_manager_class.go) [PiG 0.8.0 custom entries](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/extensions/sdk/context.go#L708-L724)

Reopening restores the tree and waits for input. Supply the recovery notice with the recipient's next owner message. The owner is the human for a root and the immediate parent for a dependent session. Keep the original system instructions when reopening a child.

## Alternatives considered

The Sol design modeled changes as a chain with recovery receipts. The Astra design used a single entry per state transaction with complete checkpoints. Both explored growth and replay cost. The owner chose to reuse native persistence with minimal metadata. A database beside the conversation would add a second store and an architecture change. [Independent recovery designs](../../reports/2026-11-27-interview-techspec.md#independent-recovery-designs)

## Consequences

Verify ordinary quit, process crash, and reopen on the stock host. Include a crash after successful admission and before the child starts. Confirm that the parent keeps its tool result and receives its notice at the agreed input boundary. Confirm that an ephemeral root states the recovery limitation at launch. This verification covers process crashes. Power-loss durability remains unverified. [PiG 0.8.0 append path](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/internal/codingagent/session.go#L579-L594)
