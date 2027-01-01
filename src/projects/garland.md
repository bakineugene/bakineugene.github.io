---
title: Новогодняя гирлянда
repository: bakineugene/attiny13a_new_years_lights
---

Гирлянда на WS2812 с контроллером ATtiny13A. У гирлянды девять цветовых режимов. Короткое нажатие на кнопку включает следующий режим, длинное сохраняет выбранный режим в EEPROM.

[Прошивка (main.c)](https://github.com/bakineugene/attiny13a_new_years_lights/blob/main/main.c) · [Схемы и монтаж](#wiring) · [Скачать PDF, 3 листа A4](garland/layout.pdf){download="garland.pdf"}

## История проекта

1. [Первые огоньки на WS2812, замеры мощности и выбор ATtiny13A](../blog/2025-12-14-WS2812/index.html)
2. [Обработка нажатия кнопки и подавление дребезга](../blog/2025-12-20-Interrupts/index.html)
3. [Переключение цветовых режимов гирлянды](../blog/2026-01-02-Attiny/index.html)
4. [Память EEPROM для хранения настроек](../blog/2026-01-19-Eeprom/index.html)
5. [Короткое нажатие для смены режима, длинное для сохранения](../blog/2026-01-20-Avr/index.html)

По теме · [ATtiny13A на практике](../series/attiny13a.html)

## Схемы и монтаж {#wiring}

::: {.wiring}
[![](garland/schematic.svg){alt="Принципиальная схема гирлянды на ATtiny13A"}](garland/schematic.svg)

[![](garland/breadboard.svg){alt="Монтаж на беспаечной макетной плате"} Беспаечная макетка](garland/breadboard.svg)

[![](garland/layout.svg){alt="Расположение компонентов и соединений со стороны пайки"} Плата под пайку](garland/layout.svg)
:::

[Инструкция в README](https://github.com/bakineugene/attiny13a_new_years_lights#wiring) · [Версия схем на GitHub](https://github.com/bakineugene/attiny13a_new_years_lights/tree/7ff8fb2dcf3bbba6173f36bd63553289cdc57789/docs)

[На главную](../index.html)
