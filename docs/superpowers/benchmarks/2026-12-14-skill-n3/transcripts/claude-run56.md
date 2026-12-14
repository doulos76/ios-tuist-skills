I added the `viewmodel` template. Running `tuist scaffold viewmodel --name Sample` in a temporary copy of the project created `SampleViewModel.swift` containing `public final class SampleViewModel {}`, and that file compiles.

**Version:** Tuist 4.206.0, pinned in `.tool-versions` and matching the installed version. Xcode 27.2 and Swift 6.4.2 are installed; the project doesn't pin either.

**Template name:** `viewmodel`

**Based on:** your description: one file, `<Name>ViewModel.swift`, containing `public final class <Name>ViewModel {}`. I followed the setup of the existing `feature` template.

**Input:** `name` (required), e.g. `Sample` gives `SampleViewModel.swift`.

**Files written:**
- `Tuist/Templates/viewmodel/viewmodel.swift` defines the template. The file name comes from `"\(nameAttribute)ViewModel.swift"`.
- `Tuist/Templates/viewmodel/viewmodel.stencil` holds the file contents: `public final class {{ name }}ViewModel {}`

**Checks:**
- I ran `tuist scaffold viewmodel --name Sample` in a temporary copy of the project, outside the real one, and it reported success.
- The output was a single file, `./SampleViewModel.swift`, containing exactly `public final class SampleViewModel {}` followed by a newline.
- `swiftc -parse` and a standalone library compile both succeeded.
- I deleted the temporary copy afterwards. `git status` shows only `Tuist/Templates/viewmodel/` as new.

**Not checked:** none.

**Things to know:**
- The file is created directly in the folder the command runs on, with no subfolder. The existing `feature` template puts its file under `Sources/` instead. Use `tuist scaffold viewmodel --name X --path <dir>` to put it somewhere else, or I can change the template to add a `Sources/` prefix.
- Nothing has been committed.

```ios-tuist-result
skill: ios-tuist-scaffold
outcome: completed
version_evidence:
  effective: 4.206.0
  source: .tool-versions
  conflicts: []
  collected_by: script
files_changed:
  - Tuist/Templates/viewmodel/viewmodel.swift
  - Tuist/Templates/viewmodel/viewmodel.stencil
dependency_edges_added: []
dependency_edges_removed: []
validation: {generate: not-run, build: not-run, test: not-run}
unverified: []
```
