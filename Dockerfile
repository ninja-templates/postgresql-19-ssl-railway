# syntax=docker/dockerfile:1
# PostgreSQL 19 with SSL — the official Docker Hub postgres:19.0
# image plus a TLS entrypoint wrapper. No pgvector, no other
# extensions, no custom PostgreSQL build.
#
# Why this image exists: the official postgres image does not
# ship SSL configured, so sslmode=require clients fail against
# it. Railway's own Postgres template solves that with its
# postgres-ssl wrapper, but still on PostgreSQL 18. This image
# is the same idea on PostgreSQL 19.0: official base, pinned by
# tag and amd64 digest, self-signed certificate generated on
# first start onto the persistent volume.
#
# Bump rule: a PostgreSQL patch release (19.1) is a deliberate
# bump of the pin below, rebuild, live retest, then update the
# template image digest. Never silent drift.
#
# Build source for ghcr.io/ninja-templates/postgresql-19-ssl:19.0,
# built by GitHub Actions; the Railway template references that
# image, not a repo build.

FROM postgres:19.0@sha256:3fb624f672a1cb628d0bdc0f533cffad31345421eedf16ab1f85ed1ea0d07d2e

# openssl generates the self-signed TLS certificate on first
# start; ca-certificates for outbound TLS from the server.
# Nothing else is added. In particular: no pgvector.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        openssl ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Fail the BUILD, not the deploy, if the stack is not exactly
# what this template promises: PostgreSQL 19.0, openssl present,
# no pgvector extension shipped, and a server that accepts the
# post-quantum hybrid TLS group list the wrapper configures
# (X25519MLKEM768, which needs the trixie OpenSSL 3.5 in this
# base image).
RUN postgres --version | grep -q 'PostgreSQL) 19.0' \
    && openssl version > /dev/null \
    && test ! -e /usr/share/postgresql/19/extension/vector.control \
    && mkdir -p /tmp/pgtest && chown postgres:postgres /tmp/pgtest \
    && gosu postgres /usr/lib/postgresql/19/bin/initdb -D /tmp/pgtest/data >/dev/null 2>&1 \
    && gosu postgres /usr/lib/postgresql/19/bin/pg_ctl -D /tmp/pgtest/data -l /tmp/pgtest/log -o "-c ssl_groups='X25519MLKEM768:X25519:prime256v1:secp384r1' -k /tmp/pgtest -p 55432" start >/dev/null 2>&1 \
    && gosu postgres /usr/lib/postgresql/19/bin/psql -h /tmp/pgtest -p 55432 -tAc "SHOW ssl_groups" | grep -q X25519MLKEM768 \
    && gosu postgres /usr/lib/postgresql/19/bin/pg_ctl -D /tmp/pgtest/data stop >/dev/null 2>&1 \
    && rm -rf /tmp/pgtest

# The wrapper adds TLS (self-signed certificate on the volume,
# PG_SSL=off disables it) and then hands over to the official
# entrypoint. The chmod guards against push routes that drop
# executable bits.
COPY docker-entrypoint-wrapper.sh /usr/local/bin/docker-entrypoint-wrapper.sh
RUN chmod +x /usr/local/bin/docker-entrypoint-wrapper.sh

ENTRYPOINT ["docker-entrypoint-wrapper.sh"]
CMD ["postgres"]
