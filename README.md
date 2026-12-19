# Contacts Manager (Flutter)

Flutter version: [output of `flutter --version`]
Run: `flutter pub get && flutter run`
Test: `flutter test`

## Architecture
presentation → domain → data. Repository pattern (interface in domain,
implementation in data), Riverpod for state and dependency injection,
sqflite for local storage, dio for networking, go_router for routing.
The UI reads only from the local database.

## What is complete
- Paginated list (limit/skip) with loading footer, pull-to-refresh
- Local database as the source of truth; the list works offline
- Loading, loaded, empty and error states with retry
- [create / edit / delete: only if they are in this commit]
- [tests: what you actually have]

## Not completed
- Sync queue, backoff retry and per-row sync status
- Search
- [anything else missing]

## Known issue
After the commit that added the sync service, the app stopped launching
with `Could not prepare isolate`. I could not identify the cause in the
time available. That work is on branch `wip-sync` and is untested. This
branch (`submission`) is the last commit where the app ran.

## Design for the part not built
Every offline change would be a row in a `sync_queue` table, flushed on
reconnect with exponential backoff. Creating then deleting a contact
offline would remove the queue row and send nothing.
