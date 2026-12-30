---
title: "Почему после CubeMX прошивка загружалась только с Reset"
date: 2025-12-12
author: Eugene
tags: ['stm32', 'cubemx', 'hal', 'll', 'spl', 'cmsis']
series: stm32
summary: "Генерация проекта в CubeMX, настройки отладки и сравнение размеров прошивок HAL, SPL и CMSIS с -Og."
---

## 8 декабря. HAL и LL

Современные альтернативы SPL - HAL и LL

По идее лежат в репозиториях по типу вот этого ([stm32f1xx-hal-driver](https://github.com/STMicroelectronics/stm32f1xx-hal-driver)), и также представляют собой отдельные модули для каждого элемента периферии. Насколько я понимаю можно пользоваться прямо так.

Сегодня я добрался до Stm32 Cube MX - [ST · stm32cubemx](https://www.st.com/en/development-tools/stm32cubemx.html). Инструмента, который позволяет забутстрапить проект (на основе HAL или LL) для любого доступного MCU натыкав нужное в графическом интерфейсе. Есть вариант сгенерировать Makefile, который сходу работает.

Получился вот такой проектик.
[main.c](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/main/Core/Src/main.c)

Единственный прикол, который я словил - почему то прошивку, сгенерированную этим проектом, нужно перезатирать удерживая reset, иначе "unable to connect to the target" - пока еще не понял в чем причина.

P.S. Размер blink прошивки с HAL - 3,5 Кбайт

![Выбор режима GPIO_Output для PC13 в STM32CubeMX](../2025-12-08-Stm32/images/photo_48@08-12-2025_23-49-59.jpg)

## 12 декабря. Загрузка прошивки без Reset

Немного покопал сгенерированный проект

Нашлась причина по которой не работала загрузка прошивки без зажатия reset'а
[Обсуждение на Stack Overflow](https://stackoverflow.com/questions/30829838/stm32-flashing-disabled-after-flashing-a-code-without-r-w-protection)

В сгенерированном проекте CubeMX отключал JTAG и SWD.

```c
/**
  * @brief Disable the Serial wire JTAG configuration
  * @note  DISABLE: JTAG-DP Disabled and SW-DP Disabled
  * @retval None
  */
#define __HAL_AFIO_REMAP_SWJ_DISABLE()  AFIO_DBGAFR_CONFIG(AFIO_MAPR_SWJ_CFG_DISABLE)
```

Если включить отладку через JTAG - она меняется на вот такой вызов и все работает

```c
/**
  * @brief Enable the Serial wire JTAG configuration
  * @note  NONJTRST: Full SWJ (JTAG-DP + SW-DP) but without NJTRST
  * @retval None
  */
#define __HAL_AFIO_REMAP_SWJ_NONJTRST()  AFIO_DBGAFR_CONFIG(AFIO_MAPR_SWJ_CFG_NOJNTRST)
```

## Сборка проекта

[stm32-f1-cubemx-hal-blink](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink)

Пытался повторить ручками то, что сделал cubemx на основе голых репозиториев и что-то все время не работало. Пошел от обратного и перевел все что можно на использование файлов из репозиториев. Что конкретно у меня не работало пока не разобрался, но в принципе в таком виде проект мне нравится.

Вместо использования `-nostdlib` cubemx генерирует заглушки ([syscalls.c](https://github.com/bakineugene/stm32-f1-cubemx-hal-blink/blob/main/src/syscalls.c)).

Пока не могу судить о преимуществах того или иного подхода

## Размеры прошивок {#sizes}

Ну и когда я сравнивал размеры прошивок - естественно не учел оптимизации компилятора.
cubemx по дефолту ставит `OPT = -Og`, в то время как cmsis я собирал с `-O0`

Если все собирать с -Og, то:

| Вариант | Размер прошивки |
|:---|---:|
| CMSIS | 848 байт |
| SPL | 2,6 Кбайт |
| HAL | 3,6 Кбайт |
