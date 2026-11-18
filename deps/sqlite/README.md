# Bundled SQLite

Unmodified upstream SQLite **3.54.1** (2026-10-16), public domain.

- Source: https://sqlite.org/2026/sqlite-amalgamation-3540100.zip
- Release notes: https://sqlite.org/releaselog/3_54_1.html
- Archive SHA3-256 (verified against the download page):
  `92281c86e2957f9b9305890f9ac04204caa7b677cc868dc326d942689df28e30`
- Archive SHA256:
  `0a9c8e34352dad46006aa82836d5383bff9dc6bc9ce5a60553c05aa30e6ad1f9`
- `SQLITE_SOURCE_ID`:
  `2026-10-16 14:45:20 555e07ef33f69a0957d24d8e555b702464a131d6f1607f4c3c1e4551e8e6ca76`

SHA256 checksums of the extracted files:

```text
0c657666d819f261cc4007526ad57e1669de9949df7a8ea847aa284a2bf0ee52  sqlite3.c
d6c84557261893439b341d2e6c35187ae3ea24fbfd843ad94616f72d89242b8c  sqlite3.h
48963abfefb41ac329ef9d706acb5eadba952a99a748285c9ded6b5e0942721b  sqlite3ext.h
```

## Updating

1. Find the latest stable amalgamation on https://sqlite.org/download.html.
2. Download the archive over HTTPS and verify its SHA3-256 against that page
   **before** extracting anything.
3. Replace all three files together and update this provenance record.
4. Review https://sqlite.org/cves.html and the release notes. Compile-time
   options live in `build.zig`; optional extensions are not all enabled.
5. Run `zig build test`, `zig build test -Doptimize=ReleaseSafe`, and
   `zig build release`. Test `-Dbundle-sqlite=false` on a host with SQLite
   development headers/libraries as well.

Dependabot does not track this vendored C dependency; it needs manual review.
