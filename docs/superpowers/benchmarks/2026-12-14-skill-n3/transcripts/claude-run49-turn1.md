I've audited `.github/workflows/ci.yml` and haven't changed anything. Nothing is broken: the Tuist version in CI matches the project. But CI does some work twice: dependencies are resolved twice, the app is compiled twice, and pull-request branches run the whole pipeline twice.

**Version context**
- Tuist 4.206.0 in `.tool-versions`. The workflow installs 4.206.0 and that's also the local version, so there's no conflict.
- The project doesn't set Xcode or Swift versions. Locally I have Xcode 27.2 and Swift 6.4.2; the `macos-15` runner may have different ones.
- The manifests use `buildableFolders` with the `.target(...)` syntax. There are no external dependencies (no `Tuist/Package.swift`).

**Workflow inspected:** `.github/workflows/ci.yml` has one job, `build-and-test`, on `macos-15`. It runs on every push to any branch and on pull requests to `main`.

## Findings

1. **`tuist install` runs twice** (the "Resolve dependencies" and "Resolve dependencies again" steps).
   - **Cost:** the second run does nothing useful and adds startup time to every run.
   - **Fix:** remove the duplicate. Since there's no `Tuist/Package.swift`, even the first run resolves nothing. I'd keep it so adding a package later doesn't break CI.

2. **The app is compiled twice.** The Build step compiles for `generic/platform=iOS Simulator`, then the Test step compiles again for `name=iPhone 16`. Because the destinations differ, the second compile can't reuse the first one's output.
   - **Cost:** roughly double the compile time.
   - **Fix:** compile once with `build-for-testing`, then run tests with `test-without-building` on the same destination. The build and tests are still both validated.

3. **Pull-request branches run CI twice.** `on: push:` has no branch filter, so pushing to a branch with an open PR to `main` starts both a `push` run and a `pull_request` run.
   - **Cost:** twice the macOS runner minutes on every PR push.
   - **Fix:** limit `push` to `main` and add a `concurrency` group that cancels outdated runs.

4. **The Tuist version is written in two places.** The workflow has `tool_versions: tuist 4.206.0` inline, separate from `.tool-versions`. They match today but will drift apart on the next upgrade.
   - **Fix:** remove the inline `tool_versions`. `mise-action` reads `.tool-versions` by default, so the version stays the same and `.tool-versions` becomes the only place it's set.

5. **Smaller risks** (in the proposed diff too, not separate fixes):
   - The `iPhone 16` simulator name depends on the runner image and will fail once that image drops it. I'd use `OS=latest`.
   - The job has no `timeout-minutes`, so a stuck simulator can hold a runner for the default 6 hours.

**Not recommended:** a dependency cache, since there are no dependencies to cache. Splitting into parallel jobs also isn't worth it with one app target and one test target.

## Proposed diff (not applied)

```diff
 on:
   push:
+    branches: [main]
   pull_request:
     branches: [main]

+concurrency:
+  group: ${{ github.workflow }}-${{ github.ref }}
+  cancel-in-progress: true
+
 jobs:
   build-and-test:
     runs-on: macos-15
+    timeout-minutes: 30
     steps:
       - uses: actions/checkout@v6

       - name: Install Tuist
         uses: jdx/mise-action@v4
-        with:
-          tool_versions: |
-            tuist 4.206.0

       - name: Resolve dependencies
         run: tuist install

-      - name: Resolve dependencies again
-        run: tuist install
-
       - name: Generate project
         run: tuist generate --no-open

-      - name: Build
+      - name: Build for testing
         run: >-
           xcodebuild -workspace App.xcworkspace -scheme App
-          -destination 'generic/platform=iOS Simulator' build
+          -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest'
+          build-for-testing

       - name: Test
         run: >-
-          xcodebuild test -workspace App.xcworkspace -scheme App
-          -destination 'platform=iOS Simulator,name=iPhone 16'
+          xcodebuild test-without-building -workspace App.xcworkspace -scheme App
+          -destination 'platform=iOS Simulator,name=iPhone 16,OS=latest'
```

**Changes made:** none.

**Validation performed:** I read the workflow and manifests and collected version evidence with the skill's script. `actionlint` isn't installed here, so after applying I'd check the YAML syntax at minimum.

**Not verified:**
- I haven't run generate, build or test, locally or under the modified workflow.
- I can't confirm the `iPhone 16` simulator is available on the `macos-15` runner image.

Do you want me to apply all of this, or only some of it (for example findings 1, 2 and 4 without the trigger changes)? I'd then lint the file and run generate, build-for-testing and test-without-building locally to check it.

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
  - Generate, build and test not run (audit only; no changes applied).
  - iPhone 16 simulator availability on the macos-15 runner image not confirmed.
```
