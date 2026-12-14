# ios-tuist-bootstrap

Create a new Tuist-based iOS project with the minimum structure for the selected architecture profile. Establish the local toolchain context, then generate the project, build the app, and run its tests. [SKILL.md](../../skills/ios-tuist-bootstrap/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-bootstrap/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>New project path with no Tuist<br/>or existing Xcode project markers?"}
    Start -->|Existing project| Refused["outcome: refused<br/>Route Tuist work to feature<br/>and Xcode conversion to official Tuist migrate"]
    Start -->|New project| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Context
    Manual --> Context["1. Establish Tuist Context including manifest compatibility<br/>Use active Tuist in New Project Mode"]
    Context -->|Required environment unavailable| Blocked["outcome: blocked<br/>Report missing prerequisites"]
    Context -->|Context established| Requirements["2. Resolve app, platform, architecture, test,<br/>dependency, and resource requirements"]
    Requirements --> Structure["3. Plan the minimum required structure<br/>Justify any Workspace.swift"]
    Structure --> Profile["4. Select minimal, feature-modular, or clean<br/>Use minimal as the base for explicit custom direction"]
    Profile --> Generation["5. Write manifests compatible with the detected version"]
    Generation --> Validate["6. Validation<br/>Resolve dependencies if applicable, generate,<br/>build the app, and run generated tests"]
    Validate -->|Failure or unavailable check| Incomplete["outcome: partial or blocked<br/>Record command evidence and unverified items"]
    Validate -->|Checks passed| Output
    Blocked --> Output
    Refused --> Output
    Incomplete --> Output
    Output["Output Contract<br/>Project, validation report, and exactly one ios-tuist-result"]
```

Check Xcode project and workspace markers at the target path and one directory level below it. Report the active Tuist version as the working version, the changes made, and the actual validation commands and results. [Preconditions](../../skills/ios-tuist-bootstrap/SKILL.md#preconditions) · [Output Contract](../../skills/ios-tuist-bootstrap/SKILL.md#output-contract)
