---
title: "Мигалка на STM32F1 с CMSIS"
date: 2025-11-06
author: Eugene
tags: ['stm32', 'cmsis', 'stm32f103']
series: stm32
summary: "CMSIS для STM32F1, структуры регистров, битовые маски и ошибка линкера при сборке мигалки."
---

Хотя прошлые посты я пометил как `#cmsis` - оказалось, что это не совсем корректно.

CMSIS это набор стандартов для разработки кода под Cortex-M микроконтроллеры ([CMSIS](https://www.arm.com/technologies/cmsis)).

Т.е. включает в себя в том числе и набор инструментов для бутстрапа ([CMSIS Toolbox](https://github.com/Open-CMSIS-Pack/cmsis-toolbox/blob/main/README.md))

Со стороны ST есть как адаптация армового репозитория под нужды stm32 ([cmsis-core](https://github.com/STMicroelectronics/cmsis-core))
Так и наборы "расширений" для конкретных семейств микроконтроллеров

Эти репозитории могут как использоваться самостоятельно, так и в рамках более масштабного инструмента под названием Stm32Cube ([STM32CubeF1](https://github.com/STMicroelectronics/STM32CubeF1))

Конкретно cmsis репозитории ([cmsis-device-f1](https://github.com/STMicroelectronics/cmsis-device-f1)) содержат:

1. Скрипт для линкера
2. Ассемблерный код для инициализации микроконтроллера
3. C код инициализации
4. Макросы и определения с адресами блоков регистров, регистров и бит

![Репозитории CMSIS](../2025-10-18-Cpp/images/photo_46@22-10-2025_11-43-57.jpg)

## Мигалка на CMSIS

[stm32-f1-cmsis-blink](https://github.com/bakineugene/stm32-f1-cmsis-blink)

На этот раз собрал пример моргалки используя cmsis репозитории
В итоге понадобились

[cmsis-device-f1](https://github.com/STMicroelectronics/cmsis-device-f1)
И
[CMSIS_5](https://github.com/ARM-software/CMSIS_5)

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

> **Примечание.** При компиляции с оптимизацией `volatile` у счётчика `i` нужен, чтобы компилятор не удалил пустой цикл задержки.

В cmsis каждый блок регистров задается через структуру. Поля структуры задают смещения для конкретных регистров блока.
Также есть define'ы для битовых масок определенных значений.

Например
```c
#define RCC_APB2ENR_IOPCEN                   RCC_APB2ENR_IOPCEN_Msk            /*!< I/O port C clock enable */
```

Кажется без чтения документации все равно не обойтись, но кое-что можно найти просто поиском по header файлу

## Ошибка линкера

Единственное с чем я не разобрался - это ошибка линкера
```
 undefined reference to `_init'
```

В стартовом файле есть вызов `__libc_init_array`.

```
/* Call static constructors */
    bl __libc_init_array

```

и, вроде бы, отвечает за инициализацию c++ объектов. Т.е. скорее всего не важен для c кода.
Заткнул заглушкой, как нужно делать идиоматично - пока без понятия.
