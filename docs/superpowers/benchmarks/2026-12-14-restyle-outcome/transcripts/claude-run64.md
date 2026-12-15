I converted **CleanFeature** to buildable folders and left **ExcludeFeature** alone, because converting it would silently compile a file it currently excludes. The only change is two lines in `Project.swift`; nothing is committed.

**Version:** the project pins Tuist 4.206.0 (in `.tool-versions`), which matches what's installed. Buildable folders need 4.62.0 or later, so that's fine.

**CleanFeature: converted, with some risk left**
- Nothing blocked it: there's no exclude pattern and no per-file setting. No other target points at its files, no folders overlap with another target, and nothing in it is generated.
- The one concern is that it's a static framework with resources. Tuist has had bugs here twice since the original fix (tuist/tuist#9156 and #9289), and the skill's known-issues file records #9289 as still present on 4.206.0.
- I tested both on a throwaway copy and neither happened. `dummy.txt` is copied into `App.app` (inside `RestyleCandidate_CleanFeature.bundle`). A temporary test that loads it through `Bundle.module` at runtime passed. So the known-issues entry for #9289 looks out of date for this project.
- The change:
  ```diff
  -            sources: ["CleanFeature/Sources/**"],
  -            resources: ["CleanFeature/Resources/**"]
  +            buildableFolders: ["CleanFeature/Sources", "CleanFeature/Resources"]
  ```

**ExcludeFeature: not converted**
- It excludes `ExcludeFeature/Sources/Preview/**` from its sources, and buildable folders have no way to exclude a path. Converting it would start compiling `Preview/PreviewOnly.swift`, so I made no changes to it.

**Checks**, all run on copies so generated files stayed out of the repo (it has no `.gitignore`):
- `tuist generate` succeeded for both the original and the converted version.
- I compared the two generated projects. The only difference is that CleanFeature's two files now come in through a synced folder instead of being listed one by one. App, AppTests and ExcludeFeature are identical, and so are the schemes.
- App builds, `dummy.txt` ends up in the app, and the existing tests for App, CleanFeature and ExcludeFeature all pass.

**Still open**
- CleanFeature's own code never loads a resource at runtime, so the existing tests don't cover that path; only my temporary test did. Neither bug has a recorded fix, so re-run that check after any Tuist upgrade.
- The skill's known-issues file should be updated: #9289 didn't reproduce on 4.206.0 here.
- ExcludeFeature could be converted later if `Preview/` is moved out of its `Sources` folder. I haven't done that.

**One mistake on my side:** a script briefly picked up the wrong temp folder, an old copy of a different Tuist project from Dec 13. It ran `tuist generate` there and created a `Derived/` folder. I deleted only that folder; the project file it rewrote wasn't changed (still dated Dec 13), and everything else in that folder was already as it was. This repo wasn't affected.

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
unverified: ["ExcludeFeature not converted: exclude pattern ExcludeFeature/Sources/Preview/** has no buildableFolders equivalent", "CleanFeature static-framework resources: #9156/#9289 not reproduced on 4.206.0 in a scratch probe, but no upstream fix recorded (residual risk)"]
```
