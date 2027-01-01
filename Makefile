BINARY := bloody-sqlite
VERSION := $(shell awk -F'"' '/^[[:space:]]*version:/ {print $$2}' cli/package.blood)
ARCHIVE := $(BINARY)-$(VERSION)-linux-x86_64.tar.gz

.PHONY: version all lock build check lines types test bench ci package smoke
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

check: lines types test build version smoke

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

version: build
	test -n "$(VERSION)"
	test "$$(./$(BINARY) --version)" = "$(BINARY) $(VERSION)"
	test "$(VERSION)" = "$$(awk -F'"' '/^[[:space:]]*version:/ {print $$2}' lib/package.blood)"
	@if [ "$$GITHUB_REF_TYPE" = tag ]; then test "$$GITHUB_REF_NAME" = "v$(VERSION)"; fi

package: version smoke
	test "$$(uname -sm)" = "Linux x86_64"
	file ./$(BINARY) | grep -q 'ELF 64-bit.*x86-64'
	git archive --prefix=bloody-db-$(VERSION)/ -o bloody-db-$(VERSION)-source.tar.gz HEAD:lib
	tar -czf $(ARCHIVE) $(BINARY)
