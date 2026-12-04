# Ubuntu 26.10

Use Ubuntu 26.10 on the target CPU architecture. The setup script installs the shared build prerequisites through APT. It uses `sudo` when run as a regular user. [Ubuntu 26.10 release notes](https://documentation.ubuntu.com/release-notes/26.10/)

```sh
./platform/20261204-0905-ubuntu/setup/init-dev-ubuntu.sh
./build.sh 20261204-0905-ubuntu path/to/input.bin
./tools/test-core.sh
./platform/20261204-0905-ubuntu/tools/test.sh
```

Use the same setup command for Ubuntu debug and CI jobs. This platform runs directly on Ubuntu and requires no flashing.

The build embeds a snapshot of the input as a byte array and links a native static ELF. GCC is the default Ubuntu compiler. Set `CC` to a compatible compiler executable to override it. Source size, compiler memory, and filesystem filename limits constrain input size and names.

Pass an optional third argument to `build.sh` to choose an output directory. The default is `dist/` relative to the working directory. The output is named `raw-file-extractor_<filename>_20261204-0905-ubuntu.elf`, including the complete input basename. A successful build replaces any prior artifact of the same name. A failed build leaves it intact.

Run the ELF to write uppercase hex to stdout once per invocation. Empty input produces empty output. Success exits with status zero. Detected stdout errors exit with a nonzero status.
