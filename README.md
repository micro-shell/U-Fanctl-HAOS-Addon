# U-Fanctl v0.2.3 Ingress preview (unverified)
Upload `ufanctl-rust-dryrun/` and `.github/workflows/publish-rust-dryrun.yml` to `micro-shell/U-Fanctl-HAOS-Addon`.

This is a staging candidate. It uses Ingress on 8099, an nginx reverse proxy restricted to the Supervisor source IP, and a private Rust Unix socket. Non-GET requests to `/api/v1/` are blocked. No I2C device is mapped; hardware writes remain disabled.

1. Commit files, run GitHub Actions Publish Rust U-Fanctl dry-run, verify GHCR tag 0.2.3 is public.
2. Refresh HAOS repository and update, leaving autostart disabled.
3. Start manually, open Web UI, inspect browser console and logs.
4. Verify status GET and WebSocket, plus rejection of control PUT. Stop on errors.

Caveats: the existing frontend may use absolute paths and may not render under Ingress. `panel_admin` is not a backend authorization guarantee. The proxy embeds the secret in a 0600 config file, and the Rust process receives it via environment. Do not display or commit the token. Keep v0.2.2 available for rollback.
