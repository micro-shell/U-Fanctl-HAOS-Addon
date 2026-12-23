# Rust U-Fanctl dry-run deployment (staging)

Copy the `ufanctl-rust-dryrun/` folder and `.github/workflows/publish-rust-dryrun.yml` into your existing `U-Fanctl-HAOS-Addon` repository. Keep the diagnostics add-on unchanged.

## Important limitations
- This package is a **staging build template**. It has not been built or tested against the entire live repository.
- The image build may need changes to the `webui`/`wwwroot` copy paths based on actual project build outputs.
- It deliberately uses a private Unix socket with no Ingress and no published port. You cannot open its Web UI yet.
- `UFANCTL_API_TOKEN` must be provided securely at runtime. The current package does **not** provision this secret through Supervisor; it will refuse to start until a secure secret-injection mechanism is implemented. Do not commit a production token to a public config.yaml.
- The build checks the source lock but the runtime must remain isolated from I2C hardware.

## Next steps
1. Commit files to the add-on repository.
2. Run `Publish Rust U-Fanctl dry-run` in GitHub Actions.
3. Make GHCR package public after build.
4. Do not install/start the Rust app yet. First integrate secure token provisioning and validate the resulting container image. 
