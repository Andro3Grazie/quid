# Architecture

How Quid is built. Goals, quality requirements and the glossary are in [vision.md](vision.md).

## Context and scope

```mermaid
flowchart LR
    user([User])
    releases[GitHub Releases]
    subgraph mac[The user's Mac, no network access for Quid]
        quid[Quid]
        data[(Encrypted database and vault file)]
        keychain[Keychain and Touch ID]
        files[CSV and PDF files]
    end
    user -->|records and explores| quid
    user -->|downloads the app| releases
    quid <--> data
    quid <-->|optional unlock| keychain
    quid <-->|imports CSV, exports CSV and PDF| files
```

Quid talks only to the Mac it runs on. The user downloads new versions from GitHub Releases: the app never checks for them.

## Decisions

Only the choices that aren't obvious:

- **SQLite.swift with SQLCipher:** the database is encrypted from day one, and GRDB would need a fork that has to be kept in sync.
- **Key model:** a random data key encrypts the database and is stored only wrapped, by the passphrase and by the recovery key, with an optional Touch ID copy in the Keychain. Changing the passphrase doesn't re-encrypt the data, and there is no backdoor.
- **No network access:** the sandbox has no network entitlements, so the app can't send data anywhere and anyone can verify it.
- **Library validation is off:** releases use the hardened runtime, which only loads libraries signed by Apple or by the app's own developer team. Ad-hoc signed apps have no team, so macOS would refuse the SQLCipher library and the app wouldn't start. The entitlement `com.apple.security.cs.disable-library-validation` turns off that one check. It is the only exception to the hardened runtime, and it goes away if releases are ever signed with a Developer ID.
- **Trunk-based, with release candidates on Quid Beta:** everything merges into `main`, and testing a candidate never touches real data.
- **Black-box tests in `quid-e2e`:** a separate repo tests the packaged app from the outside, as a user gets it. It finds elements by accessibility identifier, so identifiers are documented in this repo and changed only on purpose.

## Building blocks

```mermaid
flowchart TD
    app[App: SwiftUI views and view models]
    core[FinanceCore: domain, analytics, CSV format]
    security[FinanceSecurity: keys, Keychain, Touch ID]
    store[FinanceStore: encrypted database, migrations, repositories]
    app --> core
    app --> security
    app --> store
    store --> core
```

- `Packages/FinanceCore`: domain types, money, recurrence, analytics, pattern detection, CSV format. Pure Swift, depends on nothing.
- `Packages/FinanceSecurity`: key derivation and wrapping, recovery key, Keychain and Touch ID access behind protocols.
- `Packages/FinanceStore`: encrypted database, migrations, and repositories that implement protocols declared in FinanceCore.
- `App/`: SwiftUI views and view models (MVVM). It wires the packages together and holds no business logic.

## Deployment

```mermaid
flowchart LR
    main[main] -->|tag vX.Y.Z-rc.N| ci1[CI] --> beta[Quid Beta, pre-release]
    main -->|tag vX.Y.Z on the tested commit| ci2[CI] --> prod[Quid, release]
```

Both builds are published on GitHub Releases, ad-hoc signed and not notarized. They install side by side, each with its own sandbox and encrypted database:

- **Quid Beta:** `io.github.andro3grazie.quid.beta`
- **Quid:** `io.github.andro3grazie.quid`

## Crosscutting concepts

- Money is stored as integer cents, never floating point. Computed values are rounded half-up to the cent.
- There is one currency for the whole app. It is only a label, with no conversion.
- Analytics use "my share" by default.
- Transfers between accounts aren't recorded.
- Seasons are meteorological: winter is Dec–Feb, and December counts towards the next year's winter.
- Import and export share one CSV format: [data-format.md](data-format.md).

## Risks

- **Encrypted storage setup:** settled in [#4](https://github.com/Andro3Grazie/quid/issues/4). SQLite.swift with SQLCipher works in the package tests and in the sandboxed release apps.
