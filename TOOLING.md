# Tooling

Keep CLI output narrow: scope each query, select only the fields you need, and cap the result count. Start narrow, and widen when the result is not enough.

## Library documentation: `ctx7`

1. Resolve the library ID: `ctx7 library <name> "<query>"`.
2. Fetch the documentation: `ctx7 docs <library-id> "<query>"`, for example `ctx7 docs /facebook/react "useEffect cleanup"`. Ask about one topic per query.

To diagnose an access failure, run `ctx7 whoami`.

## GitHub: `gh`

- Narrow output with `--json <fields>` and `--jq '<expression>'`. To list the available fields, run the command with `--json` and no field names.

## Search: `rg`, `fd`

- Narrow the search root and globs first. Use `rg -l` when file names are enough, `rg -m 1` for one match per file, and `fd -1` for the first match only.
- Both skip hidden and ignored paths. To include hidden paths such as `.github/`, add `--hidden` to `rg` or `-H` to `fd`. To also include ignored paths, use `rg -uu` or `fd -u`; `rg -uuu` adds binary files.
- An `fd` pattern is a regular expression matched against the file name. Use `-g '*.test.tsx'` for a glob or `-p` to match the full path. To filter by flags alone, pass `.` as the pattern: `fd -e tsx . app/`.
- `fd` uses smart case: a pattern with an uppercase letter is case-sensitive. `rg` is case-sensitive; add `-i` to ignore case, or `-F` to match a literal string.
- For ripgrep's short help, run `RTK_DISABLED=1 rg -h`. RTK replaces a plain `rg -h` with its wrapper help, and ripgrep's `--help` is about ten times longer.

## JSON: `jq`

- Keep stderr out of JSON that you pipe to `jq` or save to a file. CLIs print errors and notices on stderr, and `2>&1` turns them into a `jq: parse error` that hides the real message.
