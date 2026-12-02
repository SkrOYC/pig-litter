---
# RUN_DIR is a fresh directory owned by one verification run.
verification_commands:
  - name: test
    label: Repository Go tests, race checks, vet, and builds
    command: scripts/test-pig-litter.sh
    exists: true
  - name: probe
    label: Released PiG smoke checks
    command: scripts/verify-pig-litter/stock.sh smoke RUN_DIR
    exists: false
    owner: PL-B001
layout:
  - path: package.json
    purpose: PiG Package manifest for the source extension
    exists: false
  - path: extensions/pig-litter/go.mod
    purpose: Extension module and SDK pin
    exists: true
  - path: extensions/pig-litter/operations.go
    purpose: Agent tool registrations, arguments, and outcomes
    exists: true
  - path: extensions/pig-litter/tree.go
    purpose: Tree coordination and serialized admission
    exists: true
  - path: extensions/pig-litter/adapter.go
    purpose: Released PiG child session and event integration
    exists: true
  - path: extensions/pig-litter/persistence.go
    purpose: Pig Litter metadata stored in PiG custom entries
    exists: true
  - path: extensions/pig-litter/config.go
    purpose: Settings and profile parsing and resolution
    exists: true
  - path: extensions/pig-litter/panel.go
    purpose: Interactive session list and child overlay
    exists: true
  - path: extensions/pig-litter/peer_protocol.go
    purpose: Local peer discovery and protocol codec
    exists: false
  - path: extensions/pig-litter/detached.go
    purpose: Native detached launch and process-bound shutdown
    exists: false
  - path: scripts/verify-pig-litter/stock.sh
    purpose: Isolated released-host verification driver
    exists: false
  - path: .github/workflows/verify-pig-platforms.yml
    purpose: Contribution verification on native Linux and macOS runners
    exists: true
  - path: README.md
    purpose: Installation, operation, and known host limits
    exists: true
commit_convention: Use a descriptive summary and explain the reason for a change in the body when needed. Keep code and constitution stage changes in separate commits.
live_verification:
  - name: stock-install
    surface: cli
    launch: scripts/verify-pig-litter/stock.sh launch stock-install RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor stock-install RUN_DIR
    drive: scripts/verify-pig-litter/stock.sh drive stock-install RUN_DIR
    drive_kind: command
    evidence:
      kind: file
      ref: RUN_DIR/install.json
    cleanup: scripts/verify-pig-litter/stock.sh cleanup stock-install RUN_DIR
    exists: false
    owner: PL-B001
  - name: headless-hold
    surface: library
    launch: scripts/verify-pig-litter/stock.sh launch headless-hold RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor headless-hold RUN_DIR
    drive: scripts/verify-pig-litter/stock.sh drive headless-hold RUN_DIR
    drive_kind: command
    evidence:
      kind: file
      ref: RUN_DIR/hold.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup headless-hold RUN_DIR
    exists: false
    owner: PL-B001
  - name: dependent-sessions
    surface: json
    launch: scripts/verify-pig-litter/stock.sh launch dependent-sessions RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor dependent-sessions RUN_DIR
    drive: scripts/verify-pig-litter/stock.sh drive dependent-sessions RUN_DIR
    drive_kind: command
    evidence:
      kind: file
      ref: RUN_DIR/dependent-sessions.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup dependent-sessions RUN_DIR
    exists: false
    owner: PL-B001
  - name: tree-recovery
    surface: data-model
    launch: scripts/verify-pig-litter/stock.sh launch tree-recovery RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor tree-recovery RUN_DIR
    drive: scripts/verify-pig-litter/stock.sh drive tree-recovery RUN_DIR
    drive_kind: command
    evidence:
      kind: file
      ref: RUN_DIR/tree-recovery.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup tree-recovery RUN_DIR
    exists: false
    owner: PL-B001
  - name: child-overlay
    surface: cli
    launch: scripts/verify-pig-litter/stock.sh launch child-overlay RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor child-overlay RUN_DIR
    drive: Open the session list, select a nested child, follow a response and tool state, and submit a steer. Close the view and confirm focus returns to the root.
    drive_kind: manual
    evidence:
      kind: file
      ref: RUN_DIR/child-overlay.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup child-overlay RUN_DIR
    exists: false
    owner: PL-B001
  - name: settings-resolution
    surface: other
    launch: scripts/verify-pig-litter/stock.sh launch settings-resolution RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor settings-resolution RUN_DIR
    drive: scripts/verify-pig-litter/stock.sh drive settings-resolution RUN_DIR
    drive_kind: command
    evidence:
      kind: file
      ref: RUN_DIR/settings-resolution.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup settings-resolution RUN_DIR
    exists: false
    owner: PL-B001
  - name: local-peer-exchange
    surface: json
    launch: scripts/verify-pig-litter/stock.sh launch local-peer-exchange RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor local-peer-exchange RUN_DIR
    drive: scripts/verify-pig-litter/stock.sh drive local-peer-exchange RUN_DIR
    drive_kind: command
    evidence:
      kind: file
      ref: RUN_DIR/local-peer-exchange.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup local-peer-exchange RUN_DIR
    exists: false
    owner: PL-B001
  - name: claude-code-peer-exchange
    surface: json
    launch: scripts/verify-pig-litter/stock.sh launch claude-code-peer-exchange RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor claude-code-peer-exchange RUN_DIR
    drive: Start a disposable Claude Code session. Exchange messages in both directions, steer during a tool batch, and correlate a hold or refusal that wakes an idle sender. Record the permission classes and any unsupported case.
    drive_kind: manual
    evidence:
      kind: file
      ref: RUN_DIR/claude-code-peer-exchange.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup claude-code-peer-exchange RUN_DIR
    exists: false
    owner: PL-B001
  - name: detached-stop
    surface: native
    launch: scripts/verify-pig-litter/stock.sh launch detached-stop RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor detached-stop RUN_DIR
    drive: scripts/verify-pig-litter/stock.sh drive detached-stop RUN_DIR
    drive_kind: command
    evidence:
      kind: file
      ref: RUN_DIR/detached-stop.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup detached-stop RUN_DIR
    exists: false
    owner: PL-B001
  - name: detached-pane
    surface: native
    launch: scripts/verify-pig-litter/stock.sh launch detached-pane RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor detached-pane RUN_DIR
    drive: In a dedicated tmux server or iTerm2 window, launch a detached root, verify its pane and readiness, restart the launcher, and stop the original process. Verify unrelated panes stay open.
    drive_kind: manual
    evidence:
      kind: file
      ref: RUN_DIR/detached-pane.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup detached-pane RUN_DIR
    exists: false
    owner: PL-B001
---
# Implementation guidelines

This decisions pass describes the first stock PiG release of Pig Litter. It uses the project requirements and architecture, as clarified by the TechSpec interview. The checkout at `64da23c` builds against a patched 0.7.0 host. The target pin and planned artifact behavior settle after implementation and released-host checks. [TechSpec interview](../reports/2026-11-27-interview-techspec.md) [Stock PiG decision](adrs/ADR-0001-stock-pig-release.md)

## Code and boundaries

Keep one coordinator per root tree. Serialize admission, lifecycle transitions, and root metadata writes through it. Keep PiG host calls in the session host adapter. Pass the verified caller identity into agent operations and keep session transcript reads in the operator view path. Use PiG's model registry and session APIs for the runtime behavior. [Architecture boundaries](../architecture/boundaries.yaml) [Child session decision](adrs/ADR-0002-dependent-session-host.md)

Resolve settings once for each root start or reopen. Use that configuration for admission. Preserve the original launch profile for a restored child. The Go implementation carries the tool schemas, protocol declarations, and persisted structures. Verify each pinned shape before parallel work depends on it. [Settings contract](contracts/settings.md) [Tree data](data-models/tree-record.md)

Reuse matching parsing, process identity, panel plumbing, and fixture patterns from the checkout. Use ordinary Go formatting and `go vet`. Prefer names and types that express invariants. Reserve comments for API contracts and external constraints that the code cannot express.

The `64da23c` baseline has the following differences from the target.

| Area | Preview behavior | Target record |
| --- | --- | --- |
| Runtime | The extension embeds a PiG runtime. Model selection and peer registration use patched SDK calls. | [Child host decision](adrs/ADR-0002-dependent-session-host.md) and [peer protocol decision](adrs/ADR-0005-local-peer-protocol.md) |
| Agent tools | Stop pauses a subtree. Wait returns and consumes the handback. | [Agent operations contract](contracts/agent-tools.md) |
| Admission and settings | The tree counts running children and tests equal writer directories. The loader reads the child's directory and inline profile definitions. | [Constrained orchestration flow](../architecture/flows/run-constrained-orchestration.md) and [settings contract](contracts/settings.md) |
| Recovery | The preview stores child and team metadata and can recover pending handbacks. | [Root tree data](data-models/tree-record.md) |
| Peer and terminal behavior | The preview uses its own wire and a panel for status and controls. | [Local peer contract](contracts/peer-messaging.md) and [operator view](#operator-view) |

The two interviews record the checked repository evidence for these differences. [Architecture interview findings](../reports/2026-11-25-interview-architecture.md#repository-findings) [TechSpec interview findings](../reports/2026-11-27-interview-techspec.md#repository-and-host-evidence)

## Operator view

Expose the session list through `/pig-litter` in the PiG terminal. Show dependent names, state, profile, and directory. Display detached sessions separately with peer-visible fields. Open a dependent child in a focused component through `Context.Custom`. Present the live conversation with compact tool names and statuses. Label steering from this view as operator input. Use the largest area the host supports and describe its limits. [Follow and steer flow](../architecture/flows/follow-and-steer-child.md) [PiG 0.8.0 focused component](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/extensions/sdk/context.go#L2094-L2123)

## Compatibility and failures

Use the source Package install path. Keep the matching stock host and SDK pins in the module and development configuration. Use PiG's project trust result for the settings contract. Report the failure observed at the operation boundary, including an unsupported host interaction or unconfirmed peer delivery. Preserve the historical successful tool result if a launch is interrupted after acknowledgement. [Source package installation](contracts/package-install.md) [Local peer contract](contracts/peer-messaging.md) [Native storage decision](adrs/ADR-0003-native-conversation-storage.md)

Use tmux pane commands and iTerm2 AppleScript only when the current terminal supports the corresponding operation. Capture the actual pane and process identities before claiming readiness. Use the background form when a pane host is unavailable. An iTerm2 launch uses the host's Automation permission. Verify ownership before cleaning up a partially created pane. [Detached process contract](contracts/detached-process.md) [tmux 3.8 manual](https://github.com/tmux/tmux/blob/3.8/tmux.1) [iTerm2 scripting](https://iterm2.com/documentation-scripting.html)

## Contribution and release verification

The owner chose GitHub Actions for the open source project and delegated the runner split. Use standard hosted runners for Linux x64 and arm64 and macOS x64 and arm64. Run package build and registration and deterministic smoke cases on pull requests. Keep those checks usable without provider credentials. Run live workflows on a release candidate for the interactions the automated checks leave uncovered. The product requirements set platform coverage. Live Claude Code checks on both platforms are outside the release gate. [Verification policy ruling](../reports/2026-11-27-interview-techspec.md#working-assumptions) [Product compatibility meter](../prd/constraints.yaml) [GitHub-hosted runner reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners#standard-github-hosted-runners-for-public-repositories)

Prefer focused behavior checks through the shipped interface. Use isolated unit checks for cases where they provide decisive evidence. Keep test workflows and publication workflows independent. Use the candidate revision, exact binary identity, environment, outcome, and run reference in each verification record. Keep evidence concise and retain full logs with the run. Strip private grants and unrelated conversation content from shared evidence.

Run `scripts/test-pig-litter.sh` for local Go tests, race checks, vet, and builds. The platform workflow checks the official PiG 0.8.0 archives and matching released Go modules. It builds and verifies the Pig Litter registration on Linux and macOS, each on amd64 and arm64. PL-A003 recorded successful registration on all four native runners. Full stock compatibility requires the applicable behavior checks for each declared platform and parent mode under NFC-01. [Native platform workflow](../../.github/workflows/verify-pig-platforms.yml) [PL-A003 registration evidence](../evidence/PL-A003/registration.md) [Product compatibility meter](../prd/constraints.yaml)

## Verification recipes

The planned verifier uses `RUN_DIR` for isolated profiles, work directories, and evidence. Use `PIG_CODING_AGENT_DIR` for the host profile. Give settings tests an isolated user configuration directory and keep test peers and panes scoped to the run. The `doctor` step checks the released host build and the recipe prerequisites. For an early probe, confirm registration of the thin fixture. For acceptance, confirm the exact candidate and required operations. Record which phase and platform produced the result. The `cleanup` step closes sessions and removes resources owned by the run. Stage 4 assigns `PL-B001` to the creator of the verification entry point.

Use the release's test-only provider for deterministic checks on 0.8.0. In an isolated profile with `PIG_TEST_FAUX=1`, the published Linux x64 binary returned `stock` for `reply with exactly: stock`. The archive matched the release asset digest. The `pig version` command identified commit `73585394f40cde45fd40889db265179ac3c2af99`. This check establishes the fixture entry point. The following recipes verify Pig Litter behavior. [PiG 0.8.0 fixture registration](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/coding/test_faux_enable.go) [PiG 0.8.0 fixture responses](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/ai/test_faux.go)

Each recipe needs a readiness observation and enough evidence to reproduce its result.

| Recipe | Readiness | Observation to record |
| --- | --- | --- |
| `stock-install` | Clean profile and the exact candidate source from the [install contract](contracts/package-install.md). | Package validation, install and fresh-session registration. Record the candidate commit, source, host build, tools, and command on each runner. |
| `headless-hold` | Persisted print root and a child held at a known tool boundary. | The root stays alive, handles the message in the same conversation, and exits when the tree goes idle. Record cancellation during the hold and repeat on macOS. |
| `dependent-sessions` | Root, child, and grandchild with separate fixture directories. A tool-start signal identifies the steer boundary. | In the thin fixture, record use of a permitted extension-registered model and a tool supplied only by the parent. Verify the tool runs in the child's directory. Check exclusions through direct calls, tool search, and codemode, including after a late registration attempt. Record steer order, failure handback, and the applicable authority, admission, and wait cases. |
| `tree-recovery` | Persisted root ID and signals for launch acknowledgement and first child turn. | Reopen after orderly close and crash, including a crash between acknowledgement and first turn. Record child identity, the original profile, paused or interrupted state, and notice delivery on owner input. For the shipped tree, verify the saved profile name and resolved settings after editing and removing the file in separate runs. Crash after persisting a finished child with a pending handback. Verify the child stays finished and its parent receives neither the handback nor an interruption notice for that child. |
| `child-overlay` | Interactive terminal with a live nested child. | Capture tool status and conversation display. In the shipped session list, verify the original profile name after reopening a child whose profile file is absent. Record the operator label and actual steer delivery, a refused steer to a stopped child, and restored editor focus. A screenshot can supplement the event record. |
| `settings-resolution` | Isolated user and project files with conflicting values and profiles. | Record trusted and untrusted resolution, whole-profile replacement, and a malformed-file error. Edit files while a root is open. Verify its snapshot, the settings after reopen, and independent settings in a detached root. |
| `local-peer-exchange` | Two run-owned stock roots and discoverable endpoints. Observe recipient admission and rejection in the fixture. | Compare a compatible receipt for admitted input, a write without a receipt, and a rejection. Record their sender results and later notices by message ID. Reopen the launcher and send to its saved address. Exercise offline, invalid, and oversized sends. |
| `claude-code-peer-exchange` | A working released Claude Code session with local messaging and a stock PiG root. | Record version, both directions, delivery during a tool batch, and receiver policy and sender wake for a correlated later notice. Identify unsupported or untested cases. This check follows the separately scoped Claude Code policy. |
| `detached-stop` | Live background process, restartable launcher, and a second unrelated root. | Record survival across launcher exit, rejection of an unrelated root's stop, verified original-process exit after the launcher restarts, and the reopened replacement surviving the old grant. |
| `detached-pane` | Dedicated tmux server or a real iTerm2 window with Automation permission. | Record pane host version, launch, stop, failure fallback, and cleanup. Confirm an unrelated pane stays open. |

Use the following cases when measuring the product constraints. Add the observed result to the named recipe's evidence.

| Constraint | Required cases |
| --- | --- |
| `NFC-01` | `stock-install`, `dependent-sessions`, `headless-hold`, `local-peer-exchange`, `detached-stop`, `detached-pane`, and `child-overlay` cover applicable stock Linux and macOS modes. |
| `NFC-02` | In `dependent-sessions`, exercise excluded direct and indirect calls at each depth. Attempt lifecycle control from an ancestor or other session, and detached launch from a dependent child. In `detached-stop`, attempt stop from an unrelated root. Require zero unauthorized calls or actions. |
| `NFC-03` | In `dependent-sessions`, `local-peer-exchange`, and `detached-stop`, call state, discovery, and lifecycle tools as an immediate parent, ancestor, launcher, and peer where applicable. Count private transcript entries and traces returned by tools. Require zero. |
| `NFC-04` | In `dependent-sessions`, race launches and wakes at capacity and depth. Cover active roots, waiting parents, idle ancestors of active children, and wakes that require multiple ancestor slots. Check equal, nested, and sibling directories and the writer exemptions. Require zero out-of-policy admissions. |
| `NFC-05` | In `dependent-sessions`, wait on a specific child. Cover a queued or later message, handback, selected child crash or stop, an inactive child, an unrelated steer, timeout above the maximum, and expiration. Check return status and delivery through steer. |
| `NFC-06` | In `local-peer-exchange` and `detached-stop`, exercise unavailable targets, unsupported interactions, and a successful socket write with no receipt. Record the reason or uncertainty and the absence of automatic retry. |

## Checks before dependent implementation

Run the following probes at the earliest point where the relevant released interface can be exercised. A build, package validation, or successful registration establishes setup. Behavior evidence requires running the applicable workflow.

| Question | Decisive probe | Work that depends on it |
| --- | --- | --- |
| Can 0.8.0 hold a headless root? | Run `headless-hold` on Linux x64 with stock PiG. Observe continuation in the same conversation and normal exit. | Headless tree retention and background detached hosting. |
| Can the SDK child host preserve tools, models, and recovery? | Use `dependent-sessions` and `tree-recovery` with a thin child harness. Verify the tool ceiling, the registered model, and same-conversation reopen with the original profile. | Child host implementation and the operations that require it. |
| Does PiG preserve the admission record? | Use `tree-recovery` around successful admission and first prompt. Recover the acknowledged interruption through the root conversation. | Durable admission and recovery notices. |
| Can PiG end the exact detached process? | Use `detached-stop` on Linux and macOS after launcher restart and during busy or held work. Observe the original process exit and the replacement survive. | Native detached stop support. |
| Can a stock terminal render and steer a child? | Use `child-overlay` with a minimal live child. Observe input, redraw, and focus. | Interactive child overlay. |
| Does the local address resolve across reopen? | Use `local-peer-exchange` with the same saved launcher address before close and after reopen. | Detached reply addressing and peer gateway integration. |
| Can the peer protocol confirm admission at handoff? | Use `local-peer-exchange` to compare a message-correlated admission receipt, a write without a receipt, and a receiver rejection. Record the receipt and outcome mapping the protocol supports. | The confirmed peer handoff result. |

## Recovery requirements

Architecture `v0.0.2` distinguishes orderly close from a crash and specifies when to deliver a recovery notice. The release check must cover an acknowledged launch interrupted before its first turn. [Tree record boundary](../architecture/boundaries.yaml#L65-L77) [Recovery flow](../architecture/flows/halt-and-recover-tree.md)
