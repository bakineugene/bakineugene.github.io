---
title: "Мигалка на SPL и где искать документацию"
date: 2025-12-08
author: Eugene
tags: ['stm32', 'spl', 'cmsis', 'gpio']
series: stm32
summary: "Standard Peripheral Library для STM32F1. Модули GPIO и RCC, размер прошивки и частота тактирования."
---

Следующий шаг - SPL (Standard Peripheral Library)

В каком-то виде можно найти на гитхабе, но там структура немного отличается
[stm32f103_spl](https://github.com/dcmde/stm32f103_spl)
[stm32f103](https://github.com/Derppening/stm32f103)

Можно пройти квест с VPN и регистрацией и скачать у ST

[ST · stsw-stm32054](https://www.st.com/en/embedded-software/stsw-stm32054.html#get-software)

![Сообщение ST об ограничении загрузки](../2025-10-18-Cpp/images/photo_45@21-10-2025_12-25-02.jpg)

Discovering the STM32 Microcontroller

Достаточно глубокая, но доступная книга по SPL для STM32F1xx. Примечательно использование GNU Linux тулчейна.

## Мигалка на SPL

[Исходник мигалки с функцией delay](https://github.com/bakineugene/stm32-f1-spl-blink/blob/main/main.c)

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

Прошивка занимает 2,4 Кбайт против примерно 1 Кбайт для чистого CMSIS

SPL при этом поставляется вместе с CMSIS, но поскольку SPL официально больше не поддерживается; версия, которая поставляется с SPL-пакетом, устарела (а важно ли это вообще?).

Каждый элемент периферии поддержан в отдельном "модуле" SPL, который нужно подключать отдельно. В данном случае использованы gpio и rcc.

При этом SPL по дефолту, похоже, устанавливает частоту работы 72 МГц и чтобы версия на cmsis соответствовала - пришлось нагенерировать еще кода ([Изменения на GitHub](https://github.com/bakineugene/stm32-f1-cmsis-blink/commit/12682b2b6d1edecfba93ae0f2969d8f63a92226e))

[Сравнение размеров прошивок с одинаковым уровнем оптимизации](../2025-12-12-Stm32/index.html#sizes)
