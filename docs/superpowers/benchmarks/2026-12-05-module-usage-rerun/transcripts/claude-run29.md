`PricingKit` is now its own module. CheckoutFeature and SettingsFeature both use it. The project generates, everything builds, and all tests pass, including the test schemes I ran before making any changes.

**Version context:** Tuist 4.206.0 (the version pinned in `.tool-versions` and CI, and also the one installed), Xcode 27.2, Swift 6.4.2.

**Why it was worth a separate module:** the formatting code had two real users: `Cart` in Checkout, and an identical copy in `SettingsViewModel`. The alternative was making Settings depend on CheckoutFeature, which would tie one feature to another. The formatter's tests also stand alone.

**Changes made**
- New `PricingKit` target, set up like the other shared modules: a static framework with no dependencies and no resources, using the same folder layout as the newer targets.
- New `PricingKitTests` target.
- Moved `Checkout/Formatting/PriceFormatter.swift` to `PricingKit/Sources/PriceFormatter.swift` without changing the code.
- Split the old `CheckoutTests/PriceFormatterTests.swift`:
  - the formatter test moved to `PricingKit/Tests/PriceFormatterTests.swift`;
  - the cart test stays in Checkout's tests as `CheckoutTests/CartTests.swift`.
- `Checkout/Cart/Cart.swift` now imports `PricingKit`.
- `SettingsViewModel.subscriptionPrice(cents:)` now calls `PriceFormatter.format(cents:)` instead of its own copy. The copy was character-for-character the same, so the output doesn't change.
- `Project.swift`: added the two new targets and the dependency edges below.

**Dependency changes** (each one checked against an actual use in the code)
- SettingsFeature → PricingKit (used at `SettingsFeature/Sources/SettingsViewModel.swift:2`)
- CheckoutFeature → PricingKit (used at `Checkout/Cart/Cart.swift:2`)
- PricingKitTests → PricingKit (used at `PricingKit/Tests/PriceFormatterTests.swift:2`)

**Validation** (on an iPhone 17 Pro simulator)

| Step | Result |
|---|---|
| `tuist generate` | success |
| Build PricingKit | success |
| Build SettingsFeature | success |
| Test PricingKit | 1 test passed |
| Test CheckoutFeature (ran before and after) | passed |
| Test App (ran before and after) | passed |

My first baseline test run failed only because I picked an iOS 16 simulator, which is below the iOS 17 minimum. I reran on iOS 17 or later and it passed.

**Not verified**
- SettingsFeature has no tests, so the swap there was only checked by building it.

**Follow-up**
- **CI doesn't run the new tests.** `PricingKitTests` isn't in any CI test step: the steps at `.github/workflows/ci.yml:33-53` cover App, HomeFeature, CheckoutFeature, CatalogDomain and CoreNetworking. You'd need to add a step for the `PricingKit` scheme; I didn't edit the CI file.
- **Untracked generated files.** The repo has no `.gitignore`, so the files from generating and building (`Derived/`, `*.xcodeproj`, `*.xcworkspace`, `.build/`) now show up as untracked. Leave them out when you commit.
- **Nothing is committed yet.**

```ios-tuist-result
skill: ios-tuist-module
status: success
tuist_version: 4.206.0
changes:
  - created PricingKit target (extracted from CheckoutFeature/Checkout/Formatting)
  - created PricingKitTests with moved formatter test
  - SettingsFeature duplicate price formatting replaced with PricingKit.PriceFormatter
edges_added:
  - from: SettingsFeature
    to: PricingKit
    usage: SettingsFeature/Sources/SettingsViewModel.swift:2
  - from: CheckoutFeature
    to: PricingKit
    usage: Checkout/Cart/Cart.swift:2
  - from: PricingKitTests
    to: PricingKit
    usage: PricingKit/Tests/PriceFormatterTests.swift:2
validation:
  generate: success
  build: [PricingKit: success, SettingsFeature: success, CheckoutFeature: success, App: success]
  test: [PricingKit: success, CheckoutFeature: success, App: success]
unverified:
  - PricingKitTests not covered by CI test schemes (.github/workflows/ci.yml:33-53)
  - SettingsFeature has no tests; change verified by build only
```
