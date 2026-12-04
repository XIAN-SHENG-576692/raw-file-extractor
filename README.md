# Raw File Extractor

Package a file into a standalone executable that writes its bytes as uppercase hexadecimal.

```sh
./platform/20261204-0905-ubuntu/setup/init-dev-ubuntu.sh
./build.sh 20261204-0905-ubuntu path/to/sample.bin
./dist/raw-file-extractor_sample.bin_20261204-0905-ubuntu.elf > sample.hex
```

The Ubuntu build targets 26.10 and uses the build machine's architecture. The executable writes two hex digits per byte, without separators or a trailing newline, then exits.

See the [Ubuntu build and test guide](platform/20261204-0905-ubuntu/docs/build.md) for prerequisites and validation.

For USART1 extraction on the NUCLEO-U3C5ZI-Q, see the [board build and capture guide](platform/20261204-1112-nucleo-u3c5zi-q-usart1-uppercase-hex/docs/build.md).
