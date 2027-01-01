---
title: "Мигалка на SPL и где искать документацию"
date: 2025-12-08
author: Eugene
tags: ['stm32', 'spl', 'cmsis', 'gpio']
series: stm32
summary: "Standard Peripheral Library для STM32F1. Модули GPIO и RCC, размер прошивки и частота тактирования."
---

Следующий шаг — SPL (Standard Peripheral Library).

## Где искать библиотеку и документацию

В каком-то виде SPL можно найти на GitHub, но там структура каталогов немного отличается.

- [dcmde/stm32f103_spl](https://github.com/dcmde/stm32f103_spl)
- [Derppening/stm32f103](https://github.com/Derppening/stm32f103) — отсюда можно взять SPL 3.5.0 для сборки мигалки из этой статьи.

Можно пройти квест с VPN и регистрацией и скачать у ST [пакет STSW-STM32054](https://www.st.com/en/embedded-software/stsw-stm32054.html#get-software).

![Сообщение ST об ограничении загрузки](../2025-10-18-Cpp/images/photo_45@21-10-2025_12-25-02.jpg)

Если сайт ST не открывается, вот что можно вбить в поисковик. Первая строка — номер пакета, вторая — конкретная версия библиотеки, третья — справка по функциям SPL.

```text
STSW-STM32054 STM32F10x Standard Peripheral Library
STM32F10x_StdPeriph_Lib_V3.5.0
STM32F10x_StdPeriph_Lib.chm
```

[Geoffrey Brown. Discovering the STM32 Microcontroller (PDF)](https://legacy.cs.indiana.edu/~geobrown/book.pdf)

Достаточно глубокая, но доступная книга по SPL для STM32F1xx. Примечательно использование тулчейна GNU/Linux.

## Мигалка на SPL

[Исходник мигалки с функцией `delay()`](https://github.com/bakineugene/stm32-f1-spl-blink/blob/main/main.c) и [инструкция по сборке для STM32F103C6](https://github.com/bakineugene/stm32-f1-spl-blink#readme).

```c
int main(void) {
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOC, ENABLE);

    GPIO_InitTypeDef gpio;
    gpio.GPIO_Pin   = GPIO_Pin_13;
    gpio.GPIO_Mode  = GPIO_Mode_Out_PP;   // Push-pull
    gpio.GPIO_Speed = GPIO_Speed_2MHz;

    GPIO_Init(GPIOC, &gpio);

    while (1) {
        GPIO_ResetBits(GPIOC, GPIO_Pin_13);
        delay(5000000);

        GPIO_SetBits(GPIOC, GPIO_Pin_13);
        delay(1000000);
    }
}
```

Прошивка занимает 2,4 Кбайт против примерно 1 Кбайт для чистого CMSIS.

**UPD.** После [исправления сборки для STM32F103C6](https://github.com/bakineugene/stm32-f1-spl-blink/pull/1) с GCC 13.2.1, SPL 3.5.0 и `-O2` получилось 2396 байт. Для C6 нужны `STM32F10X_LD` и `startup_stm32f10x_ld.s` (Low Density).

Кстати, в [этом startup-файле](https://github.com/Derppening/stm32f103/blob/8d3bb1ba4a6cbc5ffa9bbf51b585af3a8f65b233/lib/CMSIS/CM3/DeviceSupport/ST/STM32F10x/startup/gcc_ride7/startup_stm32f10x_ld.s#L93-L97) сразу после `SystemInit()` вызывается `main()`. Вызова `__libc_init_array()` здесь нет, так что [знакомая по предыдущей статье проблема с `_init`](../2025-11-06-Cmsis/index.html#upd.-кто-вызывает-_init) в этой сборке не возникает.

SPL при этом поставляется вместе с CMSIS. В комплекте с SPL 3.5.0 версия CMSIS уже изрядно устарела (а важно ли это вообще?).

У каждого вида периферии свой «модуль» SPL, который нужно подключать отдельно. В данном случае использованы GPIO и RCC.

## Откуда взялись 72 МГц?

В `main()` мы только включили тактирование порта C. А кто настроил частоту ядра?

Это работа `SystemInit()`. В [system_stm32f10x.c](https://github.com/Derppening/stm32f103/blob/8d3bb1ba4a6cbc5ffa9bbf51b585af3a8f65b233/lib/CMSIS/CM3/DeviceSupport/ST/STM32F10x/system_stm32f10x.c#L105-L116) для STM32F103C6 по дефолту выбрана конфигурация `SYSCLK_FREQ_72MHz`. Если внешний генератор (HSE) успешно запустился, то с кварцем на 8 МГц и [множителем PLL ×9](https://github.com/Derppening/stm32f103/blob/8d3bb1ba4a6cbc5ffa9bbf51b585af3a8f65b233/lib/CMSIS/CM3/DeviceSupport/ST/STM32F10x/system_stm32f10x.c#L1056) как раз и получаются 72 МГц.

Чтобы версия на CMSIS работала на той же частоте, пришлось [нагенерировать ещё кода](https://github.com/bakineugene/stm32-f1-cmsis-blink/commit/12682b2b6d1edecfba93ae0f2969d8f63a92226e). В этом коммите опечатка — `GIOC` вместо `GPIOC`. [Исправил позже](https://github.com/bakineugene/stm32-f1-cmsis-blink/commit/ac5ec4ac6f1cd466cc6408d0e27ceeee8ba4f384).

[Сравнение размеров прошивок с одинаковым уровнем оптимизации](../2025-12-12-Stm32/index.html#sizes)
