# bloody-sqlite

Follow the [Bloody Solutions guide](https://github.com/bloody-solutions/.github/blob/main/AGENTS.md). Use Blood throughout the application, tests and benchmarks. Keep each file at or below 100 lines, including blank lines and comments.

## Build and verify

Use Blood 0.0.30, Git and GNU Make. Use Clang 19 on Linux. Run from the repository root.

- `make` builds `./bloody-sqlite`.
- `make -j2 check` checks file sizes, types, native tests and the release build plus disk and CSV behaviour.
- `make bench` needs the sqlite3 CLI. It checks the build first and compares the same queries and output on one machine.
- `make ci` runs the full Linux checks. Keep shared setup in the organisation workflow.

## Design trade-offs

[sqlite3](https://sqlite.org/cli.html) offers broad SQL support and an interactive shell. It requires separate bindings for Blood code. [LiteCLI](https://github.com/dbcli/litecli) provides completion and syntax highlighting but adds a Python environment. We want to share one typed Blood library with the desktop client and keep scripted queries predictable. Test parameter binding, read-only access and exact CSV output.

Compare point lookups, 50-row pages and scans with sqlite3. Report median elapsed time and mismatches. Record regressions as well as improvements in [BENCHMARKS.md](BENCHMARKS.md).
