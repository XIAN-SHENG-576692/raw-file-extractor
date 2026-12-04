#include "bundled_file.h"
#include "raw_file.h"
#include "stm32u3xx.h"

enum {
    HSI16_HZ = 16000000,
    USART2_BAUD = 115200,
    USART2_TX_PIN = 2,
    USART2_RX_PIN = 3,
    USART2_AF = 7,
    GPIO_MODE_AF = 2,
    GPIO_MODE_MASK = 3,
    GPIO_AF_MASK = 15
};

static void configure_usart2(void)
{
    const uint32_t pins = (1UL << USART2_TX_PIN) | (1UL << USART2_RX_PIN);
    const uint32_t modes = (GPIO_MODE_MASK << (2 * USART2_TX_PIN)) |
                           (GPIO_MODE_MASK << (2 * USART2_RX_PIN));
    const unsigned int tx_af_shift = 4 * USART2_TX_PIN;
    const unsigned int rx_af_shift = 4 * USART2_RX_PIN;
    const uint32_t af_mask = (GPIO_AF_MASK << tx_af_shift) | (GPIO_AF_MASK << rx_af_shift);

    RCC->CR |= RCC_CR_HSION;
    while ((RCC->CR & RCC_CR_HSIRDY) == 0U) {
    }
    RCC->CCIPR2 |= RCC_CCIPR2_USART2SEL;
    RCC->AHB2ENR1 |= RCC_AHB2ENR1_GPIOAEN;
    RCC->APB1ENR1 |= RCC_APB1ENR1_USART2EN;
    /* Read the enables back before accessing the peripherals. */
    (void)RCC->AHB2ENR1;
    (void)RCC->APB1ENR1;

    USART2->CR1 = 0;
    USART2->CR2 = 0;
    USART2->CR3 = 0;
    USART2->PRESC = 0;
    USART2->BRR = (HSI16_HZ + USART2_BAUD / 2) / USART2_BAUD;
    USART2->CR1 = USART_CR1_UE | USART_CR1_TE | USART_CR1_RE;
    while ((USART2->ISR & USART_ISR_TEACK) == 0U) {
    }

    GPIOA->AFR[0] = (GPIOA->AFR[0] & ~af_mask) |
                    (USART2_AF << tx_af_shift) | (USART2_AF << rx_af_shift);
    GPIOA->OTYPER &= ~pins;
    GPIOA->OSPEEDR &= ~modes;
    GPIOA->PUPDR &= ~modes;
    GPIOA->MODER = (GPIOA->MODER & ~modes) |
                   (GPIO_MODE_AF << (2 * USART2_TX_PIN)) |
                   (GPIO_MODE_AF << (2 * USART2_RX_PIN));
}

static void transmit(const uint8_t byte)
{
    while ((USART2->ISR & USART_ISR_TXE) == 0U) {
    }
    USART2->TDR = byte;
}

void reset_handler(void)
{
    const raw_file file = {
        .bytes = bundled_bytes,
        .length = sizeof(bundled_bytes) - sizeof(*bundled_bytes)
    };

    configure_usart2();
    for (size_t offset = 0; offset < file.length; ++offset) {
        const raw_file_byte byte = raw_file_read(file, offset);
        transmit((uint8_t)byte.value);
    }
    while ((USART2->ISR & USART_ISR_TC) == 0U) {
    }
    for (;;) {
        __WFI();
    }
}
