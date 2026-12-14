# ios-tuist-ci

Audit an existing Tuist CI workflow for version consistency, caching, redundant work, and parallelization. Apply improvements the user approves while preserving validation coverage. [SKILL.md](../../skills/ios-tuist-ci/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-ci/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Existing CI workflow with Tuist steps?"}
    Start -->|New pipeline requested| Refused["outcome: refused<br/>Report that workflow creation is out of scope"]
    Start -->|Workflow unavailable| Blocked["outcome: blocked<br/>Report the missing prerequisite"]
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Evaluate manifest compatibility<br/>Use the project pin as the CI reference"]
    Version --> Inventory["1. Inventory jobs, triggers, runners, version pins,<br/>validation steps, and caches"]
    Inventory --> Compare["2. Compare the workflow-installed Tuist with the project pin<br/>Report mismatches only; do not change pins<br/>Pin changes are the user's decision"]
    Compare --> Findings["3. Identify evidence-backed caching, scoping,<br/>parallelization, or redundancy improvements"]
    Findings -->|Audit only| Audit["Report findings<br/>List fixture checks as unverified if skipped"]
    Findings -->|Edits proposed| Propose["4. Present the specific diff<br/>Preserve build, test, and lint coverage"]
    Propose -->|Edits pending approval| BlockedApproval["outcome: partial or blocked<br/>Report findings and pending approval"]
    Propose -->|User approves| Apply["5. Apply approved workflow edits"]
    Apply --> Validate["6. Validation<br/>Run actionlint or validate YAML syntax"]
    Validate -->|Failure or unavailable| Incomplete["outcome: partial or blocked<br/>Record failed or unavailable checks under unverified"]
    Validate -->|Passed| Fixture{"Does a fixture exercise this change?"}
    Fixture -->|No| Output
    Fixture -->|Yes| RunFixture["Run fixture resolve, generate, build, and test"]
    RunFixture -->|Checks passed| Output
    RunFixture -->|Failure or unavailable| Incomplete
    Audit --> Output
    Blocked --> Output
    BlockedApproval --> Output
    Refused --> Output
    Incomplete --> Output
    Output["Output Contract<br/>Findings, approved changes, and exactly one ios-tuist-result"]
```

Report Tuist version-pin mismatches without changing pins; changing a pin is the user's decision. [Decision Rules](../../skills/ios-tuist-ci/SKILL.md#decision-rules)

Report the workflows inspected and the evidence, risk or cost, and recommendation for each finding. Record the actual validation status for generate, build, and test, including `not-run` for audit-only work. [Output Contract](../../skills/ios-tuist-ci/SKILL.md#output-contract)
