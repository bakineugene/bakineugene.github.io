---
title: "Как зажечь светодиод на STM32 через регистры"
date: 2025-10-19
author: Eugene
tags: ['stm32', 'stm32f103', 'gpio', 'rcc', 'linux']
series: stm32
summary: "Карта памяти STM32F103C6, тактирование GPIOC и настройка PC13 через регистры."
---

Разбираюсь с кодом инициализации stm32 (форкнул репозиторий [stm32-blink](https://github.com/bakineugene/stm32-blink/))

## Карта памяти

Есть [datasheet](https://www.st.com/resource/en/datasheet/stm32f103c6.pdf#page=11), а есть [reference manual RM0008](https://www.st.com/resource/en/reference_manual/rm0008-.pdf).

Т.е. для разработки нужен RM, а за какой-то спецификой RM посылает в datasheet конкретной модели.

Адреса в `linker.ld` для STM32F103C6

```
MEMORY
{
  FLASH (rx) : ORIGIN = 0x08000000, LENGTH = 32K
  RAM (xrw)  : ORIGIN = 0x20000000, LENGTH = 10K
}
```

![Начало флеш-памяти и SRAM на карте памяти](../2025-10-18-Cpp/images/photo_40@19-10-2025_22-51-59.jpg)

## Инициализация периферии

Периферия - это все, что не память и CPU. GPIO порты, таймеры, ADC, i2c, spi, usart и вообще все встроенное в чип, что может предложить конкретная модель stm32.

Вся периферия подключена через шины AHB и APB. Первая Advanced High-Performance Bus, вторая Advanced Peripheral Bus.

![Порт GPIOC и шина APB2 на блок-схеме STM32F103](../2025-10-18-Cpp/images/photo_41@19-10-2025_22-52-00.jpg)

Для работы с GPIOC нужно включить тактирование порта.

Включить периферию - означает "затактировать" ее. Т.е. начать подавать на нее тактирующие импульсы. После чего можно настроить работу самой периферии.

Для настройки мы обращаемся к некоторым блокам памяти, называемым регистрами. В STM32 регистры периферии обычно имеют размер 32 бита.

Регистры объединены в логические блоки. Начало каждого блока регистров (его адрес) можно найти в разделе `3.3 Memory map` документа RM0008.

Например для настройки тактирования периферии используется блок регистров RCC (`0x40021000` - `Reset and clock control`).

## Тактирование GPIOC

Идем дальше

```c
#include <stdint.h>

#define RCC_BASE 0x40021000
#define RCC_APB2ENR (*(volatile uint32_t *)(RCC_BASE + 0x18))
#define RCC_IOPCEN (1U << 4)
```

```c
RCC_APB2ENR |= RCC_IOPCEN;
```

Откуда взялся RCC_BASE - уже понятно.

Поскольку задача - мигать встроенным в BluePill светодиодом (GPIOC 13), а GPIOx подключены к APB2 - нам нужен регистр управления тактированием для APB2 - называется RCC_APB2ENR.

![Регистр RCC_APB2ENR и бит включения порта C](../2025-10-18-Cpp/images/photo_42@20-10-2025_12-40-50.jpg)

С этой схемы мы берем и 0x18 адрес регистра в блоке и смещение 4 для IOPC_EN

Переключая IOPC_EN в 1 - включаем тактирование для GPIOC порта

## Настройка PC13

Добрались до регистров, работающих с пинами.

**CRL, CRH** (Configuration Register Low/High)
Первый отведен под конфигурацию для пинов с 0 по 7, второй для пинов с 8 по 15

Позволяет задать MODE (режим)
```
00: Input mode (reset state)
01: Output mode, max speed 10 MHz.
10: Output mode, max speed 2 MHz.
11: Output mode, max speed 50 MHz.
```
Еще два бита позволяют задать конфигурацию
```
Для выхода (Output):
00: Push-Pull - можем подтянуть к земле/питанию
01: Open-Drain можем подтянуть к земле/подвесить в воздухе
```

[Исходный код мигалки](https://github.com/bakineugene/stm32-blink/blob/master/blinky-no-lib/src/main.c)

Мы берем адрес блока регистров GPIOC из таблицы (0x40011000)
Добавляем оффсет для GPIOx_CRH (0x04)
CRH - т.к. там лежат настройки 13 пина

![Начало блока GPIOC по адресу 0x40011000](../2025-10-18-Cpp/images/photo_44@20-10-2025_23-09-02.jpg)

```c
#define GPIOC_BASE 0x40011000
#define GPIOC_CRH (*(volatile uint32_t *)(GPIOC_BASE + 0x04))
#define GPIOC_ODR (*(volatile uint32_t *)(GPIOC_BASE + 0x0C))
#define GPIOC13 (1U << 13)
```

![В регистре CRH поля CNF13 и MODE13 занимают биты 23–20](../2025-10-18-Cpp/images/photo_43@20-10-2025_23-09-02.jpg)

```c
GPIOC_CRH &= 0xFF0FFFFF;
GPIOC_CRH |= 0x00200000;
```

`0x2` в двоичной записи — `0010`. Старшие два бита `00` задают push-pull, младшие `10` — выход с максимальной скоростью 2 МГц по [таблице режимов GPIO](https://www.st.com/resource/en/reference_manual/rm0008-.pdf#page=161).

## Регистры IDR и ODR

IDR - для чтения (input)
ODR - для записи (output)

Для мигания мы используем 13 бит "выходного" регистра.

```c
while (1) {
    GPIOC_ODR |= GPIOC13;
    for (volatile int i = 0; i < 500000; i++) {}

    GPIOC_ODR &= ~GPIOC13;
    for (volatile int i = 0; i < 500000; i++) {}
}
```

> **Примечание.** При компиляции с оптимизацией `volatile` у счётчика `i` нужен, чтобы компилятор не удалил пустой цикл задержки.

Итого: платка опять мигает как и в прошлый раз.
Но теперь я понимаю что там происходит. Так что теперь я залил ту же прошивку, но с уважением =)

### Дополнение от 19 декабря

[Статья про настройку среды для работы с STM32 под Linux](https://habr.com/ru/companies/timeweb/articles/787328/)

Я уже забыл, что конкретно ставил. Плюс дебаггер я так и не настраивал.
