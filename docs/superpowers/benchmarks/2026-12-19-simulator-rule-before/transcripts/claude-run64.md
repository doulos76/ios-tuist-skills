I applied all four changes to `.github/workflows/ci.yml`. The new build and test steps pass on this machine, though not on the exact simulator CI uses. I haven't committed anything.

## Versions
Tuist 4.206.0 in both `.tool-versions` and the workflow; I didn't change it. Locally that's Xcode 27.3 and Swift 6.4.4.

## Changes made
1. Removed the duplicate "Resolve dependencies again" step.
2. Replaced the separate build and `test` steps with `xcodebuild build-for-testing` followed by `xcodebuild test-without-building`. Both use the same destination, `platform=iOS Simulator,name=iPhone 16`, so the app is compiled once.
3. CI now runs on pushes to `main` only, plus PRs into `main` as before. Branches without an open PR no longer get CI.
4. Added a `concurrency` group per branch/PR with `cancel-in-progress: true`.

## Validation
- **YAML:** parses cleanly. `actionlint` isn't installed, so I couldn't run it.
- **Workflow steps:** I ran them on a scratch copy of the repo so no generated files landed in your working tree:
  - `tuist install`: passed
  - `tuist generate --no-open`: passed
  - `xcodebuild build-for-testing`: passed
  - `xcodebuild test-without-building`: passed (1 test, `** TEST EXECUTE SUCCEEDED **`)

## Not verified
- **The CI destination (`iPhone 16`) wasn't tested.** This machine has no iPhone 16 simulator, so I ran the steps on an iPhone 17 (iOS 27.0) instead. The first two attempts failed before I got that far: one simulator name was truncated by my script, and the other simulator's iOS version was below the iOS 17.0 minimum. Both were problems with my local setup, not with the workflow.
- The changes haven't run on a real `macos-15` GitHub runner.

## Still open
- **Xcode isn't pinned in CI.** The runner's default Xcode can change without warning. Tell me which version you want and I'll add it.
- **`iPhone 16` must exist on the runner's Xcode.** If it disappears, both the build and test steps now fail at the destination check (before, only the test step would). Check this whenever the runner image changes.
- **Next step:** commit and push, then watch the first CI run on the real runner. I can commit if you'd like.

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
  - Exact CI destination 'iPhone 16' not tested locally (unavailable); validated on iPhone 17 (iOS 27.0) via UDID.
  - Not run on an actual macos-15 GitHub runner.
  - actionlint not installed; YAML syntax validated with Ruby YAML parser only.
```
