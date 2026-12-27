# PostgreSQL 19 with SSL — Railway template

PostgreSQL 19.0 on the official Docker Hub `postgres:19.0` image
(digest pinned in the Dockerfile) plus a TLS entrypoint wrapper.
No pgvector, no other extensions, no custom PostgreSQL build.

Railway's own PostgreSQL template still runs PostgreSQL 18
(`postgres-ssl:18`). The stock official `postgres:19.0` image
does not configure SSL, so `sslmode=require` clients fail
against it. This template closes both gaps: current major
version, SSL on by default.

## Marketplace listing

- Title: `PostgreSQL 19`
- Description: `PostgreSQL 19.0 [Dec '26] | SSL Enabled (Official Image)`
- Category: Storage (Railway has no Database category)
- Overview: `TEMPLATE_OVERVIEW.md`

Marketed as PostgreSQL 19, not bare PostgreSQL, so it does not
duplicate Railway's official template or our own exact-title
PostgreSQL (19 + pgvector) listing.

## Image

`ghcr.io/ninja-templates/postgresql-19-ssl:19.0`, built by
GitHub Actions from this repo's Dockerfile. The Railway
template references the prebuilt image, digest pinned in the
Composer after the first build. Pin the full 64-hex digest and
count the characters; the Composer UI truncates display.

Build gate in the Dockerfile fails the build unless: server is
PostgreSQL 19.0, openssl is present, no pgvector extension is
shipped, and a scratch cluster accepts the wrapper's
`ssl_groups` list including X25519MLKEM768.

## TLS behaviour

- `PG_SSL=on` by default. On first start the wrapper generates
  a self-signed certificate into `/var/lib/postgresql/certs` on
  the persistent volume and starts the server with `ssl=on`.
- Clients connect with `sslmode=require`. The certificate is
  self-signed, so `sslmode=verify-full` cannot validate it and
  is not claimed.
- Plain connections still work; `PG_SSL=off` disables TLS.
- `ssl_groups='X25519MLKEM768:X25519:prime256v1:secp384r1'`
  offers post-quantum hybrid TLS 1.3 key exchange first.

## Composer settings

- One service, name `Postgres`, image above, restart ON_FAILURE
- Volume mounted at `/var/lib/postgresql` (never the old
  `/var/lib/postgresql/data` path; the official image refuses
  that layout). Data lands in `19/docker` under the mount.
- TCP proxy enabled, application port `5432`
- No HTTP healthcheck; database health is an authenticated
  `SELECT 1` plus `SHOW ssl`, not process liveness

Variables (no required user fields; password generated):

| Variable | Value |
| --- | --- |
| `POSTGRES_USER` | `postgres` |
| `POSTGRES_PASSWORD` | generated secret |
| `POSTGRES_DB` | `railway` |
| `PG_SSL` | `on` |
| `DATABASE_URL` | `postgres://${{Postgres.POSTGRES_USER}}:${{Postgres.POSTGRES_PASSWORD}}@${{Postgres.RAILWAY_PRIVATE_DOMAIN}}:5432/${{Postgres.POSTGRES_DB}}?sslmode=require` |
| `DATABASE_PUBLIC_URL` | `postgres://${{Postgres.POSTGRES_USER}}:${{Postgres.POSTGRES_PASSWORD}}@${{Postgres.RAILWAY_TCP_PROXY_DOMAIN}}:${{Postgres.RAILWAY_TCP_PROXY_PORT}}/${{Postgres.POSTGRES_DB}}?sslmode=require` |
| `PGHOST` | `${{Postgres.RAILWAY_PRIVATE_DOMAIN}}` |
| `PGPORT` | `5432` |
| `PGUSER` | `${{Postgres.POSTGRES_USER}}` |
| `PGPASSWORD` | `${{Postgres.POSTGRES_PASSWORD}}` |
| `PGDATABASE` | `${{Postgres.POSTGRES_DB}}` |
| `PGSSLMODE` | `require` |

## Honest scope

Not included: pgvector or any extension, point-in-time
recovery, scheduled backups, replication or high availability,
major-version auto upgrade (dump and restore), verify-full TLS.
A test that has not run is not a pass; live Railway verification
status belongs in the template record, not assumed here.
