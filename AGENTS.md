# AGENTS.md — working in this repo

PostgreSQL 19 with SSL, official Docker Hub `postgres:19.0`
base, NO pgvector and no other extensions. Sibling of
`postgres-19-starter` (exact-title PostgreSQL, 19 + pgvector);
this one is marketed as PostgreSQL 19 so it does not duplicate
Railway's official template (still PostgreSQL 18,
`postgres-ssl:18`) or the pgvector listing, and does not get
superseded as a plain duplicate.

## Rules

- Never fake a capability. Self-signed certificate:
  `sslmode=require` works, `verify-full` is never claimed.
- Base pin: `postgres:19.0` by tag and amd64 digest in the
  Dockerfile. A patch release is a deliberate pin bump,
  rebuild, live retest, then Composer digest update. Count
  digest characters (64 hex); UI display truncates.
- TLS wrapper pattern is proven in `postgres-19-starter`:
  certificate on the volume at `/var/lib/postgresql/certs`,
  `PG_SSL=on` default, `PG_SSL=off` disables, ssl_groups led
  by X25519MLKEM768, build gate fails if the server rejects
  the group list. Do not weaken the gate.
- Volume mount is `/var/lib/postgresql`, never
  `/var/lib/postgresql/data` with the official image.
- Image: `ghcr.io/ninja-templates/postgresql-19-ssl:19.0`
  via GitHub Actions. Template references the prebuilt image,
  not a repo build.
- Verification/testing deploys go on a draft test template,
  exactly the count Ahmed names. Publish only on his yes.
- Title `PostgreSQL 19`, description
  `PostgreSQL 19.0 [Dec '26] | SSL Enabled (Official Image)`.
