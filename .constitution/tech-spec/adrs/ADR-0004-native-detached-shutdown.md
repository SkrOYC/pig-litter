---
id: ADR-0004
status: accepted
date: 2026-11-28
certainty: settled
evidence:
  kind: ruling
  ref: reports/2026-11-27-interview-techspec.md
  date: 2026-11-28
---
# Stop detached sessions through PiG

## Context

A detached root outlives its launcher and runs in its own PiG process. The launcher keeps stop authority over the original process after reopening. An operator can reopen the detached conversation in another process. Conversation identity alone cannot establish authority to stop that instance. [Detached launch flow](../../architecture/flows/launch-detached-session.md) [TechSpec interview rulings](../../reports/2026-11-27-interview-techspec.md#phase-b-rulings)

## Decision

Start a released PiG process in a supported pane or as held print mode with an independent process group and detached standard streams. The detached extension validates a private launch-specific stop request and invokes PiG's shutdown API. The launcher keeps the stop grant in its tree record and requires cascade acknowledgement before sending the request. Tie the grant to the original process lifetime. Report a confirmed stop only after observing that process exit. [Unattended hosting spike](../../spikes/SPK-PL-OD001.md) [PiG 0.8.0 shutdown API](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/extensions/sdk/context.go#L2533-L2537)

## Alternatives considered

The Sol design lets the detached extension validate the grant and request host shutdown. The Astra design uses a resident direct-parent helper that signals and reaps the child. The helper improves exit evidence and adds a process and terminal forwarding. The owner chose native shutdown inside the existing extension to limit implementation and runtime complexity. [Independent recovery designs](../../reports/2026-11-27-interview-techspec.md#independent-recovery-designs)

## Consequences

Verify shutdown of held print, busy, and pane-hosted sessions. Restart the launcher before stopping the original detached process. Reopen the detached conversation separately and verify its new process survives a stop against the expired grant. If shutdown or exit confirmation fails, expose the limitation and revisit the affected platform design. PiG's SDK discards the return value from its shutdown request, so a call alone gives no exit evidence.
