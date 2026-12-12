I added `WishlistFeature` with a view, a view model and two unit tests. The project generates, the app builds, and all tests pass. Nothing is committed. CI won't run the new tests yet, and no screen in the app shows the wishlist.

**Version Context**
- The project pins Tuist 4.206.0 in `.tool-versions`; CI and the active version match.
- I built with Xcode 27.2 and Swift 6.4.2.

**Changes Made**
- **View model:** `WishlistViewModel` holds the products, ignores duplicates when adding, and removes by id.
- **View:** `WishlistView` shows the list with swipe-to-remove, or an empty message. It's the first SwiftUI view in a feature module; the others only have view models.
- **Conventions:** it follows `HomeFeature`: static framework, `buildableFolders`, Swift Testing and the same bundle ID pattern.

**Files Changed**
- `Project.swift`
- `App/Sources/LargeGraphApp.swift` (import only, like the other features)
- `WishlistFeature/Sources/WishlistViewModel.swift`
- `WishlistFeature/Sources/WishlistView.swift`
- `WishlistFeature/Tests/WishlistFeatureTests.swift`

**Dependency Changes**
- `WishlistFeature` depends on `CatalogDomain` (for `Product`) and `CoreUI` (for `Layout`).
- `App` and `WishlistFeatureTests` depend on `WishlistFeature`.

**Validation Performed**
- I ran everything in a temporary copy, because the repo has no `.gitignore` and generated files would have cluttered it. Run `tuist install` and `tuist generate` in your checkout before opening the project.
- `tuist generate` succeeded, with one warning about `CoreUtilities` being linked from both `App` and `LegacyHelpers`. I didn't touch those links.

**Build Result:** `WishlistFeature` and `App` both build.

**Test Result:** `WishlistFeature` passed 2 of 2 tests, and `App` passed 1 of 1.

**Unverified Items**
- I haven't checked how `WishlistView` looks on screen.
- `WishlistFeatureTests` hasn't run in CI. The workflow lists its test schemes one by one (`.github/workflows/ci.yml:31-54`), and `WishlistFeature` isn't among them.

**Risks / Follow-up**
- **CI:** add a "Test WishlistFeature" step to `.github/workflows/ci.yml:31-54`, or these tests won't catch regressions. I left the CI file alone.
- **Navigation:** the app's root is still just a title, so `WishlistView` needs to be hooked up when you add navigation.
- **Saving:** wishlist items are only kept in memory.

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
  - "WishlistView on-screen appearance not checked"
  - "WishlistFeatureTests not covered by CI test schemes (.github/workflows/ci.yml:31-54)"
```
