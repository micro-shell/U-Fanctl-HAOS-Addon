# U-Fanctl HAOS hardware diagnostics (phase 1)

This is a **read-only diagnostic add-on**, not the Rust fan controller. It performs no I2C ioctl, has no network listener, and never changes fan speed.

## Install
1. Place `repository.yaml` at the root of a dedicated local add-on repository and `ufanctl-diagnostics/` beside it, or publish the folder in a dedicated add-on repository.
2. Add the repository in Home Assistant Settings > Apps > App Store > Repositories, then refresh.
3. Install **U-Fanctl HAOS Hardware Diagnostics** and start it manually.
4. Inspect logs for `coretemp`, `acpitz` and temperature readings. If `/sys/class/hwmon` is not visible, stop and investigate; do not enable host access broadly.

This phase does **not** test the Rust API, Bearer authentication, Ingress, persistent configuration, or `/dev/i2c-0`. Those require a separate integration phase and must not be inferred from a successful sensor test.

Do not enable `ALLOW_HARDWARE_WRITES` in the Rust source. Do not grant privileged mode or mount the host `/dev`.
