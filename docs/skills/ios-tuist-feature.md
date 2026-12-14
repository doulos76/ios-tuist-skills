# ios-tuist-feature

Add or modify a feature in an existing Tuist project using its architecture, folder layout, dependency conventions, and test framework. [SKILL.md](../../skills/ios-tuist-feature/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-feature/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Readable existing Tuist project<br/>and a feature code change?"}
    Start -->|New project, dependency-only request, or module extraction| Refused["outcome: refused<br/>New project: ios-tuist-bootstrap<br/>Dependency only: ios-tuist-dependency<br/>Module extraction: ios-tuist-module"]
    Start -->|Project unreadable| Blocked["outcome: blocked<br/>Report missing project access"]
    Start -->|Yes| Architecture{"Architectural change also requested?"}
    Architecture -->|Yes| Confirm["Confirm the architectural change<br/>as a separate explicit decision before proceeding"]
    Architecture -->|No| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Confirm -->|User confirms| Evidence
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Verify manifest compatibility with the project pin<br/>Report any active versus pinned mismatch"]
    Version --> Inspect["1. Inspect neighboring features, target graph, scaffolds,<br/>tests, dependencies, naming, and resources"]
    Inspect --> Scaffold{"2. Existing scaffold for the feature pattern?"}
    Scaffold -->|Yes| Reuse["Reuse the existing scaffold"]
    Scaffold -->|No| Minimal["Create the minimum feature files<br/>Justify a new scaffold only for established repetition"]
    Reuse --> Wire
    Minimal --> Wire["3. Wire only dependencies the feature target uses<br/>Check CI scheme coverage for a new test target"]
    Wire --> Validate["4. Validation<br/>Generate, build the feature and immediate consumers,<br/>and run feature tests using the existing framework"]
    Validate -->|Graph-wide change| Full["Validate the broader affected graph"]
    Validate -->|Scoped checks passed| Output
    Full -->|Broader checks passed| Output
    Validate -->|Failure or unavailable check| Incomplete
    Full -->|Failure or unavailable check| Incomplete
    Incomplete["outcome: partial or blocked<br/>Record command evidence and unverified items"] --> Output
    Blocked --> Output
    Refused --> Output
    Output["Output Contract<br/>Changes, validation, and exactly one ios-tuist-result"]
```

Report version context, file and dependency changes, and validation results. If CI coverage for a new test target is missing or uncertain, record the evidence in Unverified Items, Risks / Follow-up, and the result's `unverified` list. Keep CI edits outside this workflow. [Decision Rules](../../skills/ios-tuist-feature/SKILL.md#decision-rules) · [Output Contract](../../skills/ios-tuist-feature/SKILL.md#output-contract)
