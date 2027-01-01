---
title: "Почему после CubeMX прошивка загружалась только с Reset"
date: 2025-12-12
author: Eugene
tags: ['stm32', 'cubemx', 'hal', 'll', 'spl', 'cmsis']
series: stm32
summary: "Генерация проекта в CubeMX, настройки отладки и сравнение размеров прошивок HAL, SPL и CMSIS с -Og."
---

## 8 декабря. HAL и LL

Современные альтернативы SPL — HAL и LL.

Для STM32F1 и то и другое лежит в репозитории [stm32f1xx-hal-driver](https://github.com/STMicroelectronics/stm32f1xx-hal-driver). Как и в SPL, для каждого вида периферии свой модуль. Насколько я понимаю, можно пользоваться прямо так.

Сегодня я добрался до [STM32CubeMX](https://www.st.com/en/development-tools/stm32cubemx.html) — инструмента, который позволяет забутстрапить проект на основе HAL или LL для выбранного микроконтроллера, натыкав нужное в графическом интерфейсе. Есть вариант сгенерировать Makefile, который с ходу работает.

![Выбор режима GPIO_Output для PC13 в STM32CubeMX](../2025-12-08-Stm32/images/photo_48@08-12-2025_23-49-59.jpg)

Получился [вот такой проектик](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/eb508d92e309f86604eb504f443b6b114be8f722/Core/Src/main.c).

Единственный прикол, который я словил, — почему-то прошивку приходится перезатирать, удерживая Reset. Иначе — «unable to connect to the target». Пока ещё не понял, в чём причина.

P.S. Размер прошивки мигалки с HAL — 3,5 Кбайт ([3608 байт](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/eb508d92e309f86604eb504f443b6b114be8f722/build/blink.bin)).

## 12 декабря. Загрузка прошивки без Reset

Немного покопал сгенерированный проект. [Нашлась причина](https://stackoverflow.com/questions/30829838/stm32-flashing-disabled-after-flashing-a-code-without-r-w-protection), по которой не работала загрузка прошивки без зажатого Reset.

Первым делом в `main()` вызывается `HAL_Init()`, а из неё — [HAL_MspInit()](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/eb508d92e309f86604eb504f443b6b114be8f722/Core/Src/stm32f1xx_hal_msp.c#L77). И вот там в сгенерированном проекте CubeMX отключал и JTAG, и SWD.

```c
/**
  * @brief Disable the Serial wire JTAG configuration
  * @note  DISABLE: JTAG-DP Disabled and SW-DP Disabled
  * @retval None
  */
#define __HAL_AFIO_REMAP_SWJ_DISABLE()  AFIO_DBGAFR_CONFIG(AFIO_MAPR_SWJ_CFG_DISABLE)
```

Получается, что прошивка сама отключала интерфейс, через который я её заливал. При сбросе JTAG и SWD снова доступны. Если удерживать Reset, отладчик успевает подключиться до того, как дело дойдёт до `HAL_MspInit()`.

Если в CubeMX включить четырёхпроводный JTAG, то [вместо `__HAL_AFIO_REMAP_SWJ_DISABLE()` вызывается `__HAL_AFIO_REMAP_SWJ_NONJTRST()`](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/commit/4dd5437994cb382718158465bc46cf3bdc75b1f8) и всё работает.

```c
/**
  * @brief Enable the Serial wire JTAG configuration
  * @note  NONJTRST: Full SWJ (JTAG-DP + SW-DP) but without NJTRST
  * @retval None
  */
#define __HAL_AFIO_REMAP_SWJ_NONJTRST()  AFIO_DBGAFR_CONFIG(AFIO_MAPR_SWJ_CFG_NOJNTRST)
```

Кстати, если нужен только SWD, в STM32CubeMX достаточно выбрать **System Core → SYS → Debug → Serial Wire**.

Вот что оставляют включённым [макросы HAL](https://github.com/STMicroelectronics/stm32f1xx-hal-driver/blob/8bd4940e7210d7a22368e7c3a4d770c854563dec/Inc/stm32f1xx_hal_gpio_ex.h).

| Макрос | JTAG | SWD |
|:---|:---|:---|
| `__HAL_AFIO_REMAP_SWJ_ENABLE()` | Да | Да |
| `__HAL_AFIO_REMAP_SWJ_NONJTRST()` | Без NJTRST | Да |
| `__HAL_AFIO_REMAP_SWJ_NOJTAG()` | Нет | Да |
| `__HAL_AFIO_REMAP_SWJ_DISABLE()` | Нет | Нет |

На STM32F103 за это отвечают биты `SWJ_CFG` регистра `AFIO_MAPR` ([RM0008, раздел 9.4.2](https://www.st.com/resource/en/reference_manual/rm0008-.pdf#page=184)). Про настройки отладки в STM32CubeMX можно почитать в [AN4989](https://www.st.com/resource/en/application_note/an4989-introduction-to-debug-toolbox-for-stm32-mcus-stmicroelectronics.pdf#page=41).

Если сайт ST не открывается, вот что искать.

```text
RM0008 STM32F103 AFIO_MAPR SWJ_CFG
AN4989 Introduction to debug toolbox for STM32 MCUs
```

## Сборка проекта

[Текущая версия main.c](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/main/src/main.c) и [инструкция по сборке и прошивке](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink#readme).

Пытался повторить ручками то, что сделал CubeMX, на основе голых репозиториев. И что-то всё время не работало. Пошёл от обратного и перевёл всё, что можно, на использование файлов из репозиториев. Что конкретно у меня не работало, пока не разобрался, но в принципе в таком виде проект мне нравится.

В [Makefile](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/main/Makefile), который сгенерировал CubeMX, нет привычного [`-nostdlib`](https://gcc.gnu.org/onlinedocs/gcc/Link-Options.html). Этот флаг отключает автоматическое подключение стандартных стартовых файлов и библиотек.

Здесь же используется newlib-nano (`-specs=nano.specs`), а для системных вызовов, которые могут понадобиться библиотеке, CubeMX генерирует заглушки. Например, `_read()` и `_write()` можно найти в [syscalls.c](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/main/src/syscalls.c).

Пока не могу судить о преимуществах того или иного подхода.

## Размеры прошивок {#sizes}

Ну и когда я сравнивал размеры прошивок, естественно, не учёл оптимизации компилятора. В моём проекте CubeMX по дефолту поставил `OPT = -Og`, в то время как CMSIS я собирал с `-O0`.

Если всё собирать с `-Og`, то получается вот что.

| Вариант | Размер прошивки |
|:---|---:|
| CMSIS | 848 байт |
| SPL | 2,6 Кбайт |
| HAL | 3,6 Кбайт |

Даже с одинаковым уровнем оптимизации сравнение условное. В варианте с HAL тактирование идёт от внутреннего генератора HSI, а в [варианте с SPL](../2025-12-08-Stm32/index.html) — от внешнего кварца через PLL. В HAL задержку отсчитывает `HAL_Delay()` с помощью SysTick, в SPL крутится цикл. Да и параметры линковки отличаются. Так что в таблице — размеры трёх конкретных мигалок.
