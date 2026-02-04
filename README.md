# DuckDB for Alpine Linux

Pre-built DuckDB CLI binary for Alpine Linux (musl libc).

DuckDB doesn't provide official Alpine/musl binaries, so this repo builds them from source and publishes to GHCR.

## Usage

In your Dockerfile:

```dockerfile
# Copy DuckDB binary from pre-built image
COPY --from=ghcr.io/tempestteam/duckdb:latest /usr/local/bin/duckdb /usr/local/bin/duckdb

# Ensure libstdc++ is installed (required for C++ runtime)
RUN apk add --no-cache libstdc++
```

## Available Tags

- `latest` - Latest build from main branch (currently DuckDB v1.4.4)
- `1.4.4`, `1.4` - Specific DuckDB version (semver without `v` prefix)

## Building a New Version

1. Create a tag matching the DuckDB version:
   ```bash
   git tag v1.5.0
   git push origin v1.5.0
   ```

2. Or trigger manually via GitHub Actions with a custom version.

## Local Build

```bash
docker build -t duckdb-alpine .

# Test
docker run --rm duckdb-alpine

# Extract binary
docker create --name tmp duckdb-alpine
docker cp tmp:/usr/local/bin/duckdb ./duckdb
docker rm tmp
```

## Why?

DuckDB provides pre-built binaries for glibc-based Linux distributions, but not for musl-based ones like Alpine. Since Alpine is commonly used for minimal Docker images, this fills that gap.

Building from source takes ~10 minutes, so having a pre-built image saves significant CI time.
