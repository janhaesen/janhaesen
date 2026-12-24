# Coding coach

[COACH.md](COACH.md) captures the way I want AI tools to help me learn
while working on real projects. The profile works on its own. It has no
dependency on another checkout, a model provider or an exercise tracker.

## Install for Codex

From the repository root, review the preferences and install them once.

```sh
./terminal/coaching/setup.sh print
./terminal/coaching/setup.sh install
./terminal/coaching/setup.sh status
```

Start a new Codex session in any project. For a fresh terminal setup,
`./terminal/install.sh --with-codex` includes the same installation.
Running the standalone installer leaves shell configuration alone.

With the terminal setup loaded, `coding-coach` works from any directory.
It prints the guide by default. Paste the output into another assistant's
personal instructions or a chat. Only Codex gets a personal installation.

## Practise on real changes

Use ordinary requests. Choose one skill to practise during a change.

| Request | What to practise |
| --- | --- |
| “Coach me through why two orders share a discount. Give me one hint.” | Draw which references point to the same object before predicting a mutation. |
| “Review this retry loop for duplicate writes.” | Identify what should stay true between attempts. Find the first failing transition. |
| “Build the pagination fix and explain the boundary test.” | Turn a requirement into an example covering the last page. |
| “Give me a handoff for another session.” | Capture the prediction, evidence and next independent step. Review it for private details before sharing. |

After a review, try one new input without help. A week later, explain the
same concept in a different project. Keep project details and progress notes
out of the personal profile.

## Scope and rollback

The installer creates a private snapshot at `${CODEX_HOME:-$HOME/.codex}/AGENTS.md`.
It recognizes an identical snapshot and refuses to replace other files,
directories, symlinks or edited copies. A nonempty personal `AGENTS.override.md`
blocks installation. The script never searches for or updates project instructions.

[Codex reads personal defaults before applicable project instructions](https://developers.openai.com/codex/guides/agents-md/).
Local instructions take precedence where they conflict. These are preferences
for an assistant. Keep tests, permissions and code reviews in place.

Use `coding-coach remove` or `./terminal/coaching/setup.sh remove` to remove
an unchanged snapshot. Pulling changes here never silently updates the installed
copy. If `status` reports a difference, compare the personal file with
[COACH.md](COACH.md) and merge any changes you want to keep manually.

Run `./terminal/tests/coaching.sh` to test installation, repeat runs, conflicts
and removal in a temporary home.
