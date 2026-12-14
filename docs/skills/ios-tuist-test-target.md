# ios-tuist-test-target

Create a unit, integration, or UI test target for one named existing target. Follow project conventions and enroll it in the relevant custom test action or verify coverage through the default generated scheme. [SKILL.md](../../skills/ios-tuist-test-target/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-test-target/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Readable Tuist project, one named target,<br/>and one requested test kind?"}
    Start -->|Project unreadable| Blocked["outcome: blocked<br/>Report missing project access"]
    Start -->|No target named| Refused["outcome: refused<br/>Report why the target cannot be added"]
    Start -->|Test kind unclear| BlockedKind["outcome: blocked<br/>Clarify unit, integration, or UI"]
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Check target and scheme syntax against the project pin"]
    Version --> Resolve["1. Resolve the named non-test target"]
    Resolve -->|Missing or test target| Refused
    Resolve -->|Found| Kind["2. Resolve test kind and use the existing naming convention"]
    Kind --> Existing{"3. Requested test kind already exists for that target?"}
    Existing -->|Yes| Duplicate["outcome: refused<br/>Report the existing test target name"]
    Existing -->|No| Framework["4. Choose the framework from project conventions<br/>Use XCTest for UI tests"]
    Framework --> Create["5. Create test target with a dependency on named target<br/>Use .unitTests for unit or integration and .uiTests for UI<br/>Write one labeled structural placeholder"]
    Create --> Scheme{"6. Existing custom scheme tests the named target?"}
    Scheme -->|Yes| Custom["Append new target to the custom test action"]
    Scheme -->|No| Default["Use the named target's generated scheme"]
    Custom --> CI
    Default --> CI["Check CI test scheme coverage"]
    CI --> Validate["7. Validation<br/>Generate, build the new target, and run the placeholder<br/>Verify existing target and scheme behavior"]
    Validate -->|Failure or unavailable check| Incomplete["outcome: partial or blocked<br/>Report command evidence and unverified items"]
    Validate -->|Checks passed| Output
    Blocked --> Output
    BlockedKind --> Output
    Refused --> Output
    Duplicate --> Output
    Incomplete --> Output
    Output["Output Contract<br/>Target and scheme details and exactly one ios-tuist-result"]
```

Report the requested target and kind, duplicate check, product, framework, and scheme enrollment. Integration uses `.unitTests` with a distinct name and folder. Report CI coverage gaps or uncertainties and actual build and test results. [Output Contract](../../skills/ios-tuist-test-target/SKILL.md#output-contract)
