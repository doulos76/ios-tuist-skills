# ios-tuist-module

Extract existing code into a new Tuist target when the modularization checklist shows a concrete benefit. Evaluate ownership, reuse, and the actual project graph before moving files. [SKILL.md](../../skills/ios-tuist-module/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-module/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Readable Tuist project and identifiable existing code?"}
    Start -->|New feature with nothing existing to extract| Feature["outcome: refused<br/>Route to ios-tuist-feature"]
    Start -->|Opinion on splitting only; no extraction requested| Review["outcome: refused<br/>Route to ios-tuist-architecture-review"]
    Start -->|Missing prerequisite| Blocked["outcome: blocked<br/>Report missing project or extraction scope"]
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Verify manifest compatibility with the project pin<br/>Report any active versus pinned mismatch"]
    Version --> Candidate["1. Identify candidate code and its current target"]
    Candidate --> Checklist["2. Apply the full extraction checklist<br/>Use actual usage, graph, and resource evidence"]
    Checklist --> Gate{"3. Concrete ownership and reuse benefits,<br/>plus compile isolation, a test boundary,<br/>or clearer resource ownership?"}
    Gate -->|No| Refused["outcome: refused<br/>Report failed items and reasons with no code changes"]
    Gate -->|Yes| Linkage["4. Choose linkage using the actual dependency graph"]
    Linkage --> Extract["5. Record manifest and existing test baselines<br/>Move code and existing tests, preserving behavior<br/>Add edges only from verified usage sites"]
    Extract --> Validate["6. Validation<br/>Generate and build the new, original, and consumer targets<br/>Run moved tests and rerun previously passing schemes"]
    Validate --> EvidenceChecks["Check added edges against the manifest baseline<br/>Check CI scheme coverage for a new test target"]
    EvidenceChecks -->|Checks passed| Output
    EvidenceChecks -->|Failure or unavailable check| Incomplete["outcome: partial or blocked<br/>Report failing schemes and unverified items"]
    Refused --> Output
    Feature --> Output
    Review --> Output
    Blocked --> Output
    Incomplete --> Output
    Output["Output Contract<br/>Extraction or refusal evidence and exactly one ios-tuist-result"]
```

Record the checklist reasons for refusal and mark validation as `not-run` on that path. For an extraction, include each new edge's usage evidence and report any missing baseline, missing usage evidence, or CI coverage gap as prescribed by the skill. [Output Contract](../../skills/ios-tuist-module/SKILL.md#output-contract)
