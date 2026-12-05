`PriceFormatter` now lives in a new `PricingKit` module. CheckoutFeature and SettingsFeature both use it, and SettingsFeature's own copy of the formatting code is gone. The project generates, everything builds, and all test schemes pass. Nothing is committed yet.

**Should it be a separate module?** Yes:
- **Two real users:** CheckoutFeature uses it in `Cart.swift` and SettingsFeature had an identical copy.
- **Stands alone:** the code doesn't depend on anything else in Checkout.
- **Avoids a worse option:** the alternative was making SettingsFeature depend on CheckoutFeature, one feature depending on another.
- **Tests on their own:** its tests now run without CheckoutFeature.

**Version Context**
- Tuist 4.206.0 (pinned in `.tool-versions`, no conflicts). I wrote the manifest in the same style as the existing targets.
- Xcode 27.2, Swift 6.4.2 installed locally.

**Changes Made**
- **New targets:** `PricingKit` and `PricingKitTests`. `PricingKit` is a static framework like every other library target here, has no dependencies and uses folder references like most targets. Checkout keeps its existing source-list style.
- **Moved:** `Checkout/Formatting/PriceFormatter.swift` → `PricingKit/Sources/PriceFormatter.swift`, code unchanged. The empty `Formatting/` folder is removed.
- **Tests split:** the old `CheckoutTests/PriceFormatterTests.swift` held two tests.
  - `formatsDollarsAndCents` moved to `PricingKit/Tests/PriceFormatterTests.swift`.
  - `cartTotalIsFormatted` tests `Cart`, so it stays in Checkout, in a file renamed to `CheckoutTests/CartTests.swift`.
- **Cart:** `Checkout/Cart/Cart.swift` now has `import PricingKit`.
- **SettingsFeature:** `subscriptionPrice(cents:)` in `SettingsFeature/Sources/SettingsViewModel.swift` now calls `PriceFormatter.format(cents:)`. The code it replaced was identical, so the output is the same.
- **CI:** added a `Test PricingKit` step to `.github/workflows/ci.yml`, so the moved test keeps running in CI.

**Dependency Changes** (the edge check found real usage for each)
- CheckoutFeature → PricingKit (`Checkout/Cart/Cart.swift:2`)
- SettingsFeature → PricingKit (`SettingsFeature/Sources/SettingsViewModel.swift:2`)
- PricingKitTests → PricingKit (`PricingKit/Tests/PriceFormatterTests.swift:2`)
- No dependencies removed.

**Validation**
- `tuist generate`: success
- Builds: PricingKit and SettingsFeature succeed. CheckoutFeature and App build as part of their test runs.
- Tests before the change: CheckoutFeature, App, HomeFeature, CatalogDomain and CoreNetworking all passed, and SettingsFeature built.
- Tests after the change: PricingKit (new) plus the same five schemes all pass.

**Unverified Items**
- Tests ran on a local "iPhone Duo" simulator, not the "iPhone 16" that CI uses.
- I judged tests by exit code (`-quiet` mode); I didn't open the per-test results.

**Risks / Follow-up**
- SettingsFeature has no tests, so the unchanged price output is covered only by `PricingKitTests`.

```ios-tuist-result
skill: ios-tuist-module
outcome: extracted
new_target: PricingKit
source_target: CheckoutFeature
linkage: staticFramework
edges_added:
  - from: CheckoutFeature
    to: PricingKit
    usage: Checkout/Cart/Cart.swift:2
  - from: SettingsFeature
    to: PricingKit
    usage: SettingsFeature/Sources/SettingsViewModel.swift:2
  - from: PricingKitTests
    to: PricingKit
    usage: PricingKit/Tests/PriceFormatterTests.swift:2
edges_removed: []
tuist_version: 4.206.0
validation:
  generate: success
  build: success
  tests: success
  preexisting_schemes: success
```
