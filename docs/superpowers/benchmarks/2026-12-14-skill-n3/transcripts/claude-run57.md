I added a `viewmodel` scaffold template. I tested it in a temporary copy of the project, and running `tuist scaffold viewmodel --name <Name>` produces `Sources/<Name>ViewModel.swift` containing `public final class <Name>ViewModel {}`.

**Version Context:** Tuist 4.206.0, which is both the version pinned in `.tool-versions` and the one installed. No conflicts. Xcode 27.2 and Swift 6.4.2 are installed.

**Template Name:** `viewmodel`

**Shape Modeled On:** your description. The file layout copies the existing `feature` template: a required `name` attribute, output under `Sources/`, and the file name built from the name in the manifest.

**Attributes Defined:** `name` (required), for example `Sample` → `SampleViewModel`.

**Files Written:**
- `Tuist/Templates/viewmodel/viewmodel.swift`: the template definition, which writes one file to `Sources/<name>ViewModel.swift`.
- `Tuist/Templates/viewmodel/viewmodel.stencil`: the file content, `public final class {{ name }}ViewModel {}`.

**Validation Performed:**
- Ran `tuist scaffold viewmodel --name Sample` in a temporary copy (`/tmp/scaffold-verify.*`). It succeeded.
- It produced `Sources/SampleViewModel.swift` containing exactly `public final class SampleViewModel {}`, so the name was filled in correctly.
- `swiftc -parse` on that file passed.
- I deleted the temporary copy. Nothing was generated in the real project; the only change is the new, uncommitted `Tuist/Templates/viewmodel/` folder.

**Unverified Items:** None.

**Risks / Follow-up:**
- I put the output in `Sources/` to match the `feature` template. If you want the file somewhere else, it's a one-line change to `path:` in the template definition.
- The generated file is an empty class with no imports. Anything more, like a matching test file, would need to be added to the template.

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
