I added the `viewmodel` template. Running `tuist scaffold viewmodel --name Sample` in a scratch copy of the project produced `SampleViewModel.swift` containing `public final class SampleViewModel {}`, and the file parses as valid Swift.

**Version Context:** Tuist 4.206.0 is pinned in `.tool-versions` and matches the installed version; there are no conflicting pins. Xcode 27.2, Swift 6.4.2. The new manifest follows the same `Template(description:attributes:items:)` form as the existing `feature` template.

**Template Name:** `viewmodel`

**Shape Modeled On:** your description: `<Name>ViewModel.swift` containing `public final class <Name>ViewModel {}`. The manifest layout copies the existing `Tuist/Templates/feature/` template.

**Attributes Defined:** `name` (required), e.g. `Login` → `LoginViewModel`.

**Files Written:**
- `Tuist/Templates/viewmodel/viewmodel.swift` (the manifest)
- `Tuist/Templates/viewmodel/viewmodel.stencil` (the file body: `public final class {{ name }}ViewModel {}`)

**Validation Performed:**
- **Scratch run:** ran `tuist scaffold viewmodel --name Sample` in a temporary copy of the project. It succeeded and created `./SampleViewModel.swift`.
- **Substitution check:** a byte-level check shows the file is exactly `public final class SampleViewModel {}` plus a newline. `{{ name }}` was filled in correctly.
- **Swift check:** `swiftc -parse SampleViewModel.swift` passed.
- **Cleanup:** the scratch copy was deleted. `git status` shows only `Tuist/Templates/viewmodel/` as new; nothing was generated in the real project.

**Unverified Items:** none.

**Risks / Follow-up:**
- The file is created at the root of the directory where you run `tuist scaffold`, not in a `Sources/` folder. That's because you only specified the file name. The existing `feature` template puts its output under `Sources/`. If you want the same here, change `path:` to `"Sources/\(nameAttribute)ViewModel.swift"`.
- Nothing has been committed yet.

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
