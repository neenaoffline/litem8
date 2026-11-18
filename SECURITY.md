# Security and dependency maintenance

## Trust model

Migration files are executable SQL, not sandboxed input. Only run migrations
and open databases from trusted sources, using an OS account with access only
to the files it needs. Migration SQL can modify data, attach other databases,
and consume resources. Blocking transaction/savepoint statements protects the
migration transaction; it is not an SQL security sandbox.

Hashes detect changes relative to the migration history, not authenticity.
Someone who can modify both the database and migration files can rewrite both.
Legacy migration records with NULL hashes are not hash-verified. Keep backups
and do not modify migration files while the tool is running.

For Docker bind mounts, run as the owning host user, for example:

```sh
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD:/data" \
  ghcr.io/neenaoffline/litem8 up --db /data/app.db --migrations /data/migrations
```

The runtime image is `scratch` with a statically linked musl executable. It has
no shell or runtime OS packages; SQLite remains part of the executable and
still needs security updates. Dynamic releases use the host's SQLite library;
updating bundled SQLite does not patch that library.

## Maintenance review (2026-11-18)

The previous bundled SQLite 3.48.0 predates upstream fixes including:

| Issue | Upstream fix | Relevance |
| --- | --- | --- |
| CVE-2025-3277 / CVE-2025-29087 | 3.49.1 | `concat_ws()` heap-buffer overflow with attacker-controlled SQL. |
| CVE-2025-6965 | 3.50.2 | Integer overflow/out-of-bounds read with attacker-controlled SQL. |
| CVE-2026-119371 / CVE-2026-119376 / CVE-2026-119591 | 3.54.0 | Stack exhaustion from crafted SQL or database views. |
| CVE-2026-119375 | 3.54.0 | Information disclosure from a crafted database/WAL. |

Updated to **3.54.1**, the current stable release at review time, including its
additional 32-bit heap-buffer overflow fix. This matters for the ARM 32-bit
release too. FTS3/FTS5, R-Tree, session, ZIP, and SQLite CLI advisories must be
assessed against actual enabled features; those extensions/CLI are not enabled
in the bundled build. This is an upstream-advisory review, not a claim that
all vulnerabilities or exploit paths have been ruled out.

Sources:
- https://sqlite.org/cves.html
- https://sqlite.org/releaselog/3_54_0.html
- https://sqlite.org/releaselog/3_54_1.html
- https://sqlite.org/security.html
- Archive provenance and update steps: [deps/sqlite/README.md](deps/sqlite/README.md)

Additional hardening in this pass:
- Restore SQLite's 1000-level expression-depth limit rather than compiling
  with unlimited expression depth.
- Hash the same migration buffer that is executed, avoiding a second file read.
- Reject empty prepared statements and embedded NULs instead of panicking or
  silently preparing a truncated string; check C API length bounds.
- Verify downloaded Zig toolchains, pin actions and container images, limit CI
  token permissions, disable persisted checkout credentials, and fail container
  build/test scripts immediately when a command fails.

## Ongoing updates

- Dependabot checks GitHub Actions and the Dockerfile weekly. Review major
  action changes before merging.
- Refresh `flake.lock` with `nix flake update` and validate the package build.
- Review vendored SQLite and container references embedded in workflow scripts
  manually; these are not covered by the configured Dependabot ecosystems.
- Zig remains pinned to **0.15.2**, the supported compiler. Newer stable Zig
  releases exist, but upgrading across their breaking standard-library/build
  API changes is a separate migration. Toolchain URLs/checksums live in
  `scripts/install-zig.sh`; CI setup uses signature-verifying `mlugg/setup-zig`.
- Run native Debug and ReleaseSafe tests, system-SQLite tests, all release
  cross-builds, and Docker smoke tests after dependency changes.
