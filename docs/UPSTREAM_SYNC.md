# Bettbox Upstream Sync Record

Audit date: 2026-12-19
Upstream: `https://github.com/appshubcc/Bettbox`

## Confirmed history

- The current Fluxora history begins at `e63a2bf` (2026-09-20), an unparented
  snapshot labeled Bettbox+ v1.19.2. The upstream `v1.19.2` tag points to
  `b2d8734e365053d6c6fecd4c50903b8032713717` and is not an ancestor of Fluxora.
  The snapshot differs from that tag, so v1.19.2 is a source-era baseline, not
  evidence of a complete tag-to-tag sync.
- Explicit selective adaptations include `44c5dcf` (Bettbox 1.19.4 streaming
  platform detection and media-card rendering) and `d034a4fd` (delay animation
  alignment, 2026-10-17).
- `readme/CORE_AUDIT.md` records a module-level comparison through Bettbox
  1.19.8. `docs/benchmark/FLUXORA_VS_BETTBOX_MATRIX.md` records a 77-item
  comparison through v1.20.3 (2026-12-06). Neither establishes a later complete
  source sync.
- Patch-id comparison found no exact cherry-pick matches across the inspected
  upstream and Fluxora histories. Fluxora’s later behavior is therefore tracked
  as independent or selective adaptation, not as a direct merge.

## This audit

- Latest official release: `v1.20.5`, release commit
  `1424c8088f5a5ab8b460439f0d6421bc9a263ca1`, published 2026-12-18.
- The `v1.20.5-test` tag is a test tag, not a GitHub Release.
- This audit reuses the v1.20.3 comparison matrix and reviews the cumulative
  `v1.20.3..v1.20.5` source changes. It does not claim Fluxora is fully
  synchronized to v1.20.5.
- The release span contains 120 commits and 436 changed paths in the complete
  local tag comparison. GitHub's compare API response was capped at 300 paths,
  so that response was not used as the complete path count.
- Initial triage classified all 120 commits: 69 KEEP, 17 BLOCKED, 17 REJECT,
  9 ALREADY, 5 ADAPT, 2 SYNC, and 1 PORT. This is retained as the first-pass
  record; the final S06 classifications below take precedence. The full
  decision and path manifests are kept outside the repository under
  `D:\MyASUS\Documents\ChatGPT\codex\fluxora-bettbox-upstream-20261219`.
- Directly synced: `463d02c2` (persist timeout and exclusion preferences) and
  `72905dc4` (Korean and Persian relative-time localization). Adapted:
  `2755b6ec`, `6e0246d9`, `0dab32af`, `2fa58e4f`, and `19a91d29`. Ported the
  Linux TUN authorization lesson from `985e3ba4` without adding capabilities or
  policy files.
- Actual app-layer adaptation: commit `2755b6ec` search debounce behavior was
  adapted so navigation, replacement, and Enter flush a pending search before
  reading its results. The final fix also cancels pending work when the search
  panel is hidden or cleared.
- Background subscription refresh now performs YAML shape checks even when Core
  validation is skipped. Error envelopes, malformed sections, and documents
  without recognized Mihomo structure are rejected before the atomic write;
  provider-only, DNS-only, and rule-only configurations remain accepted.
- Script logs now retain only per-level counts. Script errors omit source
  excerpts and reduce unexpected runtime failures to safe diagnostics while
  preserving the fixed "no proxy nodes" retry signal required by provider
  materialization.
- A compact dashboard subscription card overflow found by widget regression
  tests was fixed locally; this is a Fluxora layout correction, not a Bettbox
  UI port.

## Module decisions

| Area / upstream change | Decision | Fluxora status and rationale |
|---|---|---|
| Profiles and node search (`6e6adcc`), batch node delete (`20d11c6`) | ALREADY | Current profile-node management already supports search, selection, and deleting selected nodes. |
| Inject nodes into a chosen policy group (`4705857`) | ALREADY | WARP and chain injection already allow selecting destination groups and validate cycles. |
| Aggregate member order and usage display (`f6f5928`, `a33d088`) | KEEP | Fluxora has explicit member ordering, synchronization, and its own usage-card design. |
| Delay history and health ranking (`248eb89`) | REJECT | No measured user benefit or stable history semantics justified persistence and ranking behavior; keep existing manual delay testing and selection. |
| Search debounce and compact result updates (`2755b6e`) | ADAPT | Kept Fluxora’s UTF-16-to-scalar conversion and 1,000-result cap; fixed pending-query actions to use current results. |
| Screen-reader semantics (`4709fd2`, `19a91d2`) | ALREADY / NOT_VERIFIED | Fluxora has custom `Semantics` on key profile, proxy, chain, and control widgets. Full screen-reader operation is not verified on every platform. |
| Group-tab animation disposal (`339a0bd`) | KEEP | Fluxora uses its own group navigation and rendering. No matching resource-lifetime defect was reproduced; no animation rewrite was justified. |
| Invalid backup entries are skipped (`18eee86`) | KEEP | Fluxora restore preview identifies invalid profiles and blocks unsafe application; silently skipping would weaken its transactional restore contract. |
| Restore failure detail (`d7c8fc7`) | ALREADY | Fluxora already surfaces structured preflight and restore failures. |
| EasyTier rules left behind after disable/delete (issue `#708`) | ALREADY / NO COUNTERPART FOUND | EasyTier accepts no subnet-rule fields in Fluxora; subnet routes are Tailscale-only. Mesh config is rebuilt from source state and applied transactionally, with rollback on failure. |
| Profile update rejects non-config data (`6e0246d9`) | ADAPT (client) / CORE_REQUIRED (Core semantics) | The client performs YAML shape preflight before a background update can replace the saved file; full Core semantic validation from the upstream change is not implemented. |
| Offline proxy count cache (`0ce2f3bb`) | CORE_REQUIRED | The cached count changes Core config/IPC and Provider reads; no Dart approximation was added. |
| Profile node-count display (`b3aaab31`) | DEFER | It is Dart-only, but adds profile parsing work and no measured UX need justified the extra cache/invalidation behavior. |
| Core parsing, TUN, relay, DNS, and dependency changes (`29975089` and related commits) | CORE_REQUIRED | Core X, Go dependencies, FFI, and network behavior remain unchanged. |
| Smart switch sensitivity / takeover (`fd836fa`, `5019b56`) | REJECT | Changes automatic selection policy and touches Core behavior; no product need justified introducing it. |
| Auto-connect overlay nodes at startup (`54ab91f`) | REJECT | Adds startup connection behavior not required for Fluxora’s explicit connection flow. |
| Shared library-node bindings across scripts (`f2e8010`, `b76a60d`, `211180a`) | KEEP | Fluxora retains constrained provider/script materialization and credential boundaries; broader script-visible node access was not justified. |
| Skip inactive DNS override reload and restore node DNS (`ac89ca7`, `d4a2282`) | KEEP | Fluxora’s DNS registry, strict private-DNS policy, and lifecycle guards remain authoritative; no safe defect requiring this behavior was found. |
| Local rule-set files (`f35d22de`) | DEFER | Path trust, backup migration, and Android sandbox behavior are unresolved; no minimal compatible user-facing gap was established. |
| WebDAV rewrite, wallpaper, TV-specific focus, metered-use prompts, UI refreshes, and broad file splits | KEEP / REJECT | These are product/platform-specific or architectural changes. Fluxora’s existing implementations are retained unless a concrete correctness gap was found. |
| Failover, fallback pool, automatic standby, failure-to-DIRECT | REJECT | Explicit Fluxora product constraint; no such behavior is introduced. |

## Ongoing differences and boundaries

- Fluxora keeps Mihomo Core X v1.19.35 and its local security/performance patches.
- No Go source, Core dependency, build script, FFI/IPC contract, DNS/TUN behavior,
  Mesh, WARP, or chain-proxy implementation was modified in this audit.
- No dependency or asset was added.
- Exact platform/runtime parity remains unverified without the corresponding
  native devices, operating systems, and authorized test networks.

## Final audit supplement (2026-12-19)

- The saved manifests were re-counted: 120 unique commit decisions and 436 path
  records. The 17 items initially marked BLOCKED were reclassified from the
  source: 1 ALREADY (`88e54101`), 3 DEFER (`f35d22de`, `b3aaab31`,
  `280dc6e2`), and 13 CORE_REQUIRED (`223bf4d8`, `12ae54dd`, `4f0fc052`,
  `0ce2f3bb`, `29975089`, `50282b6a`, `0bbe2d03`, `634c2420`, `21d2e971`,
  `695beb81`, `df2ebd94`, `df9f471d`, `7fbbfe39`). No candidate met
  SAFE_APP. The Dart-only node-count display (`b3aaab31`) is DEFER; the
  separate cached Core/IPC count (`0ce2f3bb`) remains CORE_REQUIRED.
- `6e0246d9` is only partially adapted: the client rejects error envelopes,
  malformed YAML sections, and documents with no recognized Mihomo shape
  before a background update can replace the prior file. This is not full Core
  parsing or semantic validation; the latter remains CORE_REQUIRED.
- A focused history-gap review found the checked v1.19.2–v1.20.3 client
  features already present in Fluxora, but the local Bettbox checkout is only
  a v1.20.3 snapshot and the historical manifest contains metadata rather than
  per-commit source decisions. Therefore a complete commit-by-commit audit of
  that earlier span remains NOT_VERIFIED.
- The task acceptance report and raw validation files are outside the repo at
  `D:\MyASUS\Documents\ChatGPT\codex\fluxora-bettbox-upstream-20261219`.
- No Core X, Go, dependency, FFI/IPC, DNS/TUN, Mesh, WARP, or chain-proxy
  implementation changed. No release workflow was triggered because it would
  build a remote ref rather than this dirty local checkout.
- Final S06 mapping for the 17 items first marked `BLOCKED`:
  - `ALREADY`: `88e54101` (shutdown cleanup is present; host TUN lifecycle
    remains runtime-unverified).
  - `DEFER`: `f35d22de` (local rule sources), `b3aaab31` (Dart-only node count
    display; no measured need), `280dc6e2` (Bettbox Windows CI/TUN patch).
  - `CORE_REQUIRED`: `223bf4d8` (push-group update contract),
    `12ae54dd` (complete config semantic/import validation),
    `4f0fc052` (Tailscale upstream-proxy UDP session lifecycle),
    `0ce2f3bb` (provider/config node-count cache), `29975089`, `50282b6a`,
    `0bbe2d03`, `634c2420`, `21d2e971`, `695beb81`, `df2ebd94`, `df9f471d`,
    and `7fbbfe39` (Core, dependencies, build or network data path).
  - No item qualified as `SAFE_APP`; the node-count display and its Core/IPC
    cache are separate changes and are not grouped together.
- Final classification of all 120 commits (supersedes the initial triage):
  `KEEP 69`, `REJECT 17`, `CORE_REQUIRED 13`, `ALREADY 10`, `ADAPT 5`,
  `DEFER 3`, `SYNC 2`, `PORT 1`. Total: 120. Final labels describe decisions; `BLOCKED` / `NOT_VERIFIED` describe validation limits.
- Historical audit of v1.19.2–v1.20.3 remains `NOT_VERIFIED` at the
  commit-by-commit level: the source checkout is a v1.20.3 snapshot and the
  historical list lacks per-commit source decisions. Targeted checks found no
  concrete client omission worth porting.
- The audit script verified 120 classified commits and the local diff manifest
  assertion of 436 path changes. The 17-item reclassification above supersedes
  their initial `BLOCKED` triage labels; the original CSV remains the raw
  first-pass manifest.
- The full Flutter verification on 2026-12-19 reported 5,355 named tests
  passed, 45 skipped, and 0 failed. A subsequent Windows x64 native-script
  run loaded the existing Release `code_forge.dll` (SHA-256
  `29E9EAE518299266F78D9D1B888B4F610BF00EE5B5F297428DA4E1A30FED82EC`):
  the eight non-benchmark `SCRIPT_DLL` test suites reported 212 passed and
  one skipped user-reference fixture. The final provider runtime suite was
  rerun after its assertion correction: 6 passed, 1 skipped (the same private
  reference fixture). Native log redaction, source-excerpt suppression, fixed
  Provider retry signals, ordinary-error no-retry, and Provider materialization
  passed. No real user script or subscription fixture was used.
- The initial `SCRIPT_DLL`-less run had 45 environment-gated skips; the
  follow-up explicitly supplied the existing DLL path and exercised the
  available non-benchmark native suites. Opt-in benchmark suites and the
  private user-reference fixture remain unrun. The raw final runtime JSONL is
  `provider-script-native-final.log` in the external audit directory.
- Windows Release and Android arm64 Debug builds passed. Android passed
  `zipalign -c -P 16 4` and all arm64 ELF `PT_LOAD` alignment checks. Runtime
  on Android, macOS/Linux native builds, and real network/Core scenarios remain
  unverified.
