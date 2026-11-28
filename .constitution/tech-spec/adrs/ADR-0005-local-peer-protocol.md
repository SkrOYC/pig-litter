---
id: ADR-0005
status: accepted
date: 2026-11-28
certainty: settled
evidence:
  kind: ruling
  ref: reports/2026-11-25-interview-architecture.md
  date: 2026-11-25
---
# Use the Claude Code local peer protocol

## Context

BND-06 serves local root peers on the same operating-system account. The architecture chose Claude Code's local protocol for PiG-to-PiG and PiG-to-Claude Code messaging. The operator wants a launcher to remain addressable when it reopens its conversation. [Peer exchange flow](../../architecture/flows/exchange-peer-messages.md) [Architecture interview](../../reports/2026-11-25-interview-architecture.md#design-decisions)

## Decision

Use protocol 1 for local peer discovery and socket messages. Resolve a Pig Litter conversation address to its current live endpoint before sending. Return an unreachable result while the conversation is closed. Keep the endpoint's process identity for liveness checks. Message origin labels carry no tool authority. [Peer contract](../contracts/peer-messaging.md)

Return the handoff result promptly. When a socket write is the only evidence, report delivery as unconfirmed. A subsequent hold or refusal can wake the sender with a separate notice tied to the message ID. Report a known failure and leave retry decisions to the sender. [Claude Code message delivery](https://code.claude.com/docs/en/cross-session-messaging#message-delivery) [Peer interoperability findings](../../reports/2026-11-27-interview-techspec.md#peer-interoperability-findings)

## Alternatives considered

The preview uses a Pig Litter-specific registry and wire for local peers. Keeping it alongside the Claude Code wire would require two discovery and message paths. A process address would simplify endpoint lookup and require rediscovery when a launcher reopens. The owner chose one peer protocol and a reusable conversation address. [TechSpec interview rulings](../../reports/2026-11-27-interview-techspec.md#phase-a-rulings)

## Consequences

Verify PiG-to-PiG exchange on released hosts and exercise both directions with Claude Code. Verify that a saved conversation address resolves after reopening and returns unreachable while closed. Claude Code can change its wire independently of PiG. State observed failures and delivery limits for the version in use.
