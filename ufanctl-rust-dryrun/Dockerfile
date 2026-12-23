FROM rust:1-bookworm AS builder
WORKDIR /source
COPY source/Cargo.toml source/Cargo.lock source/build.rs source/openapi.json ./
COPY source/src ./src
COPY source/webui ./webui
RUN cargo build --locked --release

FROM debian:bookworm-slim
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates openssl gosu \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --gid 10001 fanctl \
 && useradd --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin fanctl \
 && mkdir -p /app/wwwroot /run/u-fanctl /data \
 && chown 10001:10001 /run/u-fanctl
COPY --from=builder /source/target/release/u-fanctl /usr/local/bin/u-fanctl
COPY source/webui/ /app/wwwroot/
COPY ufanctl-rust-dryrun/entrypoint.sh /entrypoint.sh
RUN chmod 0755 /entrypoint.sh && chmod 0755 /usr/local/bin/u-fanctl
WORKDIR /app
ENV UFANCTL_CONFIG=/data/config.json
ENTRYPOINT ["/entrypoint.sh"]
