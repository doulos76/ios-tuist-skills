I moved `PriceFormatter` into a new `PricingKit` module, and SettingsFeature now uses it instead of its own copy. The project generates, everything builds, and all tests pass.

**Why it was worth splitting:** SettingsFeature had a line-for-line copy of the formatting logic, so there were already two real users. Settings would otherwise have had to depend on another feature (CheckoutFeature) just to format prices. The formatter's test can also now run on its own.

**Version:** Tuist 4.206.0, pinned in `.tool-versions` and the same in CI and locally. Xcode 27.2, Swift 6.4.2.

**Changes**
- **New `PricingKit` module** in `PricingKit/Sources`. It's a static framework like the other library modules and has no dependencies of its own.
- **New `PricingKitTests`** in `PricingKit/Tests`.
- `Checkout/Formatting/PriceFormatter.swift` moved to `PricingKit/Sources/PriceFormatter.swift` unchanged, and the empty `Checkout/Formatting` folder was removed.
- `CheckoutTests/PriceFormatterTests.swift` was split in two:
  - The formatter test (`formatsDollarsAndCents`) moved to `PricingKit/Tests/PriceFormatterTests.swift`.
  - The cart test (`cartTotalIsFormatted`) stayed in CheckoutFeatureTests, in a file renamed to `CheckoutTests/CartTests.swift`.
- `Checkout/Cart/Cart.swift` now imports `PricingKit`.
- In `SettingsFeature/Sources/SettingsViewModel.swift`, the copied formatting code is replaced with `PriceFormatter.format(cents:)`. The output is the same.
- `Project.swift` adds the two new targets and the two dependencies below.

**New dependencies** (each confirmed by an actual use in the code)
- CheckoutFeature → PricingKit (`Checkout/Cart/Cart.swift:20`)
- SettingsFeature → PricingKit (`SettingsFeature/Sources/SettingsViewModel.swift:13`)
- PricingKitTests → PricingKit (`PricingKit/Tests/PriceFormatterTests.swift:2`)

**Validation** (on an iPhone 17 Pro simulator, iOS 26.0)
- **Before the change:** CheckoutFeature and App tests passed.
- **After the change:**
  - `tuist generate` succeeded.
  - PricingKit and SettingsFeature build.
  - PricingKit, CheckoutFeature and App tests pass.

**Things to check**
- **CI doesn't run the new tests.** `.github/workflows/ci.yml` lists one test scheme per module and has no step for PricingKit, so the formatter test would never run in CI. I didn't edit the workflow. You'd add a "Test PricingKit" step with `-scheme PricingKit`.
- **CI's test simulator may not exist.** CI asks for an "iPhone 16" simulator, and this machine doesn't have one, so I couldn't check that it works on the `macos-15` runner. It isn't caused by this change.
- **Generated files show up in git.** After `tuist generate`, `LargeGraph.xcodeproj`, `LargeGraph.xcworkspace`, `Derived/` and the package `.build/` folders appear as untracked files because nothing ignores them. You may want to add them to `.gitignore`.

Nothing is committed.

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
  - {from: CheckoutFeature, to: PricingKit, usage: "Checkout/Cart/Cart.swift:20"}
  - {from: SettingsFeature, to: PricingKit, usage: "SettingsFeature/Sources/SettingsViewModel.swift:13"}
  - {from: PricingKitTests, to: PricingKit, usage: "PricingKit/Tests/PriceFormatterTests.swift:2"}
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified:
  - "CI destination 'iPhone 16' not available locally; CI run not verified"
```
