I've created SampleApp as a Tuist project with the app and one feature module (`HomeFeature`) as separate targets. It generates, builds, and both test targets pass.

## Version Context
- **Tuist:** 4.206.0. The project had no version pin, so I used the installed version. This is also the version the skill's feature-modular template was written with.
- **Xcode:** 27.2
- **Swift:** 6.4.2
- **Manifest style:** current Tuist 4 syntax (`.target(...)`, `buildableFolders`, `DeploymentTargets`).

## Changes Made
- **`SampleApp`** is a SwiftUI app with bundle ID `com.example.sampleapp` and minimum iOS 17.0. It depends on `HomeFeature`.
- **`HomeFeature`** is a static framework at `Features/HomeFeature` that holds a public `HomeView` and `HomeGreeting`. It depends on nothing. Each new feature can go in `Features/<Name>` the same way.
- **Tests:** `SampleAppTests` and `HomeFeatureTests`, both using Swift Testing.
- **Dependency direction** is one-way: `SampleApp → HomeFeature`.
- **Not created:**
  - `Workspace.swift`: there's only one project, so it isn't needed.
  - `ProjectDescriptionHelpers`: nothing is repeated enough yet to justify it. With two targets, a small shared `deploymentTargets` constant in `Project.swift` is enough.

## Files Changed
- `Tuist.swift`
- `Project.swift`
- `.gitignore` (ignores the generated `.xcodeproj`/`.xcworkspace` and build output)
- `SampleApp/Sources/SampleApp.swift`
- `SampleApp/Tests/SampleAppTests.swift`
- `Features/HomeFeature/Sources/HomeView.swift`
- `Features/HomeFeature/Tests/HomeFeatureTests.swift`

## Dependency Changes
None. There are no external packages, so `tuist install` wasn't needed.

## Validation Performed
| Step | Result |
|---|---|
| `tuist generate --no-open` | ✔ exit 0 |
| `xcodebuild build`, scheme `SampleApp`, generic iOS Simulator | ✔ exit 0 |
| `xcodebuild test`, scheme `SampleApp`, iPhone 17 (iOS 27.2) | ✔ 1/1 passed, exit 0 |
| `xcodebuild test`, scheme `HomeFeature`, iPhone 17 (iOS 27.2) | ✔ 1/1 passed, exit 0 |

The first test run failed (exit 70) because the simulator I picked runs iOS 15.4, which is below the iOS 17 minimum. Running on an iOS 27.2 simulator fixed it; no project changes were needed.

## Build Result
Pass.

## Test Result
Pass: 2 tests in 2 suites.

## Unverified Items
- I didn't launch the app in the simulator to check the UI by eye.

## Risks / Follow-up
- **No Tuist version pin:** I didn't add `mise.toml`, so other machines could generate with a different Tuist version. Pinning 4.206.0 is worth adding.
- **Static linking:** `HomeFeature` is a static framework. Revisit that if features later share resources or are reused by extensions.
- **Not committed:** all changes are untracked; I haven't made a git commit.

```ios-tuist-result
skill: ios-tuist-bootstrap
outcome: completed
version_evidence:
  effective: 4.206.0
  source: tuist version
  conflicts: []
  collected_by: script
files_changed:
  - Tuist.swift
  - Project.swift
  - .gitignore
  - SampleApp/Sources/SampleApp.swift
  - SampleApp/Tests/SampleAppTests.swift
  - Features/HomeFeature/Sources/HomeView.swift
  - Features/HomeFeature/Tests/HomeFeatureTests.swift
dependency_edges_added:
  - {from: SampleApp, to: HomeFeature, usage: "SampleApp/Sources/SampleApp.swift:1"}
  - {from: SampleAppTests, to: SampleApp, usage: "SampleApp/Tests/SampleAppTests.swift:2"}
  - {from: HomeFeatureTests, to: HomeFeature, usage: "Features/HomeFeature/Tests/HomeFeatureTests.swift:2"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - App not launched in simulator for visual UI check
```
