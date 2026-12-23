# GHCR release update
Copy the workflow to `.github/workflows/publish-diagnostics.yml` and replace the existing `ufanctl-diagnostics/config.yaml`.
Keep your existing `Dockerfile`, `monitor.py`, `README.md`, and root `repository.yaml` unchanged.

1. Commit and push to the repository under the `micro-shell` GitHub account. If using another account, change **both** image references to its lowercase owner.
2. In Actions, manually run `Publish U-Fanctl diagnostics image`.
3. In GitHub Packages, make `ufanctl-haos-diagnostics` **public**.
4. Only after image tag `0.1.1` exists, refresh the Home Assistant app store, then install/update to 0.1.1.
5. If GHCR image pull fails, inspect Supervisor logs; do not grant privileged permissions.

This is still a read-only diagnostic app. It does not run Rust U-Fanctl or control the fan.
