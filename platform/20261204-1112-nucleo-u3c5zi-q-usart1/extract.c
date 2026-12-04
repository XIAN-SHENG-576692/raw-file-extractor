#include "bundled_file.h"
#include "raw_file.h"
#include "stm32u3xx.h"

enum {
    HSI16_HZ = 16000000,
    USART1_BAUD = 115200,
    USART1_TX_PIN = 9,
    USART1_RX_PIN = 10,
    USART1_AF = 7,
    GPIO_MODE_AF = 2,
    GPIO_MODE_MASK = 3,
    GPIO_AF_MASK = 15,
    GPIO_AFRH_FIRST_PIN = 8
};

static void configure_usart1(void)
{
    const uint32_t pins = (1UL << USART1_TX_PIN) | (1UL << USART1_RX_PIN);
    const uint32_t modes = (GPIO_MODE_MASK << (2 * USART1_TX_PIN)) |
                           (GPIO_MODE_MASK << (2 * USART1_RX_PIN));
    const unsigned int tx_af_shift = 4 * (USART1_TX_PIN - GPIO_AFRH_FIRST_PIN);
    const unsigned int rx_af_shift = 4 * (USART1_RX_PIN - GPIO_AFRH_FIRST_PIN);
    const uint32_t af_mask = (GPIO_AF_MASK << tx_af_shift) | (GPIO_AF_MASK << rx_af_shift);

    RCC->CR |= RCC_CR_HSION;
    while ((RCC->CR & RCC_CR_HSIRDY) == 0U) {
    }
    RCC->CCIPR1 |= RCC_CCIPR1_USART1SEL;
    RCC->AHB2ENR1 |= RCC_AHB2ENR1_GPIOAEN;
    RCC->APB2ENR |= RCC_APB2ENR_USART1EN;
    /* Read the enables back before accessing the peripherals. */
    (void)RCC->AHB2ENR1;
    (void)RCC->APB2ENR;

    USART1->CR1 = 0;
    USART1->CR2 = 0;
    USART1->CR3 = 0;
    USART1->PRESC = 0;
    USART1->BRR = (HSI16_HZ + USART1_BAUD / 2) / USART1_BAUD;
    USART1->CR1 = USART_CR1_UE | USART_CR1_TE | USART_CR1_RE;
    while ((USART1->ISR & USART_ISR_TEACK) == 0U) {
    }

    GPIOA->AFR[1] = (GPIOA->AFR[1] & ~af_mask) |
                    (USART1_AF << tx_af_shift) | (USART1_AF << rx_af_shift);
    GPIOA->OTYPER &= ~pins;
    GPIOA->OSPEEDR &= ~modes;
    GPIOA->PUPDR &= ~modes;
    GPIOA->MODER = (GPIOA->MODER & ~modes) |
                   (GPIO_MODE_AF << (2 * USART1_TX_PIN)) |
                   (GPIO_MODE_AF << (2 * USART1_RX_PIN));
}

static void transmit(const char digit)
{
    while ((USART1->ISR & USART_ISR_TXE) == 0U) {
    }
    USART1->TDR = (uint8_t)digit;
}

void reset_handler(void)
{
    static const char hex_digits[] = "0123456789ABCDEF";
    const raw_file file = {
        .bytes = bundled_bytes,
        .length = sizeof(bundled_bytes) - sizeof(*bundled_bytes)
    };

    configure_usart1();
    for (size_t offset = 0; offset < file.length; ++offset) {
        const raw_file_byte byte = raw_file_read(file, offset);
        transmit(hex_digits[byte.value >> 4]);
        transmit(hex_digits[byte.value & 0x0FU]);
    }
    while ((USART1->ISR & USART_ISR_TC) == 0U) {
    }
    for (;;) {
        __WFI();
    }
}
