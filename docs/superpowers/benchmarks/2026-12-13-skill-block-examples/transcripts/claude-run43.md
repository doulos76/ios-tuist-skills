I added a `FeatureBTests` unit test target and enrolled it in the `App` scheme. The project generates, and all three test targets pass. It only has a placeholder test so far, so FeatureB has no real coverage yet.

**Version Context:** Tuist 4.206.0 (pinned in `.tool-versions`, matches the active version), Xcode 27.2, Swift 6.4.2. The manifest syntax was accepted by the pinned version.

**Target Requested:** FeatureB (`.staticFramework`)
**Test Kind Requested:** unit

**Existing Test Target Check:** none found for FeatureB.

**Test Target Created:**
- `FeatureBTests`, with product `.unitTests` and settings that mirror `FeatureATests`
- Dependencies: `[.target(name: "FeatureB")]`
- One labeled placeholder test in `FeatureB/Tests/FeatureBTests.swift`

**Framework Chosen:** Swift Testing, matching the neighbouring `FeatureATests`. `AppTests` uses XCTest.

**Scheme Enrollment:** added to the custom `App` scheme's `testAction`, alongside the two existing entries.

**Validation Performed:** I ran this in a temporary copy, because the repo has no `.gitignore` and generated files would have shown up as untracked.
- `tuist generate`: success
- `xcodebuild test` on the `App` scheme (iPhone 17 simulator): `AppTests`, `FeatureATests` and `FeatureBTests` all built and passed

**Unverified Items:** CI test scheme list not found, as the repo has no CI files.

**Risks / Follow-up:**
- Replace the placeholder with real tests, for example checking `FeatureBLabel.text` the way `FeatureATests` checks its label.
- CI test scheme list not found. If you add CI, running the `App` scheme will include this target.
- The changes are not committed.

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
