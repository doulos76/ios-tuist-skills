# ios-tuist-dependency

Add, remove, or move a dependency in an existing Tuist project. Use the integration approach appropriate for its dependency type and attach it only to the targets that need it. [SKILL.md](../../skills/ios-tuist-dependency/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-dependency/SKILL.md) is the authoritative source. Last source change `17783ea` (2026-11-14). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Existing Tuist project and identifiable consumer?"}
    Start -->|No project| NoProject["outcome: blocked<br/>Report missing project<br/>For a new project, use ios-tuist-bootstrap"]
    Start -->|Request outside dependency wiring| Refused["outcome: refused<br/>Route to the appropriate skill"]
    Start -->|Consumer unclear| Blocked["outcome: blocked<br/>Ask which target needs the dependency"]
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Verify manifest compatibility<br/>Use the project pin and existing conventions"]
    Version --> Consumer["1. Identify the narrowest consumer from the request<br/>or by searching actual or intended imports"]
    Consumer --> Integration["2. Inspect the existing integration mechanism"]
    Integration --> Type["3. Classify the dependency type"]
    Type --> Declaration["4. Choose a compatible declaration<br/>Record the pre-change manifest state"]
    Declaration --> Edit["5. Change the dependency only for its identified consumer"]
    Edit --> Resolve["6. Validation<br/>Resolve or install the dependency"]
    Resolve --> Generate["7. Run tuist generate"]
    Generate --> Build["8. Build the affected targets and the app"]
    Build -->|Applicable edges added| Edges["9. Run check-consumer-edges.sh against the baseline<br/>Verify product and module name mismatches via imports"]
    Build -->|No applicable new edge| Output
    Edges --> Output
    Resolve -->|Failure or unavailable| Incomplete
    Generate -->|Failure or unavailable| Incomplete
    Build -->|Failure or unavailable| Incomplete
    Incomplete["outcome: partial or blocked<br/>Record command evidence and unverified items"] --> Output
    Blocked --> Output
    NoProject --> Output
    Refused --> Output
    Output["Output Contract<br/>Dependency changes and exactly one ios-tuist-result"]
```

No existing project is a missing prerequisite (`outcome: blocked`); direct new-project requests to `ios-tuist-bootstrap`. Requests belonging to another skill are outside this skill's scope (`outcome: refused`). [Non-Trigger Conditions](../../skills/ios-tuist-dependency/SKILL.md#non-trigger-conditions) · [Outcome definitions](../../references/output-contract.md#ios-tuist-result-block)

Report version evidence, dependency constraints, edge changes with usage evidence, and validation results. Record `usage: none-found` for an added edge with no usage evidence and report the risk. The required validation ends with the affected targets and app building. Record test as `not-run` if no tests ran. [Output Contract](../../skills/ios-tuist-dependency/SKILL.md#output-contract)
