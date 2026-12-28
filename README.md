# Quid

A native macOS app to record expenses and incomes and understand where the money goes.

**Private by design.** Your data never leaves your Mac: it is encrypted at rest, and the app has no network access and no telemetry.

**Status:** early development. There is nothing to install yet.

## Quick start

To build Quid from source you need a Mac with Apple silicon, macOS 26 or later, Xcode 27.2 and [Homebrew](https://brew.sh).

```sh
git clone https://github.com/Andro3Grazie/quid.git
cd quid
make setup
open Quid.xcodeproj
```

`make setup` installs the tools and git hooks, and generates the Xcode project. In Xcode, choose the scheme **Quid** or **Quid Beta** and press Run. No Apple developer account is needed.

For now, the app is an empty window.

## Documentation

- [Vision](docs/vision.md): why Quid exists, scope, quality requirements, glossary
- [Architecture](docs/architecture.md): how it is built and the main decisions
- [Data format](docs/data-format.md): the CSV files for import and export
- [Contributing](CONTRIBUTING.md): how to propose a change
- [GitHub Issues](https://github.com/Andro3Grazie/quid/issues) and the Quid Project: stories, tasks, open questions and their status
- [Releases](https://github.com/Andro3Grazie/quid/releases): release candidates (Quid Beta) and final releases (Quid)

## Security

Please don't open a public issue for a security problem. [Report it privately](https://github.com/Andro3Grazie/quid/security/advisories/new) through GitHub's private vulnerability reporting.

## Dependencies

Every dependency has a GPL-compatible license. These are the ones chosen for 0.1.0, each added with the issue shown:

| Dependency | License | Used for | Added in |
|---|---|---|---|
| [SQLite.swift](https://github.com/jberkel/SQLite.swift) | MIT | Database access | [#4](https://github.com/Andro3Grazie/quid/issues/4) |
| [SQLCipher.swift](https://github.com/sqlcipher/SQLCipher.swift) | BSD-3-Clause | Database encryption | [#4](https://github.com/Andro3Grazie/quid/issues/4) |
| [XcodeGen](https://github.com/yonaskolb/XcodeGen) | MIT | Generates the Xcode project, not in the app | [#3](https://github.com/Andro3Grazie/quid/issues/3) |
| [SwiftFormat](https://github.com/nicklockwood/SwiftFormat) | MIT | Formats the code, not in the app | [#5](https://github.com/Andro3Grazie/quid/issues/5) |
| [SwiftLint](https://github.com/realm/SwiftLint) | MIT | Checks style, complexity and length, not in the app | [#5](https://github.com/Andro3Grazie/quid/issues/5) |
| [gitleaks](https://github.com/gitleaks/gitleaks) | MIT | Finds secrets in commits, not in the app | [#5](https://github.com/Andro3Grazie/quid/issues/5) |
| [mise](https://github.com/jdx/mise) | MIT | Installs the tools in fixed versions, not in the app | [#6](https://github.com/Andro3Grazie/quid/issues/6) |
| [Lefthook](https://github.com/evilmartians/lefthook) | MIT | Runs the git hooks, not in the app | [#6](https://github.com/Andro3Grazie/quid/issues/6) |
| [ViewInspector](https://github.com/nalexn/ViewInspector) | MIT | SwiftUI view tests, not in the app | [#8](https://github.com/Andro3Grazie/quid/issues/8) |

## License

[GPL-3.0](LICENSE)
