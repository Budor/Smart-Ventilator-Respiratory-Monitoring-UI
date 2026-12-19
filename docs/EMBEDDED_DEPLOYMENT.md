# Embedded Deployment Checklist

## Yocto

- Add `deploy/yocto/smart-ventilator-ui.bb` to the product layer.
- Replace the placeholder `SRC_URI` with the production repository URL.
- Pin `SRCREV` for release builds.
- Pass `APP_VERSION` and `BUILD_ID` to CMake from CI (as cache variables or
  environment variables).
- Include the SQLite driver package in the image.

## systemd

- Install both `smart-ventilator-ui.service` and
  `smart-ventilator-gpu-power.service` from `deploy/systemd/`.
- Enable `smart-ventilator-ui.service` for boot. It starts the GPU power
  service first, which writes `on` to the GPU power control file. It waits up
  to 20 seconds for the file to become writable.
- Use `Restart=always` for UI process recovery. The application does not send
  systemd watchdog notifications.
- Inspect startup with `systemctl status smart-ventilator-ui.service` and
  `journalctl -u smart-ventilator-gpu-power.service -u smart-ventilator-ui.service`.
- Run with a read-only root filesystem and writable state/log partitions.
- Keep ventilator safety control outside the UI process.

## Runtime Safety

- Hardware controller must continue safe ventilation or enter safe standby if
  the UI exits.
- Backend heartbeat must alarm the UI when data is stale or disconnected.
- Storage-full/read-only/corrupt states must be visible to the operator and
  logged when possible.
- Audit database must be backed up or exported through a controlled workflow.
