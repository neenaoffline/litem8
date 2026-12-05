# Stage 1: Build with Debian + Zig
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS builder

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    xz-utils \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Download and verify the supported Zig toolchain.
ARG TARGETARCH
COPY scripts/install-zig.sh /tmp/install-zig.sh
RUN case "${TARGETARCH}" in \
        amd64) ZIG_ARCH="x86_64" ;; \
        arm64) ZIG_ARCH="aarch64" ;; \
        *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac && sh /tmp/install-zig.sh "$ZIG_ARCH"

ENV PATH="/opt/zig:${PATH}"

WORKDIR /build
COPY . .

# Build optimized release binary (SQLite is bundled, no external deps)
RUN case "${TARGETARCH}" in \
        amd64) ZIG_ARCH="x86_64" ;; \
        arm64) ZIG_ARCH="aarch64" ;; \
        *) exit 1 ;; \
    esac && zig build -Doptimize=ReleaseSafe -Dtarget="$ZIG_ARCH-linux-musl"

# Stage 2: No runtime OS packages; the musl binary is fully static.
FROM scratch

# Copy the self-contained binary from builder
COPY --from=builder /build/zig-out/bin/litem8 /usr/local/bin/litem8

ENTRYPOINT ["litem8"]
