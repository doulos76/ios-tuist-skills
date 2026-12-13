I added the `WishlistFeature` module with a simple `WishlistView`, a view model and a passing unit test. The app doesn't show the view yet, and CI doesn't run the new test.

**Version Context**
- **Tuist:** 4.206.0, pinned in `.tool-versions`. The active version and CI both match.
- **Xcode and Swift:** 27.2 and 6.4.2.

**Changes Made**
- **`WishlistView`:** lists product titles with a swipe-to-remove action, and shows an empty state when there are none.
- **`WishlistViewModel`:** a public struct like the other features' view models, with `products`, `isEmpty`, `padding` and `remove(_:)`.
- **Test:** a Swift Testing test checks that removing a product keeps the others, and that the wishlist ends up empty.
- **Targets:** `WishlistFeature` and `WishlistFeatureTests` use the same settings and folder layout as `HomeFeature`.

**Files Changed**
- `Project.swift`
- `App/Sources/LargeGraphApp.swift` (one import)
- `WishlistFeature/Sources/WishlistView.swift`
- `WishlistFeature/Sources/WishlistViewModel.swift`
- `WishlistFeature/Tests/WishlistFeatureTests.swift`

**Dependency Changes**
- `WishlistFeature` depends on `CatalogDomain` (for `Product`) and `CoreUI` (for `Layout`).
- `App` depends on `WishlistFeature`, as it does on every other feature.
- `WishlistFeatureTests` depends on `WishlistFeature`.

**Validation Performed**
- `tuist install` and `tuist generate` succeeded. Generate warned that `CoreUtilities` is linked from both `App` and `LegacyHelpers`; this change doesn't touch those links.
- My first build and test attempt failed because I picked an iOS 15.4 simulator and the targets need 17.0. I reran both on a compatible one.
- I deleted the generated project and build files afterwards, so run `tuist install` and `tuist generate` before opening the project.

**Build Result:** `App` builds.

**Test Result:** `WishlistFeatureTests` passes (1 of 1). I didn't run the other test targets.

**Unverified Items**
- `WishlistFeatureTests` isn't covered by CI: the test schemes listed in `.github/workflows/ci.yml:33-53` don't include `WishlistFeature`.
- I compiled `WishlistView` but didn't check it visually.

**Risks / Follow-up**
- To run the new test in CI, add a `WishlistFeature` test step next to the ones at `.github/workflows/ci.yml:33-53`. I left CI files alone.
- `App` only shows its title text and doesn't display any feature yet, so `WishlistView` still needs to be added to a screen.
- Removing a product only changes the view's in-memory state; nothing is saved.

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
  - WishlistFeature/Sources/WishlistView.swift
  - WishlistFeature/Sources/WishlistViewModel.swift
  - WishlistFeature/Tests/WishlistFeatureTests.swift
dependency_edges_added:
  - {from: WishlistFeature, to: CatalogDomain, usage: "WishlistFeature/Sources/WishlistView.swift:1"}
  - {from: WishlistFeature, to: CoreUI, usage: "WishlistFeature/Sources/WishlistViewModel.swift:2"}
  - {from: WishlistFeatureTests, to: WishlistFeature, usage: "WishlistFeature/Tests/WishlistFeatureTests.swift:3"}
  - {from: App, to: WishlistFeature, usage: "App/Sources/LargeGraphApp.swift:9"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "WishlistFeatureTests is not covered by CI: test schemes at .github/workflows/ci.yml:33-53 do not include WishlistFeature"
  - "WishlistView was compiled but not checked visually"
```
