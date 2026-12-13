# ---------- Stage 1: build ----------
FROM rust:1.90-slim AS builder
WORKDIR /app

RUN apt-get update && apt-get install -y \
    build-essential \
    clang \
    libclang-dev \
    cmake \
    pkg-config \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

COPY Cargo.toml Cargo.lock ./
COPY src ./src

RUN cargo build --release

# ---------- Stage 2: runtime ----------
FROM debian:trixie-slim AS runtime
WORKDIR /app

ENV DATA_DIR=/app/data

RUN apt-get update && apt-get install -y \
    ca-certificates \
    libssl3t64 \
    libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m appuser \
    && mkdir -p /app/data \
    && chown -R appuser:appuser /app

USER appuser

COPY --from=builder /app/target/release/oxigraph_web /usr/local/bin/oxigraph_web
COPY --chown=appuser:appuser static ./static


VOLUME ["/app/data"]
EXPOSE 8080
CMD ["oxigraph_web"]