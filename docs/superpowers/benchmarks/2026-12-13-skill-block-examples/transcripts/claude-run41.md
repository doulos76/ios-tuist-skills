I added a `FeatureBTests` unit test target for FeatureB. The full `App` scheme passes with it included. It contains only a placeholder test, so FeatureB still has no real test coverage.

**Version Context:** Tuist 4.206.0, pinned in `.tool-versions` and matching the active version. Xcode 27.2, Swift 6.4.2. The existing manifest syntax works with the pinned version.

**Target Requested:** FeatureB

**Test Kind Requested:** unit

**Existing Test Target Check:** none found for FeatureB.

**Test Target Created:** `FeatureBTests`
- **Product:** `.unitTests`, with the same settings as `FeatureATests`
- **Dependencies:** `[.target(name: "FeatureB")]`
- **Test file:** `FeatureB/Tests/FeatureBTests.swift`, with one labeled placeholder test

**Framework Chosen:** Swift Testing, matching the neighbouring `FeatureATests`.

**Scheme Enrollment:** added to the existing custom `App` scheme's test action, after `AppTests` and `FeatureATests`.

**Validation Performed** (on an iPhone 18 Pro Max simulator, iOS 27.2):
- `tuist generate`: success
- Build and test of the `App` scheme: `AppTests`, `FeatureATests` and `FeatureBTests` all passed
- I ran this in a temporary copy because the repo has no `.gitignore`, so no generated Xcode files were left in your project. Run `tuist generate` to get the new target in your workspace.

**Unverified Items:**
- CI test scheme list not found, so CI coverage of the new target can't be confirmed.

**Risks / Follow-up:**
- Replace the placeholder with real tests, such as a check on `FeatureBLabel.text`.
- CI test scheme list not found. If you add CI, testing the `App` scheme will cover this target.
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
