I've applied all five changes to `.github/workflows/ci.yml`. Running the workflow's steps locally, tuist install, tuist generate, the build and the test all succeed, but I had to use an iPhone 17 simulator instead of iPhone 16.

## Changes Made
1. `push` now runs only on `main`, so a branch with an open pull request no longer runs CI twice.
2. A `concurrency` group cancels an older run on the same branch when a newer one starts.
3. The workflow no longer repeats the Tuist version; `mise-action` reads 4.206.0 from `.tool-versions`.
4. The duplicate `tuist install` step is gone.
5. Build and test now share one compile: `build-for-testing` then `test-without-building`, both on `iPhone 16`.

## Validation Performed
- **YAML syntax:** valid (checked with Ruby; `actionlint` isn't installed).
- **`tuist install` / `tuist generate --no-open`:** both succeeded.
- **`build-for-testing`:** succeeded.
- **`test-without-building`:** passed. The summary line says "Executed 0 tests" because it only counts XCTest. Your test uses Swift Testing, and `greetingTextIsStable()` passed.

## Unverified Items
- This Mac has no iPhone 16 simulator, so the local run used iPhone 17 (iOS 26.0). I haven't confirmed that the `macos-15` runner has an iPhone 16 simulator; the first CI run will show whether it does.
- No GitHub Actions run has happened yet.

## Risks / Follow-up
- Xcode and the simulator still aren't pinned, so a runner image update could break the test step. That one is your call.
- Pushes to a branch with no open pull request no longer run CI.
- Generating the project locally left untracked `App.xcodeproj/`, `App.xcworkspace/` and `Derived/` in the repo. I didn't delete them or add them to `.gitignore`.
- I haven't committed anything.

```ios-tuist-result
skill: ios-tuist-ci
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed:
  - .github/workflows/ci.yml
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - actionlint not installed; only YAML syntax validated.
  - Local validation used iPhone 17 (iOS 26.0) simulator; iPhone 16 availability on macos-15 runner not verified.
  - No GitHub Actions run performed.
```
