---
id: ADR-0002
status: accepted
date: 2026-11-27
certainty: settled
evidence:
  kind: ruling
  ref: reports/2026-11-27-interview-techspec.md
  date: 2026-11-27
---
# Use native PiG child sessions

## Context

BND-04 runs dependent sessions within the root's lifetime. NFC-02 requires the immediate parent's tool permissions to hold across nesting and indirect calls. A child uses its own working directory and conversation. [Delegation flow](../../architecture/flows/delegate-work.md) [Nested work flow](../../architecture/flows/coordinate-nested-work.md)

## Decision

Create dependent sessions through `Context.CreateAgentSession`. Let PiG manage their model runtime, tool execution, events, and session logs. Bind Pig Litter operations to the actual caller through a child-specific custom tool callback. The tree coordinator retains authority over admission and lifecycle actions. [PiG 0.8.0 child creation and callbacks](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/extensions/sdk/child_session.go)

Resolve a child tool set from the immediate parent's permitted callable implementations and the selected profile. Use the child's native registry so tools use its working directory. Apply explicit exclusions for Model Context Protocol (MCP) tools as needed. Test tool search, codemode, and registration after launch against the same ceiling.

Resolve models with `ModelRegistry.GetAvailable`. Select the explicit launch model, the profile default, or the immediate parent's current model, in that order. Pass the resolved model object to PiG. [PiG 0.8.0 model registry](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/extensions/sdk/model_registry.go) [PiG 0.8.0 callable tools](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/extensions/sdk/child_session_members.go) [PiG 0.8.0 tool filtering](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/coding/extension/tool_filter.go)

## Alternatives considered

The Sol design uses the native registry filters and binds Pig Litter tools through custom callbacks. The Astra design also checks the permitted implementations and compares active and callable tools before starting work. Both use the native child host. An embedded PiG runtime would add control over tool construction and require reproducing the host's live provider registrations and permission behavior. [Independent host designs](../../reports/2026-11-27-interview-techspec.md#independent-host-designs)

## Consequences

Before building on this design, verify a parent-only permitted tool in a distinct child directory, a permitted host-registered model, and blocked direct and indirect calls. Verify same-conversation recovery with the original profile. A missing permitted capability, a successful excluded call, or a failed recovery reopens the hosting decision.
