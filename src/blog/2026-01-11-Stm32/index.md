---
title: "Два примера прерываний на STM32 — SysTick и EXTI"
date: 2026-01-11
author: Eugene
tags: ['stm32', 'interrupts', 'systick', 'exti', 'cmsis']
series: stm32-interrupts
summary: "Настройка SysTick на одну миллисекунду, выбор порта в AFIO и обработка прерывания EXTI на PB9."
---

## SysTick

Самый простой таймер для настройки. Нужно вызвать всего одну CMSIS функцию [`SysTick_Config(ticks_count)`](https://arm-software.github.io/CMSIS_5/Core/html/group__SysTick__gr.html): вся магия обращения к правильным регистрам произойдет внутри. Таймер вызовет исключение через `ticks_count` тиков.

Максимальное значение 24-битного регистра `LOAD` — 16 777 215. В [реализации CMSIS](https://github.com/ARM-software/CMSIS_5/blob/5.9.0/CMSIS/Core/Include/core_cm3.h) в него записывается `ticks_count - 1`, поэтому максимальный аргумент функции — 16 777 216 тактов.

Удобно оперировать долей от `SystemCoreClock`, например:

```c
if(SysTick_Config(SystemCoreClock / 1000)) {  // 1 мс
    /*
     * Может вернуть 1 (failure)
     * Тогда попадем в этот блок
     */
}
```

Чтобы `SystemCoreClock` содержал актуальное значение - необходимо вызвать [`SystemCoreClockUpdate`](https://arm-software.github.io/CMSIS_6/main/Core/group__system__init__gr.html) после правок RCC конфигурации

Пример обработчика:
```c
void SysTick_Handler(void) {
    UpdateBlinkTime();
}
```

## EXTI

Для настройки маршрутизации EXTI на STM32F1 необходимо включить тактирование AFIO (Alternate Function Input/Output).

### Выбор порта в AFIO

[RM0008](https://www.st.com/resource/en/reference_manual/rm0008-.pdf), разделы 9.4.3–9.4.6 и 10.2.5.

| Регистр | Линии EXTI |
|---|---|
| EXTICR1 | 0–3 |
| EXTICR2 | 4–7 |
| EXTICR3 | 8–11 |
| EXTICR4 | 12–15 |

Все пины с одинаковым номером обрабатываются одной "линией" EXTI.
Для настройки линии есть 4 бита в EXTICR регистрах, чтобы выбрать, с какого именно порта мы будем "ловить" исключение.
Т.е. нельзя одновременно отслеживать и PA1 и PB1:

```
0000: PA[x] pin
0001: PB[x] pin
0010: PC[x] pin
0011: PD[x] pin
0100: PE[x] pin
0101: PF[x] pin
0110: PG[x] pin
```

Сделал пару макросов для настройки EXTICR

```c
#define RESET_EXTICR(reg, pin) \
    (AFIO->EXTICR[(reg) - 1] &= ~AFIO_EXTICR##reg##_EXTI##pin)
#define SET_EXTICR(reg, pin, port) \
    (AFIO->EXTICR[(reg) - 1] |= AFIO_EXTICR##reg##_EXTI##pin##_##port)
```

```c
RESET_EXTICR(3, 9);
SET_EXTICR(3, 9, PB);
```

### Настройка EXTI

1. `Hardware interrupt selection` - Настроить обработку прерывания в ответ на событие
2. `Hardware event selection` - Настроить некоторую реакцию периферии в ответ на событие
3. `Software interrupt/event selection` - Настроить программный вызов события

Интересный пункт про возможность задавать реакцию периферии
Но пока больше интересен пункт 1

| Регистр | За что отвечает |
|---|---|
| `IMR` | Пропускать ли запрос прерывания |
| `EMR` | Разрешить ли событие |
| `RTSR` | Реагировать на переход из 0 в 1 |
| `FTSR` | Реагировать на переход из 1 в 0 |
| `SWIER` | Сформировать запрос программно |
| `PR` | Узнать, на каких линиях есть запрос, и сбросить их флаги |

Тоже временно добавил макросов. Возможно потом пойму, что это неудобно, но пока хочется и CMSIS и читаемого кода

```c
#define ENABLE_EXTI(pin)         (EXTI->IMR |= EXTI_IMR_MR##pin)
#define ENABLE_EXTI_FALLING(pin) (EXTI->FTSR |= EXTI_FTSR_TR##pin)
#define DISABLE_EXTI_RISING(pin) (EXTI->RTSR &= ~EXTI_RTSR_TR##pin)
#define RESET_EXTI_PENDING(pin)  (EXTI->PR = EXTI_PR_PR##pin)
#define EXTI_PENDING(pin)        (EXTI->PR & EXTI_PR_PR##pin)
```

```c
ENABLE_EXTI(9);
ENABLE_EXTI_FALLING(9);
DISABLE_EXTI_RISING(9);
RESET_EXTI_PENDING(9);
```

После настройки необходимо активировать прерывание

```
NVIC_EnableIRQ(EXTI9_5_IRQn);
```

### Групповые прерывания

`EXTI0`, `EXTI1`, `EXTI2`, `EXTI3`, `EXTI4`, `EXTI9_5`, `EXTI15_10`

Я было думал, что у STM32 на каждую ногу можно повесить по обработчику, но и тут не обошлось без групповых. Разве что, в отличие от AVR, с помощью Pending флага можно в точности узнать на какой ножке произошло "событие".

Pending флаг нужно сбрасывать вручную, записывая единицу в соответствующий бит `EXTI->PR`.

```c
void EXTI9_5_IRQHandler(void) {
    if (EXTI_PENDING(9)) {
        RESET_EXTI_PENDING(9);
        BlinkSecondLED();
    }
}
```
