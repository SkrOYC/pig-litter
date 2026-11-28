---
verification_commands:
  - name: test
    label: Repository Go tests, race checks, vet, and builds
    command: scripts/test-pig-litter.sh
    exists: true
  - name: probe
    label: Released PiG smoke checks
    command: scripts/verify-pig-litter/stock.sh smoke RUN_DIR
    exists: false
    owner: PL-V001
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
    owner: PL-V001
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
    owner: PL-V001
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
    owner: PL-V001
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
    owner: PL-V001
  - name: child-overlay
    surface: cli
    launch: scripts/verify-pig-litter/stock.sh launch child-overlay RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor child-overlay RUN_DIR
    drive: Open the session list, select a nested child, follow a response and tool state, and submit a steer. Close the view and confirm focus returns to the root.
    drive_kind: manual
    evidence:
      kind: screenshot
      ref: RUN_DIR/child-overlay.png
    cleanup: scripts/verify-pig-litter/stock.sh cleanup child-overlay RUN_DIR
    exists: false
    owner: PL-V001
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
    owner: PL-V001
  - name: claude-code-peer-exchange
    surface: json
    launch: scripts/verify-pig-litter/stock.sh launch claude-code-peer-exchange RUN_DIR
    doctor: scripts/verify-pig-litter/stock.sh doctor claude-code-peer-exchange RUN_DIR
    drive: Start a disposable Claude Code session. Verify discovery, one message in each direction, and a receiver hold or refusal when available.
    drive_kind: manual
    evidence:
      kind: file
      ref: RUN_DIR/claude-code-peer-exchange.jsonl
    cleanup: scripts/verify-pig-litter/stock.sh cleanup claude-code-peer-exchange RUN_DIR
    exists: false
    owner: PL-V001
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
    owner: PL-V001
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
    owner: PL-V001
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

The `scripts/test-pig-litter.sh` file exists and exercises the current repository Go modules. The existing platform workflow registers the preview extension. Stock compatibility requires the candidate host, matching released SDK modules, and stock verification. Preserve the existing native runner coverage while adapting the harness. [Preview platform workflow](../../.github/workflows/verify-pig-platforms.yml) [Preview environment](../../devenv.nix)

## Verification recipes

Use `RUN_DIR` as a fresh directory owned by the verification invocation. The planned verifier prepares isolated profiles, work directories, and fixture sessions. Give settings tests an isolated user configuration directory. Its `doctor` step confirms the released host, candidate registration, and readiness for the recipe. Its `cleanup` step closes the sessions and removes resources it owns. Stage 4 assigns the reserved verification owner `PL-V001` to the creator of that entry point.

Use the release's test-only provider for deterministic checks on 0.8.0. In an isolated profile with `PIG_TEST_FAUX=1`, the published Linux x64 binary returned `stock` for `reply with exactly: stock`. The archive matched the release asset digest. The `pig version` command identified commit `73585394f40cde45fd40889db265179ac3c2af99`. This check establishes the fixture entry point. The following recipes verify Pig Litter behavior. [PiG 0.8.0 fixture registration](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/coding/test_faux_enable.go) [PiG 0.8.0 fixture responses](https://github.com/MichaelKinsy/PiG/blob/v0.8.0/ai/test_faux.go)

| Recipe | Observation |
| --- | --- |
| `stock-install` | Validate the Package, run install validation, install in a clean profile, and start a session. Observe the registered tools and command on each native runner. |
| `headless-hold` | In Linux print mode, keep the root alive during dependent work, handle a child message in the same conversation, and exit after the tree goes idle. Repeat for abort during the hold and on macOS as separate observations. |
| `dependent-sessions` | Launch and steer through stock agent tools. Check a permitted parent-only tool in the child directory, the chosen model, blocked direct and indirect tools, and immediate-parent controls. Exercise nested capacity, writer-directory conflicts, a queued child message ending a wait, and failure handback. |
| `tree-recovery` | Test clean close and abrupt process exit, including an exit after launch acknowledgement and before the first child turn. Reopen through ordinary PiG commands. Check the original profile, child identity, and notice on the next owner input. |
| `child-overlay` | Follow a live nested child in an interactive terminal with compact tool state. Steer it from the view and verify the operator label, stopped state, and return to the root editor. |
| `local-peer-exchange` | Exchange messages between two stock PiG roots. Observe unconfirmed writes and correlated receiver status. Close and reopen the launcher conversation and use its saved address. Exercise offline, invalid, and oversized sends. |
| `claude-code-peer-exchange` | Observe discovery and exchange in both directions. Record Claude Code version and known gaps for the session under test. This recipe requires a working Claude Code session. |
| `detached-stop` | Keep a background detached root alive across launcher exit, then stop it from the restarted launcher during active work. Confirm original-process exit and rejection of the old authority against a reopened replacement. |
| `detached-pane` | Verify actual pane launch and native stop in tmux and iTerm2. Record the pane host version and test fallback, owned cleanup, and preservation of unrelated panes. A real iTerm2 terminal with Automation permission is required for its live result. |

## Checks before dependent implementation

Run the following probes at the earliest point where the relevant released interface can be exercised. A build, package validation, or successful registration establishes setup. Behavior evidence requires running the applicable workflow.

| Question | Decisive probe | Work that depends on it |
| --- | --- | --- |
| Can 0.8.0 hold a headless root? | Run `headless-hold` on Linux x64 with stock PiG. Observe continuation in the same conversation and normal exit. | Headless tree retention and background detached hosting. |
| Can the SDK child host preserve tools, models, and recovery? | Use `dependent-sessions` and `tree-recovery` with a thin child harness. Prove allowed and denied tool behavior, stable identity, and launch profile restoration. | Child host implementation and the operations that require it. |
| Does PiG preserve the admission record? | Use `tree-recovery` around successful admission and first prompt. Recover the acknowledged interruption through the root conversation. | Durable admission and recovery notices. |
| Can PiG end the exact detached process? | Use `detached-stop` on Linux and macOS after launcher restart and during busy or held work. Observe the original process exit and the replacement survive. | Native detached stop support. |
| Can a stock terminal render and steer a child? | Use `child-overlay` with a minimal live child. Observe input, redraw, and focus. | Interactive child overlay. |
| Does the local address resolve across reopen? | Use `local-peer-exchange` with the same saved launcher address before close and after reopen. | Detached reply addressing and peer gateway integration. |

## Upstream recovery wording

The architecture recovery flow distinguishes a clean close from a crash. The BND-05 summary describes only the interrupted result. Route the summary and recovery notice timing to Architecture. The interview also requires reporting acknowledged launches interrupted before their first turn. Stage 4 must preserve those rulings when it sequences recovery work. [Tree record boundary](../architecture/boundaries.yaml#L65-L77) [Recovery flow](../architecture/flows/halt-and-recover-tree.md) [Interview handoff](../reports/2026-11-27-interview-techspec.md#handoff-to-the-techspec-decisions-pass)
