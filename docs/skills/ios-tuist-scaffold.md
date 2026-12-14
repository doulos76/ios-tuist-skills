# ios-tuist-scaffold

Author one named `tuist scaffold` template with a Swift manifest and referenced Stencil files. Model it on a concrete requested shape or existing files, then verify the generated output in a scratch location. [SKILL.md](../../skills/ios-tuist-scaffold/SKILL.md#purpose)

This diagram summarizes the skill. [SKILL.md](../../skills/ios-tuist-scaffold/SKILL.md) is the authoritative source. Last source change `426f0a0` (2026-12-13). Reviewed at repository snapshot `9cd95a7` on 2026-12-14.

## Workflow

```mermaid
flowchart TD
    Start{"Preconditions<br/>Readable project with Tuist/ and one named<br/>template with a concrete output shape?"}
    Start -->|Project or Tuist directory unavailable| Blocked["outcome: blocked<br/>Report the missing prerequisite"]
    Start -->|Shape missing or template usage requested| Refused["outcome: refused<br/>Report the authorship scope or ask for the shape"]
    Start -->|Yes| Evidence["Version Safety<br/>Run collect-version-evidence.sh"]
    Evidence -->|Script unavailable| Manual["Follow manual version-safety procedure<br/>List the fallback reason under Unverified Items"]
    Evidence -->|Script ran| Version
    Manual --> Version["Verify Template API syntax against the project pin"]
    Version --> Shape["1. Resolve the name, file shape, and relative paths<br/>Read any existing files used as the model"]
    Shape --> Attributes["2. Resolve required and optional attributes<br/>Confirm ambiguous fixed versus variable content"]
    Attributes -->|Unconfirmed boundary or unsupported shape| Refused
    Attributes -->|Substitution-only shape confirmed| Stencil["3. Write Stencil files using attribute substitution only"]
    Stencil --> Manifest["4. Write one Swift template manifest<br/>Use .file items and Swift interpolation for dynamic paths"]
    Manifest --> Trial["5. Validation<br/>Run tuist scaffold with representative values<br/>for required attributes in a scratch location"]
    Trial -->|Command ran| Inspect["Check generated paths and exact substitutions<br/>Parse generated Swift and compile in context if applicable"]
    Trial -->|Command failed or unavailable| Cleanup
    Inspect --> Cleanup["Clean up scratch output"]
    Cleanup -->|Failure or unavailable check| Incomplete["outcome: partial or blocked<br/>Report command evidence and unverified items"]
    Cleanup -->|Checks passed| Output
    Blocked --> Output
    Refused --> Output
    Incomplete --> Output
    Output["Output Contract<br/>Template and scratch run details and exactly one ios-tuist-result"]
```

Report the modeled shape, attributes, template files, scratch output checks, and cleanup. The only project files written are template definitions. Record generate, build, and test as `not-run` and report the scratch validation in prose. [Output Contract](../../skills/ios-tuist-scaffold/SKILL.md#output-contract)
