---
title: "Первые огоньки на WS2812"
date: 2025-12-14
author: Eugene
tags: ['ws2812', 'avr', 'atmega', 'attiny13a']
project: garland
summary: "Гирлянда на WS2812, библиотека tinyLED, замеры мощности и выбор ATtiny13A для прошивки в 330 байт."
---

Я обзавелся гирляндой для программистов.

Типа такой: [Гирлянда](https://ozon.ru/t/8Ds9UT3)

К счастью, сначала потренировался на небольших кусочках светодиодных лент, т. к. каким-то образом умудрился сжечь парочку светодиодов.

В общем, оно работает. Режимы работы пока придумываю. Среди вариантов обязательно должна быть сортировка. Где-то я видел такое видео 😂

![](images/photo_50@16-12-2025_21-59-14.jpg){alt="Гирлянда и макетная плата"}

[Видео с гирляндой](../2025-12-14-Stm32/videos/video_12@14-12-2025_17-10-21.mp4)

## tinyLED

[Первая версия для ATmega328P](https://github.com/bakineugene/attiny13a_new_years_lights/tree/12097c8d8495b1b7e99758096c7da79458e863a9) · [Актуальная версия для ATtiny13A](https://github.com/bakineugene/attiny13a_new_years_lights)

В итоге, чтобы завести «огоньки», я воспользовался «гайверовской» библиотечкой tinyLED ([microLED](https://github.com/GyverLibs/microLED)).

Ссылка на microLED, а внутри есть header-only библиотечка для C++ — [tinyLED.h](https://github.com/GyverLibs/microLED/blob/470f4f5a1aabb362cd584b7be62b6afc44fae37f/src/tinyLED.h).

Так я «внезапно» узнал, что у тулзов AVR и ARM под Linux есть компиляторы и для C, и для C++ 😅

Библиотечка изначально написана под Arduino, но её можно использовать без всякого Arduino. В [первой версии](https://github.com/bakineugene/attiny13a_new_years_lights/blob/12097c8d8495b1b7e99758096c7da79458e863a9/main.c#L5-L7) хватило одного `#define` перед подключением библиотеки.

```cpp
#define byte uint8_t

#include "tinyLED.h"
```

Ещё понадобился пустой файл `Arduino.h`, потому что его подключает [color_utility.h](https://github.com/GyverLibs/microLED/blob/470f4f5a1aabb362cd584b7be62b6afc44fae37f/src/color_utility.h#L6).

## Немного замеров

100 RGB-светодиодов.

| Цвет | Значение `setBrightness()` | Мощность |
|---|---:|---:|
| Белый | 250/255 | 4,5 Вт |
| Жёлтый | 250/255 | ≈ 3,4 Вт |
| Жёлтый | 150/255 | ≈ 1,8 Вт |
| Радуга | 150/255 | ≈ 1,55 Вт |

В [tinyLED.h](https://github.com/GyverLibs/microLED/blob/470f4f5a1aabb362cd584b7be62b6afc44fae37f/src/tinyLED.h#L269-L273) яркость пересчитывается нелинейно.

```cpp
_bright = getCRT_SQUARE(bright);
```

А вот и сам макрос из [color_utility.h](https://github.com/GyverLibs/microLED/blob/470f4f5a1aabb362cd584b7be62b6afc44fae37f/src/color_utility.h#L115).

```cpp
#define getCRT_SQUARE(x) (((long)(x) * (x) + 255) >> 8)
```

Так что при `setBrightness(250)` в `_bright` попадает 245, а при `setBrightness(150)` — 88.

Ну и с «точностью» цветопередачи у данной гирлянды (или библиотеки) все не очень хорошо. Если врубать не на полную мощность, то цвет сильно «уходит в красный», и приходится уменьшать кол-во красного, чтобы цвет соответствовал задуманному.

---

```
Writing | ################################################## | 100% 0.23 s 

avrdude: 330 bytes of flash written
avrdude: verifying flash memory against ./build/main.hex
```

В воскресенье, когда смотрел на вывод `avrdude`, я сначала не понял, а потом как понял, что размер прошивки меньше килобайта.

А значит, я смогу применить вот этих крохотуль, которых когда-то непонятно для чего приобрел. ATtiny13A, настало ваше время!

У ATtiny13A всего 1 Кбайт Flash и 64 байта SRAM ([даташит DS40002307A](https://ww1.microchip.com/downloads/en/devicedoc/attiny13a-data-sheet-ds40002307a.pdf)).

![](images/photo_51@16-12-2025_21-59-14.jpg){alt="Микроконтроллер ATtiny13A"}
