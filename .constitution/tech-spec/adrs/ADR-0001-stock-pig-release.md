---
id: ADR-0001
status: accepted
date: 2026-11-27
certainty: settled
evidence:
  kind: ruling
  ref: reports/2026-11-27-interview-techspec.md
  date: 2026-11-27
---
# Qualify a stock PiG release

## Context

Pig Litter must run on unmodified PiG in interactive and headless modes on Linux and macOS (NFC-01). The checkout uses a patched 0.7.0 host and SDK. The unattended hosting spike measured stock 0.7.0 on Linux. PiG 0.8.0 changes the extension wire and exposes a child's callable tools and current system prompt. [PiG 0.8.0 release notes](https://github.com/MichaelKinsy/PiG/releases/tag/v0.8.0) [Unattended hosting spike](../../spikes/SPK-PL-OD001.md)

## Decision

Qualify stock PiG 0.8.0 with Go extension SDK 0.8.0 first. Build and verify against the matching released tags. Add later PiG releases to the supported set after they pass the same compatibility checks. Use `pig version` to record the release and build identity of the binary under test.

The first stock release starts with a fresh Pig Litter setup. Subsequent Pig Litter releases must preserve compatible tool and configuration contracts or document how callers adapt. Treat persisted tree metadata as versioned Pig Litter data. Follow PiG's session format for child and root conversations. Specify how existing metadata is read or migrated before introducing an incompatible format.

Distribute one source Package through PiG's standard installer. Its manifest can change before the first release independently of the tool and session contracts. [Source package installation](../contracts/package-install.md)

## Alternatives considered

Both interview designs selected 0.8.0. The Sol design emphasized PiG's single extension wire and the rebuild required across the release boundary. The Astra design emphasized direct observations of the child permission set and system prompt. Stock 0.7.0 would reuse the measured Linux hold and requires other ways to observe those child properties. Supporting both would add a second host and SDK combination to the matrix. [Independent host designs](../../reports/2026-11-27-interview-techspec.md#independent-host-designs)

## Consequences

Requalify the Linux headless hold on 0.8.0 before building on it. A failure specific to 0.8.0 reopens the host baseline decision. Verify hold abort, macOS behavior, and the applicable modes on the declared platforms. The initial pins express the target. The compatibility claim settles with released-host behavior evidence.
