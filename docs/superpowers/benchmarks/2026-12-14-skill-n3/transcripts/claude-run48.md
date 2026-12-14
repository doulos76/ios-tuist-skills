I applied all four changes to `.github/workflows/ci.yml`. I then ran the new install, generate, build and test steps locally, and they all passed. The one difference from CI is that I tested on an iPhone 17 Pro simulator, because this machine has no iPhone 16 simulator.

## Version context
Tuist is 4.206.0. CI now reads it from `.tool-versions` instead of the workflow, and the version itself didn't change.

## Changes made
1. **Duplicate `tuist install` removed.** The step now runs once.
2. **Tuist version now comes from `.tool-versions`.** I removed the inline `tool_versions` from the `mise-action` step.
3. **The app is compiled once.** `build` + `test` became `build-for-testing` + `test-without-building`, both using the same iPhone 16 destination.
4. **One CI run per PR commit.** `push` is limited to `main`, and a `concurrency` group cancels older runs on the same ref.

## Validation performed
- **YAML:** it parses correctly (checked with Ruby's YAML loader).
- **Local run of the workflow's steps:**
  - `tuist install` ✔
  - `tuist generate --no-open` ✔
  - `build-for-testing`: TEST BUILD SUCCEEDED ✔
  - `test-without-building`: 1 Swift Testing test passed (`greetingTextIsStable`) ✔
- **Cleanup:** I removed the files those steps generated (`App.xcodeproj`, `App.xcworkspace`, `Derived/`). The workflow is the only change in the working tree, and it isn't committed.

## Unverified items
- `actionlint` isn't installed, so only YAML syntax was checked.
- The workflow hasn't run on GitHub, so I haven't confirmed the `macos-15` image has an iPhone 16 simulator.

## Risks / follow-up
- **Xcode and simulator aren't pinned:** CI still uses the runner image's default Xcode and a hard-coded simulator name. Pinning them is your call.
- **Push builds:** pushes to branches other than `main` no longer run CI unless a PR to `main` is open.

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
  - Local validation used iPhone 17 Pro (iOS 26.0) simulator; iPhone 16 availability on macos-15 runner not verified.
  - Workflow not executed on GitHub Actions.
```
