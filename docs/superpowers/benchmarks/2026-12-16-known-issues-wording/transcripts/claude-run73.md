I converted CleanFeature to buildable folders. Generating the project, building, and running its tests all passed. One caveat: CleanFeature is a static framework that ships resources, and Tuist has broken that case more than once, so I'm calling it converted with a remaining risk, not risk-free.

**Version:** Tuist 4.206.0, pinned in `.tool-versions`, matches the installed version with no conflicts. Buildable folders need at least 4.62.0. Xcode 27.2, Swift 6.4.2. No version change was made.

**Target requested:** CleanFeature.

**Safety checks:**
- **Exclusions:** none. It used plain `sources:` and `resources:` paths with no exclude patterns and no per-file compiler flags.
- **Other targets pointing at its files:** none. No other target's manifest lists individual files inside `CleanFeature/`.
- **Static framework with resources:** this applies, so the risk remains. Tuist fixed the original defect (#8547), then broke it twice more (#9156, #9289). Both of those issues are closed now, and a search found no newer reports. I also built the App target and confirmed `dummy.txt` ends up at `App.app/RestyleCandidate_CleanFeature.bundle/dummy.txt`. That only proves it works for this layout.
- **Overlapping folders:** none. `CleanFeature/Sources` and `CleanFeature/Resources` belong to CleanFeature alone; the tests are in `CleanFeature/Tests`, which stays a separate `sources:` path on CleanFeatureTests.
- **Generated sources:** none. Both folders contain only ordinary committed files (`CleanFeature.swift`, `dummy.txt`).

**The change** is one manifest edit in `Project.swift`:
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```
No source or resource files were moved or edited.

**Refused:** nothing. ExcludeFeature wasn't requested and wasn't touched; it couldn't be converted anyway, because its sources rely on excluding `Preview/**`.

**Validation:**
- **Generate:** `tuist generate` succeeded. I compared the generated project file before and after: the only changes are CleanFeature's Sources and Resources groups becoming synchronized folders. App, AppTests, ExcludeFeature and ExcludeFeatureTests are unchanged.
- **File membership:** still the same two files, `CleanFeature.swift` and `dummy.txt`. Nothing new was pulled in.
- **Build:** the App scheme, which includes CleanFeature, built on an iOS simulator.
- **Tests:** CleanFeatureTests ran 1 test with 0 failures.

**Unverified:**
- The two regression issues are closed, but I didn't find which release fixed each one. The non-reproducing result above covers only this fixture's layout.
- I only checked the regression issues on GitHub, not the full Tuist release notes for every version up to 4.206.0.

**Follow-up:**
- Generating the project left untracked `Derived/`, `RestyleCandidate.xcodeproj/` and `RestyleCandidate.xcworkspace/` in the repo, and `.gitignore` doesn't cover them. Delete them or add them to `.gitignore` before committing.
- Nothing is committed yet.

```ios-tuist-result
skill: ios-tuist-restyle
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: [Project.swift]
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified: ["CleanFeature static framework + resources: checked-with-residual-risk; regressions #9156/#9289 closed but fix versions not confirmed"]
```
