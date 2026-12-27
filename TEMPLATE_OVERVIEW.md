# Deploy and Host PostgreSQL 19 on Railway

PostgreSQL 19.0 with SSL enabled, built on the official Docker Hub `postgres:19.0` image. No pgvector, no extra extensions, no custom PostgreSQL build. Just the current major version with TLS on, which the stock official image does not configure.

## About Hosting PostgreSQL 19

Single PostgreSQL service with a persistent Railway volume at `/var/lib/postgresql`. The data directory is `/var/lib/postgresql/19/docker`, matching the official image layout for PostgreSQL 19. On first start a self-signed TLS certificate is generated onto the volume, so the same certificate survives restarts and redeploys. TLS 1.3 offers the post-quantum hybrid group X25519MLKEM768 first, with X25519 fallback for older clients.

Railway's own PostgreSQL template is still on PostgreSQL 18. This template is for the version search: PostgreSQL 19, official image, SSL working with `sslmode=require` from day one.

## Why Deploy PostgreSQL 19 on Railway

Clean official PostgreSQL for apps that need a standard database without extensions, with encrypted connections for external tools. Private networking for Railway services, TCP proxy for your machine and GUI clients, generated password, ready connection variables. Plain connections still work, so existing clients do not break; set `PG_SSL=off` only if you deliberately want TLS disabled.

Honest limit: the certificate is self-signed. `sslmode=require` encrypts the connection and works. `sslmode=verify-full` cannot validate a self-signed certificate, so this template does not claim it.

## Common Use Cases

- Application database for web apps and APIs on PostgreSQL 19
- Staging and production databases that need SSL for external access
- BI, analytics and internal tools connecting over the TCP proxy
- Migration testing from PostgreSQL 18 before upgrading production

## Dependencies for PostgreSQL 19 Hosting

- Official Docker image `postgres:19.0`, digest pinned, plus a TLS entrypoint wrapper
- Railway volume mounted at `/var/lib/postgresql`
- Variables: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`, `DATABASE_URL`, `DATABASE_PUBLIC_URL`, `PG_SSL`
- TCP proxy on port `5432`

Connect from another Railway service with `DATABASE_URL`. Connect from your machine or GUI client with `DATABASE_PUBLIC_URL`. Both carry `sslmode=require`.

Need vector search instead? Use the PostgreSQL template with pgvector. This one deliberately ships no extensions.

Major version upgrades need a dump and restore or pg_upgrade. Do not point PostgreSQL 19 at an older major version data directory.
