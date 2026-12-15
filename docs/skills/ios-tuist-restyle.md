# ios-tuist-restyle

Convert explicitly named Tuist targets from literal source or resource arrays to `buildableFolders` when each target clears the safety checklist. Each target gets its own decision. [SKILL.md](../../skills/ios-tuist-restyle/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-restyle/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Readable Tuist project and explicitly named targets?"}
    Start -->|No readable project| Blocked["outcome: blocked<br/>Report the missing prerequisite"]
    Start -->|No named targets or sweep requested| Refused["outcome: refused<br/>Ask which targets to convert"]
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Establish the project pin and manifest compatibility"]
    Version --> List["1. Resolve named targets and their literal arrays"]
    List --> Floor{"2. Project pin at or above the buildableFolders floor?"}
    Floor -->|Below minimum| RefuseAll["outcome: refused<br/>Refuse every named target and report the version floor"]
    Floor -->|Meets minimum| Next{"Another named target to evaluate?"}
    Next -->|Yes| Eligible{"Target exists and uses literal sources<br/>or resources arrays?"}
    Eligible -->|No| Skip["Refuse this target and record why it is ineligible"]
    Skip --> Next
    Eligible -->|Yes| Checklist["3. Check exclusions and per-file flags, cross-target file<br/>references, static resources, folder overlap, and derived files"]
    Checklist --> Resource{"Static product with resources?"}
    Resource -->|Yes| Notes["Review regression history through the pinned release<br/>Record residual risk if no regression is found"]
    Resource -->|No| Gate
    Notes --> Gate{"4. Did the checklist find a concrete risk?"}
    Gate -->|Yes| RefuseTarget["Refuse this target and record the failed items"]
    RefuseTarget --> Next
    Gate -->|No| Convert["5. Replace arrays with one buildableFolders array<br/>Edit the manifest only"]
    Convert --> Next
    Next -->|No| Converted{"Was any target converted?"}
    Converted -->|No| RefuseNone["outcome: refused<br/>Report each target's decision"]
    Converted -->|Yes| Validate["6. Validation<br/>Generate for converted and dependent targets<br/>Build and test converted targets<br/>Compare file membership and other targets' generated output"]
    Validate -->|Failure or unavailable check| Incomplete["outcome: partial or blocked<br/>Report command evidence and unverified items"]
    Validate -->|Checks passed| Mixed{"Was any named target refused?"}
    Mixed -->|Yes| Partial["outcome: partial<br/>List each refused target under Unverified Items and in unverified"]
    Mixed -->|No| Completed["outcome: completed<br/>Every named target converted and validated"]
    Partial --> Output
    Completed --> Output
    Blocked --> Output
    Refused --> Output
    RefuseAll --> Output
    RefuseNone --> Output
    Incomplete --> Output
    Output["Output Contract<br/>Per-target decisions and exactly one ios-tuist-result"]
```

The documented version floor is 4.62.0. Report any static-resource residual risk even when release-note review finds no regression. A mixed conversion and refusal has `outcome: partial`; list each refused target under Unverified Items and in `unverified`. If every named target is converted and validated, use `completed`. If every named target is refused, use `refused` with `files_changed: []`. [Known Issues](../../skills/ios-tuist-restyle/references/tuist-known-issues.md#buildablefolders-minimum-version) · [Output Contract](../../skills/ios-tuist-restyle/SKILL.md#output-contract)
