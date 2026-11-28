# Local peer contract

Implement protocol 1 in the `peer_protocol.go` file. The same-account Unix domain socket carries one JSON object per line. Use the 1 MiB frame limit when validating a serialized message. Preserve the message ID, sender address, plain-text payload, and request for immediate priority. Correlate subsequent receiver status with the original message ID. [Peer interoperability findings](../../reports/2026-11-27-interview-techspec.md#peer-interoperability-findings) [Claude Code inbox socket](https://code.claude.com/docs/en/cross-session-messaging#the-sessions-inbox-socket)

The gateway shares the following fields with agent operations and detached launch.

| Field | Meaning |
| --- | --- |
| Conversation identity | Stable identifier from the PiG conversation. Reopening the same conversation preserves this identity. |
| Peer address | Opaque send target. A Pig Litter conversation address resolves to a live endpoint. A Claude Code address follows its local protocol. |
| Peer name and activity | Display name and busy or idle state when known. A name can collide. |
| Message ID | Correlation value for the send outcome and any later hold or refusal. |
| Handoff outcome | Accepted when the recipient confirms admission, sent with delivery unconfirmed after a write alone, or failed with a reason. |

Publish only roots whose peer setting is on. Validate a live endpoint before routing. Pass incoming content to steer delivery with its peer label. Preserve the sender's permission class when known. A hold or refusal notice can wake an idle sender. [Peer exchange flow](../../architecture/flows/exchange-peer-messages.md) [Peer protocol decision](../adrs/ADR-0005-local-peer-protocol.md)
