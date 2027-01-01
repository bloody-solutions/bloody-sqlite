# bloody-sqlite

A SQLite library and CLI written in [Blood](https://github.com/anomalyco/blood). The [desktop and web browser](https://github.com/bloody-solutions/bloody-sqlite-browser) uses the same library. Both run on Blood's [bsqlite engine](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/bsqlite/README.md).

## Try it

[Try SELECT 6 * 7 in your browser](https://bloody-solutions.github.io/bloody-sqlite-browser/play/?example=answer). Choose **Run read-only** to get 42, then edit the query and run it again. The WebAssembly app runs SQL locally. Shell commands and CLI flags below need the terminal.

[Create a notes table in the playground](https://bloody-solutions.github.io/bloody-sqlite-browser/play/?example=notes) with **Run on copy**. Confirm the change and run the following statements one at a time. Use **Download copy** to keep your database.

```sql
INSERT INTO notes(title) VALUES('Dublin, IE');
SELECT * FROM notes;
```

## Run the CLI

Grab the Linux x64 build from a [successful CI run](https://github.com/bloody-solutions/bloody-sqlite/actions/workflows/check.yml) and extract the ZIP, then the Linux tar archive. Or install Blood 0.0.30, Git and Clang 19 and run the following from the repository root.

```sh
blood pkg lock
blood test --engine native
blood build bloody_sqlite.main --release -o ./bloody-sqlite
```

Create a file and export its data.

```sh
./bloody-sqlite --script notes.db "CREATE TABLE notes(title TEXT); INSERT INTO notes VALUES('Dublin, IE');"
./bloody-sqlite --tables notes.db
./bloody-sqlite --schema notes.db
./bloody-sqlite --read-only --header --csv notes.db 'SELECT * FROM notes' > notes.csv
printf 'SELECT 6 * 7' | ./bloody-sqlite :memory:
```

- Pass one SQL statement after the path or pipe UTF-8 input to stdin (128 MiB maximum). Single statements buffer all rows, so use LIMIT for large results. The default output is tab-separated. CSV uses CRLF, quotes special fields and prints NULL as an empty field. BLOBs appear as hex literals.
- Use `--read-only` for existing files. The ordinary query path enables foreign keys and can create files. `--tables` and `--schema` always open a reader.
- Use `--script` for several statements. It runs the engine's own script processor. Set `PRAGMA foreign_keys = ON;` explicitly there. Use BEGIN and COMMIT for atomic changes. Earlier commits survive an error. Script mode rejects `--csv` and `--read-only`.
- Exit codes are 0 for success, 1 for a database or I/O error and 2 for invalid usage.

## Use the library

The [lib package](lib/database.blood) exports `bloody_db`. See the [desktop manifest](https://github.com/bloody-solutions/bloody-sqlite-browser/blob/main/package.blood) for the two database dependencies. Bind values with `bsqlite.OwnedVal`.

```blood
fn find(path: str, title: str) -> bloody_db.Table
    needs { std.sys.Fs, std.sys.Random, std.sys.Clock } fails { bsqlite.Error } {
    let args: Vec<bsqlite.OwnedVal> = [bsqlite.OwnedVal.text(title)]
    bloody_db.query(path, "SELECT * FROM notes WHERE title = ?", true, args.view_of(), 50)?
}
```

For several statements on one connection use `bloody_db.open`, `bloody_db.run` and `defer bsqlite.Database.close(move db)`. The row cap limits retained results. It still drains RETURNING statements to completion. Check `table.more` for truncation.

## Compatibility

Blood's engine supports a subset of SQLite 3 SQL and file formats. Check [its limits](https://github.com/anomalyco/blood/blob/v0.0.30/pkg/bsqlite/README.md#file-format-and-sql-support) before editing files. Work on a backup first.

## Version and platforms

The CLI and library share SemVer 0.1.0. The CLI targets Linux x86-64. The library ships once as platform-independent Blood source. CI builds on Ubuntu 24.04 x86-64. Run `make -j2 check` on that host with the tools above and Make. Install sqlite3 for [benchmarks](BENCHMARKS.md).

- Public CLI syntax is `bloody-sqlite [--header] [--csv] [--read-only] [--tables|--schema|--script] DB [SQL]`. The options, output and exit codes above are part of the interface. Use `--help` or `--version` without a database.
- The public `bloody_db` API comprises `open`, `run`, `query`, `identifier`, `display` and `Table` with its fields `columns`, `rows`, `more` and `changes`.
- For a release, tag a tested commit with `v` and the manifest version. CI checks the tag and binary, tests the tagged code and publishes both archives only on success. Never move a published tag.
