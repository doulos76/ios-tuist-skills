I created a new `PricingKit` module, moved `PriceFormatter` into it, and switched SettingsFeature to use it instead of its own copy. The project generates, builds, and all tests pass. One gap: CI doesn't run the new module's test yet.

**Was the split justified?** Yes. The formatter has two real users: `Cart.formattedTotal` in CheckoutFeature, and `SettingsViewModel.subscriptionPrice`, which was a byte-for-byte copy of the same code. Price formatting also isn't specific to checkout, and its test can run separately.

**Versions:** Tuist 4.206.0 (pinned in `.tool-versions`, no conflicts), Xcode 27.2, Swift 6.4.2.

**What changed**
- `PricingKit/Sources/PriceFormatter.swift` is the file moved from `Checkout/Formatting/`, with no changes to the code. The empty `Formatting` folder is gone.
- `PricingKit/Tests/PriceFormatterTests.swift` holds the moved `formatsDollarsAndCents` test.
- `CheckoutTests/PriceFormatterTests.swift` now holds only `cartTotalIsFormatted`, because that test checks `Cart` and still belongs to Checkout.
- `Checkout/Cart/Cart.swift` now imports `PricingKit`.
- In `SettingsFeature/Sources/SettingsViewModel.swift`, `subscriptionPrice` now just calls `PriceFormatter.format(cents:)`. The output is the same as before.
- `Project.swift` gains two targets:
  - `PricingKit` is a static framework with no dependencies, like the other internal modules.
  - `PricingKitTests` uses the same folder style as the newer modules.

**New dependencies** (each one checked against real code that uses it)
- CheckoutFeature → PricingKit (`Checkout/Cart/Cart.swift:2`)
- SettingsFeature → PricingKit (`SettingsFeature/Sources/SettingsViewModel.swift:2`)
- PricingKitTests → PricingKit (`PricingKit/Tests/PriceFormatterTests.swift:2`)

**Checks**
- I had to run `tuist install` first because the external packages weren't fetched. After that, `tuist generate` succeeded.
- Before the change, the five test schemes CI runs (App, HomeFeature, CheckoutFeature, CatalogDomain, CoreNetworking) all passed on an iOS 27.2 simulator.
- After the change, PricingKit and SettingsFeature build. The PricingKit tests and those same five schemes all pass, including the App build.

**Still to do**
- **CI doesn't run the new test.** `.github/workflows/ci.yml` tests five schemes (lines 33–53) and none is `PricingKit`, so `formatsDollarsAndCents` no longer runs in CI. I left the workflow alone because I don't edit CI files in this kind of change. Adding a `-scheme PricingKit` step would fix it.
- `CheckoutTests/PriceFormatterTests.swift` now only tests the cart, so you may want to rename it to `CartTests.swift`.
- Nothing is committed.

```ios-tuist-result
skill: ios-tuist-module
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed:
  - Project.swift
  - Checkout/Formatting/PriceFormatter.swift
  - PricingKit/Sources/PriceFormatter.swift
  - PricingKit/Tests/PriceFormatterTests.swift
  - CheckoutTests/PriceFormatterTests.swift
  - Checkout/Cart/Cart.swift
  - SettingsFeature/Sources/SettingsViewModel.swift
dependency_edges_added:
  - {from: CheckoutFeature, to: PricingKit, usage: "Checkout/Cart/Cart.swift:2"}
  - {from: SettingsFeature, to: PricingKit, usage: "SettingsFeature/Sources/SettingsViewModel.swift:2"}
  - {from: PricingKitTests, to: PricingKit, usage: "PricingKit/Tests/PriceFormatterTests.swift:2"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "PricingKit test scheme not run in CI (.github/workflows/ci.yml:33-53)"
```
