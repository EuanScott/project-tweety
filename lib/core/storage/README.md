# App-owned storage

This folder holds the two ways the app stores data on the device. Each one fits
a different shape and lifetime of data. Neither one hides behind a general
storage interface.

## SQLite database

`AppDatabase` owns the native SQLite connection for relational app data. Its
design follows the `sqflite` package on purpose. It manages the connection and
the transactions in one place. It does not promise that you can replace SQLite
with another database engine without changes.

The database runs on Android and iOS. On first use, it opens
`project_tweety.db` in the platform database directory.

### Access contract

- `read` gives query-only operations.
- `write` runs the callback in one transaction. If the callback fails, `write`
  rolls the transaction back.
- When several operations start before the database is open, they share one
  open.
- If the open fails, the operation gets the error. The next operation tries a
  new open.
- `close` lets operations that already started finish. Later operations wait
  for the close, then open the database again.
- Injectable calls `close` when it disposes the registered database.

Each database callback must use the executor that `AppDatabase` passes to it.
A callback must not call `read`, `write`, or `close` on `AppDatabase` itself.

### Log entries schema

The `cards` table stores log entries. The table and column names are older
than the Logs name, and the project keeps them
([ADR-0019](../../../docs/decisions/0019-log-entries-keep-the-cards-storage-names.md)).

Version 1 creates `cards` with these columns:

- `id TEXT PRIMARY KEY`
- `title TEXT NOT NULL`
- `description TEXT NOT NULL`

Version 2 adds the Sync columns:

- `sync_status TEXT NOT NULL DEFAULT 'synced'`
- `updated_at TEXT NOT NULL DEFAULT ''`
- `last_synced_at TEXT`
- `deleted_at TEXT`

Version 3 once inserted ten sample rows into an empty table. It now does
nothing
([ADR-0008](../../../docs/decisions/0008-cards-are-owned-by-the-signed-in-account.md)),
so a new database starts with no log entries.

Version 4 adds the owning Account:

- `user_id TEXT`, which stays nullable, with the index `cards_user_id`

Rows from before version 4 keep a null `user_id` until the first signed-in
Account adopts them. The Logs datasource does the Adoption. The migration does
not.

Version 5 adds the creation time:

- `created_at TEXT NOT NULL DEFAULT ''`. For existing rows, the migration copies
  the value from `updated_at`.

The migrations update an older database file in place and keep its rows. The
app rejects a downgrade. It never deletes a database to recover from a version
mismatch.

### Add a log entry column

You can only add migrations. Do not edit a migration that already exists.

1. Increase `AppDatabaseMigrations.latestVersion` by one.
2. Add a `case` for the new version that calls a new `_add...V<n>` method.
3. Map the column in `toDatabaseRow` and `fromDatabaseRow` of the log entry DTO.
   Add the field to `toValue()`, `LogEntry` and `LogEntryDraft`. Also add it to
   `createLogEntry` and `updateLogEntry` in `LogsRepositoryImpl`. If you do not,
   the app cannot read or save the field.
4. If the field syncs, add it to the Firestore datasource and to `isValidCard`
   in [`firestore.rules`](../../../firestore.rules). The rules allow only the
   listed keys, so a push with an unlisted key fails. You deploy the rules by
   hand, separately from the app.
5. Extend the migration tests in `test/core/storage/`.

## Preferences storage

`AppPreferencesStorage` stores small settings that are not sensitive. It keeps
them as one JSON value in one shared-preferences entry. It stores:

- the theme mode, which defaults to `ThemeMode.system`
- the theme colour, which defaults to `fjord`
- the language code, which defaults to none, so the app follows the device

`readPreferences` returns the defaults when the entry is missing or is not
valid JSON.

To use the storage, inject the concrete class through the constructor:

```dart
class ExampleService {
  ExampleService(this._appPreferencesStorage);

  final AppPreferencesStorage _appPreferencesStorage;
}
```

## What this storage is not for

Do not store auth tokens or other secrets in either one. Do not use preferences
storage for relational data, data that syncs, or large data.
