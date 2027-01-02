# bloody-sqlite

Query SQLite files from the command line or a [Blood](https://github.com/anomalyco/blood) app. Back up files before editing. [bsqlite supports a subset of SQLite 3](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/bsqlite/README.md#file-format-and-sql-support).

[Architecture · C1 and C2](https://github.com/bloody-solutions/bloody-sqlite/blob/main/ARCHITECTURE.md) · [Try a query](https://bloody-solutions.github.io/bloody-sqlite-browser/play/?example=answer) · [Create a table](https://bloody-solutions.github.io/bloody-sqlite-browser/play/?example=notes) · [CI downloads](https://github.com/bloody-solutions/bloody-sqlite/actions/workflows/check.yml) · [Benchmarks](BENCHMARKS.md)

## CLI 0.1.0 · Linux x86-64

`bloody-sqlite [--header] [--csv] [--read-only] [--tables|--schema|--script] DB [SQL]`

```
./bloody-sqlite :memory: 'SELECT 6 * 7'
./bloody-sqlite --read-only --header --csv notes.db 'SELECT * FROM notes LIMIT 50' > notes.csv
```

- Omit SQL for UTF-8 stdin (128 MiB max). Single statements buffer all rows. Use `LIMIT`.
- Default output is TSV. CSV uses CRLF, quotes special fields and leaves NULL empty. BLOBs print as hex literals.
- Writable queries can create files and enable foreign keys. `--tables`, `--schema` and `--read-only` require an existing file.
- `--script` accepts multiple statements. Set `PRAGMA foreign_keys = ON` explicitly. Wrap changes in `BEGIN` and `COMMIT` for atomicity. Earlier commits survive errors. No `--csv` or `--read-only`.
- Exit 0 for success, 1 for database or I/O errors and 2 for usage errors. `--help` and `--version` take no database.

## bloody_db 0.1.0 · portable Blood source

- [API](lib/database.blood) · [Dependencies](https://github.com/bloody-solutions/bloody-sqlite-browser/blob/main/package.blood) · Use `query` for one statement or `open` and `run` for a session. Close with `defer bsqlite.Database.close(move db)`.
- Bind `bsqlite.OwnedVal` values. Quote names with `identifier` and format cells with `display`.
- `Table` exposes `columns`, `rows`, `more` and `changes`. Check `more` for truncation. The row cap still lets `RETURNING` finish.

## Build and test

On Ubuntu 24.04 x86-64 with Blood 0.0.30, Git, Make and Clang 19, run `make -j2 check`. Add sqlite3 for `make bench`.
