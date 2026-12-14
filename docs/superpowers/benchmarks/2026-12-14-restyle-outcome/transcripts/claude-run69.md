I didn't convert ExcludeFeature, so nothing in the project changed. Its source glob excludes the `Preview` folder, and buildable folders can't express that exclusion.

**Version Context:** The project pins Tuist 4.206.0 in `.tool-versions`, and that's also the installed version. Buildable folders need 4.62.0 or later, so the version isn't the problem. Active toolchain: Xcode 27.2, Swift 6.4.2.

**Targets Requested:** ExcludeFeature

**Checklist Results (ExcludeFeature):**
- **Exclude patterns: this is the blocker.** `Project.swift:56` declares `sources: [.glob("ExcludeFeature/Sources/**", excluding: ["ExcludeFeature/Sources/Preview/**"])]`. Buildable folders have no way to leave out part of a folder. Converting would quietly start compiling `ExcludeFeature/Sources/Preview/PreviewOnly.swift` into the framework.
- **Other targets pointing at its files:** none. I checked every other target in `Project.swift`; none references a single file under `ExcludeFeature/`.
- **Static framework with resources:** doesn't apply. It's a `.staticFramework`, but it has no `resources:`.
- **Folder overlap:** none. `ExcludeFeatureTests` uses `ExcludeFeature/Tests/**`, which is a separate folder.
- **Generated sources:** none. Everything is a plain committed file.

**Targets Converted:** none

**Targets Refused:** ExcludeFeature, because of the `Sources/Preview/**` exclusion described above.

**Validation Performed:** I didn't run `tuist generate`, a build or tests, because there was nothing to validate. `git status` is still clean.

**Unverified Items:**
- ExcludeFeature not converted: exclude pattern `ExcludeFeature/Sources/Preview/**`

**Risks / Follow-up:**
- ExcludeFeature can be converted later if you move `Sources/Preview/` outside `ExcludeFeature/Sources`, for example into a separate preview or debug target. Then the exclusion isn't needed and the conversion is safe. I didn't make that move because it changes the file layout, which this conversion never does.
- I didn't look at any other targets because you only named ExcludeFeature. If you want CleanFeature converted, ask for it by name. It's a static framework with resources, which Tuist has broken before, so it would need its own safety check.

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
