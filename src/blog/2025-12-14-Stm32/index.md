---
title: "Перенос мигалки с STM32F1 на G0"
date: 2025-12-14
author: Eugene
tags: ['stm32', 'hal', 'cmsis', 'cubemx', 'stm32g0']
series: stm32
summary: "Попытка перенести проект с F1 на G0 заменой репозиториев HAL и CMSIS."
---

Сегодня в качестве эксперимента попробовал перенести [мигалку на HAL с STM32F1](../2025-12-12-Stm32/index.html) на STM32G0. А что, если просто заменить репозитории HAL и CMSIS на соответствующие версии для G0?

Фокус не особо удался. Всё-таки надо читать документацию 😅

Во-первых, в [той версии CMSIS для G0, которую я использовал](https://github.com/STMicroelectronics/cmsis-device-g0/tree/f484fe852535f913a02ee79787eafa74dd7f9488/Source/Templates/gcc), почему-то есть стартовые файлы, а скрипта линкера нет.

Во-вторых, файлы с настройками всё же существенно отличаются. Например, в обоих проектах тактирование идёт от внутреннего генератора HSI. Но в `SystemClock_Config()` для G0 появился делитель `HSIDiv`, а отдельная настройка `APB2CLKDivider`, которая была в F1, исчезла.

Сгенерировал проект в CubeMX и почистил по аналогии с предыдущим. Вот что в итоге получилось.

| | [STM32F1](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink) | [STM32G0](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink) |
|:---|:---|:---|
| Микроконтроллер | STM32F103C6 | STM32G030F6 |
| Ядро | Cortex-M3 | Cortex-M0+ |
| Флаг GCC | `-mcpu=cortex-m3` | `-mcpu=cortex-m0plus` |
| Макрос устройства | `STM32F103x6` | `STM32G030xx` |
| Стартовый файл | `startup_stm32f103x6.s` | `startup_stm32g030xx.s` |
| Скрипт линкера | Из CMSIS | Сгенерирован CubeMX |
| Вывод, который переключает код | PC13 | PA8 |

Кстати, в [blink_g.ioc](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink/blob/main/blink_g.ioc) остался PA7, а в [main.c](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink/blob/main/src/main.c) — PA8. Насколько помню, я тогда экспериментировал с выводами, потому что не мог понять, к какому из них подключён встроенный светодиод.

[Как собрать и прошить мигалку на STM32G0](https://github.com/bakineugene/stm32-g0-cubemx-hal-blink#readme)

[Видео с результатом](videos/video_11@14-12-2025_00-31-25.mp4)
