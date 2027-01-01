BINARY := bloody-sqlite

.PHONY: all lock build check lines types test bench ci package smoke
all: build

lock:
	blood pkg lock

build: lock
	blood build bloody_sqlite.main --release -o ./$(BINARY)

lines:
	@git ls-files -z | xargs -0 awk 'FNR == 101 { print FILENAME " exceeds 100 lines"; bad=1 } END { exit bad }'

types: lock
	blood check

test: lock
	blood test --engine native

check: lines types test build smoke

smoke: build
	@set -eu; tmp=$$(mktemp -d); trap 'rm -rf "$$tmp"' EXIT; \
	db="$$tmp/notes.db"; \
	./$(BINARY) --script "$$db" "CREATE TABLE notes(title TEXT); INSERT INTO notes VALUES('Dublin, IE');"; \
	test "$$(./$(BINARY) --tables "$$db")" = notes; \
	test "$$(./$(BINARY) --read-only "$$db" 'SELECT title FROM notes')" = 'Dublin, IE'; \
	if ./$(BINARY) --read-only "$$db" 'DELETE FROM notes'; then exit 1; fi; \
	printf 'SELECT count(*) FROM notes' | ./$(BINARY) "$$db" | grep -Fx 1; \
	./$(BINARY) --csv --header "$$db" 'SELECT title FROM notes' > "$$tmp/out"; \
	printf 'title\r\n"Dublin, IE"\r\n' | cmp - "$$tmp/out"

# Finish compilation and tests before timing either executable.
bench: check
	git rev-parse HEAD
	uname -smr
	@if command -v lscpu >/dev/null; then lscpu | grep -E '^(Model name|CPU\(s\)):'; else sysctl -n machdep.cpu.brand_string; fi
	blood --version
	sqlite3 --version
	blood run bench.blood -- ./$(BINARY) --read-only

ci: bench

package: build
	tar -czf $(BINARY)-linux-x64.tar.gz $(BINARY)
