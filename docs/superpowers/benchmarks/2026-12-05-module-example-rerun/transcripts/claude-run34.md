I created the `PricingKit` module, moved `PriceFormatter` into it, and switched both CheckoutFeature and SettingsFeature to use it. Generate, builds and all test schemes pass. Nothing is committed yet.

**Versions:** Tuist 4.206.0 (pinned in `.tool-versions`, same as the installed one), Xcode 27.2, Swift 6.4.2.

**Why the split is worth it:** SettingsFeature had a line-for-line copy of the formatter (`SettingsViewModel.swift:11-15`), so there are two real users. Price formatting isn't checkout-specific. And the formatter tests no longer have to build OrderDomain or CoreUI.

**Changes**
- **New targets:** `PricingKit` (static framework with no dependencies, same as the other internal modules) and `PricingKitTests`.
- **Move:** `Checkout/Formatting/PriceFormatter.swift` is now `PricingKit/Sources/PriceFormatter.swift`, unchanged. I moved it with `git mv` and removed the empty `Formatting/` folder.
- **SettingsFeature:** `subscriptionPrice(cents:)` now calls `PriceFormatter.format(cents:)`. The copied code was identical, so the output is the same.
- **CheckoutFeature:** `Cart.swift` now has `import PricingKit`.
- **Tests:** `formatsDollarsAndCents` moved to `PricingKit/Tests/PriceFormatterTests.swift`. The Cart test stays in CheckoutFeatureTests, in a file renamed to `CheckoutTests/CartTests.swift`.
- **CI:** I added a "Test PricingKit" step to `.github/workflows/ci.yml`. Without it, the moved formatter test would stop running in CI.

**New dependencies** (each confirmed by a real import and use)
- SettingsFeature → PricingKit (`SettingsFeature/Sources/SettingsViewModel.swift:2`)
- CheckoutFeature → PricingKit (`Checkout/Cart/Cart.swift:2`)
- PricingKitTests → PricingKit (`PricingKit/Tests/PriceFormatterTests.swift:2`)

**Checks**
- `tuist generate` succeeded.
- PricingKit, SettingsFeature and CheckoutFeature build. App built as part of its test run.
- Before the change, all 5 CI test schemes passed (App, HomeFeature, CheckoutFeature, CatalogDomain, CoreNetworking). After it, those 5 plus PricingKit all pass.

**Follow-up**
- The repo has no `.gitignore`. To generate I had to run `tuist install`, and it and `tuist generate` left untracked build output (`Derived/`, `*.xcodeproj`, `*.xcworkspace`, `.build/`). Don't commit those; adding a `.gitignore` would prevent it.
- SettingsFeature had no test target before this change, and I didn't add one.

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
  - .github/workflows/ci.yml
  - Checkout/Formatting/PriceFormatter.swift
  - PricingKit/Sources/PriceFormatter.swift
  - PricingKit/Tests/PriceFormatterTests.swift
  - CheckoutTests/PriceFormatterTests.swift
  - CheckoutTests/CartTests.swift
  - Checkout/Cart/Cart.swift
  - SettingsFeature/Sources/SettingsViewModel.swift
dependency_edges_added:
  - {from: SettingsFeature, to: PricingKit, usage: "SettingsFeature/Sources/SettingsViewModel.swift:2"}
  - {from: CheckoutFeature, to: PricingKit, usage: "Checkout/Cart/Cart.swift:2"}
  - {from: PricingKitTests, to: PricingKit, usage: "PricingKit/Tests/PriceFormatterTests.swift:2"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified: []
```
