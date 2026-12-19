# Slow skills: where the time goes (ci and migrate)

Generated on 2026-12-19 from the [N=3 runs](../2026-12-14-skill-n3/README.md) of `ios-tuist-ci` (runs 47-49) and `ios-tuist-migrate` (runs 50-52), using `scripts/bench-turn-timeline.sh` on the raw stream-json of turn 1 and turn 2. Report only; no `skills/` file changed.

## Method

`scripts/bench-turn-timeline.sh <run.jsonl> [<turn2.jsonl>...]` splits a run into two kinds of intervals from the message timestamps:

- `tool`: from a `tool_use` message until the `tool_result` with the same id.
- `model`: from the previous tool result (or the start of the file) until the next assistant message, that is, model thinking and generation.

The gap between turn 1 and turn 2 (waiting for the next prompt) is not counted. Raw streams stay outside the repository.

> **Correction (2026-12-19, after re-measurement).** The causal reading below, that a failed by-name destination attempt costs about two minutes, was not reproduced. Six later runs on Xcode 27.3 show the mismatch error in 5 of 6 runs, but each failed call took 1-2 s; the 122 s calls did not recur. Why runs 47 and 49 took 122 s is unexplained. See the [before runs](../2026-12-19-simulator-rule-before/README.md). The timings and the call-by-call facts in the tables stay as measured; the "what it means" statements and the Decision do not.

## Result

| Run | Skill | Total | Tool time | Model time | Model share | Slowest tool call |
|---|---|---:|---:|---:|---:|---|
| 47 | ci | 210 s | 173 s | 37 s | 17% | 122 s, one `xcodebuild` call |
| 48 | ci | 69 s | 35 s | 34 s | 49% | 32 s, generate + build + test in one call |
| 49 | ci | 211 s | 170 s | 41 s | 20% | 122 s, one `xcodebuild` call |
| 50 | migrate | 107 s | 59 s | 48 s | 45% | 30 s, `xcodebuild test` |
| 51 | migrate | 80 s | 40 s | 41 s | 51% | 15 s |
| 52 | migrate | 104 s | 48 s | 56 s | 54% | 19 s, `xcodebuild test` |

## What the data shows

**Confirmed from the streams**

- In ci runs 47 and 49, one tool call took 122 s each, about 58% of the run. In run 48 the same validation took 32 s in total.
- The outputs of those two calls show why. Both chose the simulator by name (`name=iPhone ...`), and `xcodebuild` listed candidates whose runtimes (15.4, 16.1) do not match the fixture's iOS 17.0 deployment target (`doesn't match App.app's iOS Simulator 17.0 deployment target`). Both then retried with a compatible simulator and passed.
- Run 48 put a simulator UDID chosen from the available list straight into the destination and ran generate, build and test in one command. It had no failed attempt.
- The validation itself is required: `skills/ios-tuist-ci/SKILL.md` says to prove that resolve/generate/build/test still work with the change applied, and never to remove a validation step. The cost is not the validation but the failed destination attempt.
- ci run 47 and 49 each ran `xcodebuild` three times (the failed attempt, a retry, and a re-run of the tests); run 48 ran it once.
- Migrate has no comparable outlier. Its longest calls (14-30 s) are real `xcodebuild test` runs, and about half of its time is model time (15-21 turns).

**Estimates, not measured**

- That the 122 s is `xcodebuild` waiting on destination resolution is an inference from the duration and the error text; the streams do not time inside the call.
- If the failed attempt is avoided, a ci run would be about 70-110 s instead of 210 s, using run 48 (69 s) as the only example of the good path. One example is not a distribution.
- Whether the old simulator runtimes (15.4, 16.1) exist on other machines is unknown. They exist on the machine that produced these runs, so the failure depends on the local simulator list as well as on the skill.

## Candidates

| Candidate | Where | Expected effect | Cost and risk |
|---|---|---|---|
| Add a simulator selection rule to the validation step: pick an available simulator whose runtime is at least the project's deployment target, and pass its UDID | `ios-tuist-ci` and `ios-tuist-migrate` Validation sections (or the shared `references/testing.md`) | Removes the 120 s failed attempt in the runs that hit it (2 of 3 ci runs here) | Changes `skills/`; needs a N=3 before/after run for ci and migrate, and the routing evaluation only if a `description:` changes (it would not) |
| Tell the agent to find simulators with `xcrun simctl list devices available` and not to look for or open a GUI app | same rule | Reported by the user, not seen in these runs: on Xcode 27 the standalone Simulator.app is replaced by DeviceHub.app, and an agent that searches for Simulator.app can lose time. The streams contain no such search (no `Simulator.app`, `DeviceHub`, `open -a` or `mdfind` in any of the 36 streams), so the effect is unmeasured | One line; must stay valid on Xcode 26 and earlier, where Simulator.app exists. That `simctl` and `xcodebuild` behave the same on both was checked only on this machine (Xcode 27.3) |
| Run generate, build and test in one command | same place | Fewer turns; run 48 did it | Small; hides which step failed unless the command reports each exit code |
| Do nothing | | none | The slow path stays at roughly 1 in 2 ci runs on a machine with old runtimes |

## Limits

- N=3 per skill, one fixture each, one model, one machine. Two of three ci runs hit the slow path; that frequency is not a rate.
- Turn gaps are excluded, so totals differ from the `duration_ms` in the earlier README.
- Timestamps come from message arrival in the stream, not from inside the tools.
- The DeviceHub observation above comes from the user's own experience, not from these runs; the search for such lookups covered the 36 streams in the local benchmark folder only.

## Decision

Superseded by the correction at the top. The simulator selection rule was not pursued: re-measurement shows a few seconds to gain, not two minutes. Slimming bodies for speed is still not recommended; see the [slimming review](../2026-12-16-slimming-review/README.md).
