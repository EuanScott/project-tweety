# Domain

`lib/domain/` holds rules that the mobile app owns. Most features do not need
it.

## Most features skip this layer

The backend for this app is Firebase. Firebase stores the data. The app does
not apply its own business rules to most of that data. Logs is an example. The
Logs BLoCs call `LogsRepository` in [`lib/data/`](../data/README.md) directly.

A domain layer that only passes calls through to a repository adds files but
no rules. Do not add one for that reason.

## When a feature needs a domain layer

Add a domain layer when the app itself owns a rule. Examples:

- The app validates or decides something that no backend checks.
- One action must coordinate more than one repository.
- The feature holds state that exists only on the device.

App preferences is the current example. The app owns the theme mode, the
theme colour, and the language. No backend stores them.

## What goes in this layer

| Folder          | What it holds                                                                                              |
|-----------------|------------------------------------------------------------------------------------------------------------|
| `entities/`     | Immutable app values, such as `AppPreferences`. They do not depend on Flutter, storage, or transport.      |
| `repositories/` | Contracts, such as `AppPreferencesRepository`. The implementation is in `lib/data/repositories/`.          |

A use case is a class that holds one rule. The template puts use cases in
`usecases/`. No feature has one yet. A use case that only forwards one
repository call is not a rule, so do not add one.

The domain layer does not import DTOs, datasources, widgets, or BLoCs.

To add a domain layer, start from the
[domain template](../../tool/templates/feature/domain/README.md). The rules for
agents are in [`AGENTS.md`](AGENTS.md).
