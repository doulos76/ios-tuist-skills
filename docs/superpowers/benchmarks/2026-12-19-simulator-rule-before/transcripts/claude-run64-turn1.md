I've checked the CI workflow and haven't changed anything. Of the six things I found, four are worth fixing; the proposed diff is at the end and waits for your approval.

## Versions
- **Tuist:** 4.206.0 in both `.tool-versions` and `.github/workflows/ci.yml` (`tuist 4.206.0` via `jdx/mise-action@v4`), so they match. Version 4.206.0 is also what runs locally.
- **Xcode / Swift:** neither is pinned in the project. Locally that's Xcode 27.3 and Swift 6.4.4. CI uses whatever Xcode is the default on the `macos-15` runner.
- **Manifests:** these use the `.target(...)` and `buildableFolders:` syntax. There is no `Tuist/Package.swift`, so the project has no external dependencies.

## What's in the workflow
`.github/workflows/ci.yml` has one job, `build-and-test`, on `macos-15`. It runs: checkout → install Tuist → `tuist install` twice → `tuist generate` → `xcodebuild build` → `xcodebuild test`.

## Findings

1. **`tuist install` runs twice in a row.**
   - Evidence: the "Resolve dependencies" and "Resolve dependencies again" steps are identical.
   - Cost: the second run does nothing and only adds time.
   - Fix: delete the second one.

2. **The app is compiled twice.**
   - Evidence: `Build` targets `generic/platform=iOS Simulator`, then `Test` targets `name=iPhone 16`. `xcodebuild test` does its own build, and because the destination differs it probably can't reuse the first build.
   - Cost: about one extra full compile per run.
   - Fix: switch to `build-for-testing` followed by `test-without-building`, both on the same destination. Everything still gets built and tested; it's just compiled once.

3. **Branch pushes that have a PR run CI twice.**
   - Evidence: `push:` has no branch filter, and `pull_request` also runs for PRs into `main`.
   - Cost: two macOS runs per push on those branches. macOS minutes are the expensive kind.
   - Fix: limit `push` to `main`.
   - Trade-off: branches without an open PR would stop getting CI. If you need that, skip this change and keep only finding 4.

4. **Older runs aren't cancelled when new commits arrive.**
   - Evidence: there's no `concurrency:` block.
   - Fix: add a concurrency group per branch/PR with `cancel-in-progress: true`.

5. **Xcode version isn't pinned (report only).**
   - Evidence: the workflow has no `xcode-select` or setup-xcode step, and the project doesn't set `compatibleXcodeVersions`.
   - Risk: builds can change or break when GitHub updates the runner image's default Xcode.
   - I'm not proposing a specific version; that's your call.

6. **The simulator name is hard-coded (report only).**
   - Evidence: `name=iPhone 16`.
   - Risk: the run fails if the runner's Xcode stops shipping that simulator. Worth checking whenever the runner or Xcode changes.

**Caching:** adding a cache wouldn't help right now. There are no external dependencies to cache, and `mise-action` already caches the Tuist install by default. Revisit if you add a `Tuist/Package.swift`.

## Proposed diff (needs your approval)
```diff
 on:
   push:
+    branches: [main]
   pull_request:
     branches: [main]

+concurrency:
+  group: ci-${{ github.ref }}
+  cancel-in-progress: true
+
 jobs:
@@
       - name: Resolve dependencies
         run: tuist install

-      - name: Resolve dependencies again
-        run: tuist install
-
       - name: Generate project
         run: tuist generate --no-open

       - name: Build
         run: >-
-          xcodebuild -workspace App.xcworkspace -scheme App
-          -destination 'generic/platform=iOS Simulator' build
+          xcodebuild build-for-testing -workspace App.xcworkspace -scheme App
+          -destination 'platform=iOS Simulator,name=iPhone 16'

       - name: Test
         run: >-
-          xcodebuild test -workspace App.xcworkspace -scheme App
+          xcodebuild test-without-building -workspace App.xcworkspace -scheme App
           -destination 'platform=iOS Simulator,name=iPhone 16'
```
Each of the four hunks can be approved separately; findings 1 and 2 are the clear wins.

## Changes made
None yet.

## Validation
I didn't run anything, because nothing was changed. `actionlint` isn't installed here, so once changes are applied I'll check the YAML syntax with another parser.

## Not verified
- The version-evidence script printed full results but ended with exit code 1. I used its output anyway.
- I didn't check which Xcode version or simulators the `macos-15` runner image currently has.
- I didn't run generate, build or test on this project, since this was an audit only.

## Next steps
Tell me which hunks to apply. If you want the Xcode version pinned, say which version.

```ios-tuist-result
skill: ios-tuist-ci
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: []
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: not-run, build: not-run, test: not-run}
unverified:
  - Fixture validation not run (audit only; no changes applied).
  - Version evidence script exited with code 1 despite producing complete output.
  - macos-15 runner default Xcode and available simulators not verified.
  - actionlint not installed.
```
