I've verified the plan in a scratch copy. The skill requires your approval before I edit the real project, so nothing in the repo has changed yet.

## Migration plan: Tuist 3.42.2 → 4.206.0

**Current state:** the project is pinned to 3.42.2 in `.tool-versions`. Your installed Tuist is 4.206.0. There is no CI config, `.mise.toml` or `.tuist-version`.

**Before the change, on 3.42.2:** `tuist generate` worked, the build worked, and the 1 test in `AppTests` passed on an iOS 26.1 simulator.

**Required change: the old `Target(...)` initializer no longer exists in Tuist 4.**
- Running 4.206.0 on the project as it is fails with "extra arguments at positions #1…#7 in call" at both `Target(` calls in `Project.swift`.
- I confirmed this against 4.206.0's `ProjectDescription` API: the only replacement is `.target(name:destinations:…, deploymentTargets:…)`.
- I couldn't read Tuist's online release notes because the web fetch permission was denied. This evidence comes from the 4.206.0 toolchain installed on your machine.

**Edits I'll make:**
1. **`.tool-versions`:** change `tuist 3.42.2` to `tuist 4.206.0`.
2. **`Project.swift`**, for both targets:
   - `Target(` becomes `.target(`
   - `platform: .iOS` becomes `destinations: [.iPhone]`. This keeps the app iPhone-only, as `devices: [.iphone]` did. The generated project confirms it: iPhone only, no Mac Catalyst, no "Designed for iPhone/iPad" on Mac. Using `.iOS` instead would quietly add iPad, Mac and visionOS.
   - `deploymentTarget: .iOS(targetVersion: "17.0", devices: [.iphone])` becomes `deploymentTargets: .iOS("17.0")`
   - Nothing else in the file changes.

**What I'm leaving alone:**
- **`Tuist/Config.swift`:** 4.206.0 still reads it, and `Config` still works as another name for the new `Tuist` type. Generating prints a warning that the file is deprecated, but it still succeeds. Renaming it isn't required, so I'll leave it out of this migration and list it as a follow-up. If you want it done now, I'd rename it to `Tuist.swift` at the project root.

**Testing in the scratch copy:** with these edits, `tuist generate` on 4.206.0 succeeds. After you approve, I'll apply them to the repo and run generate, build and the full test suite again to compare against the 3.42.2 result.

Should I go ahead? And do you want the `Config.swift` → `Tuist.swift` rename included, or left for later?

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
  - "Tuist 3->4 release notes not fetched (WebFetch permission denied); breaking changes verified against the installed 4.206.0 ProjectDescription API and a scratch tuist generate instead"
```
