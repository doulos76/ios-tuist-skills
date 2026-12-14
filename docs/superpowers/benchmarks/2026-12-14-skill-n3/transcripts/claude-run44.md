I created SampleApp as a Tuist project with a feature-modular layout. It generates, builds and passes its tests. Nothing has been committed.

**Version Context**
- Tuist 4.206.0 is the version installed on this machine. The project had no version pin, so this is the version I used. It is also the version the feature-modular template was written with.
- Xcode 27.2, Swift 6.4.2.

**Changes Made**
- I used the feature-modular template and adapted it. The app target is thin and depends on one feature module, and the dependency only goes one way: `SampleApp → HomeFeature`.
- `SampleApp` is the SwiftUI app target, with bundle ID `com.example.sampleapp` and a minimum of iOS 17.0.
- `HomeFeature` is a static framework containing a public `HomeView` and `HomeGreeting`.
- `SampleAppTests` and `HomeFeatureTests` test the two targets using Swift Testing.
- Every target uses buildable folders, which this Tuist/Xcode combination supports.
- I didn't add a `Workspace.swift` or `ProjectDescriptionHelpers`, because one project with two modules doesn't need them yet.

**Files Changed**
- `Tuist.swift`
- `Project.swift`
- `SampleApp/Sources/SampleApp.swift`
- `SampleApp/Tests/SampleAppTests.swift`
- `Features/HomeFeature/Sources/HomeView.swift`
- `Features/HomeFeature/Tests/HomeFeatureTests.swift`
- `.gitignore` (ignores the generated `.xcodeproj`/`.xcworkspace`, `Derived/` and `xcuserdata/`)

**Dependency Changes**
- No external packages, so `tuist install` wasn't needed.
- Dependencies between targets: `SampleApp → HomeFeature`, `SampleAppTests → SampleApp`, `HomeFeatureTests → HomeFeature`.

**Validation Performed**
- `tuist generate --no-open` succeeded.
- `xcodebuild build` for the `SampleApp` scheme on a generic iOS Simulator exited with 0.
- `xcodebuild test` ran for both the `SampleApp` and `HomeFeature` schemes on an iPhone 17 simulator (iOS 27.2).

**Build Result**
- Exit 0, no errors.

**Test Result**
- SampleApp: 1 test passed, `** TEST SUCCEEDED **`.
- HomeFeature: 1 test passed, `** TEST SUCCEEDED **`.

**Unverified Items**
- I haven't tested on an iOS 17.x simulator: none is installed on this machine (the installed ones are iOS 15.4, 16.1 and 27.2), so the iOS 17 minimum was only checked at compile time.
- My first test run picked an old iOS 16.1 simulator and was refused because of the deployment target. The passing results above are from the rerun on iOS 27.2.

**Risks / Follow-up**
- The project doesn't pin a Tuist version. Adding a `mise.toml` pinning `tuist = "4.206.0"` would keep builds consistent across machines and CI.
- `HomeFeature` is a static framework. If you add many features, it's worth checking that choice again.
- New features can follow the same pattern under `Features/<Name>/`. Once there are several, a shared helper for defining feature targets would make sense.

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
  - SampleApp/Sources/SampleApp.swift
  - SampleApp/Tests/SampleAppTests.swift
  - Features/HomeFeature/Sources/HomeView.swift
  - Features/HomeFeature/Tests/HomeFeatureTests.swift
  - .gitignore
dependency_edges_added:
  - {from: SampleApp, to: HomeFeature, usage: "SampleApp/Sources/SampleApp.swift:1"}
  - {from: SampleAppTests, to: SampleApp, usage: "SampleApp/Tests/SampleAppTests.swift:2"}
  - {from: HomeFeatureTests, to: HomeFeature, usage: "Features/HomeFeature/Tests/HomeFeatureTests.swift:2"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "Runtime on an iOS 17.x simulator (none installed; tests ran on iOS 27.2)"
```
