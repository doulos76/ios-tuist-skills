I've moved `PriceFormatter` into a new `PricingKit` module, and SettingsFeature now uses it instead of its own copy. The project generates, everything that depends on the module builds, and all tests pass. Nothing is committed.

**Versions:** Tuist 4.206.0 (pinned in `.tool-versions`, no conflicts), Xcode 27.2, Swift 6.4.2.

**Why it was worth splitting out:** the price formatting had two real users, the cart in CheckoutFeature and a hand-copied version in `SettingsViewModel.subscriptionPrice`. It's a single, self-contained piece with its own tests, no dependencies and no resources. PricingKit is set up the same way as the other core modules (`.staticFramework` with `buildableFolders`).

**What changed:**
- **New module:** `PricingKit` (code in `PricingKit/Sources/PriceFormatter.swift`, unchanged) plus a `PricingKitTests` test target.
- **Tests:** the `formatsDollarsAndCents` test moved to `PricingKit/Tests/PriceFormatterTests.swift`. The cart test stays in CheckoutFeature, and I renamed its file to `CheckoutTests/CartTests.swift` since it now only tests the cart.
- **`Checkout/Cart/Cart.swift`:** added `import PricingKit`. The now-empty `Checkout/Formatting/` folder is removed.
- **`SettingsFeature/Sources/SettingsViewModel.swift`:** the duplicated formatting code is replaced with `PriceFormatter.format(cents:)`. The output is the same as before.
- **`Project.swift`:** adds the two new targets and the dependencies below.

**New dependencies** (each one backed by actual use in the code):
- CheckoutFeature → PricingKit (`Checkout/Cart/Cart.swift:2`)
- SettingsFeature → PricingKit (`SettingsFeature/Sources/SettingsViewModel.swift:2`)
- PricingKitTests → PricingKit (`PricingKit/Tests/PriceFormatterTests.swift:2`)

**Checks run** (on an iOS 17+ simulator):
- **Before the change:** the CheckoutFeature and App test schemes both passed.
- **Generate:** `tuist generate` succeeded.
- **Builds:** PricingKit and SettingsFeature built on their own. CheckoutFeature and App built as part of their test runs.
- **Tests after the change:** PricingKit 1/1, CheckoutFeature 1/1 and App 1/1 all passed.

**Things to follow up on:**
- **CI doesn't run the moved test.** `.github/workflows/ci.yml` (lines 25–48) has no `PricingKit` test step, and I didn't edit CI. Add a step like the existing ones with `-scheme PricingKit`.
- **SettingsFeature has no tests.** It had none before either, so the switch to the shared formatter is only checked by the build.
- **Generated files show up as untracked.** `tuist generate` / `tuist install` created `LargeGraph.xcworkspace`, `LargeGraph.xcodeproj`, `Derived/`, `Tuist/.build/` and similar folders under `Packages/`, and the repo has no `.gitignore`. Don't commit them; you may want to add a `.gitignore`.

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
  - CheckoutTests/CartTests.swift
  - Checkout/Cart/Cart.swift
  - SettingsFeature/Sources/SettingsViewModel.swift
dependency_edges_added:
  - {from: CheckoutFeature, to: PricingKit, usage: "Checkout/Cart/Cart.swift:2"}
  - {from: SettingsFeature, to: PricingKit, usage: "SettingsFeature/Sources/SettingsViewModel.swift:2"}
  - {from: PricingKitTests, to: PricingKit, usage: "PricingKit/Tests/PriceFormatterTests.swift:2"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "CI does not run the PricingKit test scheme (.github/workflows/ci.yml:25-48)"
  - "SettingsFeature has no tests; the switch to PriceFormatter is only covered by the build"
```
