I haven't changed anything yet. Because a version migration is hard to undo, I'm showing the plan first. Reply "go" to apply it.

## Where things stand
- **Before:** Tuist 3.42.2, pinned in `.tool-versions`. There are no other pin sources: no `.mise.toml`, `.tuist-version`, CI workflows or scripts.
- **After:** Tuist 4.206.0, which is installed through mise.
- **Baseline under 3.42.2:** `tuist generate` succeeded, and `xcodebuild test` passed with 1 test on an iPhone 17 Pro simulator running iOS 26. The older simulators can't run the 17.0 deployment target. I then deleted the generated files, so the tree is clean.

## What breaks under 4.206.0
Running `tuist generate` on 4.206.0 with no changes fails in `Project.swift:6` with "extra arguments… / missing argument for parameter 'from'". The 3.x `Target(name:platform:…deploymentTarget:…)` initializer is gone in 4.x. The 4.206.0 `ProjectDescription` interface only offers `.target(name:destinations:…deploymentTargets:…)`.

## Proposed changes
1. **`.tool-versions`:** change `tuist 3.42.2` to `tuist 4.206.0`.
2. **`Project.swift`**, for both targets (`App` and `AppTests`):
   - `Target(` becomes `.target(`
   - `platform: .iOS` becomes `destinations: [.iPhone]`
   - `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` becomes `deploymentTargets: .iOS("17.0")`

   I'm proposing `[.iPhone]` rather than `.iOS` on purpose. The 3.x manifest limited the app to iPhone, and `.iOS` in 4.x also adds iPad and Mac (Designed for iPad) as destinations. `[.iPhone]` keeps the current device set.

   Nothing else in the file changes.
3. **`Tuist/Config.swift`:** no change. It compiles under 4.206.0 as-is. Renaming it to `Tuist.swift` would be cleanup, not a fix, so I'd leave it as a possible follow-up.

## How I'll check it
`tuist generate`, then build and run the full test suite under 4.206.0, compared against the 3.42.2 baseline above.

## Not verified yet
- I didn't read the release notes for every Tuist version between 3.42.2 and 4.206.0. The plan rests on the compiler errors and on 4.206.0's own API, which together cover every part of the manifests that 4.206.0 rejects.

Should I apply this?

```ios-tuist-result
skill: ios-tuist-migrate
outcome: blocked
version_evidence:
  effective: 3.42.2
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: []
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: not-run, build: not-run, test: not-run}
unverified:
  - "Release notes for intermediate 4.x versions not reviewed one by one; plan rests on 4.206.0 compiler output and ProjectDescription interface"
```
