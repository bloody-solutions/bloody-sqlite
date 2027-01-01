# CLI benchmark

The CLI took less time for a lookup and a scan. It took more time for a page of 50 rows.
All queries returned identical, non-empty TSV output.

| Query | sqlite3 (ns) | bloody-sqlite (ns) | Time vs sqlite3 |
| --- | ---: | ---: | ---: |
| Find id 7777 | 922,512 | 883,911 | 4.2% less |
| Read 50 rows after 5,000 | 998,245 | 1,132,504 | 13.4% more |
| Sum all 10,000 amounts | 1,260,702 | 1,058,238 | 16.1% less |

## Method

[Recorded run](https://github.com/bloody-solutions/bloody-sqlite/actions/runs/53174451937/job/164663733875) for [2eda7a5](https://github.com/bloody-solutions/bloody-sqlite/commit/2eda7a588cff0c0f099c434c1887cabc9d55fc02), version 0.1.0.

- Ubuntu 24.04.5 LTS, Linux 7.0.0-1018-aws x86_64, Intel Xeon 6975P-C, 4 vCPUs.
- Blood 0.0.30 (b47e811c), bundled bsqlite, Clang 19 and sqlite3 3.45.1 (64-bit).
- [The Blood benchmark](bench.blood) uses sqlite3 to create a fresh 10,000-row file. Both tools open it read-only on the same runner.
- Each query has one warm-up pair and 11 measured pairs. The tools alternate which runs first. The table shows each tool's median.
- Timing includes starting a process, opening the file, running SQL and capturing output. It excludes database creation and output checks. Runner load can affect small differences.

## Reproduce

Install the [build dependencies](README.md), Make and sqlite3. Run this from the repository root on Linux.

```sh
BLOOD_CC=/usr/bin/clang-19 make -j"$(nproc)" ci
```

To repeat the measurements with the release build, run the following.

```sh
blood run bench.blood -- ./bloody-sqlite --read-only
```
