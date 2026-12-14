CleanFeature now uses buildable folders. The generated project builds, its test passes, and its `dummy.txt` resource still ends up inside the built app. The only file changed is `Project.swift`; no source or resource files were moved or edited.

**Version Context:** The project pins Tuist 4.206.0 in `.tool-versions`, and that's also the installed version. Buildable folders need 4.62.0 or later, so the version is fine. The manifests already use the `.target(...)` form, so no other syntax changes were needed.

**Targets Requested:** CleanFeature

**Checklist Results (CleanFeature):**
- **Exclude patterns:** None. It used plain `sources:`/`resources:` patterns with no exclusions and no per-file flags.
- **Other targets pointing at its files:** None. No other target references an individual file under `CleanFeature/Sources` or `CleanFeature/Resources`.
- **Static framework + resources:** This one applies, so I'm calling it "checked, some risk remains" rather than clear. CleanFeature is a `.staticFramework` with resources. Tuist has a history of losing resources in exactly this setup:
  - The skill's known-issues list records one problem (tuist/tuist#9289) as still present on 4.206.0 as of 2026-10-13, and the check it cites is this exact case.
  - I tested it in a scratch copy, building the app before and after the change. In both builds, `dummy.txt` was inside `App.app/RestyleCandidate_CleanFeature.bundle/`, and the converted project really did use Xcode's synchronized folders. The problem didn't show up here.
  - I didn't check Tuist's release notes. The fresh build was the evidence I relied on.
- **Folder overlap with other targets:** None. CleanFeatureTests uses `CleanFeature/Tests`, which sits next to the two folders, not around them.
- **Generated sources:** None. Both folders hold only ordinary committed files, with no symlinks or generated code.

**Targets Converted:**
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```

**Targets Refused:** None.

**Validation Performed:**
- `tuist generate` succeeded. Its output was byte-for-byte the same as the scratch copy I built, so that build covers the real project too.
- The App build, which includes CleanFeature, succeeded, with `dummy.txt` in the app bundle.
- The CleanFeature test scheme ran on the iOS Simulator: 1 test, 0 failures.
- The other targets are unaffected. App, AppTests, ExcludeFeature and ExcludeFeatureTests include the same files as before, and `PreviewOnly.swift` is still excluded. The App and ExcludeFeature schemes are unchanged.
- I deleted the generated `.xcodeproj`, `.xcworkspace` and `Derived/` afterwards, since the repo doesn't track them.

**Unverified Items:**
- I only checked that the resource is in the app bundle. I didn't check that it can be loaded at runtime, because no code or test loads `dummy.txt`.
- I didn't check Tuist's release notes for the static-framework resource problem.

**Risks / Follow-up:**
- The static-framework resource problem has come back after earlier fixes, so re-check that `dummy.txt` is still in `App.app` after any future Tuist upgrade.
- The skill's known-issues entry for #9289 says the problem is present on 4.206.0, but the build here says otherwise, so that entry may need re-checking.
- ExcludeFeature wasn't requested and wasn't touched. It relies on an exclusion pattern that buildable folders can't express, so it couldn't be converted safely as it stands.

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
unverified: ["CleanFeature dummy.txt runtime loading not exercised (bundle membership only)", "Tuist release notes for static-framework resource regressions not consulted"]
```
