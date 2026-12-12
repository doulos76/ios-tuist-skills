I added the `WishlistFeature` module with a simple `WishlistView`, its view model and unit tests. The project generates and builds, and the tests pass. CI won't run the new tests yet, and the app doesn't show the view anywhere. Nothing is committed.

**Version Context**
- Tuist is 4.206.0, pinned in `.tool-versions`; CI and the active version match.
- Active toolchain is Xcode 27.2 and Swift 6.4.2.

**Changes Made**
- **`WishlistViewModel`**: a public struct like the other features' view models. It takes a list of `Product`s and provides `isEmpty`, `summary` and `padding`.
- **`WishlistView`**: shows the summary text, plus a list of product titles when the wishlist isn't empty. It's the first SwiftUI view in a feature module; the others only have view models.
- **Tests**: two Swift Testing tests cover the empty message and the singular and plural item counts.
- **Targets**: `WishlistFeature` is a static framework and `WishlistFeatureTests` is its unit test target. Both use `buildableFolders`, like most of the project.

**Files Changed**
- `Project.swift`
- `App/Sources/LargeGraphApp.swift` (import only, as for the other features)
- `WishlistFeature/Sources/WishlistViewModel.swift`
- `WishlistFeature/Sources/WishlistView.swift`
- `WishlistFeature/Tests/WishlistFeatureTests.swift`

**Dependency Changes**
- `WishlistFeature` depends on `CatalogDomain` and `CoreUI`.
- `App` and `WishlistFeatureTests` depend on `WishlistFeature`.

**Validation Performed**
- I ran `tuist install`, `tuist generate --no-open`, and `xcodebuild test` for the `WishlistFeature` and `App` schemes on an iPhone 17 simulator (iOS 27.2).
- I then removed the generated artifacts, because the repo has no `.gitignore`. Run `tuist install` and `tuist generate` again before opening the project.

**Build Result:** `WishlistFeature` and `App` both built.

**Test Result:** `WishlistFeature` passed 2 of 2 tests, and `App` passed 1 of 1.

**Unverified Items**
- `WishlistFeatureTests` isn't covered by CI: the schemes tested in `.github/workflows/ci.yml:33-53` don't include `WishlistFeature`.
- I haven't checked how `WishlistView` looks on screen.

**Risks / Follow-up**
- To cover the new tests in CI, add a "Test WishlistFeature" step alongside those in `.github/workflows/ci.yml:33-53`. I left CI unchanged.
- The app still shows only its title text, so `WishlistView` needs navigation before users can reach it.
- `tuist generate` warns that `CoreUtilities` is linked from both `App` and `LegacyHelpers`. This change didn't touch those targets.

```ios-tuist-result
skill: ios-tuist-feature
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed:
  - Project.swift
  - App/Sources/LargeGraphApp.swift
  - WishlistFeature/Sources/WishlistViewModel.swift
  - WishlistFeature/Sources/WishlistView.swift
  - WishlistFeature/Tests/WishlistFeatureTests.swift
dependency_edges_added:
  - {from: WishlistFeature, to: CatalogDomain, usage: "WishlistFeature/Sources/WishlistViewModel.swift:1"}
  - {from: WishlistFeature, to: CoreUI, usage: "WishlistFeature/Sources/WishlistViewModel.swift:2"}
  - {from: WishlistFeatureTests, to: WishlistFeature, usage: "WishlistFeature/Tests/WishlistFeatureTests.swift:3"}
  - {from: App, to: WishlistFeature, usage: "App/Sources/LargeGraphApp.swift:9"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "WishlistFeatureTests is not covered by the CI test schemes (.github/workflows/ci.yml:33-53)"
  - "WishlistView on-screen appearance was not checked"
```
