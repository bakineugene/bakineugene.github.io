---
title: "Мигалка на STM32F1 с CMSIS"
date: 2025-11-06
author: Eugene
tags: ['stm32', 'cmsis', 'stm32f103']
series: stm32
summary: "CMSIS для STM32F1, структуры регистров, битовые маски и ошибка линкера при сборке мигалки."
---

В [прошлый раз](../2025-10-19-STM32-GPIO/index.html) я сам выписывал из документации адреса регистров и считал битовые маски. На этот раз собрал мигалку для STM32F103C6 с помощью CMSIS.

## Что откуда брать

[CMSIS](https://www.arm.com/technologies/cmsis) — набор стандартов и программных компонентов Arm. Для нашей мигалки нужны две части. Обе можно взять у ST.

- [STMicroelectronics/cmsis-core](https://github.com/STMicroelectronics/cmsis-core) — заголовочные файлы для работы с ядром процессора. У STM32F103 ядро Cortex-M3, поэтому нас интересует [`core_cm3.h`](https://github.com/STMicroelectronics/cmsis-core/blob/1f0cb46299afcb71934d25ce1763915d407c2a5b/CMSIS/Core/Include/core_cm3.h).
- [STMicroelectronics/cmsis-device-f1](https://github.com/STMicroelectronics/cmsis-device-f1) — файлы для конкретного семейства микроконтроллеров. Вот здесь уже появляются знакомые нам GPIO и RCC.

Эти компоненты можно использовать по отдельности или взять из [STM32CubeF1](https://github.com/STMicroelectronics/STM32CubeF1/tree/master/Drivers/CMSIS). Версии в составе STM32CubeF1 и в отдельных репозиториях могут отличаться.

А ещё есть [CMSIS-Toolbox](https://github.com/Open-CMSIS-Pack/cmsis-toolbox) — инструменты для управления проектами и их сборки. Для этой мигалки они не понадобились, здесь обычный Makefile.

![Репозитории CMSIS](../2025-10-18-Cpp/images/photo_46@22-10-2025_11-43-57.jpg)

## Мигалка на CMSIS

[Исходники stm32-f1-cmsis-blink на 6 ноября 2025 года](https://github.com/bakineugene/stm32-f1-cmsis-blink/tree/5f1c58441fbcb1d2905829940592f38f47fdfa1a). В основной ветке код с тех пор поменялся.

В ноябрьской версии я использовал `cmsis-device-f1` от ST и [CMSIS_5 от Arm](https://github.com/ARM-software/CMSIS_5/tree/55b19837f5703e418ca37894d5745b1dc05e4c91/CMSIS/Core/Include). 18 декабря 2025 года Arm архивировала этот репозиторий. Его преемник — [ARM-software/CMSIS_6](https://github.com/ARM-software/CMSIS_6). ST публикует свою копию части этого репозитория в `cmsis-core`. Пример ниже проверен и с ней.

В [`config.mk`](https://github.com/bakineugene/stm32-f1-cmsis-blink/blob/5f1c58441fbcb1d2905829940592f38f47fdfa1a/config.mk) указан ключ компилятора `-DSTM32F103x6`. По нему общий заголовок [`stm32f1xx.h`](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Include/stm32f1xx.h#L128) выбирает [`stm32f103x6.h`](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Include/stm32f103x6.h). А тот уже подключает `core_cm3.h`.

Кроме заголовочных файлов, из `cmsis-device-f1` понадобились ещё три файла. Если ссылки не открываются, их можно найти по имени в репозитории ST.

- [`STM32F103X6_FLASH.ld`](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Source/Templates/gcc/linker/STM32F103X6_FLASH.ld) — скрипт линкера. В нём уже указаны 32 КБ Flash и 10 КБ SRAM.
- [`startup_stm32f103x6.s`](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Source/Templates/gcc/startup_stm32f103x6.s) — таблица векторов и стартовый код на ассемблере.
- [`system_stm32f1xx.c`](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Source/Templates/system_stm32f1xx.c) — код на C, в том числе функция `SystemInit()`, которую вызывает стартовый код.

А вот и сама мигалка.

```c
#include "stm32f1xx.h"

// Need that for some reason
void _init(void) {}

int main(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPCEN;
    GPIOC->CRH &= ~(GPIO_CRH_CNF13 | GPIO_CRH_MODE13);
    GPIOC->CRH |= GPIO_CRH_MODE13_1;

    while (1)
    {
        GPIOC->ODR |= GPIO_ODR_ODR13;
        for (volatile int i = 0; i < 500000; i++)
            ; // arbitrary delay
        GPIOC->ODR &= ~GPIO_ODR_ODR13;
        for (volatile int i = 0; i < 100000; i++)
            ; // arbitrary delay
    }
}
```

> **Примечание.** В ноябрьском коммите счётчики объявлены без `volatile`. При компиляции с оптимизацией `volatile` у счётчика `i` нужен, чтобы компилятор не удалил пустой цикл задержки.

## Куда делись адреса и битовые маски

В CMSIS каждый блок регистров описан структурой. Например, вот как выглядит [`GPIO_TypeDef` в `stm32f103x6.h`](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Include/stm32f103x6.h#L351-L361).

```c
typedef struct
{
  __IO uint32_t CRL;
  __IO uint32_t CRH;
  __IO uint32_t IDR;
  __IO uint32_t ODR;
  __IO uint32_t BSRR;
  __IO uint32_t BRR;
  __IO uint32_t LCKR;
} GPIO_TypeDef;
```

`GPIOC` — указатель на такую структуру по адресу `0x40011000`. Первым идёт поле `CRL`, оно занимает четыре байта. Следом идёт `CRH`. Вот и получается знакомое смещение `0x04`. А у `ODR` перед ним три поля по четыре байта, т. е. смещение `0x0C`.

Для битовых масок тоже есть свои дефайны. Например, [для включения тактирования GPIOC](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Include/stm32f103x6.h#L1257-L1259).

```c
#define RCC_APB2ENR_IOPCEN_Pos               (4U)
#define RCC_APB2ENR_IOPCEN_Msk               (0x1UL << RCC_APB2ENR_IOPCEN_Pos)  /*!< 0x00000010 */
#define RCC_APB2ENR_IOPCEN                   RCC_APB2ENR_IOPCEN_Msk            /*!< I/O port C clock enable */
```

Если поставить рядом код из прошлой статьи и сегодняшний, получится вот что.

| В прошлый раз | С CMSIS |
|---|---|
| `RCC_APB2ENR` | `RCC->APB2ENR` |
| `1U << 4` | `RCC_APB2ENR_IOPCEN` |
| `GPIOC_CRH` | `GPIOC->CRH` |
| `0xFF0FFFFF` | `~(GPIO_CRH_CNF13 | GPIO_CRH_MODE13)` |
| `0x00200000` | `GPIO_CRH_MODE13_1` |
| `GPIOC_ODR` | `GPIOC->ODR` |
| `1U << 13` | `GPIO_ODR_ODR13` |

Кажется, без чтения документации всё равно не обойтись, но кое-что можно найти просто поиском по заголовочному файлу. Например, по `MODE13` видно, какие биты отвечают за режим PC13. А вот почему для этого вывода выбраны именно 2 МГц, разобрались [в прошлой статье](../2025-10-19-STM32-GPIO/index.html#настройка-pc13).

## Ошибка линкера

Единственное, с чем я не разобрался, — это ошибка линкера.

```text
undefined reference to `_init'
```

В стартовом файле есть вызов `__libc_init_array`.

```asm
/* Call static constructors */
    bl __libc_init_array
```

Он вроде бы отвечает за инициализацию объектов C++. Т. е. скорее всего, для кода на C не важен.

Заткнул заглушкой. Как нужно делать идиоматично — пока без понятия.

### UPD. Кто вызывает `_init`

Воспроизвести ошибку удалось и на чистом C. Для проверки использовались `arm-none-eabi-gcc` 13.2.1 и newlib 4.4. Достаточно убрать из примера строчку `void _init(void) {}`.

В [`Reset_Handler`](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Source/Templates/gcc/startup_stm32f103x6.s#L61-L101) видно, что происходит до входа в `main`.

1. Вызывается `SystemInit()`.
2. Начальные значения для секции `.data` копируются из Flash в SRAM, а секция `.bss` обнуляется.
3. Вызывается `__libc_init_array()`.
4. Управление передаётся в `main()`.

Откуда же взялась `_init`? В файле `output.map`, который создаёт линкер, видно, что `__libc_init_array` подтянулась из `libc.a` (newlib). А в дизассемблированной прошивке видно, что именно она вызывает `_init`. Даже если никаких конструкторов C++ в программе нет.

В `config.mk` у меня стоят [флаги GCC](https://gcc.gnu.org/onlinedocs/gcc/Link-Options.html) `-nostartfiles` и `-nostdlib`. Уже одного `-nostdlib` достаточно, чтобы GCC автоматически не подключал стандартные стартовые файлы и библиотеки. А в [скрипте линкера](https://github.com/STMicroelectronics/cmsis-device-f1/blob/c8e9a4a4f16b6d2cb2a2083cbe5161025280fb22/Source/Templates/gcc/linker/STM32F103X6_FLASH.ld#L158-L164) явно упоминается `libc.a` в секции `/DISCARD/`. В этой сборке код из неё попал в прошивку, а стартовые файлы с реализацией `_init` — нет.

В этом наборе инструментов начало функции `_init` находится в `crti.o`, а завершение — в `crtn.o`. Найти подходящие для Cortex-M3 файлы можно с помощью самого компилятора.

```bash
arm-none-eabi-gcc -mcpu=cortex-m3 -mthumb -print-file-name=crti.o
arm-none-eabi-gcc -mcpu=cortex-m3 -mthumb -print-file-name=crtn.o
```

Если при линковке поставить `crti.o` перед объектными файлами проекта, а `crtn.o` после них, эта мигалка собирается и без заглушки. Проверялась именно сборка, на плате этот вариант не запускался.
