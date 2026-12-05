`PriceFormatter` now lives in a new `PricingKit` module. CheckoutFeature and SettingsFeature both use it, and SettingsFeature's duplicate formatting code is gone. The project generates, builds and passes all tests. The new tests aren't in CI yet (see below).

**Why the split was worth doing:** the same formatting code was in two places (`Checkout/Formatting/PriceFormatter.swift` and `SettingsViewModel.subscriptionPrice`). Price formatting isn't specific to checkout, and Settings shouldn't depend on the checkout module just to format a price. The formatter also had its own tests that move with it.

**Version context:** Tuist 4.206.0, pinned in `.tool-versions` and in CI; the installed version matches and nothing conflicts. Xcode 27.2, Swift 6.4.2.

**What changed**
- **New module:** `PricingKit` is a static framework like the other modules, with no dependencies of its own, plus a `PricingKitTests` test target.
- **Formatter:** moved from `Checkout/Formatting/PriceFormatter.swift` to `PricingKit/Sources/PriceFormatter.swift` with no code changes. The empty `Checkout/Formatting` folder is removed.
- **Tests:** the formatter test moved to `PricingKit/Tests/PriceFormatterTests.swift`. The cart test (`cartTotalIsFormatted`) is about `Cart`, so it stayed in CheckoutFeature, and I renamed its file to `CheckoutTests/CartTests.swift`.
- **`Cart.swift`:** now imports PricingKit.
- **`SettingsViewModel.swift`:** imports PricingKit, and `subscriptionPrice(cents:)` now calls `PriceFormatter.format(cents:)`. The old copy was identical, so its output doesn't change.
- **`Project.swift`:** adds the two new targets and the dependencies below. CheckoutFeature still lists its files with `sources:`; I didn't switch it to the folder style the other modules use.

**New dependencies**, each backed by actual code that uses PricingKit:
- SettingsFeature → PricingKit (`SettingsFeature/Sources/SettingsViewModel.swift:2`)
- CheckoutFeature → PricingKit (`Checkout/Cart/Cart.swift:2`)
- PricingKitTests → PricingKit (`PricingKit/Tests/PriceFormatterTests.swift:2`)

**Checks** (on an iPhone 17 Pro simulator, iOS 26.0)
- Before the change, I ran the five test schemes CI runs (App, HomeFeature, CheckoutFeature, CatalogDomain, CoreNetworking). All passed.
- After the change, `tuist generate` succeeds, and PricingKit and SettingsFeature build.
- The PricingKit tests pass (1 test), and the same five schemes pass again. CheckoutFeature now has 1 test instead of 2 because the formatter test moved.

**What to decide next**
- **CI gap:** `.github/workflows/ci.yml:41-54` runs tests for specific schemes and doesn't include PricingKit, so the moved formatter test won't run in CI. I didn't edit the CI file. You'd need to add a "Test PricingKit" step like the others.
- **Simulator:** CI uses `name=iPhone 16`. I tested on a different simulator because that one isn't installed here.

Nothing is committed yet.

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
  - CheckoutTests/PriceFormatterTests.swift
  - CheckoutTests/CartTests.swift
  - PricingKit/Tests/PriceFormatterTests.swift
  - Checkout/Cart/Cart.swift
  - SettingsFeature/Sources/SettingsViewModel.swift
dependency_edges_added:
  - {from: SettingsFeature, to: PricingKit, usage: "SettingsFeature/Sources/SettingsViewModel.swift:2"}
  - {from: CheckoutFeature, to: PricingKit, usage: "Checkout/Cart/Cart.swift:2"}
  - {from: PricingKitTests, to: PricingKit, usage: "PricingKit/Tests/PriceFormatterTests.swift:2"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "PricingKit tests not run by CI (.github/workflows/ci.yml:41-54)"
  - "Tests run on iPhone 17 Pro (iOS 26.0), not CI's iPhone 16"
```
