# Architecture review

The project is small and its dependency direction is sound. The main problem is that **CoreKit is a dead module**: FeatureA declares a dependency on it but never uses it, and FeatureA has its own copy of CoreKit's only function. I didn't edit any files.

## Version Context
- **Tuist:** 4.206.0. It's pinned in `.tool-versions` and matches the installed `tuist version`, so there's no conflict.
- **Xcode:** 27.2 installed; the project pins no compatible Xcode versions.
- **Swift:** 6.4.2 installed; the project pins no Swift version.
- **Manifests:** standard Tuist 4 syntax, using `.target(...)` and `buildableFolders:`. `Tuist.swift` is an empty `Tuist()`.
- **How I collected this:** with the review skill's bundled script.

## Graph Summary
The `tuist graph` JSON export matches `Project.swift`. There are 6 targets: 3 product targets and 3 unit-test targets, with 5 dependency edges.

| Target | Product | Depends on | Dependents |
|---|---|---|---|
| App | app | FeatureA | AppTests |
| FeatureA | staticFramework | CoreKit | App, FeatureATests |
| CoreKit | staticFramework | — | FeatureA, CoreKitTests |
| AppTests / FeatureATests / CoreKitTests | unit_tests | App / FeatureA / CoreKit | — |

The only linkage type is static framework (FeatureA and CoreKit). The graph is a straight chain: App → FeatureA → CoreKit.

## Findings

**1. FeatureA → CoreKit is declared but never used**
- **Target(s):** FeatureA, CoreKit
- **Rule:** dependency direction and build cost (modularization checklist)
- **Evidence:**
  - `Project.swift:34` declares `.target(name: "CoreKit")` on FeatureA.
  - No source file under `FeatureA/Sources` contains `import CoreKit`. A search of the whole repo finds that import only in `CoreKit/Tests/CoreKitTests.swift:2`.
- **Effect:** FeatureA has to wait for CoreKit to build, and CoreKit gets linked into the app, with nothing gained.
- **Next step:** either remove the edge (`ios-tuist-dependency`) or make FeatureA actually use CoreKit (see Finding 2).

**2. The same logic exists in both FeatureA and CoreKit**
- **Target(s):** FeatureA, CoreKit
- **Rule:** reusability and public API surface
- **Evidence:**
  - `FeatureA/Sources/FeatureA.swift:12-16` defines `FeatureATitleFormatter.title(for:)`, which returns `rawValue.uppercased()`.
  - `CoreKit/Sources/CoreKit.swift:3-7` defines `CoreDisplayFormatter.title(for:)` with exactly the same body.
  - Both test files check the same thing (`"profile"` → `"PROFILE"`).
  - FeatureA's view calls its own copy (`FeatureA.swift:7`).
- **Next step:** pick one owner for this formatter. That means either FeatureA calls `CoreDisplayFormatter` (`ios-tuist-feature`), or the CoreKit copy is deleted.

**3. CoreKit isn't justified as a module**
- **Target(s):** CoreKit
- **Rule:** the modularization checklist, applied to a module that already exists:
  - **Reusability:** zero real consumers (see Finding 1).
  - **Compile-time isolation:** none. It's one 7-line file.
  - **Resource ownership:** it has no resources.
  - **Ownership boundary:** none distinct from FeatureA.
- **Evidence:** the target's entire source is `CoreKit/Sources/CoreKit.swift`, and its only real dependent is its own test target.
- **Next step:** merge it back or remove it, unless there's a concrete near-term second consumer. If one exists, keep CoreKit and fix Finding 1 by actually using it.

## Not Flagged
- **Cycles:** none. The graph is a linear chain and no source file imports against it.
- **Dependency direction:** correct. CoreKit depends on nothing, and FeatureA's source imports only SwiftUI.
- **App → FeatureA:** this edge is actually used (`ArchitectureSmellsApp.swift:1,8`).
- **Duplicate symbols from static linkage:** no risk. Only two static frameworks are linked, in a chain, and no dependency is shared across separately linked binaries.
- **Test targets:** each one depends only on the target it tests.

## Unverified Items
- My first `tuist graph --output-path /tmp/tgraph` run failed with "Parent directory not found: /tmp/tgraph". Rerunning into a `mktemp -d` directory worked, so all graph facts above come from that successful export.
- I didn't check whether the formatter is planned for reuse (for example by a future FeatureB). Nothing in the repo shows that either way. If it is planned, it changes the next step for Finding 3.
- I didn't build or run tests, because this review makes no changes.

```ios-tuist-result
skill: ios-tuist-architecture-review
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: []
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: not-run, build: not-run, test: not-run}
unverified:
  - "Initial tuist graph --output-path /tmp/tgraph failed (Parent directory not found: /tmp/tgraph); rerun into a mktemp -d directory succeeded and all graph facts come from that export."
  - Planned future consumers of the formatter (e.g. a FeatureB) not verifiable from the repository; would change Finding 3's recommendation.
  - No build or test run, since this review makes no changes.
```
