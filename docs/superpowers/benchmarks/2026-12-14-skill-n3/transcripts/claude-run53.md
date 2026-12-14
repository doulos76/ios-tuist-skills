I converted CleanFeature to a buildable folder. I left ExcludeFeature alone because converting it would silently drop the exclusion it relies on. The edit is one change to `Project.swift`; generate, build and all tests passed.

**Version:** Tuist 4.206.0 (pinned in `.tool-versions`, matches the active CLI, no conflicts). That's above the 4.62.0 minimum for `buildableFolders`.

**Targets requested:** CleanFeature, ExcludeFeature

**Safety checks**
- **CleanFeature: converted, with some leftover risk.**
  - No exclude patterns or per-file flags.
  - No other target references individual files inside `CleanFeature/Sources` or `CleanFeature/Resources`.
  - The new folders don't overlap with any other target's paths. `CleanFeature/Tests` belongs to CleanFeatureTests and isn't included.
  - No generated or symlinked sources.
  - Static framework with resources: this combination has a history of breakage in Tuist. One open issue (tuist#9289, resources not copied into the app) is marked as probed on 4.206.0 in the skill's notes, but the note is ambiguous about whether the bug is present. So I tested it directly: I converted a scratch copy and built App. `dummy.txt` ended up in `App.app/RestyleCandidate_CleanFeature.bundle/`, the same as in an unconverted baseline build. Future Tuist versions could still break this.
- **ExcludeFeature: refused.**
  - Its sources use `.glob("ExcludeFeature/Sources/**", excluding: ["ExcludeFeature/Sources/Preview/**"])`.
  - `buildableFolders` has no way to exclude a sub-path, so converting would silently start compiling `Sources/Preview/PreviewOnly.swift`.
  - I made no changes to it.

**Change** (`Project.swift`, CleanFeature target):
```diff
-            sources: ["CleanFeature/Sources/**"],
-            resources: ["CleanFeature/Resources/**"]
+            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
```

**Checks run**
- `tuist generate` succeeded.
- The App build (which includes CleanFeature) succeeded, and the resource bundle with `dummy.txt` is inside `App.app`.
- Running the workspace tests passed every suite: AppTests, CleanFeatureTests and ExcludeFeatureTests (`** TEST SUCCEEDED **`).
- I compared the generated Xcode project before and after, ignoring object IDs. The only changes are CleanFeature's own groups and the `dummy.txt` references moving into the synced folder. Nothing changed for any other target.

**Not verified:** I didn't check Tuist's release notes between 4.128.2 and 4.206.0 for static-framework resource bugs. I relied on the direct build test instead, which covers this project's setup only.

**Follow-up**
- ExcludeFeature can be converted later if `Sources/Preview` moves outside `ExcludeFeature/Sources`, or if Tuist adds an exclusion option for buildable folders.
- `tuist generate` left `Derived/`, `RestyleCandidate.xcodeproj/` and `RestyleCandidate.xcworkspace/` untracked, and the repo has no `.gitignore`. I didn't delete or ignore them, and I haven't committed anything.

```ios-tuist-result
skill: ios-tuist-restyle
outcome: partial
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: [Project.swift]
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: pass, build: pass, test: pass}
unverified: ["Tuist release notes for static-framework resource regressions between 4.128.2 and 4.206.0 (direct build probe used instead)"]
```
