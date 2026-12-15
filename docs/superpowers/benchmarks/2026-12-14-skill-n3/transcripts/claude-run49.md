I've applied all the approved changes to `.github/workflows/ci.yml`. The file is valid YAML, and the new build-once-then-test steps work locally: the build succeeded and the test (`greetingTextIsStable`) passed. I tested on an iPhone 17 simulator, though, not the iPhone 16 the workflow names, so the first real CI run is still unproven.

**Version:** Tuist 4.206.0 from `.tool-versions`. The workflow now gets its version from that file, so the version CI installs hasn't changed.

**Changes made**
1. **Duplicate install removed:** the second `tuist install` step is gone.
2. **App compiled once:** CI now builds with `build-for-testing`, then runs tests with `test-without-building` on the same simulator. Both the build and the tests still run.
3. **No more double runs on PRs:** CI runs on pushes to `main` only (plus pull requests to `main`), and a newer push cancels the older run.
4. **One place for the Tuist version:** I removed the version written inline in the workflow, so `.tool-versions` is the only source.
5. **Safety limits:** the job now times out after 30 minutes, and the simulator setting picks the latest installed iOS (`OS=latest`).

**Validation**
- **YAML:** parses correctly. `actionlint` isn't installed here, so I couldn't run a deeper workflow lint.
- **`tuist install`, `tuist generate --no-open`:** both succeeded.
- **Build and test:** ran with the same commands as the workflow, on the iPhone 17 simulator.

**Not verified**
- **iPhone 16 on the runner:** this Mac has no iPhone 16 simulator, so I couldn't test that device name. If the `macos-15` runner doesn't have one, the Build and Test steps will fail and the device name in the workflow will need to change.
- **The real CI run:** I haven't pushed anything, so the workflow hasn't run on GitHub Actions yet.

**Follow-up**
- **Generated files:** running `tuist generate` left untracked `App.xcodeproj/`, `App.xcworkspace/` and `Derived/` in the repo, and there's no `.gitignore` to hide them. I can delete them or add a `.gitignore`.
- **Not committed:** the change is only in your working tree. Say if you want it committed.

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
  - actionlint not available; only YAML syntax validated.
  - Local build and test ran on an iPhone 17 simulator; the iPhone 16 device in the workflow was not tested locally.
  - Workflow not run on GitHub Actions.
```
