I didn't convert ExcludeFeature to buildable folders, and I made no changes to the project. Its sources depend on an exclusion pattern that buildable folders can't express, so converting would quietly start compiling a file it currently leaves out.

**Tuist version:** 4.206.0, pinned in `.tool-versions` with no conflicting pins. That's above 4.62.0, the first version with buildable folders, so the version isn't what blocked this.

**Checks on ExcludeFeature:**
- **Exclusion pattern: fails.** `Project.swift:56` declares
  `sources: [.glob("ExcludeFeature/Sources/**", excluding: ["ExcludeFeature/Sources/Preview/**"])]`.
  Buildable folders have no way to exclude a path inside an included folder. After conversion, `ExcludeFeature/Sources/Preview/PreviewOnly.swift` would be compiled into the target. That file's own comment says it is "Deliberately excluded by ExcludeFeature's `.glob(excluding:)` pattern."
- **Other targets pointing at its files:** none. App and ExcludeFeatureTests depend on the ExcludeFeature target as a whole, not on individual files.
- **Static framework with resources:** doesn't apply. It's a static framework but declares no `resources:`.
- **Folder overlap with other targets:** none. ExcludeFeatureTests uses `ExcludeFeature/Tests/**`, which doesn't overlap `ExcludeFeature/Sources`.
- **Generated sources:** none. Only plain committed files.

**Checks run:** none. With no manifest change there was nothing to generate, build or test.

**Ways to unblock it later:**
- Move the files in `ExcludeFeature/Sources/Preview/` out of `ExcludeFeature/Sources`, for example into their own folder or target. Then the target can be converted without losing the exclusion.
- Or wait until Tuist adds exclusion support to buildable folders. My notes don't record when they last confirmed it's still missing, so that's worth checking against current Tuist releases.

CleanFeature, the other feature target, uses plain arrays with no exclusions. It wasn't part of this request, so I didn't check or touch it. Ask if you want me to check it for conversion.

```ios-tuist-result
skill: ios-tuist-restyle
outcome: refused
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: []
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: not-run, build: not-run, test: not-run}
unverified: ["ExcludeFeature not converted: exclude pattern ExcludeFeature/Sources/Preview/**"]
```
