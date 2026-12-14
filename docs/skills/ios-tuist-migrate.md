# ios-tuist-migrate

Advance an existing project's Tuist version pin to the exact version the user specifies or confirms. Update the pin sources and make the minimum manifest syntax changes required by the intervening releases. [SKILL.md](../../skills/ios-tuist-migrate/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-migrate/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Readable Tuist project and specific upgrade request?"}
    Start -->|No readable project| Blocked["outcome: blocked<br/>Report missing evidence, prerequisite, or approval"]
    Start -->|No version request| Refused["outcome: refused<br/>Ask for an exact target if the request is ambiguous"]
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Versions
    Manual --> Versions["1. Establish current pin and manifest compatibility<br/>Resolve the target to an exact user-approved version"]
    Versions -->|Current pin unavailable| Blocked
    Versions -->|Target unresolved| Refused
    Versions --> Delta{"2. Target version strictly newer than the pin?"}
    Delta -->|Same or older| RefusedVersion["outcome: refused<br/>Report no migration needed or downgrade out of scope"]
    Delta -->|Yes| Research["3. Verify breaking changes in official notes<br/>for each version in the range"]
    Research --> Inventory["4. Inventory affected manifests and helpers"]
    Inventory --> Plan["5. Propose pin changes and exact required edits<br/>with a reason for each affected file"]
    Plan -->|Awaiting approval| Blocked
    Plan -->|Approved| Baseline["Before editing, record the old-pin baseline<br/>Install if applicable, generate, build and test the full graph"]
    Baseline --> Apply["6. Update all pin sources and apply<br/>only the required manifest syntax changes"]
    Apply --> Validate["7. Validation<br/>Repeat the full-graph checks with the new pin<br/>and compare against the baseline"]
    Validate -->|Failure or unavailable check| Incomplete["outcome: partial or blocked<br/>Report exact results, inconsistent state, and unverified items"]
    Validate -->|Checks passed| Output
    Blocked --> Output
    Refused --> Output
    RefusedVersion --> Output
    Incomplete --> Output
    Output["Output Contract<br/>Before and after evidence and exactly one ios-tuist-result"]
```

Report before and after versions, the source and affected files for each breaking change, updated version pins, manifest changes, and the validation comparison. [Output Contract](../../skills/ios-tuist-migrate/SKILL.md#output-contract)
