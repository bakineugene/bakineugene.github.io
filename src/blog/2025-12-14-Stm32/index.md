---
title: "Перенос мигалки с STM32F1 на G0"
date: 2025-12-14
author: Eugene
tags: ['stm32', 'hal', 'cmsis', 'cubemx', 'stm32g0']
series: stm32
summary: "Попытка перенести проект с F1 на G0 заменой репозиториев HAL и CMSIS."
---

Сегодня в качестве эксперимента попробовал перенести [мигалку на HAL с STM32F1](../2025-12-12-Stm32/index.html) на STM32G0 простой заменой репозиториев HAL и CMSIS на соответствующие версии для G0.

Фокус не особо удался. Всё-таки надо читать документацию 😅

Во-первых, для G0 почему-то не положили в [CMSIS](https://github.com/STMicroelectronics/cmsis-device-g0/tree/f484fe852535f913a02ee79787eafa74dd7f9488/Source/Templates/gcc) скрипт линкера для GCC.

Во-вторых, файлы с настройками всё же существенно отличаются. Например, в обоих проектах тактирование идёт от внутреннего генератора HSI. Но в `SystemClock_Config()` для G0 появился делитель `HSIDiv`, а отдельная настройка `APB2CLKDivider`, которая была в F1, исчезла.

Сгенерировал проект в CubeMX и почистил по аналогии с предыдущим ([stm32-g0-cubemx-hal-blink](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink#readme)).

| Настройка | [STM32F1](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/tree/537b6fd0405a7031f7e7fcd25a6bc3e76b50cfea) | [STM32G0](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink/tree/7bb133498b9ccee70bf90c4f8f2713791341b7d0) |
|:---|:---|:---|
| **Конфигурация HAL** | [`stm32f1xx_hal_conf.h`](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/537b6fd0405a7031f7e7fcd25a6bc3e76b50cfea/include/stm32f1xx_hal_conf.h) | [`stm32g0xx_hal_conf.h`](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink/blob/7bb133498b9ccee70bf90c4f8f2713791341b7d0/include/stm32g0xx_hal_conf.h) |
| `HSI_VALUE` | 8 МГц | 16 МГц |
| `LSI_VALUE` | 40 кГц | 32 кГц |
| `TICK_INT_PRIORITY` | `15U` | `3U` |
| `INSTRUCTION_CACHE_ENABLE` | — | `1U` |
| **`SystemClock_Config()`** | [`main.c`](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/537b6fd0405a7031f7e7fcd25a6bc3e76b50cfea/src/main.c#L28-L51) | [`main.c`](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink/blob/7bb133498b9ccee70bf90c4f8f2713791341b7d0/src/main.c#L28-L53) |
| `HSIDiv` | — | `RCC_HSI_DIV1` |
| `APB2CLKDivider` | `RCC_HCLK_DIV1` | — |
| `RCC_CLOCKTYPE_PCLK2` | Входит в маску `ClockType` | — |
| `HAL_PWREx_ControlVoltageScaling()` | — | `PWR_REGULATOR_VOLTAGE_SCALE1` |
| **`HAL_MspInit()`** | [`stm32f1xx_hal_msp.c`](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/537b6fd0405a7031f7e7fcd25a6bc3e76b50cfea/src/stm32f1xx_hal_msp.c) | [`stm32g0xx_hal_msp.c`](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink/blob/7bb133498b9ccee70bf90c4f8f2713791341b7d0/src/stm32g0xx_hal_msp.c) |
| Тактирование системной периферии | AFIO | SYSCFG |
| Настройка SWJ через AFIO | `__HAL_AFIO_REMAP_SWJ_NONJTRST()` | — |

**Отдельный эксперимент.** Если взять `main.c` из проекта для F1, заменить в нём только `#include "stm32f1xx_hal.h"` на `#include "stm32g0xx_hal.h"` и проверить файл с заголовками и настройками компилятора для G0, то уже в `SystemClock_Config()` GCC 13.2.1 выдаёт две ошибки (приведены сокращённо).

```text
error: 'RCC_CLOCKTYPE_PCLK2' undeclared
error: 'RCC_ClkInitTypeDef' has no member named 'APB2CLKDivider'
```

[Видео с результатом](videos/video_11@14-12-2025_00-31-25.mp4)
