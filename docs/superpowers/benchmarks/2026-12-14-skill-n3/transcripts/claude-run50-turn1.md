Pre-migration work is done. I haven't changed any files yet. The skill requires you to approve the plan before I edit, so here it is.

## Where things stand
- **Pinned version:** 3.42.2, set only in `.tool-versions`. There's no CI and no other place that pins a version. 4.206.0 is already installed through mise.
- **Baseline with 3.42.2:** `tuist generate` works and `xcodebuild test` passes (1 test) on an iPhone 17 Pro simulator running iOS 26.1.
- **The unchanged project under 4.206.0:** `tuist generate` fails, and every error is in `Project.swift`, e.g. "extra arguments at positions #1…#8 in call" and "missing argument for parameter 'from'". `Tuist/Config.swift` loads without an error.

## What I couldn't check
I couldn't read Tuist's migration guide or changelog because the web fetch was denied permission. Instead I checked against the API that ships with the installed 4.206.0 (its ProjectDescription interface file and the strings in the `tuist` binary) and against the actual generate failures above. That shows what 4.206.0 accepts. It doesn't show any change in behaviour that isn't visible in the API.

## Proposed changes
1. **`.tool-versions`:** change `tuist 3.42.2` to `tuist 4.206.0`.
2. **`Project.swift` (required):** 4.x removed the old way of creating a target with `Target(...)`; the only option left is `.target(...)`. For each of the two targets:
   - `Target(` becomes `.target(`
   - `platform: .iOS` becomes `destinations: [.iPhone]`
   - `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` becomes `deploymentTargets: .iOS("17.0")`

   I'm using `[.iPhone]` rather than `.iOS` on purpose. `.iOS` would also add iPad, Mac and Vision Pro (running the iPad app), which would change what the app supports. `[.iPhone]` keeps it iPhone-only, as it is today.
3. **`Tuist/Config.swift`: leave it alone.** Tuist 4.206.0 still accepts it (`Config` is now just another name for `Tuist`). Two things in it are marked deprecated but still work: the `Tuist/Config.swift` location (the new place is `Tuist.swift` at the project root) and the `Config(generationOptions:)` form (replaced by `Tuist(project: .tuist(...))`). Neither stops the project from building, so I'd record them as follow-up work rather than include them in this change.

After the edits I'll run `tuist generate`, build and the full test suite with 4.206.0 and compare against the baseline.

**Should I go ahead with 1 and 2?** If you'd also like the `Config.swift` cleanup from item 3 done now, say so and I'll include it.

```ios-tuist-result
skill: ios-tuist-migrate
outcome: blocked
version_evidence:
  effective: 3.42.2
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed: []
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: not-run, build: not-run, test: not-run}
unverified:
  - "Tuist release notes/changelog for 3.42.2..4.206.0 not read (WebFetch permission denied); breaking changes verified against installed 4.206.0 ProjectDescription.swiftinterface, binary strings, and actual generate errors"
```
