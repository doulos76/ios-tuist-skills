I added a `FeatureBTests` unit test target and enrolled it in the `App` scheme. The project generates, and all three test targets pass. Nothing is committed.

**Version Context:** Tuist 4.206.0 (pinned in `.tool-versions`, matches the active version), Xcode 27.2, Swift 6.4.2. The existing manifest syntax is accepted by 4.206.0.

**Target Requested:** FeatureB
**Test Kind Requested:** unit

**Existing Test Target Check:** none found for FeatureB.

**Test Target Created:**
- `FeatureBTests`, with product `.unitTests`
- It depends on `.target(name: "FeatureB")`, and its other settings mirror `FeatureATests`.
- It has one labeled placeholder test in `FeatureB/Tests/FeatureBTests.swift`.

**Framework Chosen:** Swift Testing, matching the neighbouring `FeatureATests`. `AppTests` uses XCTest and is unchanged.

**Scheme Enrollment:** added `FeatureBTests` to the test action of the existing custom `App` scheme.

**Validation Performed:** I ran this in a temporary copy, so no generated Xcode files were left in your repo.
- `tuist generate`: success
- `xcodebuild test -scheme App` on an iPhone 17 (iOS 26.0) simulator: succeeded
- `FeatureBTests`, `FeatureATests` and `AppTests` each ran 1 test, and all passed.

**Unverified Items:**
- CI test scheme list not found: the repo has no CI definition, so I couldn't check CI coverage.

**Risks / Follow-up:**
- The placeholder only proves the target is wired correctly; FeatureB still has no real coverage. A natural first test is `FeatureBLabel.text`, like the one in `FeatureATests`.
- CI test scheme list not found. If you add CI, running the `App` scheme will include `FeatureBTests`.
- Run `tuist generate` to see the new target in Xcode.

```ios-tuist-result
skill: ios-tuist-test-target
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed:
  - Project.swift
  - FeatureB/Tests/FeatureBTests.swift
dependency_edges_added:
  - {from: FeatureBTests, to: FeatureB, usage: "FeatureB/Tests/FeatureBTests.swift:4"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "CI test scheme list not found"
```
