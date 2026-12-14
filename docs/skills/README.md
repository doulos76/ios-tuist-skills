# Skill workflows

Each workflow summarizes the skill's prerequisites, decisions, validation, and reporting. Use the linked `SKILL.md` on each page for the authoritative rules.

| Skill | Workflow |
| --- | --- |
| [ios-tuist-architecture-review](ios-tuist-architecture-review.md) | Inspect an existing target graph and report evidence-backed findings. |
| [ios-tuist-bootstrap](ios-tuist-bootstrap.md) | Create and validate a new Tuist-based iOS project. |
| [ios-tuist-ci](ios-tuist-ci.md) | Audit an existing CI workflow and apply approved improvements. |
| [ios-tuist-dependency](ios-tuist-dependency.md) | Wire dependencies to the targets that use them. |
| [ios-tuist-feature](ios-tuist-feature.md) | Implement or modify a feature within an existing project's conventions. |
| [ios-tuist-migrate](ios-tuist-migrate.md) | Upgrade a project's Tuist pin to a specified version. |
| [ios-tuist-module](ios-tuist-module.md) | Extract existing code when it meets the modularization checklist. |
| [ios-tuist-restyle](ios-tuist-restyle.md) | Evaluate named targets for conversion to `buildableFolders`. |
| [ios-tuist-scaffold](ios-tuist-scaffold.md) | Author and verify one reusable scaffold template. |
| [ios-tuist-test-target](ios-tuist-test-target.md) | Add one kind of test target and verify its scheme enrollment. |

## Open follow-ups

- Align the `ios-tuist-test-target` description with the format used by the other skills and rerun routing evaluation after any change.
- Evaluate a quick path through the shared version-safety reference.
- Use the measurements to identify which large skill bodies to shorten.
- Make the restyle `outcome` rule unambiguous for a partly refused request ([N=3 runs](../superpowers/benchmarks/2026-12-14-skill-n3/README.md): 2 `partial`, 1 `completed`).
- Decide whether `ci-gaps/EXPECTATIONS.md` should still expect a cache for a project without external dependencies.
- Evaluate Codex-specific skill metadata after verifying its support and schema.
