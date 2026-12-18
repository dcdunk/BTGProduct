---
name: db-schema-change
description: Steps for changing the SQLite schema in src/lib/db.ts, including migrating existing databases. Use when adding or altering a table or column.
---

### Modifying the database schema
1. Update the CREATE TABLE statements in `src/lib/db.ts`
2. For existing databases, write a migration function that runs on startup
