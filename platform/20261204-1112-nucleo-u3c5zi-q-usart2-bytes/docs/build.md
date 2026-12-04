# NUCLEO-U3C5ZI-Q USART2

On Ubuntu, install the Arm tools and pinned CMSIS headers, then build and test.

```sh
board=20261204-1112-nucleo-u3c5zi-q-usart2-bytes
./platform/$board/setup/init-dev-ubuntu.sh
printf '\000\012\177\200\377' > input.bin
./build.sh "$board" input.bin
./platform/$board/tools/test.sh
```

With TrustZone disabled (board default), flash over ST-LINK USB-C (CN1). Firmware and input must fit in 2 MiB.

```sh
pyocd pack install stm32u3c5zitxq
pyocd load -t stm32u3c5zitxq "dist/raw-file-extractor_input.bin_${board}.elf"
```

Connect a 3.3 V USB-to-UART adapter's RX to PA2 (TX, CN10 pin 18) and GND to CN10 pin 20. PA3 (RX, CN10 pin 34) can be left open for capture. [ST board manual](https://www.st.com/resource/en/user_manual/um3599-stm32u3-nucleo144-board-mb2222-stmicroelectronics.pdf#page=26)

Capture at 115200 baud, 8N1, with flow control off. Each reset sends the input once, byte for byte. An empty input sends zero bytes.

```sh
port=/dev/ttyUSB0
stty -F "$port" raw -echo 115200 cs8 -parenb -cstopb -crtscts -ixon -ixoff clocal
cat "$port" > captured.bin
```

Press RESET once, then stop capture with Ctrl+C after transmission and run `cmp input.bin captured.bin`.
