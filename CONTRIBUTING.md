# Contributing

## Setup

Setup instructions and git hooks arrive with story FND-05. The Xcode project is generated with XcodeGen: edit `project.yml`, never the `.xcodeproj`, which isn't committed.

## Pick an issue

Pick only issues with the status **Ready** in the Quid Project: they are refined, and their open questions are resolved or have a written assumption. Issues in Todo aren't refined yet. If something is unclear, ask in the issue first.

## Coding style

- Protocol-oriented Swift, value types by default, SOLID.
- Dependencies are passed in through initialisers.
- No business logic in the app target: it belongs in the [packages](docs/architecture.md#building-blocks).
- Every third-party dependency must have a GPL-compatible license and be listed in the README.

## Branch, commits and pull request

One story, task or bug = one branch = one pull request into `main`.

Everything starts with the issue key:

| Issue | Key | Example title |
|---|---|---|
| Story | the story id | `EXP-01: add an expense` |
| QA test task | the story id plus `-QA` | `EXP-01-QA: test adding an expense` |
| Other task or bug | `GH-` plus the issue number | `GH-42: fix the date filter` |

- **Commit and PR titles:** `<key>: <short summary>`. No prefixes such as `feat:`, and no `#` at the start (git treats it as a comment).
- **Branch name:** `<key>-<short-name>`, e.g. `FND-01-repo-files`.
- `main` is protected: PRs need green checks and are squash-merged, so the PR title becomes the commit title.

## PR description

The first line links the issue:

- Story: `Refs #N`. Merging doesn't close the story, because it still goes through QA.
- Task or bug: `Closes #N`.
- PR from the `quid-e2e` repo: `Closes Andro3Grazie/quid#N`.

Then:

- **Summary** (required): the approach and any notable choice, 2–5 lines.
- **How it was tested** (required).
- **Notes** (optional): risks, follow-ups, explanations.

## Tests

- Automate every acceptance criterion at the lowest level that can prove it. If one can only be checked by hand, mark it manual and say why.
  - Unit and integration: Swift Testing, with ViewInspector for SwiftUI views where useful.
  - UI: a few XCUITest smoke tests, with Xcode's accessibility audit.
  - Performance: tests on synthetic data.
- Put the criterion id (e.g. `EXP-01.2`) in the test name or a tag.
- Use synthetic data only, never real financial data.
- Don't change accessibility identifiers by accident: the tests in `quid-e2e` depend on them.

## Quality gates

CI enforces all of these. Git hooks run the format check, lint, gitleaks and title check on commit, and the package tests on push.

- SwiftFormat, and SwiftLint in strict mode
- Periphery (unused code) and gitleaks (secrets)
- At least 80% line coverage on the three packages
- PR title format, except for Dependabot

## Definition of Done for a PR

- The acceptance criteria are automated, or marked manual with a reason.
- All quality gates pass and CI is green.
- The docs are updated if a decision or the [data format](docs/data-format.md) changed.
