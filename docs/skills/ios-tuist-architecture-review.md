# ios-tuist-architecture-review

Review an existing Tuist project's target graph, dependency direction, and linkage against the modularization checklist. Produce a read-only findings report grounded in the actual graph or source. [SKILL.md](../../skills/ios-tuist-architecture-review/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-architecture-review/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Readable existing Tuist project for read-only review?"}
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Start -->|No readable project| Blocked["outcome: blocked<br/>Report unavailable evidence"]
    Start -->|Edit requested| Refused["outcome: refused<br/>Extraction: ios-tuist-module<br/>Feature changes: ios-tuist-feature<br/>Dependency changes: ios-tuist-dependency"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Establish manifest compatibility<br/>Report any active versus pinned mismatch"]
    Version --> Map["1. Map every target, dependency, and linkage<br/>Use tuist graph or inspect manifests"]
    Map -->|Graph command or parsing fails| Fallback["Record the command and error<br/>Read manifests directly"]
    Fallback -->|Graph still unavailable| Blocked
    Fallback -->|Graph established| Score
    Map -->|Graph established| Score["2. Score targets against the modularization checklist<br/>in diagnostic mode"]
    Score --> Issues["3. Check cycles, static fan-out, ownership and reuse,<br/>and dependency direction"]
    Issues --> Report["4. Report each issue with targets, rule,<br/>concrete evidence, and a recommendation"]
    Report --> Validate["Validation<br/>Verify each factual claim against graph or manifests"]
    Validate -->|Evidence incomplete| Partial["outcome: partial<br/>List unverified items and omit unsupported claims"]
    Validate -->|Findings verified| Output
    Blocked --> Output
    Refused --> Output
    Partial --> Output
    Output["Output Contract<br/>Read-only findings and exactly one ios-tuist-result"]
```

Report version context, the graph summary, findings, areas checked and found sound, and unverified items. Set `files_changed: []` and record generate, build, and test as `not-run`. [Output Contract](../../skills/ios-tuist-architecture-review/SKILL.md#output-contract)
