`PriceFormatter` is now in its own `PricingKit` module, and `SettingsFeature` uses it instead of its duplicate code. Everything generates and builds, and all tests pass, including the formatter test in its new spot. Nothing is committed or staged.

**Why the split was worth doing:** `SettingsViewModel.subscriptionPrice` was an exact copy of `PriceFormatter.format`, so the formatter really is shared by two features. Price formatting is also its own concern, and its test can now run without `Cart`.

## Version Context
- Tuist 4.206.0 (pinned in `.tool-versions`, same as the installed version)
- Xcode 27.2, Swift 6.4.2
- The new manifest code follows the newer targets' style (`buildableFolders`, `.staticFramework`)

## Changes Made
- **New `PricingKit` target:** a `.staticFramework`, like the other leaf modules. Its sources are in `PricingKit/Sources` and it has no dependencies.
- **New `PricingKitTests` target:** its tests are in `PricingKit/Tests`.
- **The code was moved, not changed:** `PriceFormatter.swift` moved as-is.
- **`SettingsViewModel.subscriptionPrice(cents:)`** now calls `PriceFormatter.format(cents:)`. Its signature and output are the same.
- **Tests were split:** `formatsDollarsAndCents` moved to `PricingKit/Tests/PriceFormatterTests.swift`. `cartTotalIsFormatted` tests `Cart`, so it stays in CheckoutFeatureTests, in a file renamed to `CheckoutTests/CartTests.swift`.

## Files Changed
- `Project.swift`
- `Checkout/Cart/Cart.swift` (adds `import PricingKit`)
- `SettingsFeature/Sources/SettingsViewModel.swift`
- `Checkout/Formatting/PriceFormatter.swift` → `PricingKit/Sources/PriceFormatter.swift`
- `CheckoutTests/PriceFormatterTests.swift` → `CheckoutTests/CartTests.swift`
- New: `PricingKit/Tests/PriceFormatterTests.swift`

## Dependency Changes
Each new edge was checked against an actual import and use in the code:
- `CheckoutFeature` → `PricingKit` (used at `Checkout/Cart/Cart.swift:2`)
- `SettingsFeature` → `PricingKit` (used at `SettingsFeature/Sources/SettingsViewModel.swift:2`)
- `PricingKitTests` → `PricingKit` (used at `PricingKit/Tests/PriceFormatterTests.swift:2`)
- `App`: no edge added, because it doesn't use `PriceFormatter` directly
- No edges were removed.

## Validation
- **Before the change:** `tuist test` passed for all tests (baseline at commit `5087291`).
- **`tuist generate`:** succeeded.
- **Builds:** `PricingKit`, `SettingsFeature`, `CheckoutFeature` and `App` all built with no errors.
- **Tests after the change:** `tuist test` passed for every test.
  - `formatsDollarsAndCents` passed in PricingKitTests.
  - `cartTotalIsFormatted` passed in CheckoutFeatureTests.
  - The App, HomeFeature, CatalogDomain and CoreNetworking tests all passed.

## Unverified Items
- I did not separately check that `xcodebuild test -scheme CheckoutFeature` in CI still works. It ran as part of `tuist test`.

## Risks / Follow-up
- **CI won't run the moved test:** `.github/workflows/ci.yml` lists its test schemes by hand, and it has no `PricingKit` scheme. So `formatsDollarsAndCents` no longer runs in CI. Adding an `xcodebuild test -scheme PricingKit` step would fix that. I didn't edit CI because it was outside this request.
- **Generated files show as untracked:** the repo has no `.gitignore`, so `Derived/`, `*.xcodeproj`, `*.xcworkspace` and `.build/` show up as untracked. I briefly staged them by mistake and then unstaged everything. You may want to ignore them before committing.

```ios-tuist-result
skill: ios-tuist-module
outcome: extracted
tuist_version: 4.206.0
version_source: .tool-versions
new_targets: [PricingKit, PricingKitTests]
moved:
  - Checkout/Formatting/PriceFormatter.swift -> PricingKit/Sources/PriceFormatter.swift
  - test formatsDollarsAndCents -> PricingKit/Tests/PriceFormatterTests.swift
edges_added:
  - from: CheckoutFeature, to: PricingKit, usage: Checkout/Cart/Cart.swift:2
  - from: SettingsFeature, to: PricingKit, usage: SettingsFeature/Sources/SettingsViewModel.swift:2
  - from: PricingKitTests, to: PricingKit, usage: PricingKit/Tests/PriceFormatterTests.swift:2
edges_removed: []
validation:
  generate: success
  build: {PricingKit: success, SettingsFeature: success, CheckoutFeature: success, App: success}
  tests: {PricingKitTests: success, CheckoutFeatureTests: success, all_preexisting: success}
risks:
  - CI workflow lacks a PricingKit test step; moved test not covered in CI
```
