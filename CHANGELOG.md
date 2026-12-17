# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.9.8] - 2026-12-18

One `description:` format fix (`ios-tuist-test-target`), a fixture expectation fix and one
report-only script. The routing evaluation was re-run because a `description:` changed.

### Changed

- `ios-tuist-test-target` description now reads `Use when … . Not for …` like the other nine
  skills (`; not for` became `. Not for`). The wording is otherwise unchanged.

### Fixed

- `tests/fixtures/ci-gaps/EXPECTATIONS.md` accepts either a cache proposal or a reasoned decision
  not to add one: the fixture declares no external dependencies, so `tuist install` has nothing to cache.

### Added

- `scripts/bench-size-vs-usage.sh` (report only) and the
  [slimming review](docs/superpowers/benchmarks/2026-12-16-slimming-review/README.md): a skill body is
  6–18% of the cache-read tokens of a run (an upper bound), and time and cost follow the number of
  turns, not body length. Shortening bodies for speed is not recommended.

### Verification gates

- Routing evaluation, `plugin-only` on `claude-opus-5-5` (Claude Code 2.1.346): 45/45, 0 forbidden-skill
  violations, 0 `eof` rows; [comparison](docs/superpowers/benchmarks/2026-12-18-routing/COMPARISON.md).
  N=1 per case: shows no regression, not an improvement.
- CI on #113 and #114 passed (`ci scripts`, `golden tests`, `skill resources`,
  `fixture pins match matrix`, `fixtures-ok`); the `ci-gaps` fixture job ran on #114.

## [0.9.7] - 2026-12-16

Two behavior fixes (`ios-tuist-restyle`, known-issues entry #9289) plus measurement tooling. No
skill `description:` changed, so the routing evaluation was not re-run.

### Fixed

- Clarify the #9289 known-issues probe result: the resource reached `App.app`
  in the tested fixture; the checklist item stays checked-with-residual-risk.
- `ios-tuist-restyle` now specifies `partial` for mixed conversion and refusal,
  listing each refused target in both Unverified Items and `unverified`. All
  converted and validated targets remain `completed`; all refused remain `refused`
  with `files_changed: []`. The example and workflow diagram follow the same rule.

### Added

- Headless benchmark runner (`scripts/run-skill-bench.sh`) and stream metrics
  (`scripts/bench-stream-metrics.sh`), with collect overrides in
  `scripts/benchmark-isolated-run.sh`. Reference reads after `cd …/references` are counted.
- [N=3 report for six previously unmeasured skills](docs/superpowers/benchmarks/2026-12-14-skill-n3/README.md),
  the [restyle outcome report](docs/superpowers/benchmarks/2026-12-14-restyle-outcome/README.md) and the
  [known-issues wording report](docs/superpowers/benchmarks/2026-12-16-known-issues-wording/README.md).

### Verification gates

- 18 runs (six skills × 3): intended skill selected and valid result block in 18/18, generate and
  build 18/18, test 17/18 (one simulator launch refusal). 12/18 runs read no reference file.
- Restyle outcome: mixed 3/3 `partial`, all refused 3/3 `refused`, all converted 2/3 `completed`
  (one refusal traced to the #9289 wording). After the wording fix, 3/3 `completed`; N=3 on one
  model and one fixture shows no regression but does not prove the fix.
- CI on #107–#110 passed (`ci scripts`, `golden tests`, `skill resources`,
  `fixture pins match matrix`, `fixtures-ok`). The fixture matrix job was skipped on those PRs.

## [0.9.6] - 2026-12-14

Documentation and tooling only; `skills/` and `references/` are unchanged.

### Added

- README routing map and a generated skill-resource graph, with a CI drift check driven by
  `scripts/gen-skill-graph.sh`. Fixed-input tests cover graph changes and relative links in the
  README and workflow documentation.
- [Workflow index](docs/skills/README.md) and ten diagrams that summarize each skill's version
  evidence, decisions, refusal paths, validation, and output contract (#103, checked against each
  `SKILL.md` in #104).
- Read-only `scripts/skill-metrics.sh` and a
  [2026-12-14 source-size baseline](docs/superpowers/benchmarks/2026-12-14-skill-metrics/README.md).
  Word counts and `chars/4` estimates are report-only approximations, not runtime speed results.

### Verification gates

- Codex CLI 0.166.0 was confirmed in an isolated temporary `CODEX_HOME`. Marketplace registration
  failed inside the sandbox because it could not resolve `github.com`. On 2026-12-14, Claude
  measured successful marketplace registration and plugin installation outside the sandbox
  with the same CLI version and a temporary `CODEX_HOME` (both exit 0). `codex plugin list`
  showed `ios-tuist-skills@doulos76-plugins` installed and enabled at 0.9.5, with ten cached
  `SKILL.md` files. This verifies the remote release, not this branch's working copy.
  `codex exec --json` skill-loading observation remains not run.
- Official documentation confirms optional `agents/openai.yaml` metadata and describes JSONL
  events. Local metadata acceptance and actual skill loading remain unverified. No metadata was
  added; adoption remains a v0.10 decision. Sources and exact CLI output are in the
  [Codex research record](docs/superpowers/benchmarks/2026-12-14-skill-metrics/codex-research.md).
- Mermaid grammar parsing is separate from browser rendering. The CLI could not launch Chromium
  in this sandbox. On 2026-12-14, Claude successfully rendered all 12 diagrams in README and the
  skill workflow documents with mermaid-cli outside the sandbox, before the resource graph
  readability change. GitHub PR preview remains not run.


## [0.9.5] - 2026-12-13

### Fixed

- Eight skills (`architecture-review`, `bootstrap`, `ci`, `feature`, `migrate`, `restyle`,
  `scaffold`, `test-target`) now carry an inline `ios-tuist-result` example in `SKILL.md`; before,
  they only linked the contract (#100). A test parses every skill's example and checks its
  `skill:` value.
- `ios-tuist-feature`: four rules that lived only in references are stated in the skill body: never
  edit CI definitions (report the gap with `file:line`), never migrate test infrastructure, no
  placeholder tests, no change of the integration mechanism. `ios-tuist-module`: no placeholder
  tests (#100).

### Changed

- `jdx/mise-action` 5.6.0 (#99).

### Benchmark records

- `docs/superpowers/benchmarks/2026-12-13-skill-block-examples/` (Claude, `claude-opus-5-5`, N=3
  per scenario): `ios-tuist-feature` on `large-graph` and `ios-tuist-test-target` on
  `test-target-candidate` gave 6/6 valid result blocks, 0/3 CI edits, and edge and file counts
  matching the harness. No pre-change baseline exists for these two skills.

### Known limitations

- Six skills (`bootstrap`, `ci`, `migrate`, `restyle`, `scaffold`, `architecture-review`) have an
  example checked only by the parser test, not by a run.
- Rule compliance is measured for `feature` in one scenario only.
- `usage: none-found` and `file:line` range accuracy: see 0.9.4; the layer-skip review finding is
  still not detected (deferred).

## [0.9.4] - 2026-12-06

### Security

- GitHub Actions are pinned to commit SHAs with weekly Dependabot updates (#90); workflows run
  with `contents: read` and checkout no longer persists credentials.
- `validate-fixtures-locally.sh` keeps its caches in an owner-only directory under `$TMPDIR`
  instead of fixed `/tmp` paths (#90).
- README has a Security section on prompt injection from project files (#90).

### Fixed

- `parse-skill-result.sh` rejects a `dependency_edges_added[].usage` that is not `none-found` or
  `<path>:<line>[-<line>]` (#93).
- `ios-tuist-module`: the result block example is inline in `SKILL.md` (#95). Valid blocks went
  from 0/3 to 3/3 (Claude, `claude-opus-5-5`, one scenario).
- `ios-tuist-module`: "never create or edit CI definitions" is stated in `SKILL.md`, not only in a
  reference (#96). 2 of 6 runs before the change edited the CI file; 0 of 3 after.

### Changed

- `actions/checkout` 7.0.1 (#92) and `jdx/mise-action` 5.5.0 (#91).

### Benchmark records

- Module reruns (#94, #95, #96; N=3 each) under `docs/superpowers/benchmarks/2026-12-05-module-*`.

### Known limitations

- Three clean runs do not show the CI-edit behavior is fixed (prior rate 2 of 6).
- In 2 of the 3 last runs the cited CI line range was inaccurate, although the reported gap was
  correct.
- Only the module and dependency result blocks have been measured since their examples were
  added; the other eight skills only link to the contract and were not measured here.
- `usage: none-found` was not exercised for `ios-tuist-module`. The range check does not require
  the end line to be at least the start line.
- The layer-skip review finding is still not detected (deferred).

## [0.9.3] - 2026-11-14

### Fixed

- `ios-tuist-dependency`: the Output Contract example now uses the nine standard section names and
  shows a schema-shaped result block (#83); step 9 says to write `usage: none-found` in the
  `ios-tuist-result` block for an edge with no usage found (#84). Rerun after #84 (Claude, N=3):
  3/3 blocks valid with `none-found`; before it, 0/3 (the `usage` value is not checked by
  `parse-skill-result.sh`).

### Changed

- `tests/fixtures/large-graph` has a CI workflow listing its five test schemes, so the test-scheme
  gap report can cite a `file:line` (#85); its version-evidence golden gained the `ci-workflow`
  source. The scenario 2 expectation no longer requires the product-name caveat sentence, which
  the skill never required (#87).

### Benchmark and decision records

- Routing baseline on `claude-opus-5-5` (#82, 45 cases, plugin 0.9.2, Claude Code 2.1.325):
  45/45, 0 forbidden-skill violations, 0 budget-capped cases. Model, CLI and plugin version differ
  from the 2026-10-31 baseline (`claude-fable-5`, 42/45), whose `description:` fields are
  unchanged. This is the new baseline for opus-5-5 runs.
- Test-scheme gap report smoke (#81, #85, N=1 each): "CI test scheme list not found" reported when
  the fixture had no CI file; `.github/workflows/ci.yml:33-53` cited once it had one. CI files
  were not edited in either run.
- Follow-up 4 diagnosis (#86, read-only): the name-mismatch caveat appeared in 1 of 9 dependency
  reports because the skill does not require it; the missed `SearchFeature` -> `CoreNetworking`
  review finding follows from `ios-tuist-architecture-review` having no layer-skip rule.

### Known limitations

- The layer-skip review finding is still not detected; adding a rule is deferred (skill scope
  decision).
- `parse-skill-result.sh` does not validate the `usage` value. Only the dependency skill was
  changed and measured; other skills that report added edges were not.
- All new smoke and rerun results are N=1 or N=3 on one scenario.

## [0.9.2] - 2026-11-07

### Added

- Consumer-edge checks cover `.external(name:)` dependencies and include
  `kind` (`target`, `project`, `external`) on added and removed JSON edges.
  External usage is searched by product name only; the report warns that
  the product name may differ from the module name when no usage is found.
- Shared CI test scheme coverage check for module extraction and new
  test targets: report gaps or missing CI definitions in Unverified Items,
  Risks / Follow-up and the result block's `unverified` list; never edit CI.

### Fixed

- Test-target scheme guidance: generated schemes belong to non-test
  targets and include their dependent test targets; test targets do not
  get schemes of their own.

### Benchmark and decision records

- Dependency scenario rerun (#77, Claude, N=3, `large-graph` scenario 2): all three
  `ios-tuist-result` blocks valid, `Project.swift` only changed, `.external(name: "RetryKit")`
  on `SearchFeature` only. The cause of the WS-F trial's invalid block is unconfirmed; no skill
  change. Cost about $1.04.
- Routing miss diagnosis (#78, 3 cases x 3 runs, `claude-opus-5-5`, `--budget 1.20`): 9/9
  correct, `Skill` the first tool call every time. This does not confirm the earlier "budget"
  reading and the model differs from the 2026-10-31 baseline (`claude-fable-5`). No
  `description:` change; `--budget` default stays 0.60.

### Known limitations

- The 45-case routing baseline is on `claude-fable-5`; a like-for-like baseline on
  `claude-opus-5-5` has not been run.
- The `.external` edge check has golden tests. The CI test-scheme report is skill text only:
  no test or paid run exercises it yet. The `.external` name-mismatch caveat appeared in 1 of
  3 dependency-rerun reports.

## [0.9.1] - 2026-11-06

### Fixed

- Routing observer (#65): plan-mode plan files written under `~/.claude/plans/` (or
  `$CLAUDE_CONFIG_DIR/plans/`) are recorded as `plan_writes` and no longer end a case
  (7 of 45 cases stopped on them in the 2026-10-13 baseline). Any other write before a
  `Skill` call still stops with `write-tool`.

### Added

- `--agent claude|codex` for `scripts/benchmark-isolated-run.sh` (#66). Codex with-skill
  workdirs get the self-contained skill folders in `.agents/skills/`; run Codex with
  `codex --disable plugins`. `run-routing-eval.sh --agent codex` exits 3 (unsupported):
  `codex exec --json` has no skill-selection event.
- `large-graph` fixture (#67): synthetic Tuist 4.206.0 project with 16 targets, 5 test
  targets and 3 local SwiftPM packages (mixed folder conventions on purpose), pinned in
  the fixture matrix and golden tests.

### Changed

- `scripts/run-routing-eval.sh` `--budget` default raised from 0.30 to 0.60 (#69): at
  0.30, 20 cases ended on the cap and the run scored 39/45.

### Benchmark and decision records

- Routing re-baseline (#68, plugin-only, Claude Code 2.1.316, plugin 0.9.0 era, $0.60/case):
  42/45 (93.3%), 0 forbidden-skill violations, 0 `eof` rows. Same accuracy as 2026-10-13;
  `pos-testtarget-en` now passes, `pos-scaffold-en` was missed.
- Routing pass rule adopted (#69): forbidden violations = 0; accuracy at most 2 cases below
  the latest baseline; no `negative` case selects a plugin skill; fewer than 6 `eof` rows
  and the run records its budget.
- WS-F trial on `large-graph` (#70, N=1 per cell): Claude and Codex, three scenarios each;
  generate, build and test pass in all six runs. Claude's `ios-tuist-result` block was
  invalid in the dependency scenario (Codex: 3/3 valid). Both agents missed the
  `SearchFeature` -> `CoreNetworking` review finding. Tests moved to a new target fall
  outside the CI test schemes.
- Hooks decision (#71): pin-file warning deferred, consumer-edge reminder rejected; no hook
  is implemented (`docs/superpowers/specs/2026-11-06-hooks-decision.md`).

### Verification gates

- Codex 0.160.0 with `--disable plugins` listed 10 `ios-tuist-*` skills in a with-skill
  workdir and 0 in the baseline workdir (#66).
- The `large-graph` fixture generates, builds and passes its five test schemes on Tuist
  4.206.0 (#67).

### Known limitations

- All benchmark and routing results are N=1 per case; a single flip is not a trend.
- Codex's sandbox cannot run `tuist`/`xcodebuild`; the harness `collect` verifies its changes.
- `scripts/skill/check-consumer-edges.sh` does not cover `.external` edges.
- Routing misses remain under-selection of `ios-tuist-feature` and `ios-tuist-test-target`
  descriptions; fixing them needs a separate change and a routing re-run.

## [0.9.0] - 2026-10-13

### Added

- WS-A (#54): read-only skill scripts `scripts/skill/collect-version-evidence.sh`
  (version-safety evidence, `--json`, `--no-commands`) and `scripts/skill/check-consumer-edges.sh`
  (added/removed local target edges with a static `import` search; "no usage found" is never
  proof a dependency is unnecessary). Golden tests on every pinned fixture plus 8 synthetic
  cases (`scripts/run-golden-tests.sh`, CI job `golden tests`).
- WS-C (#57): routing evaluation. `tests/routing/cases.yaml` (45 cases: positive, negative,
  adjacent-skill, official-plugin conflict, ambiguous; Korean and English) and
  `scripts/run-routing-eval.sh`, which records the first `Skill` tool_use from
  `claude -p --output-format stream-json` in fixture copies without `EXPECTATIONS.md`.
  Baseline (plugin-only, Claude Code 2.1.296, plugin 0.8.1): 42/45 (93.3%), no
  forbidden-skill violations; misses are under-selection of `ios-tuist-feature` (2) and
  `ios-tuist-test-target` (1). A PR that changes a skill `description:` re-runs it.
- WS-D (#58, #59): `references/tuist-known-issues.md` (minimum version, exclusion limit,
  tuist/tuist#8337, #8547 and its regressions #9156, #9289) and a monthly
  `known-issues-recheck` workflow (Tuist 4.206.0 and latest). First dispatch: 4.206.0 and
  latest (resolved to 4.211.1) both pass; the #9289 entry is verified on 4.206.0.
- WS-H (#53): benchmark `collect` reports `Tests executed` and `Test: pass-empty` (0 tests),
  raw and generated-excluded changed-file counts.

### Changed

- **Output format (WS-E, #56):** every skill's Output Contract ends with exactly one
  machine-readable `ios-tuist-result` block (spec in `references/output-contract.md`);
  `scripts/parse-skill-result.sh` and `collect` (`BENCH_TRANSCRIPT`) compare its claims with
  measured results.
- **Skill folder structure (WS-B, #55):** each `skills/<skill>/` now contains generated
  copies of the references, templates and scripts it uses
  (`scripts/sync-skill-resources.sh` + `scripts/skill-resources.manifest`; edit the root
  originals only). No `../../` links remain; cross-skill references were replaced by shared
  `references/evidence-driven-debugging.md` and `references/output-contract.md`. Affects
  anyone installing a single skill folder. Skills run the bundled scripts via
  `${CLAUDE_SKILL_DIR}/scripts/...` and fall back to the manual procedure.
- WS-D (#58): `ios-tuist-restyle` links known-issues entries instead of hard-coding
  versions; rule meaning unchanged.

### Fixed

- WS-H (#53): benchmark `prep` no longer copies the fixture's `EXPECTATIONS.md` (the
  grader's answer key) into the agent's workdir. The 2026-09-20 benchmark and the 2026-10-06
  smoke run are footnoted (scores unchanged).

### Verification gates

- `${CLAUDE_SKILL_DIR}` expands to the skill directory (code.claude.com/docs/en/skills);
  a single skill folder copied into a project's `.claude/skills/` ran its bundled script and
  read its references (2026-10-13).
- Skill selection is observable as a stream-json `Skill` tool_use (undocumented; observed on
  Claude Code 2.1.296). `codex exec --json` (0.160.0) has no skill event: Codex routing
  is not evaluated.
- In headless runs without an allow-list, a skill cannot read its own references and
  improvises the result block (`docs/superpowers/benchmarks/2026-10-13-ws-e-smoke/`).
- CI on GitHub runners must authenticate mise's GitHub API calls (`GITHUB_TOKEN`); the shared
  runner IP exhausts the anonymous limit.

### Known limitations

- Routing: 7 runs stopped at plan mode's own plan-file write (`~/.claude/plans/`), which can
  end a case before a later `Skill` call; results are N=1 per case; pass thresholds not set.
- `check-consumer-edges.sh` does not cover package (`.external`) edges.
- Deferred to v0.9.x: WS-F (large-graph fixture, cross-agent harness), WS-G (hooks decision).

## [0.8.1] - 2026-10-12

### Changed

- version-safety (#48): `.tuist-version` is a conditional Tool Version source (#3, after
  `.tool-versions`). It is honored only by `tuistenv` (Tuist 2.x/3.x) or by mise with
  `idiomatic_version_file_enable_tools` including `tuist`; Tuist 4.x never reads it.
  `ios-tuist-migrate` lists it among pin sources.
- version-safety (#47): the Swift axis collects `swiftVersion` from `Tuist.swift` or
  `Tuist/Config.swift` and labels it by Tuist version: consumed (2.x/3.x, dependency
  resolution), stored only (4.0.0-4.184.0), deprecated, ignored (4.184.1+).
- Output format: one new Tool Version Evidence row (`.tuist-version`) and a label column on
  the `swiftVersion` row. Additive; no existing row is removed.

## [0.8.0] - 2026-10-06

### Added

- WS3 (#40): every fixture in the CI matrix has its own `.tool-versions` pin
  (the manual `new-project` and `existing-xcode` scenarios have none);
  `scripts/check-fixture-pins.sh` and `lint.yml`'s `check-pins` job enforce equality
  with `tests/fixtures/ci-matrix.json`.
- WS6 (#43): `scripts/benchmark-isolated-run.sh` adds prep/collect, an isolation guard
  and a dependency-edge snapshot. `benchmark-prep-run.sh` drops hard-coded `/Users/...`
  paths; EXECUTION-GUIDE adds "Isolated runs" (Phases 2-3 documented only). Baseline and
  with-skill sessions use `--setting-sources project`: plain `claude` loads a user-scope
  installed plugin.

### Changed

- WS2 (#39): version-safety collects evidence from every source by Tool Version / Xcode /
  Swift / Manifest compatibility axis. Only Tool Version determines the effective Tuist
  version; conflicts are reported, never fixed, and commands record their cwd.
  `Package.swift` / `Tuist/Package.swift` are no longer Tuist-version sources:
  `swift-tools-version` is Swift evidence.
- WS4 (#41): "Coexisting guidance" in `ios-tuist-feature`, `ios-tuist-dependency` and
  `ios-tuist-restyle`, plus README's "Relationship to the official Tuist plugin" section.
  All 10 descriptions state what the skill does, when to use it and "Not for ...",
  preserving every existing prohibition.
- WS5 (#42): `ios-tuist-bootstrap` stops if the target path or a directory one level below
  contains a `*.xcodeproj` / `*.xcworkspace`, pointing to the official Tuist `migrate` skill.
  `tests/fixtures/existing-xcode/` is a manual scenario, outside the CI matrix.
- CI (#27, #29, #30, #37): duplicate-run handling, a measurement helper, fixture matrix in
  `tests/fixtures/ci-matrix.json`, path-based selection, `lint.yml`, `fixtures-ok` aggregate
  and a weekly full run. No behavior change for skill users. CI-3 was reverted for no gain
  (#34, #35); evidence and decision records are in #33 and #36.

### Fixed

- WS1 (#38): `ios-tuist-module` adds an edge to the new target only from targets with a
  verified usage site (import + moved-symbol reference), with file:line evidence under
  Dependency Changes; "no edge added" is valid. An emptied original test target is
  reported, never deleted. The `App -> NetworkingKit` defect was a spec contradiction
  across SKILL.md, EXPECTATIONS.md and the rubric, not an agent rule violation.
- WS1 follow-up (#44): baseline the project's pre-existing test schemes before moving code,
  re-run them afterwards and never claim success while one fails. A source-less `AppTests`
  left the `App` scheme failing/unstable while old validation said "all passed".
  Updated extract-candidate EXPECTATIONS and fixed the leftover `App` → `NetworkingKit`
  dependency contradiction.

### Breaking changes

- Version-safety output now uses per-axis evidence tables, a `Conflicts` line and cwd for
  live commands; `Effective project version` replaces the single detected version.
  Workflows that parse skill output may be affected.

### Verification gates

- `.xcode-version` / `.swift-version`: no Tuist consumption found (grep of `cli/Sources`
  on tuist/tuist main `9365e96` returned 0 hits); docs not confirmed. The "Tuist does not
  consume this" labels are kept.
- Agent Skills `description` limit: 1024 characters ([specification](https://agentskills.io/specification));
  longest description in this repo is 548.
- `tuist init --help` (4.206.0): "Get started with Tuist in your project." with only
  `--path`. Existing-project support is not clearly documented; bootstrap does not mention
  `tuist init`.
- Official plugin, tuist/agent-plugin `038e54c` (2026-08-18): `generated-projects` still says
  "Use `buildableFolders` instead of `sources` and `resources` globs"; `migrate` converts
  Xcode projects to Tuist.
- Codex: codex-cli 0.160.0 in an isolated CODEX_HOME installed the plugin from
  `.claude-plugin/` alone via `codex plugin marketplace add` + `codex plugin add`
  ("installed, enabled", 10 skills). WS7's generated Codex manifest was not implemented.
  Not verified: Codex invokes the skills at runtime.

### Known limitations

- `swiftVersion` in `Tuist.swift` / `Config.swift` is consumed by Tuist 3.42.2 (`tuist fetch`),
  only stored in the 4.62.0 and 4.184.0 sources that were checked, and deprecated/ignored
  from 4.184.1. The Swift axis does not yet label this per version.
- `.tuist-version` is unused by current Tuist (3.x behavior not verified) and is not a
  Tool Version source.
- On `extract-candidate`, with-skill outcomes varied (extracted / refused / extracted).
  The `App` scheme with a source-less test target is not deterministic: harness `Test: pass`
  does not prove tests ran; changed-file counts include Tuist generation artifacts.
- The 2026-09-20 benchmark's baseline isolation is unverified. Models were not recorded in
  the WS6 acceptance run; evidence: `docs/superpowers/benchmarks/2026-10-06-ws6-smoke/`.

## [0.7.1] - 2026-09-26

### Added

- README: Codex CLI installation instructions (`codex plugin marketplace
  add` / `codex plugin add`), confirmed working against the existing
  `.claude-plugin/marketplace.json` — no marketplace or plugin manifest
  changes were needed.
- README: note the v0.7 (marketplace-distribution) milestone alongside
  the existing v0.1-v0.6 list.

## [0.7.0] - 2026-09-24

### Added

- Skill effectiveness benchmark (Phase 1): baseline-vs-with-skill
  comparison across all 14 fixture scenarios, with real
  `tuist generate`/build/test verification and independent rubric
  scoring, in `docs/superpowers/benchmarks/2026-09-20-skill-effectiveness/`.
- `.claude-plugin/marketplace.json` so this repository can be installed
  as a Claude Code plugin marketplace via `/plugin marketplace add`.

### Changed

- Repository is now public.
- Fixture-validation CI now runs on GitHub-hosted `macos-15` runners
  instead of the temporary self-hosted runner used while the repo was
  private.
- README install instructions now lead with `/plugin marketplace add`
  and `/plugin install`; `--plugin-dir` is documented as the
  local-development path.

## [0.6.0] - 2026-09-20

### Added

- `ios-tuist-scaffold`: authors one explicitly user-named `tuist
  scaffold` template — its `Tuist/Templates/<name>/<name>.swift`
  manifest plus the `.stencil` file(s) it references — matching a shape
  the user describes or points at in existing files. Generates
  `Template.Item.file` + `.stencil` (attribute-substitution-only)
  output; never `.string`/`.directory` items or Stencil control-flow
  syntax. Verifies every authored template by actually running `tuist
  scaffold` in a scratch location, never against the real project tree.
- `scaffold-candidate` fixture: a minimal real Tuist 4.206.0 project
  with a committed `feature` scaffold template, wired into the existing
  fixture-validation CI matrix.

## [0.5.0] - 2026-09-20

### Added

- `ios-tuist-test-target`: creates a new unit, integration, or UI test
  target for one explicitly user-named existing target and enrolls it
  in the relevant scheme's test action, following the project's own
  testing and naming conventions. Represents "integration test" as a
  named `.unitTests` target since Tuist has no distinct product case for
  it. Generates a single labeled placeholder test only — never real
  coverage. Refuses when a test target of the requested kind already
  exists.
- `test-target-candidate` fixture: a real Tuist 4.206.0 project with a
  target that already has a unit test target (FeatureA) and a target
  that doesn't (FeatureB), plus a custom scheme bundling the existing
  test target, wired into the existing fixture-validation CI matrix.

## [0.4.0] - 2026-09-19

### Added

- `ios-tuist-restyle`: converts explicitly user-named targets' folder
  integration from array-based sources:/resources: declarations to
  buildableFolders, gated by a per-target safety checklist grounded in
  real Tuist defects and their regression history (tuist/tuist#8337;
  tuist/tuist#8547 and its later regressions tuist/tuist#9156,
  tuist/tuist#9289). Never sweeps a whole project, never bundles a
  version bump, never silently drops an exclusion pattern.
- `restyle-candidate` fixture: a real Tuist 4.206.0 project with a
  proceed-with-residual-risk target (CleanFeature) and a
  checklist-failing target (ExcludeFeature, with a genuine
  `.glob(excluding:)` exclusion pattern), wired into the existing
  fixture-validation CI matrix.

## [0.3.0] - 2026-09-18

### Added

- `ios-tuist-migrate`: moves a project's pinned Tuist version forward to
  a user-specified target version, updating version-pin sources and the
  minimum manifest syntax the target version actually requires. The only
  skill in this repository permitted to change a project's Tuist version
  pin, and only on explicit request — never bundles a structural/style
  migration into a version bump.
- `migrate-candidate` fixture: a real Tuist 3.42.2 project with a
  verified breaking-change surface (the Tuist 4.0 `Config.swift` ->
  `Tuist.swift` rename and `Target(...)`/`platform:` ->
  `.target(...)`/`destinations:` manifest API change), wired into the
  existing fixture-validation CI matrix at its starting version.

## [0.2.0] - 2026-09-17

### Added

- `ios-tuist-module`: extracts existing code into a new module/target,
  gated by the modularization justification checklist — refuses
  extraction and reports why when the checklist isn't concretely met.
- `ios-tuist-architecture-review`: diagnoses an existing project's
  target graph and dependency direction against modularization
  principles; read-only, reports findings only.
- `ios-tuist-ci`: audits an existing CI workflow for version-pin
  consistency, caching, and redundant steps; applies user-approved
  improvements without reducing validation coverage.
- Extended `references/modularization.md` with an "Applying this
  checklist" section shared by the extraction-gate and diagnostic-review
  use cases.
- `extract-candidate`, `architecture-smells`, and `ci-gaps` fixtures with
  scenario expectations, wired into the existing fixture-validation CI
  matrix.

## [0.1.0] - 2026-09-17

### Added

- `ios-tuist-bootstrap`: creates a new Tuist-based iOS project with a selected
  architecture profile and generate/build/test validation.
- `ios-tuist-feature`: adds features while preserving an existing project's
  conventions.
- `ios-tuist-dependency`: adds, removes, or relocates dependencies at the
  narrowest required target.
- Shared version-safety, source-of-truth, testing, dependency, and
  modularization references.
- Minimal, feature-modular, and clean templates.
- New-project, legacy-Tuist, version-mismatch, and modular fixtures with
  scenario expectations.
- macOS CI validation for fixture generation, builds, and tests.
