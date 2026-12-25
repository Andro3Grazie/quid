# Quid

Native macOS app for personal finance: local only, encrypted, no network access. Swift 6, SwiftUI, macOS 26+.

## Where things are

- Goals, scope, requirements, glossary: `docs/vision.md`
- Building blocks and decisions: `docs/architecture.md`
- CSV format: `docs/data-format.md`
- Stories, tasks and acceptance criteria: GitHub issues (`gh issue view N`)
- Coding style, tests, quality gates: `CONTRIBUTING.md`

## Commands (being added during 0.1.0)

- `make setup`: install tools and git hooks, generate the Xcode project
- `make format` / `make lint`: format the code / check format and lint
- `make test` / `make test-ui`: package tests / UI tests
- `make build` / `make coverage`: build the app / check package coverage

Edit `project.yml`, never the generated `.xcodeproj`.

## Pull requests

- One issue = one branch (`GH-<number>-<short-name>`) = one PR.
- Commit and PR titles: `GH-<number>: summary`. Descriptions follow `.github/pull_request_template.md`.
- Done means: acceptance criteria automated (or marked manual with a reason), quality gates and CI green, docs updated if a decision or the data format changed.
- Never use real financial data in code, tests, issues or logs.
