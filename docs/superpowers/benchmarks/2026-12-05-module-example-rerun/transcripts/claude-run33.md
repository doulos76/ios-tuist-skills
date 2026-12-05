I moved `PriceFormatter` into a new `PricingKit` module, and SettingsFeature now uses it instead of its own copy. Generate, builds and all tests pass. The CI workflow doesn't run the new tests yet (see Risks below). Nothing is committed.

Before moving anything I checked whether the split was worth it, and it was:
- **Reuse:** SettingsFeature had an exact copy of the formatting code, so there are two real users.
- **No dependencies:** `PriceFormatter` doesn't rely on anything else, so it can stand alone.
- **Separate tests:** its tests can run on their own, apart from Checkout's.

**Version Context**
- Tuist: 4.206.0, pinned in `.tool-versions`, and the installed version matches
- Xcode: 27.2
- Swift: 6.4.2 (`Tuist/Package.swift` uses tools-version 5.9)

**Changes Made**
- **New `PricingKit` target:** a `.staticFramework` like the other internal modules, using `buildableFolders: ["PricingKit/Sources"]` and no dependencies.
- **New `PricingKitTests` target** at `PricingKit/Tests`.
- **Code moved:** `PriceFormatter` moved from `Checkout/Formatting/` to `PricingKit/Sources/PriceFormatter.swift` with no changes. The empty `Checkout/Formatting` folder is gone.
- **Tests split:** `formatsDollarsAndCents` moved to `PricingKit/Tests/PriceFormatterTests.swift`. `cartTotalIsFormatted` tests `Cart`, so it stays in Checkout, in a file renamed to `CheckoutTests/CartTests.swift`.
- **`Cart.swift`** now imports `PricingKit`.
- **`SettingsViewModel.subscriptionPrice(cents:)`** now calls `PriceFormatter.format(cents:)` instead of its own copy. The formula was identical, so the output doesn't change.

**Files Changed**
`Project.swift`, `Checkout/Cart/Cart.swift`, `Checkout/Formatting/PriceFormatter.swift` → `PricingKit/Sources/PriceFormatter.swift`, `CheckoutTests/PriceFormatterTests.swift` → `CheckoutTests/CartTests.swift`, `PricingKit/Tests/PriceFormatterTests.swift` (new), `SettingsFeature/Sources/SettingsViewModel.swift`

**Dependency Changes**
- SettingsFeature → PricingKit (usage: `SettingsFeature/Sources/SettingsViewModel.swift:13`)
- CheckoutFeature → PricingKit (usage: `Checkout/Cart/Cart.swift:20`)
- PricingKitTests → PricingKit (usage: `PricingKit/Tests/PriceFormatterTests.swift:5`)
- The edge-check script found usage for all three edges. No edges were removed.

**Validation Performed** (iPhone 17 Pro simulator, iOS 26.1)
- **Before the change:** I first had to run `tuist install`, which wasn't done yet. The CheckoutFeature and App test schemes then both passed.
- `tuist generate`: success
- **Builds:** PricingKit and SettingsFeature built on their own. CheckoutFeature and App built as part of their test runs.
- **Tests after the change:**
  - PricingKit: `formatsDollarsAndCents` passed
  - CheckoutFeature: `cartTotalIsFormatted` passed
  - App: passed

**Unverified Items**
- I only re-ran CheckoutFeature and App, the schemes that cover the targets I changed. HomeFeature, CatalogDomain and CoreNetworking weren't re-run because none of their code or dependencies changed.

**Risks / Follow-up**
- **CI doesn't run the new tests:** `.github/workflows/ci.yml` lists test schemes one by one and has no `PricingKit` step, so `PriceFormatter`'s tests won't run in CI. Adding a "Test PricingKit" step like the others would fix this; I didn't touch CI because it's outside this task.
- **Simulator in CI:** the CI file targets `name=iPhone 16`, which isn't installed on this machine. That has nothing to do with this change.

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
  - Checkout/Cart/Cart.swift
  - Checkout/Formatting/PriceFormatter.swift
  - PricingKit/Sources/PriceFormatter.swift
  - CheckoutTests/PriceFormatterTests.swift
  - CheckoutTests/CartTests.swift
  - PricingKit/Tests/PriceFormatterTests.swift
  - SettingsFeature/Sources/SettingsViewModel.swift
dependency_edges_added:
  - {from: SettingsFeature, to: PricingKit, usage: "SettingsFeature/Sources/SettingsViewModel.swift:13"}
  - {from: CheckoutFeature, to: PricingKit, usage: "Checkout/Cart/Cart.swift:20"}
  - {from: PricingKitTests, to: PricingKit, usage: "PricingKit/Tests/PriceFormatterTests.swift:5"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "HomeFeature, CatalogDomain, CoreNetworking test schemes not re-run (unaffected by change)"
  - "CI has no PricingKit test step; PriceFormatter tests not covered in CI"
```
