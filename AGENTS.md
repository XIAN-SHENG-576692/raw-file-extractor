# Agent instructions

- Read [project development notes](docs/development.md) before changing code or build scripts.
- Read the selected platform's `docs/` before editing that platform.
- Keep core C99 code pure. Keep platform effects in platform code and reusable scripts in `tools/`. Platforms may depend on shared code only.
- Leave fetched files in `vendor/` untouched. Update the corresponding `vendor.lock` when changing pinned sources.
- Run `./tools/test-core.sh` for core changes. Run the selected platform's documented build and tests for platform or packaging changes.
