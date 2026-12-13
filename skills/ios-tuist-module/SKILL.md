---
name: ios-tuist-module
description: >
  Extracts existing code from a target into a new Tuist module/target,
  applying the modularization justification checklist before acting —
  refusing the extraction and reporting why when the checklist isn't
  concretely met, rather than splitting code on request alone. Use when
  extracting existing code with a concrete modularization checklist
  benefit. Not for splitting code without that benefit or adding new
  feature code (use ios-tuist-feature).
---

# Core Rule

Do not extract code into a new target before applying the full
modularization checklist in
[modularization](references/modularization.md). A refusal to
extract, with the failed checklist items stated, is a valid and complete
outcome of this skill.

## Purpose

Split existing code out of its current target into a new module/target
when — and only when — the concrete benefit of doing so clears the same
bar a reviewer would demand of any modularization decision.

## Trigger Conditions

- "Split [X] out into its own module"
- "Extract [Y] into [NewTargetName]"
- "Pull the [networking/analytics/etc.] code out of the app target"

## Non-Trigger Conditions

- No existing Tuist project — that's `ios-tuist-bootstrap`.
- The request is to create wholly new feature code with nothing existing
  to extract — that's `ios-tuist-feature`.
- The request is only a read-only opinion on whether something *should*
  be split, with no actual extraction wanted — that's
  `ios-tuist-architecture-review`.

## Preconditions

An existing Tuist project must be present and readable. The code or
region to extract must be identifiable — either named explicitly in the
request, or inferable from a clear, singular concern already isolated in
the source target (e.g. one file, one folder, one well-bounded type
family).

## Version Safety

Apply [version-safety](references/version-safety.md) in full. This
is **Existing Project Mode**
(see [source-of-truth](references/source-of-truth.md)): the
project-pinned version is authoritative. If the active version differs
from the pinned version, report the mismatch as a risk and generate
manifest syntax for the pinned version, not the active one.

**Evidence script.** Collect the evidence with this skill's bundled
script, run from the project root:
`"${CLAUDE_SKILL_DIR}/scripts/collect-version-evidence.sh"` in Claude
Code; other agents run `scripts/collect-version-evidence.sh` resolved
against the directory that contains this SKILL.md. It only reads files
and runs the version commands. Use its output as the Tool Version, Xcode
and Swift evidence and add the Manifest compatibility axis yourself. If
the script cannot run, follow the manual procedure in
[version-safety](references/version-safety.md) and list "evidence script
not used: <reason>" under Unverified Items.

## Workflow

1. **Identify the extraction candidate** — the code, files, or region
   the request names, and its current target.
2. **Apply the modularization checklist**
   ([modularization](references/modularization.md), "Applying this
   checklist" — extraction-gate mode). Answer every item concretely using
   the actual codebase: real usage sites, the real dependency graph, real
   resource ownership. Never answer an item hypothetically.
3. **Decision gate:**
   ```text
   Checklist bar met (concrete benefit on the decisive items —
   ownership boundary, reusability, and at least one of
   compile-isolation/test-boundary/resource-ownership)?
           |
          Yes -> proceed to extraction
           |
          No  -> refuse extraction; report which items failed and why in
                 the Output Contract's Risks/Follow-up section; make no
                 code changes
   ```
4. **If proceeding, choose linkage** per
   [modularization](references/modularization.md)'s
   linkage-is-a-graph-decision rule — inspect existing convention,
   transitive graph, resources, extensions, binaries before choosing;
   never default to a single linkage type across the project.
5. **Extract:**
   - Record the pre-change state for the edge check in step 6: if the
     project is a git work tree whose `Project.swift` files have no
     uncommitted changes, note `git rev-parse HEAD`; otherwise copy every
     `Project.swift` (keeping relative paths) into a temporary directory.
   - Before changing files, run the pre-existing test schemes (at least
     those covering the original target) to record which passed before
     extraction. If this is not possible, state that a baseline could
     not be established.
   - Create the new target, naming it to match the repo's existing
     target-naming convention.
   - Move the identified code; update imports in the source target and
     any other consumers that referenced it.
   - Add a dependency edge to the new target **only from targets with a
     verified usage site** — an `import` of the new module plus a
     reference to a moved symbol — found by searching the whole project
     after the move. The source target is not automatically a consumer:
     if nothing left in it references the moved symbols, it gets no edge.
   - Move the extracted code's existing tests with it. Do not leave
     orphaned tests behind in the old target, and do not invent new tests
     beyond what already existed for that code. If that leaves the
     original test target with no test files, do not delete it; report it
     under Risks / Follow-up and let the user decide.
6. **Validate** — generate; build the new target, the original
   (now-slimmer) target, and any other now-dependent consumers; run the
   moved tests. Re-run every pre-existing test scheme that passed before
   extraction, including those covering the original target. If any fails,
   do not claim success: report the failing scheme and cause under
   Risks / Follow-up and state plainly that validation did NOT fully pass.
   If a source-less test target's bundle can no longer load, leave the
   decision to remove the target or add tests to the user.
   Then run the bundled edge check for `.target(name:)`,
   `.project(target:path:)` and `.external(name:)` dependencies from the
   project root —
   `"${CLAUDE_SKILL_DIR}/scripts/check-consumer-edges.sh" --before <rev-or-dir>`
   in Claude Code (other agents: `scripts/check-consumer-edges.sh`
   resolved against this SKILL.md's directory) — and put its per-edge
   result in Dependency Changes. Report a `no usage found` edge under
   Risks / Follow-up; never remove it automatically (the search is static
   and can miss `@_exported` imports, macros and resource-only use). If
   the external product name differs from its module name, verify usage
   with the usage-site search from step 5 and report unresolved usage under
   Risks / Follow-up. If the script cannot run, rely on that search and
   say so under Unverified Items.

## Decision Rules

- The checklist is a gate, not a formality. Refusing to extract is a
  complete outcome — never split code just because it was asked for if
  the checklist doesn't concretely support it.
- Never widen the new target's dependencies beyond what the extracted
  code actually uses, per
  [dependencies](references/dependencies.md)'s narrowest-target
  spirit.
- Add a dependency edge to the new target only from targets with a
  verified usage site; record the evidence (`file:line`) for each added
  edge under `Dependency Changes` in the Output Contract. "No edge added
  (no usage site found)" is a valid, reportable result. Apply the
  [dependencies](references/dependencies.md) narrowest-target rule.
- Never change the extracted code's public behavior while moving it —
  this is a structural move, not a logic refactor.
- Never migrate the surrounding project's unrelated conventions (folder
  integration style, test framework, etc.) as a side effect of the
  extraction.
- Never create or edit CI definitions (workflows, Fastfile, CI scripts,
  Makefile CI targets), even when moved tests would stop running in CI.
  Report the coverage gap with the CI list's `file:line` under both
  Unverified Items and Risks / Follow-up and in the result block's
  `unverified` list; let the user decide.
- Never generate placeholder tests.

## Validation

Required before declaring success (only applies when the checklist gate
passed and extraction proceeded):

1. `tuist generate` — must succeed.
2. The new target builds.
3. The original (now-slimmer) target and any other now-dependent
   consumers build.
4. The extracted code's tests run and pass in their new location.
5. Every pre-existing test scheme that passed before extraction is re-run
   and passes (at least those covering the original target). Establish
   this baseline before changing files; if that is not possible, state
   that a baseline could not be established. If a scheme fails, report
   the scheme and cause under Risks / Follow-up and state that validation
   did NOT fully pass. A source-less test target whose bundle cannot load
   is a failure; leave removal of the target or adding tests to the user.

6. If a new test target was created for the moved tests, apply
   [CI test scheme coverage](references/testing.md#ci-test-scheme-coverage)
   and report any coverage gap or uncertainty as required there.

When extraction is refused, no build/test validation applies — the
Output Contract states "Changes Made: none — extraction refused" instead.

## Failure Handling

Apply [Evidence-Driven Debugging](references/evidence-driven-debugging.md) (Observed
Facts -> Hypotheses -> Contradiction Search -> Minimal Change). First
hypothesis to consider here specifically: a circular dependency
introduced between the new target and its former host (the extracted
code still depends on something left behind in the original target).

## Output Contract

```text
Version Context
Changes Made
Files Changed
Dependency Changes
Validation Performed
- Pre-existing test scheme(s): <scheme>: success|FAILED - <cause>
Build Result
Test Result
Unverified Items
Risks / Follow-up
```

Example (extraction proceeds):

`Dependency Changes` must give, per added edge, the usage-site evidence.

```text
Tuist: 4.x.y (project-pinned, matches active)
Xcode: 2x.x
Swift: 6.x

Changed:
- created NetworkingKit target (extracted from App/Sources/Networking)
- moved NetworkingKitTests with the extracted code

Dependency Changes:
- FeatureX -> NetworkingKit (usage: FeatureX/Sources/Api.swift:12)
- App: no edge added (no usage site found)

Validation:
- tuist generate: success
- NetworkingKit build: success
- App build: success
- NetworkingKitTests: success
- App test scheme (pre-existing): success

Risks / Follow-up:
- none
```

Example (extraction refused):

```text
Tuist: 4.x.y (project-pinned, matches active)

Changed:
- none — extraction refused

Risks / Follow-up:
- Checklist not met for "SettingsRow": no reuse beyond its single call
  site in SettingsScreen, no distinct ownership boundary, no test
  isolation benefit. Recommend keeping this code in its current target.
```

### Machine-readable result

After the sections above, end the response with exactly one
`ios-tuist-result` block as defined in
[references/output-contract.md](references/output-contract.md#ios-tuist-result-block),
with `skill: ios-tuist-module`. The block repeats facts from the sections above for
tools; it never replaces them and never adds a claim they do not support.
In the `ios-tuist-result` block, write `usage: none-found` for an added edge with no usage found.

Use only the keys shown below. Allowed `outcome` values: `completed`,
`refused`, `blocked`, `partial`. Each `validation` step (`generate`, `build`,
`test`) allows `pass`, `fail`, `not-run`. List items must be valid YAML;
use braced flow mappings for edges.

Example for the NetworkingKit extraction above (use actual paths and version evidence):

```ios-tuist-result
skill: ios-tuist-module
outcome: completed
version_evidence:
  effective: 4.x.y
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed:
  - Project.swift
  - App/Sources/Networking/Networking.swift
  - App/Tests/NetworkingTests.swift
  - NetworkingKit/Sources/Networking.swift
  - NetworkingKitTests/NetworkingTests.swift
  - FeatureX/Sources/Api.swift
dependency_edges_added:
  - {from: FeatureX, to: NetworkingKit, usage: "FeatureX/Sources/Api.swift:12"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified: []
```
