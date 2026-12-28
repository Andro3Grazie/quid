# Contributing

## Setup

You need a Mac with Apple silicon, Xcode 27.2 and [Homebrew](https://brew.sh). Run `make setup`: it installs the tools and the git hooks, and generates the Xcode project.

[mise](https://mise.jdx.dev) installs the tools in the versions pinned in `mise.toml` and `mise.lock`, and CI uses the same ones. To run a tool yourself, put `mise exec --` in front, e.g. `mise exec -- swiftlint`.

The git hooks run on their own and stop the commit or push if a check fails:

| When | What runs |
|---|---|
| Before a commit | Format check and lint on the staged Swift files, and gitleaks on the staged changes |
| After you write the commit message | Title check, `GH-<issue number>: <short summary>` |
| Before a push | The package tests |

If the format check fails, run `make format` and stage the files again.

The Xcode project is generated with XcodeGen: edit `project.yml`, never the `.xcodeproj`, which isn't committed. Run `make setup` again after changing `project.yml`, `mise.toml` or a package version, or after adding, moving or deleting files in `App/` or `UITests/`.

## Pick an issue

Pick only issues with the status **Ready** in the Quid Project: they are refined, and their open questions are resolved or have a written assumption. Issues in Todo aren't refined yet. If something is unclear, ask in the issue first.

## Coding style

- Protocol-oriented Swift, value types by default, SOLID.
- Dependencies are passed in through initialisers.
- No business logic in the app target: it belongs in the [packages](docs/architecture.md#building-blocks).
- Every third-party dependency must have a GPL-compatible license and be listed in the README.

## Branch, commits and pull request

One story, task or bug = one branch = one pull request into `main`.

The GitHub issue number is the only id, whatever the issue type:

- **Commit and PR titles:** `GH-<issue number>: <short summary>`, e.g. `GH-42: fix the date filter`. No prefixes such as `feat:`, and no `#` at the start.
- **Branch name:** `GH-<issue number>-<short-name>`, e.g. `GH-2-repo-templates`.
- **PR description:** fill in the [template](.github/pull_request_template.md) that GitHub shows when you open the PR.
- `main` is protected: PRs need green checks and are squash-merged, so the PR title becomes the commit title.

## Tests

- Automate every acceptance criterion at the lowest level that can prove it. If one can only be checked by hand, mark it manual and say why.
  - Unit and integration: Swift Testing, with ViewInspector for SwiftUI views where useful.
  - UI: a few XCUITest smoke tests, with Xcode's accessibility audit.
  - Performance: tests on synthetic data.
- Put the criterion id, `GH-<issue number>.<scenario number>` (e.g. `GH-24.2`), in the test name or a tag.
- Use synthetic data only, never real financial data.
- Don't change accessibility identifiers by accident: the tests in `quid-e2e` depend on them.

## Quality gates

CI enforces all of these. Git hooks run the format check, lint, gitleaks and title check on commit, and the package tests on push.

- SwiftFormat, and SwiftLint in strict mode with complexity and length limits
- gitleaks (secrets)
- At least 80% line coverage on each of the three packages, measured by `scripts/coverage.py`
- PR title format, except for Dependabot

## Definition of Done for a PR

- The acceptance criteria are automated, or marked manual with a reason.
- All quality gates pass and CI is green.
- The docs are updated if a decision or the [data format](docs/data-format.md) changed.
