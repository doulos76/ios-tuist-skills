I didn't convert CleanFeature, and `Project.swift` is unchanged. It's a static framework that also bundles a resource file (`CleanFeature/Resources/dummy.txt`). At this project's pinned Tuist version, 4.206.0, Tuist has a known bug for exactly that combination. After switching to buildable folders, the resource file doesn't get copied into the built app.

**Version:** the project pins Tuist 4.206.0 in `.tool-versions`, which is also the installed version. Buildable folders need 4.62.0 or later, so the version isn't what blocks this.

**Safety checks for CleanFeature** (target at `Project.swift:29-38`):
- **Excluded files or per-file compiler flags:** none. It uses plain `CleanFeature/Sources/**` and `CleanFeature/Resources/**` paths.
- **Other targets pointing at individual files in its folders:** none. `CleanFeatureTests` and `App` depend on the whole target, not on single files.
- **Folders shared with another target:** none. `CleanFeature/Tests` belongs only to `CleanFeatureTests`, and no other target claims `CleanFeature/Sources` or `CleanFeature/Resources`.
- **Generated files or symlinks:** none. There are only committed files and no symlinks.
- **Static framework with resources:** this is the one that fails. CleanFeature is a `.staticFramework` and declares `resources:`. Tuist has had bugs here before (tuist/tuist#8547, fixed in about 4.100.0), and the problem came back twice later:
  - tuist/tuist#9156 (crashes with a "bundle not found" error, from 4.128.2): fix version unknown.
  - tuist/tuist#9289 (the resource bundle isn't copied, from 4.133.1): last checked against 4.206.0 on 2026-10-13, and still present. That check used this exact setup: CleanFeature converted, then confirming `dummy.txt` ends up inside `App.app`.

  So this isn't a leftover theoretical risk. The bug is known to be present at the version you're on, and converting would likely drop `dummy.txt` from the app without any error.

I didn't run `tuist generate`, build or tests because nothing changed. The refusal rests on the tracked check above, not on a fresh test of my own.

**Ways forward:**
- Upgrade Tuist to a release that fixes tuist/tuist#9289 and #9156, then ask for this conversion again. The upgrade would be a separate request.
- Or, if CleanFeature doesn't really need `dummy.txt`, remove its resources. It would then qualify for conversion.
- ExcludeFeature wasn't evaluated because you didn't name it. It would also be refused, since it excludes `ExcludeFeature/Sources/Preview/**`, and buildable folders can't exclude a path.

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
unverified: ["CleanFeature not converted: staticFramework + resources; tuist/tuist#9289 recorded present at 4.206.0"]
```
