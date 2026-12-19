# Data

`lib/data/` gets data from a source, such as the device database or Firestore,
and gives it to the rest of the app in a form the app can use. The rest of the
app never sees where the data came from.

## Each part has one job

| Folder          | Job                                                                                                                       |
|-----------------|---------------------------------------------------------------------------------------------------------------------------|
| `datasources/`  | Talks to one concrete source. `LogsLocalDataSource` reads SQLite. `FirestoreLogsRemoteDataSource` reads Firestore.        |
| `dtos/`         | A data transfer object (DTO) is the exact shape of a stored row or document. DTOs never leave `lib/data/`.                |
| `repositories/` | Combines the datasources and maps DTOs to app values, such as `LogEntry`. The BLoCs and Cubits call the repository only.  |

BLoCs and Cubits are the state classes from the
[`bloc`](https://bloclibrary.dev/) package. They are in `lib/presentation/`.
| `services/`     | Data helpers that a repository uses, such as the log entry ID generator and the trigger that starts a Download.           |
| `constants/`    | Endpoint constants.                                                                                                       |

## Most features need only this layer

Logs is the typical case. A read goes through these parts:

```text
LogsLocalDataSource ─┐
                     ├─> LogEntryDto ─> LogsRepositoryImpl ─> LogEntry ─> Logs BLoCs
LogsRemoteDataSource ┘
```

`LogsRepository` hides SQLite, Firestore, and the Sync rules from the Logs
BLoCs. A BLoC asks for log entries and gets `LogEntry` values.

## When a feature also has a domain layer

App preferences has a domain layer. The domain layer defines the
`AppPreferencesRepository` contract and the `AppPreferences` entity. The
repository in this layer implements that contract:

```text
AppPreferencesLocalDataSource ─> AppPreferencesRepositoryImpl ─> AppPreferences entity ─> Cubit
```

The [domain README](../domain/README.md) explains when a feature needs a domain
layer.

## Before you add to this layer

- To add a repository, start from the
  [repository templates](../../tool/templates/feature/data/repositories/).
- To add a log entry field that syncs, follow
  [Add a log entry column](../core/storage/README.md#add-a-log-entry-column).
  The Firestore rules must also allow the field.
- The SQLite table and the Firestore collection are still named `cards`.
  [ADR-0019](../../docs/decisions/0019-log-entries-keep-the-cards-storage-names.md)
  keeps those names. All other code uses the names in
  [`GLOSSARY.md`](../../GLOSSARY.md).

The rules for agents are in [`AGENTS.md`](AGENTS.md).
