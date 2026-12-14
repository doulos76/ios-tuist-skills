# Codex research gate — 2026-12-14

CLI version in an isolated temporary `CODEX_HOME`: `codex-cli 0.166.0` (exit 0).
Remote `codex plugin marketplace add doulos76/ios-tuist-skills --json` failed (exit 1): GitHub DNS resolution was unavailable. See [CLI output](#cli-output) for the exact command output. No real `~/.codex` configuration was changed by this isolated research run; no authentication was copied.

## Sandbox attempt

Marketplace registration was blocked by `Could not resolve host: github.com`.
Plugin installation and the ten-skill cache check were not run in that sandbox attempt.

## Outside-sandbox measurement — 2026-12-14

Claude measured the following outside the sandbox with `codex-cli 0.166.0` and a temporary
`CODEX_HOME`:

| Command / check | Observed result |
| --- | --- |
| `codex plugin marketplace add doulos76/ios-tuist-skills` | exit 0 |
| `codex plugin add ios-tuist-skills@doulos76-plugins` | exit 0 |
| `codex plugin list` | `ios-tuist-skills@doulos76-plugins` installed, enabled, version 0.9.5 |
| Plugin cache | 10 `SKILL.md` files |

This installation is the remote 0.9.5 release, not this branch's working copy.
`codex exec --json` skill-loading observation remains **not run**. No claim about runtime
selection or a skill-loaded event is made.

## Documentation and remaining gates

Official documentation was reachable through the web tool. [Build skills](https://learn.chatgpt.com/docs/build-skills#optional-metadata) documents optional `agents/openai.yaml`: `interface` contains display name, description, icons, brand color and default prompt; `policy.allow_implicit_invocation` controls implicit activation (default true); `dependencies.tools` declares MCP dependencies with type, value, description, transport and URL. These are documented capabilities, not a local 0.166.0 compatibility measurement.

[Plugin submission errors](https://developers.openai.com/plugins/deploy/submission-errors#skill-agent-metadata-errors) gives stricter packaged-skill validation: a supplied metadata file needs an `interface` mapping, nonempty `display_name` and `short_description`; it also describes asset-path and field-type checks. Submission validation is distinct from local CLI acceptance.

[Non-interactive mode](https://learn.chatgpt.com/docs/non-interactive-mode#make-output-machine-readable) documents JSONL thread, turn, item and error events, including command executions. It does not by itself prove this plugin's skill was loaded. Runtime evidence remains unverified.

No metadata files or plugin manifests were added. Decide metadata adoption in v0.10 after local metadata acceptance and runtime skill loading can be measured.

## Sandbox CLI output

```text
Isolated CODEX_HOME: /tmp/ios-tuist-codex-research-wuc0a8yp

$ CODEX_HOME="$research_home" codex --version
codex-cli 0.166.0
[exit 0]

$ CODEX_HOME="$research_home" codex plugin marketplace add doulos76/ios-tuist-skills --json
Error: git clone https://github.com/doulos76/ios-tuist-skills.git /private/tmp/ios-tuist-codex-research-wuc0a8yp/.tmp/marketplaces/.staging/marketplace-macos-WmZRqG/checkout failed with status exit status: 128
stdout:

stderr:
Cloning into '/private/tmp/ios-tuist-codex-research-wuc0a8yp/.tmp/marketplaces/.staging/marketplace-macos-WmZRqG/checkout'...
fatal: unable to access 'https://github.com/doulos76/ios-tuist-skills.git/': Could not resolve host: github.com
[exit 1]

```
