# Local peer contract

Declare the supported protocol revision and implement its codec in the `peer_protocol.go` file. Protocol 1 carries one JSON object per line over the same-account Unix domain socket, with a 1 MiB frame limit. The fields in this table are minimum compatibility requirements drawn from the observations in this specification's interview record. Qualify the codec with released peers. [Peer interoperability findings](../../reports/2026-11-27-interview-techspec.md#peer-interoperability-findings) [Claude Code inbox socket](https://code.claude.com/docs/en/cross-session-messaging#the-sessions-inbox-socket)

| Wire record | Fields needed for the shared contract |
| --- | --- |
| Discovery | `peerProtocol` is the integer `1`. `pid` is an integer. `sessionId`, `messagingSocketPath`, and `name` are strings. Read optional `status`, `procStart`, and `pidDomain` when present. |
| User message | `msgV` is the integer `1`. `type` and `message.role` are `user`. `msg_id` and `from` are strings. `message.content` is text in the peer envelope. Request immediate priority with `priority` set to `now`. |
| Status notice | `type` is `control`, and `action` is `peer_message_status`. `orig_msg_id` identifies the original send. Interpret `held` and `refused` statuses, including the refusal form with `status` set to `expired` and `status_detail` set to `refused`. |

The sender field `from` identifies the reply socket. The text envelope includes that address and uses `from-mode` for the sender's permission class when known. Set it to the actual `prompting` or `bypass` class. [Claude Code inbound controls](https://code.claude.com/docs/en/cross-session-messaging#control-inbound-messages)

The gateway shares the following fields with agent operations and detached launch.

| Field | Meaning |
| --- | --- |
| `conversationId` | Stable string from the PiG conversation. Reopening the same conversation preserves this identity. |
| `address` | Opaque string send target. A Pig Litter conversation address resolves to a live endpoint. A Claude Code address follows its local protocol. |
| `name`, `activity` | Display name and optional `busy` or `idle` state. A name can collide. |
| `messageId` | String used to match the send result with any later `held` or `refused` notice. A notice carries the same `messageId` and its `status`. |
| `status`, `reason` | `accepted` after receiver admission, `sent_unconfirmed` after a write alone, or `failed` with a string `reason`. |

Verify the receipt mapping in the early `local-peer-exchange` probe. Return `accepted` when a compatible receipt for the same `messageId` proves that the receiving gateway admitted the steer. A rejection known at handoff returns `failed` with its reason. When the wire establishes only a successful write, report `sent_unconfirmed` and record the confirmation limit. The send completes without waiting for a model turn.

Publish only roots whose peer setting is on. Validate a live endpoint before routing. Pass incoming content to steer delivery with its peer label. Preserve the sender's permission class when known. A hold or refusal notice can wake an idle sender. [Peer exchange flow](../../architecture/flows/exchange-peer-messages.md) [Peer protocol decision](../adrs/ADR-0005-local-peer-protocol.md)
