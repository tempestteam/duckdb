# DuckDB CLI for Alpine Linux (musl)
#
# Pre-built DuckDB binary for use in Alpine-based containers.
# DuckDB doesn't provide official Alpine/musl binaries, so we build from source.
#
# Usage:
#   COPY --from=ghcr.io/tempestteam/duckdb:latest /usr/local/bin/duckdb /usr/local/bin/duckdb

FROM alpine:3.23.4 AS builder

# Install build dependencies
RUN apk add --no-cache \
    g++ \
    git \
    make \
    cmake \
    ninja \
    python3

# Clone DuckDB source
ARG DUCKDB_VERSION=v1.4.4
RUN git clone --depth 1 --branch ${DUCKDB_VERSION} https://github.com/duckdb/duckdb.git /duckdb

WORKDIR /duckdb

# Build DuckDB CLI (shell) only - skip tests and extensions for minimal build
# Uses all available CPU cores for parallel compilation
RUN mkdir -p build/release && cd build/release && \
    cmake -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_UNITTESTS=0 \
      -DENABLE_SANITIZER=FALSE \
      -DENABLE_UBSAN=0 \
      ../.. && \
    ninja -j$(nproc) duckdb

# Verify the binary works
RUN ./build/release/duckdb --version

# Final minimal image with just the binary
FROM alpine:3.23.4

# Runtime dependency for C++ stdlib
RUN apk add --no-cache libstdc++

# Copy the built binary
COPY --from=builder /duckdb/build/release/duckdb /usr/local/bin/duckdb
RUN chmod 755 /usr/local/bin/duckdb

# Verify it works
RUN duckdb --version

# Default command shows version
CMD ["duckdb", "--version"]
