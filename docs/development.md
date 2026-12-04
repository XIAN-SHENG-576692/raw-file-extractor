# Development

- `core/` contains pure C99 logic and host-runnable tests. Keep state explicit and inputs `const` where possible.
- `platform/<name>/` owns its executable format, runtime I/O, setup and tests. It may use shared code and tools. Keep platforms independent.
- `tools/` holds reusable scripts. The root `build.sh` routes the input to the selected platform. Shared tools never select or call platforms.

Use C99 with include guards and no dynamic allocation or C11 features. C standard headers are limited to `stdint.h`, `stddef.h`, `stdbool.h` and, when needed, `string.h`. Use upper snake case for macros, constants and enum members, and lower snake case for other project identifiers. Name domain constants and prioritize performance.

Use `init-<purpose>-<host>.sh` for host setup. Dev, debug, flash and CI/CD environments run the applicable setup, shared first and platform-specific second. The Ubuntu target setup invokes shared setup itself.

Store pinned third-party sources in the applicable `vendor.lock`. Keep downloaded sources read-only in the corresponding ignored `vendor/` directory. Current builds use system packages and fetch no vendored sources.

Run the core test on a development host with a C99 compiler and Bash.

```sh
./tools/test-core.sh
```
