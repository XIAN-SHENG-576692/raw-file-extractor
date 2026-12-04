# NUCLEO-U3C5ZI-Q

On Ubuntu, install GNU Arm tools and fetch the pinned CMSIS headers, then build and check the ELF.

```sh
board=20261204-1112-nucleo-u3c5zi-q-usart1-uppercase-hex
./platform/$board/setup/init-dev-ubuntu.sh
./build.sh "$board" path/to/input.bin
./platform/$board/tools/test.sh
```

The ELF is `dist/raw-file-extractor_input.bin_${board}.elf`. Pass an optional output directory to `build.sh`. Firmware and input together must fit in 2 MiB of flash. The image expects TrustZone disabled (board default) and boots from user flash.

To flash over the ST-LINK USB-C port (CN1), use pyOCD with its STM32U3 device pack.

```sh
pyocd pack install stm32u3c5zitxq
pyocd load -t stm32u3c5zitxq "dist/raw-file-extractor_input.bin_${board}.elf"
```

Open the ST-LINK virtual serial port at **115200 baud, 8N1, no flow control**, then press RESET to capture the whole stream. USART1 uses PA9 (TX) and PA10 (RX). Each reset sends the file once as two uppercase hex digits per byte, with no separators or newline. An empty file sends nothing. [ST board manual](https://www.st.com/resource/en/user_manual/um3599-stm32u3-nucleo144-board-mb2222-stmicroelectronics.pdf#page=14)

For a hardware smoke test, build a file made with `printf '\000\012\177\200\377' > input.bin` and check that a reset yields `000A7F80FF`.
