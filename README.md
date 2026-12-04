# Raw File Extractor

Package a file into a standalone executable that writes its bytes as uppercase hexadecimal or raw bytes, depending on the platform.

```sh
./platform/20261204-0905-ubuntu/setup/init-dev-ubuntu.sh
./build.sh 20261204-0905-ubuntu path/to/sample.bin
./dist/raw-file-extractor_sample.bin_20261204-0905-ubuntu.elf > sample.hex
```

The Ubuntu build targets 26.10 and uses the build machine's architecture. The executable writes two hex digits per byte, without separators or a trailing newline, then exits.

See the [Ubuntu build and test guide](platform/20261204-0905-ubuntu/docs/build.md) for prerequisites and validation.

NUCLEO-U3C5ZI-Q build and capture guides

- [USART1 uppercase hexadecimal](platform/20261204-1112-nucleo-u3c5zi-q-usart1-uppercase-hex/docs/build.md)
- [USART2 raw bytes](platform/20261204-1112-nucleo-u3c5zi-q-usart2-bytes/docs/build.md)
