---
title: "AVR под Linux. Сборка и прошивка"
date: 2025-06-08
tags: ['avr', 'max7219', 'linux', 'atmega', 'tetris_c']
project: tetris-avr
summary: "Установка инструментов для разработки под AVR, сборка «мигалки» на C и прошивка ATmega328P через USBasp. Подборка материалов по AVR и MAX7219."
---

Добрался наконец до программирования ATmega на C под Linux.

## Установка инструментов

[Настройка инструментов AVR в Linux](https://www.tonymitchell.ca/posts/setup-avr-toolchain-on-linux/)

Здесь, в принципе, всё описано.

- `gcc-avr` — компилятор.
- [`avr-libc`](https://avrdudes.github.io/avr-libc/avr-libc-user-manual/) — имплементация стандартной библиотеки C для AVR.
- `avrdude` — тулза для заливки в МК.

```shell
sudo apt install make gcc-avr avr-libc avrdude
```

## Мигалка

В примере используется ATmega328P с тактовой частотой 16 МГц. Светодиод подключён к PB5 (D13 на Arduino Uno).

Код «мигалки» (`blink.c`)

```c
#include <avr/io.h>
#include <util/delay.h>

int main()
{
    // Set built-in LED pin as output
    DDRB |= (1 << DDB5);
    while (1) {
        PORTB |=  (1 << PB5);   // LED on
        _delay_ms(500);
        PORTB &= ~(1 << PB5);   // LED off
        _delay_ms(500);
    }
    return 0;
}

```

## Сборка и прошивка

Команды для компиляции и заливки. Единственное, я поменял программатор на USBasp.

```shell
avr-gcc blink.c -o blink.elf -mmcu=atmega328p -DF_CPU=16000000UL -Os
avr-objcopy blink.elf -O ihex blink.hex
avrdude -c usbasp -p m328p -U flash:w:"blink.hex":a
```

Параметр `-DF_CPU=16000000UL` задаёт значение макроса `F_CPU` — тактовую частоту процессора в герцах. Она используется в том числе для расчёта задержек в `_delay_ms()`. Саму тактовую частоту микроконтроллера этот параметр не меняет.

## Справочники по AVR

- [AVR Cheat Sheet на GitHub](https://github.com/amirbawab/AVR-cheat-sheet)
- [Набор команд AVR](https://en.wikipedia.org/wiki/Atmel_AVR_instruction_set)
- [Справочник по ассемблеру AVR](http://www.gaw.ru/html.cgi/txt/doc/micros/avr/asm/start.htm)

## Программирование AVR на C

- [Уроки программирования AVR](https://narodstream.ru/programmirovanie-mk-avr/)
- [AVR под Linux на ассемблере и C](https://ph0en1x.net/67-avr-microcontrollers-programming-in-linux-with-assembler-and-c.html)

## MAX7219 и светодиодные матрицы

### Семисегментные индикаторы

- [Урок 28. SPI и драйвер MAX7219](https://narodstream.ru/avr-urok-28-spi-drajver-led-max7219/)
- [Пример кода на GitHub Gist](https://gist.github.com/adnbr/2352797)
- [Материал о MAX7219 в Дзене](https://dzen.ru/a/XydXNDaFGS4R-8n-)
- [Пример на AVR-Start](http://avr-start.ru/?p=3788)

### LED-матрицы

- [Бегущая строка на матрице 8×8 с MAX7219](https://embeddedthoughts.com/2016/04/19/scrolling-text-on-the-8x8-led-matrix-with-max7219-drivers/)

На самом деле основным и лучшим источником информации при работе с МК AVR является официальная документация.\
Просто не сразу понимаешь, как её читать, но после определённого момента полностью пересел на неё.

Даташит Atmel на ATmega328P — документ `7810D-AVR-01/15`. Найти его можно по запросу `ATmega328P 7810D datasheet pdf`.
