FROM rust:1-bookworm AS builder
WORKDIR /source
COPY source/Cargo.toml source/Cargo.lock source/build.rs source/openapi.json ./
COPY source/src ./src
COPY source/webui ./webui
RUN cargo build --locked --release
FROM debian:bookworm-slim
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ca-certificates openssl gosu nginx bash \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --gid 10001 fanctl \
 && useradd --uid 10001 --gid 10001 --no-create-home --shell /usr/sbin/nologin fanctl \
 && mkdir -p /app/wwwroot /run/u-fanctl /data /etc/u-fanctl \
 && chown 10001:10001 /run/u-fanctl
COPY --from=builder /source/target/release/u-fanctl /usr/local/bin/u-fanctl
COPY source/webui/ /app/wwwroot/
COPY ufanctl-rust-dryrun/entrypoint.sh /entrypoint.sh
COPY ufanctl-rust-dryrun/start-services.sh /usr/local/bin/start-services.sh
COPY ufanctl-rust-dryrun/nginx.conf.template /etc/u-fanctl/nginx.conf.template
RUN chmod 0755 /entrypoint.sh /usr/local/bin/start-services.sh /usr/local/bin/u-fanctl
WORKDIR /app
ENV UFANCTL_CONFIG=/data/config.json
ENTRYPOINT ["/entrypoint.sh"]
