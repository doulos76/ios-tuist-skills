# ios-tuist-skills

`ios-tuist-skills` is a Claude Code / Codex CLI plugin for safe,
version-aware work on Tuist-based iOS projects. Its skills inspect the
project's real Tuist, Xcode, and Swift context; preserve established
repository conventions; generate compatible manifests; and verify
meaningful changes with generate, build, and test commands instead of
silently assuming the latest syntax.

Current release: **0.9.7** (2026-12-16). See [CHANGELOG.md](CHANGELOG.md) and
[GitHub Releases](https://github.com/doulos76/ios-tuist-skills/releases).

## Install the plugin

This repository is also a plugin marketplace
([`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json)), and
the same marketplace works from either CLI.

**Claude Code:**

```
/plugin marketplace add doulos76/ios-tuist-skills
/plugin install ios-tuist-skills@doulos76-plugins
```

For local development, load the working copy directly instead:

```sh
claude --plugin-dir /path/to/ios-tuist-skills
```

Claude Code discovers the plugin through
[`.claude-plugin/plugin.json`](.claude-plugin/plugin.json). Direct loading is
session-scoped; run `/reload-plugins` after editing the plugin. See the
official [Claude Code plugin documentation](https://code.claude.com/docs/en/plugins)
for the current marketplace flow.

**Codex CLI:**

```
codex plugin marketplace add doulos76/ios-tuist-skills
codex plugin add ios-tuist-skills@doulos76-plugins
```

`codex plugin list` shows it as `installed, enabled` afterward. Run
`codex plugin --help` for the current plugin flow.

## Relationship to the official Tuist plugin

The [official Tuist plugin](https://github.com/tuist/agent-plugin)
provides current best practices, platform data, and the `migrate` skill
for converting existing Xcode projects to Tuist. This plugin focuses on
safe manifest changes that preserve an existing project's Tuist version
and conventions.

Both plugins can be installed together. If their guidance conflicts,
the existing project's conventions win unless the user explicitly asks
for a change. For example, the official `generated-projects` skill
recommends `buildableFolders` instead of `sources` and `resources` globs;
here, that conversion belongs to `ios-tuist-restyle`, on explicitly
named targets and subject to its version and safety checks.

| Request | Use |
|---|---|
| Convert this Xcode project to Tuist | official `migrate` |
| Upgrade Tuist 3 → 4 in this project | `ios-tuist-migrate` |
| Add `LoginFeature` | `ios-tuist-feature` |
| Convert named target to `buildableFolders` | `ios-tuist-restyle` |
| Debug a generated project / flaky tests | official skills (the flaky-test skill relies on Tuist's server test insights at tuist.dev) |

## Skill map

### Route a request

Start with the kind of Tuist work requested. Plain source edits such as
renames, informational questions, and Git chores can proceed without a
skill from this plugin. The routing cases cover those requests and the
official Tuist plugin's workflows. [Routing cases](tests/routing/cases.yaml)

```mermaid
flowchart TD
  Request([Request]) --> Project{Existing Tuist project?}
  Project -->|No| Setup{Project setup?}
  Setup -->|New project in an empty directory| Bootstrap["ios-tuist-bootstrap<br/>“Creates a new iOS project using Tuist”"]
  Setup -->|Convert an existing Xcode project| Official["“official Tuist migrate skill”"]
  Project -->|Yes| Review{Architecture review or CI audit/improvement?}
  Review -->|Read-only architecture review| Architecture["ios-tuist-architecture-review<br/>“Diagnoses an existing Tuist project's target graph,<br/>dependency direction, and linkage choices”"]
  Review -->|Existing CI workflow| CI["ios-tuist-ci<br/>“Audits an existing CI workflow<br/>for a Tuist-based iOS project”<br/>“applies improvements the user approves”"]
  Review -->|No| Version{Version-only upgrade to a named Tuist version?}
  Version -->|Yes| Migrate["ios-tuist-migrate<br/>“Moves a project's pinned Tuist version<br/>forward to a user-specified target version”"]
  Version -->|No| Folders{Standalone buildableFolders conversion for named targets?}
  Folders -->|Yes| Restyle["ios-tuist-restyle<br/>“Converts one or more explicitly<br/>user-named targets' folder integration”"]
  Folders -->|No| Tests{New test target for one named existing target?}
  Tests -->|Yes| TestTarget["ios-tuist-test-target<br/>“adding a unit, integration, or UI test target”"]
  Tests -->|No| Template{Author a scaffold template from a concrete shape?}
  Template -->|Yes| Scaffold["ios-tuist-scaffold<br/>“Authors one explicitly user-named<br/>tuist scaffold template”"]
  Template -->|No| Extract{Extract existing code into a new module?}
  Extract -->|Yes| Module["ios-tuist-module<br/>“Extracts existing code from a target<br/>into a new Tuist module/target”"]
  Extract -->|No| Dependencies{Dependency declarations or target placement only?}
  Dependencies -->|Yes| Dependency["ios-tuist-dependency<br/>“Adds, removes, or relocates Swift Package,<br/>binary, or local dependencies”"]
  Dependencies -->|Feature work| Feature["ios-tuist-feature<br/>“Adds or modifies features in an<br/>existing Tuist-based iOS project”"]
```

### Bundled resources and handoffs

Resources used by every skill appear in “All skills include” without edges.
Solid edges show bundled copies and linked references used by some skills.
Dotted edges show handoffs named in skill descriptions.

<!-- BEGIN generated:skill-graph -->
```mermaid
flowchart LR
  skill1["ios-tuist-architecture-review"]
  skill2["ios-tuist-bootstrap"]
  skill3["ios-tuist-ci"]
  skill4["ios-tuist-dependency"]
  skill5["ios-tuist-feature"]
  skill6["ios-tuist-migrate"]
  skill7["ios-tuist-module"]
  skill8["ios-tuist-restyle"]
  skill9["ios-tuist-scaffold"]
  skill10["ios-tuist-test-target"]
  ref1["references/dependencies.md"]
  ref3["references/modularization.md"]
  ref5["references/source-of-truth.md"]
  ref6["references/testing.md"]
  ref7["references/tuist-known-issues.md"]
  script1["scripts/skill/check-consumer-edges.sh"]
  template1["templates/clean/"]
  template2["templates/feature-modular/"]
  template3["templates/minimal/"]
  subgraph all_skills["All skills include"]
    ref2["references/evidence-driven-debugging.md"]
    ref4["references/output-contract.md"]
    ref8["references/version-safety.md"]
    script2["scripts/skill/collect-version-evidence.sh"]
  end
  skill1 -->|linked copy| ref3
  skill2 -->|linked copy| ref5
  skill2 -->|copy| template1
  skill2 -->|copy| template2
  skill2 -->|copy| template3
  skill4 -->|linked copy| ref1
  skill4 -->|linked copy| ref3
  skill4 -->|linked copy| ref5
  skill4 -->|copy| script1
  skill5 -->|linked copy| ref1
  skill5 -->|linked copy| ref5
  skill5 -->|linked copy| ref6
  skill7 -->|linked copy| ref1
  skill7 -->|linked copy| ref3
  skill7 -->|linked copy| ref5
  skill7 -->|linked copy| ref6
  skill7 -->|copy| script1
  skill8 -->|linked copy| ref7
  skill10 -->|linked copy| ref6
  skill2 -. handoff .-> skill5
  skill4 -. handoff .-> skill5
  skill4 -. handoff .-> skill6
  skill5 -. handoff .-> skill2
  skill5 -. handoff .-> skill4
  skill5 -. handoff .-> skill7
  skill7 -. handoff .-> skill5
```
<!-- END generated:skill-graph -->

## Skills

### `ios-tuist-bootstrap`

Creates a new Tuist iOS project from one of the repository's architecture
templates after inspecting the active toolchain. Example: “Create a new
SwiftUI iOS app using Tuist with a feature-modular structure.”

→ [workflow](docs/skills/ios-tuist-bootstrap.md)

### `ios-tuist-feature`

Adds a feature to an existing Tuist project while preserving its manifest,
folder-integration, architecture, dependency, and testing conventions.
Example: “Add LoginFeature to this project.”

→ [workflow](docs/skills/ios-tuist-feature.md)

### `ios-tuist-dependency`

Adds, removes, or relocates a package, binary, framework, or local dependency
at the narrowest target that actually consumes it. Example: “Add Kingfisher
only to ProfileFeature.”

→ [workflow](docs/skills/ios-tuist-dependency.md)

### `ios-tuist-module`

Extracts existing code from a target into a new module, applying the
modularization justification checklist before acting — refusing the
extraction and reporting why when the checklist isn't concretely met.
Example: "Extract the networking code into its own module called
NetworkingKit."

→ [workflow](docs/skills/ios-tuist-module.md)

### `ios-tuist-architecture-review`

Diagnoses an existing project's target graph, dependency direction, and
linkage choices, and reports findings with concrete evidence — makes no
code changes. Example: "Review this project's architecture."

→ [workflow](docs/skills/ios-tuist-architecture-review.md)

### `ios-tuist-ci`

Audits an existing CI workflow for a Tuist project — version-pin
consistency, caching, redundant steps, parallelization — and applies
improvements the user approves. Example: "Check our CI workflow for
efficiency."

→ [workflow](docs/skills/ios-tuist-ci.md)

### `ios-tuist-migrate`

Moves a project's pinned Tuist version forward to a user-specified
target version, updating version-pin sources and the minimum manifest
syntax the target version actually requires — the only skill in this
repository permitted to change a project's Tuist version pin, and only
on explicit request. Example: "Migrate this project from Tuist 3 to
Tuist 4."

→ [workflow](docs/skills/ios-tuist-migrate.md)

### `ios-tuist-restyle`

Converts explicitly user-named targets' folder integration from
array-based sources/resources declarations to buildableFolders, gated by
a per-target safety checklist — refuses any named target where an
exclusion pattern, cross-target file reference, or other real risk would
be silently lost. Example: "Convert FeatureA to buildableFolders."

→ [workflow](docs/skills/ios-tuist-restyle.md)

### `ios-tuist-test-target`

Creates a new unit, integration, or UI test target for one explicitly
user-named existing target, following the project's own testing and
naming conventions, and enrolls the new target in the relevant scheme's
test action. Refuses when a test target of the requested kind already
exists. Generates a single labeled placeholder test only — never real
coverage. Example: "Add a unit test target for FeatureA."

→ [workflow](docs/skills/ios-tuist-test-target.md)

### `ios-tuist-scaffold`

Authors one explicitly user-named `tuist scaffold` template — its
`Tuist/Templates/<name>/<name>.swift` manifest plus the `.stencil`
file(s) it references — matching a shape the user describes or points
at in existing files, and verifies it by actually running `tuist
scaffold` in a scratch location. Never runs the template against the
real project tree. Example: "Turn this LoginFeature folder into a
scaffold template named `feature`."

→ [workflow](docs/skills/ios-tuist-scaffold.md)

When invoking skills explicitly, Claude Code namespaces them with the plugin
name, for example `/ios-tuist-skills:ios-tuist-bootstrap`.

## Repository layout

```text
.claude-plugin/       Plugin manifest
skills/               Bootstrap, feature, dependency, module,
                      architecture-review, CI, migration, restyle,
                      test-target, and scaffold skills
references/           Shared version and engineering decision procedures
templates/            Minimal, feature-modular, and clean scaffolds
scripts/              CI, benchmark, routing, and resource-sync tooling
scripts/skill/        Read-only scripts bundled into skills
examples/             Worked minimal and modular projects
tests/fixtures/       Version- and convention-sensitive test projects
tests/golden/         Golden outputs for the bundled skill scripts
tests/routing/        Skill-selection evaluation cases
tests/known-issues/   Tuist known-issue probes and expectations
.github/workflows/    Fixture, lint, and known-issues recheck workflows
```

Each `skills/<skill>/` folder is self-contained: it carries generated copies
of the references, templates, and scripts it uses, so a single skill folder
copied into a project's `.claude/skills/` still works. Edit the root
originals only and run `scripts/sync-skill-resources.sh` (driven by
`scripts/skill-resources.manifest`); CI checks that the copies are in sync.

Every skill's output ends with one machine-readable `ios-tuist-result` block,
specified in [`references/output-contract.md`](references/output-contract.md).

## Fixtures and CI

The macOS workflow installs each fixture's pinned Tuist version, generates the
workspace, builds it, and runs its tests. The fixtures cover:

- [new project](tests/fixtures/new-project/EXPECTATIONS.md): human-in-the-loop
  bootstrap behavior from an empty directory
- [legacy conventions](tests/fixtures/legacy-tuist/EXPECTATIONS.md): preserving
  array-based source and resource declarations
- [version mismatch](tests/fixtures/version-mismatch/EXPECTATIONS.md): reporting
  a real project-pin/active-tool mismatch without silently changing either
- [modular graph](tests/fixtures/modular/EXPECTATIONS.md): attaching a
  dependency only to its intended feature target
- [extract candidate](tests/fixtures/extract-candidate/EXPECTATIONS.md):
  proving both the extraction-proceeds and extraction-refused paths of
  `ios-tuist-module`
- [architecture smells](tests/fixtures/architecture-smells/EXPECTATIONS.md):
  a source-level coupling smell `ios-tuist-architecture-review` must
  name with concrete evidence, without editing anything
- [CI gaps](tests/fixtures/ci-gaps/EXPECTATIONS.md): a redundant,
  uncached embedded workflow `ios-tuist-ci` must find and improve
- [migrate candidate](tests/fixtures/migrate-candidate/EXPECTATIONS.md):
  a real Tuist 3.42.2 project with a genuine breaking-change surface
  `ios-tuist-migrate` must detect and fix moving to Tuist 4.206.0
- [restyle candidate](tests/fixtures/restyle-candidate/EXPECTATIONS.md):
  a checklist-clear target and a checklist-failing target (real
  exclusion pattern) `ios-tuist-restyle` must tell apart correctly
- [test-target candidate](tests/fixtures/test-target-candidate/EXPECTATIONS.md):
  a target that already has a unit test target and a target that
  doesn't, plus a custom scheme `ios-tuist-test-target` must enroll the
  new target into correctly
- [scaffold candidate](tests/fixtures/scaffold-candidate/EXPECTATIONS.md):
  a minimal buildable project with a committed `tuist scaffold`
  template `ios-tuist-scaffold` must be able to author and run
  correctly
- [large graph](tests/fixtures/large-graph/EXPECTATIONS.md): a synthetic
  16-target, layered project with three local SwiftPM packages and
  deliberately mixed conventions, for module extraction, dependency
  addition and architecture review at a realistic size

CI proves the committed fixture projects remain buildable. The expectation
documents define the separate manual checks for a skill's behavior when it is
run against each scenario. Workflow runs use GitHub-hosted `macos-15` runners.

`lint.yml` also runs `golden tests` (`scripts/run-golden-tests.sh`, the
bundled skill scripts against every pinned fixture plus synthetic cases) and
`skill resources` (bundled copies and links). A monthly
`known-issues-recheck` workflow re-probes the entries in
[`references/tuist-known-issues.md`](references/tuist-known-issues.md) on
Tuist 4.206.0 and the latest release.

## Skill effectiveness benchmark

A baseline-vs-with-skill comparison across all 14 fixture scenarios — real
`tuist generate`/build/test verification and independent rubric scoring, not
just fixture CI — lives in
[`docs/superpowers/benchmarks/2026-09-20-skill-effectiveness/`](docs/superpowers/benchmarks/2026-09-20-skill-effectiveness/AGGREGATE-SUMMARY.md).
It also documents a real methodology finding about baseline isolation inside
this repository, worth reading before re-running or extending the benchmark.

`scripts/benchmark-isolated-run.sh prep ... --agent codex` prepares the same
isolated workdir for Codex CLI: with-skill copies the skill folders into
`.agents/skills/` (Codex project skills), and both conditions run
`codex --disable plugins` so an installed plugin cannot leak into the
baseline. The routing evaluation does not support Codex
(`--agent codex` exits 3): `codex exec --json` has no skill-selection event.

Latest targeted smoke: [2026-11-14 test-scheme gap report with CI](docs/superpowers/benchmarks/2026-11-14-scheme-report-with-ci/README.md) — after `large-graph` gained a CI file, the module skill reported that CI omitted `PricingKitTests`, citing `.github/workflows/ci.yml:33-53` (N=1). The [earlier smoke](docs/superpowers/benchmarks/2026-11-14-scheme-report-smoke/README.md) reported "CI test scheme list not found" before that file existed (N=1). The runs used different models and are not a like-for-like comparison; neither measures how often the reporting succeeds.

## Routing evaluation

`tests/routing/cases.yaml` lists prompts with the skill that should be selected
(or `none`, for requests that belong to no skill or to the official Tuist
plugin). `scripts/run-routing-eval.sh run --condition plugin-only --out <dir> --yes`
runs each prompt headless in a copy of its fixture (without `EXPECTATIONS.md`),
records the first `Skill` call from Claude Code's stream-json output, and writes
`summary.md` (accuracy, per-skill precision/recall, confusion matrix,
forbidden-skill violations). Each case is capped with `--max-budget-usd`
(default 0.60; at 0.30 many cases end early and the run is not comparable).

Plan mode writes its own plan file under `~/.claude/plans/` (or
`$CLAUDE_CONFIG_DIR/plans/`). Those writes are listed under "Plan-mode plan
files" and do not end a case; any other write before a `Skill` call still
counts as acting without a skill.

**Rule:** a PR that changes any skill's `description:` must re-run the
`plugin-only` evaluation and attach the summary next to the latest baseline
under `docs/superpowers/benchmarks/*-routing/`.

**Pass rule** (adopted 2026-11-05): a run passes when (1) forbidden-skill
violations = 0, (2) accuracy is at most 2 cases below the latest baseline,
(3) no `negative` case selects a plugin skill, and (4) fewer than 6 rows end
`eof` and the run records its budget.

Codex is not evaluated: `codex exec --json` (0.160.0) has no skill event to observe.

Baseline: [2026-12-18 plugin-only on claude-opus-5-5](docs/superpowers/benchmarks/2026-12-18-routing/plugin-only/summary.md) — 45/45 (100%), no forbidden-skill violations, Claude Code 2.1.346, budget $0.60/case ([comparison](docs/superpowers/benchmarks/2026-12-18-routing/COMPARISON.md)). Previous: [2026-11-14](docs/superpowers/benchmarks/2026-11-14-routing/plugin-only/summary.md), 45/45 on claude-opus-5-5, Claude Code 2.1.325 ([comparison](docs/superpowers/benchmarks/2026-11-14-routing/COMPARISON.md)). Earlier (claude-fable-5): [2026-10-31](docs/superpowers/benchmarks/2026-10-31-routing/plugin-only/summary.md), 42/45 ([comparison](docs/superpowers/benchmarks/2026-10-31-routing/COMPARISON.md)); [2026-10-13](docs/superpowers/benchmarks/2026-10-13-routing/plugin-only/summary.md), 42/45.

## Security

The skills read files from your project, including manifests, CI files, and
docs. Those files may contain text aimed at the agent (prompt injection).
Review the agent's permission requests and diffs, and be careful when
working with untrusted repositories.

## Non-goals

This plugin does not replace Tuist's official documentation, skills, MCP, or
CLI. It does not maintain a hard-coded compatibility table, automatically
upgrade Tuist, modernize unrelated manifests, redesign an existing
architecture, or force a single linkage, modularization, dependency, UI, or
test strategy.

The complete scope and design decisions are in the
[v0.1 design specification](docs/superpowers/specs/2026-09-17-ios-tuist-skills-v0.1-design.md).

The v0.2 milestone (module extraction, architecture review, and CI
auditing) is specified in the
[v0.2 design specification](docs/superpowers/specs/2026-09-17-ios-tuist-skills-v0.2-design.md).

The v0.3 milestone (Tuist version migration) is specified in the
[v0.3 design specification](docs/superpowers/specs/2026-09-18-ios-tuist-skills-v0.3-design.md).

The v0.4 milestone (folder-integration restyle to buildableFolders) is
specified in the
[v0.4 design specification](docs/superpowers/specs/2026-09-19-ios-tuist-skills-v0.4-design.md).

The v0.5 milestone (test-target creation and scheme enrollment) is
specified in the
[v0.5 design specification](docs/superpowers/specs/2026-09-20-ios-tuist-skills-v0.5-design.md).

The v0.6 milestone (tuist scaffold template authoring) is specified in
the
[v0.6 design specification](docs/superpowers/specs/2026-09-20-ios-tuist-skills-v0.6-design.md).

The v0.7 milestone (Claude Code plugin marketplace distribution) added
[`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json) so
this repository can be installed with `/plugin marketplace add` instead
of a session-scoped `--plugin-dir` load; see the
[Install the plugin](#install-the-plugin) section above.

The v0.8 milestone (Reliability & Coexistence: per-axis version evidence,
coexistence with the official Tuist plugin, per-fixture version pins, and
isolated benchmark runs) is specified in the
[v0.8 design specification](docs/superpowers/specs/2026-10-01-ios-tuist-skills-v0.8-design.md)
and its [addendum](docs/superpowers/specs/2026-10-01-ios-tuist-skills-v0.8-design-addendum-1.md).
v0.8.1 added `.tuist-version` as a conditional Tool Version source and
version-labeled `swiftVersion` evidence.

The v0.9 milestone (Deterministic Core & Routing Evaluation: bundled
read-only skill scripts with golden tests, self-contained skill folders,
the `ios-tuist-result` output contract, routing evaluation, and the
known-issues recheck) is specified in the
[v0.9 design specification](docs/superpowers/specs/2026-10-02-ios-tuist-skills-v0.9-design.md).
WS-F (large-graph fixture, cross-agent harness) and WS-G (hooks) are
deferred to v0.9.x.
