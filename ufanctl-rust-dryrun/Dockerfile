FROM rust:1-bookworm AS builder
WORKDIR /source
COPY source/Cargo.toml source/Cargo.lock source/build.rs ./
COPY source/src ./src
COPY source/webui ./webui
COPY source/openapi.json ./openapi.json
RUN cargo build --locked --release

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates && rm -rf /var/lib/apt/lists/* \
 && groupadd -g 10001 fanctl && useradd -u 10001 -g 10001 -M -s /usr/sbin/nologin fanctl \
 && mkdir -p /run/u-fanctl /data /app/wwwroot && chown 10001:10001 /run/u-fanctl /data
COPY --from=builder /source/target/release/u-fanctl /usr/local/bin/u-fanctl
COPY source/webui/ /app/wwwroot/
COPY ufanctl-rust-dryrun/entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh
USER 10001:10001
WORKDIR /app
ENV UFANCTL_CONFIG=/data/config.json
ENTRYPOINT ["/entrypoint.sh"]
