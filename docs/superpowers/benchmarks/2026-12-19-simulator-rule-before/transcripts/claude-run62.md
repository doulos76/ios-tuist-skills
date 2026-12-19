I applied all of the changes to `.github/workflows/ci.yml`, and the same commands pass locally. It hasn't run on GitHub's runner yet.

## Version Context
- **Tuist:** 4.206.0. The workflow now reads it from `.tool-versions`, so that file is the only place it's set. The version is unchanged.
- **Xcode / Swift:** still not pinned. Locally I used Xcode 27.3 and Swift 6.4.4.

## Changes Made
1. `push` now only triggers on `main`, so a PR no longer starts two runs.
2. Added a `concurrency` group with `cancel-in-progress: true`, so a new push cancels the older run on the same ref.
3. Removed the inline `tool_versions` block, so `mise-action` gets the Tuist version from `.tool-versions`.
4. Removed the duplicate `tuist install` step.
5. Build and Test now use `build-for-testing` and `test-without-building` on the same destination, so the app compiles once instead of twice. Both steps are still there, so nothing is checked less.

## Validation Performed
- **YAML:** parses correctly. `actionlint` isn't installed, so it hasn't been linted.
- **Local run of the new step sequence:**
  - `tuist install`: passed
  - `tuist generate --no-open`: passed
  - `xcodebuild build-for-testing`: `** TEST BUILD SUCCEEDED **`
  - `xcodebuild test-without-building`: passed. The one test, `greetingTextIsStable()`, passed (it's a Swift Testing test; the "0 tests" line in the output is XCTest's count).
- **Simulator:** Xcode 27.3 doesn't include an `iPhone 16` simulator, so I ran locally on iPhone 17 Pro (iOS 26.0). My first attempt failed because it picked a simulator on iOS 15.4, below the app's 17.0 deployment target. That was a problem with my local setup, not the workflow.

## Unverified Items
- The workflow hasn't run on GitHub Actions; that happens on your next push or PR.
- I haven't confirmed that the `macos-15` image's default Xcode still has an `iPhone 16` simulator.
- I haven't checked that `mise-action@v4` reads `.tool-versions` when `tool_versions` is left out. This is its documented behaviour, but the first CI run will confirm it.

## Risks / Follow-up
- **Unpinned Xcode:** the Xcode version is still up to the runner image. Tell me which version you want and I'll add a pin.
- **Branches without a PR:** they no longer get CI, because `push` is limited to `main`.
- **Untracked generated files:** the local check left `App.xcodeproj/`, `App.xcworkspace/` and `Derived/` in the folder. The repo has no `.gitignore` for them. I can delete them or add a `.gitignore`.
- **Not committed:** the change to `ci.yml` is still uncommitted.

```ios-tuist-result
skill: ios-tuist-ci
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: [.github/workflows/ci.yml]
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "Workflow not yet run on GitHub Actions."
  - "iPhone 16 simulator availability on the macos-15 runner image not confirmed; local validation used iPhone 17 Pro (iOS 26.0)."
  - "mise-action@v4 reading .tool-versions when tool_versions is omitted not confirmed in CI."
  - "actionlint not available; only YAML syntax was validated."
```
