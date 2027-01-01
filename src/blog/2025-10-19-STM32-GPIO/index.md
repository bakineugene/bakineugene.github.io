---
title: "STM32F103. Как зажечь светодиод через регистры"
date: 2025-10-19
author: Eugene
tags: ['stm32', 'stm32f103', 'gpio', 'rcc', 'linux']
series: stm32
summary: "Карта памяти STM32F103C6, тактирование GPIOC и настройка PC13 через регистры."
---

Разбираюсь с кодом инициализации STM32. Форкнул репозиторий [stm32-blink](https://github.com/bakineugene/stm32-blink/). Задача — помигать встроенным в Blue Pill светодиодом на выводе PC13 и понять, откуда в коде взялись все эти шестнадцатеричные числа.

## Как найти документацию

Для начала нужны два документа. Если сайт ST не открывается, вот запросы, которые можно скопировать в поисковик. В конце каждого добавил `-site:st.com`, чтобы исключить из выдачи ссылки на этот домен.

**[Datasheet на STM32F103x4/x6](https://www.st.com/resource/en/datasheet/stm32f103c6.pdf#page=11)** — объём памяти, распиновка и электрические характеристики. Для STM32F103C6 ищем именно `STM32F103x6`. Буква `x` в названии документа стоит на месте буквы `C`.

```text
STM32F103x6 "DocID15060" filetype:pdf -site:st.com
```

**[Reference manual RM0008](https://www.st.com/resource/en/reference_manual/rm0008-.pdf)** — описание периферии и регистров сразу для нескольких семейств микроконтроллеров.

```text
STM32F103 "RM0008" "Rev 21" filetype:pdf -site:st.com
```

Номера страниц в статье даны для **DocID15060 Rev 7** и **RM0008 Rev 21**. Номер и редакцию можно сверить внизу первой страницы PDF.

Если попалась другая редакция, проще искать внутри PDF через `Ctrl+F`. В даташите пригодятся `Device overview` и `PC13 to PC15`, а в RM0008 — `Memory map`, `RCC_APB2ENR`, `GPIOx_CRH` и `GPIOx_ODR`. Для STM32F103 выбираем описание RCC в главе 7. В главе 8 встречается тот же `RCC_APB2ENR`, но она относится к STM32F105 и STM32F107.

## Карта памяти

Здесь и дальше пример для **STM32F103C6**. В [`linker.ld` из репозитория](https://github.com/bakineugene/stm32-blink/blob/master/blinky-no-lib/src/linker.ld) указаны 64 КБ Flash и 20 КБ SRAM. У C6 — 32 КБ и 10 КБ соответственно (таблица 2, стр. 11). Поэтому для C6 блок `MEMORY` выглядит так.

```
MEMORY
{
  FLASH (rx) : ORIGIN = 0x08000000, LENGTH = 32K
  RAM (xrw)  : ORIGIN = 0x20000000, LENGTH = 10K
}
```

![Начало флеш-памяти и SRAM на карте памяти](../2025-10-18-Cpp/images/photo_40@19-10-2025_22-51-59.jpg)

На [карте памяти](https://www.st.com/resource/en/datasheet/stm32f103c6.pdf#page=29) нас интересуют начальные адреса областей (`ORIGIN`). Размеры (`LENGTH`) берём из таблицы для своего микроконтроллера.

## Инициализация периферии

Порты GPIO, таймеры, АЦП, I²C, SPI, USART — всё это периферия. На блок-схеме STM32F103 видно, как она подключена к шинам AHB (Advanced High-performance Bus) и APB (Advanced Peripheral Bus).

![Порт GPIOC и шина APB2 на блок-схеме STM32F103](../2025-10-18-Cpp/images/photo_41@19-10-2025_22-52-00.jpg)

Находим слева GPIOC. Если идти по стрелкам от него к центру схемы, попадём на APB2.

Для начала порт нужно «затактировать», то есть подать на него тактовые импульсы. После этого можно настроить сами выводы.

Для настройки обращаемся к регистрам периферии. У каждого регистра есть адрес, по которому к нему можно обратиться из программы. Регистры сгруппированы в блоки. Базовые адреса блоков можно найти в [разделе 3.3 Memory map, таблица 3](https://www.st.com/resource/en/reference_manual/rm0008-.pdf#page=50) документа RM0008.

За сброс и тактирование отвечает RCC (Reset and Clock Control). Его регистры начинаются с адреса `0x40021000`.

## Тактирование GPIOC

Идём дальше. Для периферии на APB2 нам нужен регистр `RCC_APB2ENR`. В RM0008 для STM32F103 это [раздел 7.3.7, стр. 112–113](https://www.st.com/resource/en/reference_manual/rm0008-.pdf#page=112).

![RCC_APB2ENR, бит 4 — IOPCEN (RM0008 Rev 21, стр. 113)](images/rcc-apb2enr.jpg)

`0x18` — это смещение регистра в байтах от начала блока RCC. Получаем адрес `0x40021000 + 0x18 = 0x40021018`. А вот `4` — уже номер бита `IOPCEN` внутри этого регистра. Нумерация начинается с нуля.

```c
#include <stdint.h>

#define RCC_BASE 0x40021000
#define RCC_APB2ENR (*(volatile uint32_t *)(RCC_BASE + 0x18))
#define RCC_IOPCEN (1U << 4)
```

```c
RCC_APB2ENR |= RCC_IOPCEN;
```

Операция `|=` устанавливает бит 4 в единицу, сохраняя остальные биты. Всё, тактирование GPIOC включено.

## Настройка PC13

Добрались до регистров, работающих с пинами. На конфигурацию одного вывода отведено четыре бита. В один 32-битный регистр помещаются настройки восьми выводов.

- `GPIOx_CRL` (Configuration Register Low) — выводы с 0 по 7.
- `GPIOx_CRH` (Configuration Register High) — выводы с 8 по 15.

Для PC13 нужен `GPIOC_CRH`. Два младших бита в каждой четвёрке задают режим (`MODE`).

```
00: Input mode (reset state)
01: Output mode, max speed 10 MHz.
10: Output mode, max speed 2 MHz.
11: Output mode, max speed 50 MHz.
```

Два старших бита (`CNF`) задают конфигурацию. Их смысл зависит от того, выбрали мы вход или выход. Вот все четыре варианта для выхода из [RM0008, раздел 9.2.2](https://www.st.com/resource/en/reference_manual/rm0008-.pdf#page=172).

| CNF | Кто управляет выводом | Тип выхода |
|---|---|---|
| `00` | GPIO | Push-pull |
| `01` | GPIO | Open-drain |
| `10` | Альтернативная функция | Push-pull |
| `11` | Альтернативная функция | Open-drain |

В режиме push-pull можем притянуть вывод к земле или к питанию. В режиме open-drain — притянуть к земле или «подвесить в воздухе». Для высокого уровня в этом случае нужна подтяжка.

Берём из таблицы базовый адрес GPIOC (`0x40011000`) и прибавляем смещение нужного регистра. Для `CRH` это `0x04`, для `ODR` — `0x0C`.

![Начало блока GPIOC по адресу 0x40011000](../2025-10-18-Cpp/images/photo_44@20-10-2025_23-09-02.jpg)

```c
#define GPIOC_BASE 0x40011000
#define GPIOC_CRH (*(volatile uint32_t *)(GPIOC_BASE + 0x04))
#define GPIOC_ODR (*(volatile uint32_t *)(GPIOC_BASE + 0x0C))
#define GPIOC13 (1U << 13)
```

![В регистре CRH поля CNF13 и MODE13 занимают биты 23–20](../2025-10-18-Cpp/images/photo_43@20-10-2025_23-09-02.jpg)

Почему именно биты 23–20? В `CRH` первым идёт PC8. До PC13 нужно пропустить пять четвёрок битов. Получаем `(13 − 8) × 4 = 20`. Биты 21–20 — это `MODE13`, а 23–22 — `CNF13`.

Для светодиода выбираем `CNF13 = 00` и `MODE13 = 10`. Вместе получается `0010`, или `0x2`. Это обычный выход push-pull с максимальной скоростью 2 МГц по [таблице 20 в RM0008](https://www.st.com/resource/en/reference_manual/rm0008-.pdf#page=161).

Почему 2 МГц, если светодиодом мы собираемся мигать куда медленнее? Частоту мигания зададим задержками в цикле. А здесь выбираем скорость переключения выхода. У PC13, PC14 и PC15 есть отдельное ограничение — не более 2 МГц при нагрузке до 30 пФ. Использовать эти выводы как источник тока тоже нельзя. См. [DocID15060 Rev 7, стр. 28, примечание 5](https://www.st.com/resource/en/datasheet/stm32f103c6.pdf#page=28).

```c
GPIOC_CRH &= 0xFF0FFFFF;
GPIOC_CRH |= 0x00200000;
```

После сброса в `GPIOC_CRH` лежит `0x44444444`. Первой строкой обнуляем четыре бита PC13 и получаем `0x44044444`. Второй записываем на их место двойку — получается `0x44244444`. Соседние выводы не трогаем.

```{=html}
<link rel="stylesheet" href="crh.css">
<section id="crh" aria-label="Интерактивная модель регистра GPIOC_CRH" hidden>
  <header><strong>GPIOC_CRH</strong><output aria-label="Значение регистра"></output></header>
  <div class="pins"></div>
  <div class="fields">
    <label>CNF13 · биты 23–22<select id="cnf13"></select></label>
    <label>MODE13 · биты 21–20<select id="mode13">
      <option value="0">00 · Вход</option>
      <option value="1">01 · Выход, 10 МГц</option>
      <option value="2">10 · Выход, 2 МГц</option>
      <option value="3">11 · Выход, 50 МГц</option>
    </select></label>
  </div>
  <div class="actions">
    <button class="clear" type="button">1. Обнулить биты</button>
    <button class="apply" type="button">2. Задать 0010</button>
    <button class="reset" type="button">Сброс</button>
  </div>
  <div aria-live="polite">
    <div class="state"></div>
    <div class="warning"></div>
  </div>
  <small>Под каждой четвёркой указаны номера битов. Можно пройти оба шага по порядку или поменять CNF и MODE вручную.</small>
</section>
<script src="crh.js" defer></script>
```

## Регистры IDR и ODR

Из `GPIOC_IDR` (Input Data Register) читаем логические уровни на выводах порта. В `GPIOC_ODR` (Output Data Register) записываем значения для выходов. Прочитать `ODR` тоже можно — именно это происходит при выполнении `|=` и `&=`.

На Blue Pill встроенный светодиод подключён через резистор между плюсом питания и PC13. Чтобы зажечь его, нужно притянуть вывод к земле. Тогда ток потечёт от плюса питания через резистор и светодиод в PC13. Поэтому **ноль в бите 13 зажигает светодиод, а единица гасит**.

```c
while (1) {
    GPIOC_ODR |= GPIOC13;   // Гасим светодиод
    for (volatile int i = 0; i < 500000; i++) {}

    GPIOC_ODR &= ~GPIOC13;  // Зажигаем светодиод
    for (volatile int i = 0; i < 500000; i++) {}
}
```

> **Примечание.** В [исходном коде мигалки](https://github.com/bakineugene/stm32-blink/blob/master/blinky-no-lib/src/main.c) счётчики задержки объявлены без `volatile`. В примере выше `volatile` у счётчика `i` нужен, чтобы при компиляции с оптимизацией компилятор не удалил пустой цикл задержки.

Итого, платка опять мигает, как и в прошлый раз.
Но теперь я понимаю, что там происходит. Так что теперь я залил ту же прошивку, но с уважением =)

### Дополнение от 19 декабря

[Статья про настройку среды для работы с STM32 под Linux](https://habr.com/ru/companies/timeweb/articles/787328/)

Я уже забыл, что конкретно ставил. Плюс дебаггер я так и не настраивал.
