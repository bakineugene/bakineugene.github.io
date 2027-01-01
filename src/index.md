---
pagetitle: Евгений Бакин — блог о программировании и электронике
lang: ru
---

::: {.intro}
# Евгений Бакин

Backend-разработчик в Яндексе.

Заметки о C++, микроконтроллерах и электронике. От первой мигалки на STM32 до поилки для кота.
:::

::: {.directory}
::: {#series}
## Серии

- [ATtiny13A на практике](series/attiny13a.html)
- [STM32 с нуля](series/stm32.html)
- [Прерывания в STM32](series/stm32-interrupts.html)
- [Управление памятью в C++](series/cpp-memory.html)
:::

::: {#projects}
## Проекты

- [Тетрис на AVR](projects/tetris-avr.html)
- [Новогодняя гирлянда](projects/garland.html)
:::

::: {#articles}
## Статьи об ATtiny13A

[Распиновка](attiny13a/index.html) · [Timer0](attiny13a/timer.html) · [ШИМ](attiny13a/pwm.html)
:::
:::

<!-- BLOG_POSTS_START -->
## Блог {#blog-posts}

- [21 марта 2026]{.post-date} [Работа, работа, работа](blog/2026-03-21-Work_work_work/index.html){.post-title} Незапланированная смена проекта на работе, переход с ATtiny13A на ATmega328P и первая практика пайки SMD-компонентов. [[работа]{.tag} [attiny13a]{.tag} [smd]{.tag} [пайка]{.tag} [эксперименты]{.tag} [atmega]{.tag} [avr]{.tag}]{.post-tags}
- [28 февраля 2026]{.post-date} [Не все жала 900M-T одинаковы](blog/2026-02-28-Til_У_Моего_Паяльника_Диаметр_Нагревателя_3/index.html){.post-title} Под одной маркировкой продаются жала с разным внутренним диаметром. Размеры жала и нагревателя на примере одного паяльника. [[пайка]{.tag}]{.post-tags}
- [27 февраля 2026]{.post-date} [Поилка для кота](blog/2026-02-27-pet-fountain/index.html){.post-title} От идеи до имплементации таймера для котопоилки [[electronics]{.tag} [transistor]{.tag} [timers]{.tag}]{.post-tags}
- [23 февраля 2026]{.post-date} [Продление жизни старому ноутбуку](blog/2026-02-23-Продление_Жизни_Старому_Ноутбуку_Зачем_То_Полез/index.html){.post-title} Два винта на экране, десяток попыток собрать ноутбук обратно и рассыпающийся пластик. [[repair]{.tag}]{.post-tags}
- [19 февраля 2026]{.post-date} [Программист против физики](blog/2026-02-19-Мысли_Вслух/index.html){.post-title} Почему при запуске мотора перезагружался микроконтроллер и как на работу схемы повлияли диод, фильтры и конденсаторы. [[мысли_вслух]{.tag} [electronics]{.tag} [pwm]{.tag} [filters]{.tag}]{.post-tags}
- [16 февраля 2026]{.post-date} [ШИМ на AVR. Fast PWM и Phase Correct PWM](blog/2026-02-16-Avr/index.html){.post-title} Сравнение режимов Fast PWM и Phase Correct PWM на видео. [[attiny13a]{.tag} [avr]{.tag} [pwm]{.tag} [timers]{.tag}]{.post-tags}
- [13 февраля 2026]{.post-date} [Шпаргалка по GDB](blog/2026-02-13-Gdb/index.html){.post-title} Как запустить программу под отладчиком, подключиться к процессу, поставить условную точку останова и отследить изменение переменной. [[cheatsheet]{.tag} [gdb]{.tag}]{.post-tags}
- [08 февраля 2026]{.post-date} [Знакомство с STM32 Nucleo](blog/2026-02-08-Stm32/index.html){.post-title} Первые впечатления после Blue Pill. Встроенный программатор ST-LINK и сравнение схем подключения светодиода на Nucleo и Arduino Uno. [[nucleo]{.tag} [stm32]{.tag}]{.post-tags}
- [07 февраля 2026]{.post-date} [std::weak_ptr и время жизни объекта](blog/2026-02-07-Cpp/index.html){.post-title} Метод lock(), сохранение адреса элемента массива и время жизни блока управления при использовании make_shared. [[cpp]{.tag} [memory]{.tag} [shared_ptr]{.tag} [smart_pointers]{.tag} [weak_ptr]{.tag}]{.post-tags}
- [31 января 2026]{.post-date} [АЦП и клавиатура на делителях напряжения](blog/2026-01-31-Adc/index.html){.post-title} Подключение нескольких кнопок к одному входу АЦП ATtiny13A. Управление ШИМ с индикацией на WS2812B. [[adc]{.tag} [attiny13a]{.tag} [pwm]{.tag} [ws2812b]{.tag} [avr]{.tag}]{.post-tags}
- [28 января 2026]{.post-date} [Счётчик и таймер Timer0 в ATtiny13A](blog/2026-01-28-Timers/index.html){.post-title} Тактирование, события счётчика, предделитель и реализация delay через прерывания. [[timers]{.tag} [avr]{.tag} [attiny13a]{.tag}]{.post-tags}
- [24 января 2026]{.post-date} [Кто владеет объектом? unique_ptr и shared_ptr](blog/2026-01-24-Cpp/index.html){.post-title} Интерфейс unique_ptr и shared_ptr, подсчёт ссылок и указатели на отдельные элементы общего массива. [[cpp]{.tag} [memory]{.tag} [move_semantics]{.tag} [shared_ptr]{.tag} [smart_pointers]{.tag} [unique_ptr]{.tag}]{.post-tags}
- [20 января 2026]{.post-date} [Работа с EEPROM через AVR-libc](blog/2026-01-20-Avr/index.html){.post-title} Короткое нажатие меняет цветовой режим гирлянды, длинное сохраняет его в EEPROM. [[attiny13a]{.tag} [avr]{.tag} [avrlibc]{.tag} [eeprom]{.tag}]{.post-tags}
- [19 января 2026]{.post-date} [EEPROM в ATtiny13A](blog/2026-01-19-Eeprom/index.html){.post-title} Чем EEPROM отличается от флеш-памяти и зачем при записи настроек гирлянды следить за напряжением питания. [[attiny13a]{.tag} [eeprom]{.tag} [avr]{.tag}]{.post-tags}
- [11 января 2026]{.post-date} [Два примера прерываний на STM32 — SysTick и EXTI](blog/2026-01-11-Stm32/index.html){.post-title} Настройка SysTick на одну миллисекунду, выбор порта в AFIO и обработка прерывания EXTI на PB9. [[stm32]{.tag} [interrupts]{.tag} [systick]{.tag} [exti]{.tag} [cmsis]{.tag}]{.post-tags}
- [08 января 2026]{.post-date} [Исключения, прерывания и NVIC в STM32](blog/2026-01-08-Interrupts/index.html){.post-title} Системные исключения и внешние прерывания Cortex-M3, таблица векторов, состояния и регистры NVIC. [[stm32]{.tag} [interrupts]{.tag} [nvic]{.tag} [cmsis]{.tag}]{.post-tags}
- [06 января 2026]{.post-date} [Семантика перемещения на примере SimpleArray](blog/2026-01-06-Cpp/index.html){.post-title} Семантика перемещения, правило пяти и передача буфера между экземплярами SimpleArray. [[cpp]{.tag} [memory]{.tag} [move_semantics]{.tag}]{.post-tags}
- [02 января 2026]{.post-date} [Переключение цветовых режимов гирлянды](blog/2026-01-02-Attiny/index.html){.post-title} Демонстрация гирлянды и переключение девяти цветовых режимов одной кнопкой. [[attiny13a]{.tag} [avr]{.tag}]{.post-tags}
- [30 декабря 2025]{.post-date} [Правило трёх и лишние копирования](blog/2025-12-30-Cpp/index.html){.post-title} Глубокое копирование массива, правило трёх и примеры copy elision в C++17. [[cpp]{.tag} [memory]{.tag} [move_semantics]{.tag}]{.post-tags}
- [29 декабря 2025]{.post-date} [От new и delete к RAII](blog/2025-12-29-Cpp/index.html){.post-title} Выделение и освобождение памяти, конструкторы и деструкторы. Пример RAII с исключением. [[cpp]{.tag} [memory]{.tag} [raii]{.tag}]{.post-tags}
- [20 декабря 2025]{.post-date} [Прерывания на AVR и подавление дребезга кнопки](blog/2025-12-20-Interrupts/index.html){.post-title} Как переключать светодиод по нажатию кнопки и отсекать повторные срабатывания с помощью таймера. [[attiny13a]{.tag} [avr]{.tag} [interrupts]{.tag}]{.post-tags}
- [19 декабря 2025]{.post-date} [Как я менял кнопку в зубной щётке Oral-B](blog/2025-12-19-Repair/index.html){.post-title} Замена тактовой кнопки и восстановление дорожки в зубной щётке Oral-B. [[repair]{.tag}]{.post-tags}
- [14 декабря 2025]{.post-date} [Первые огоньки на WS2812](blog/2025-12-14-WS2812/index.html){.post-title} Гирлянда на WS2812, библиотека tinyLED, замеры мощности и выбор ATtiny13A для прошивки в 330 байт. [[ws2812]{.tag} [avr]{.tag} [atmega]{.tag} [attiny13a]{.tag}]{.post-tags}
- [14 декабря 2025]{.post-date} [Перенос мигалки с STM32F1 на G0](blog/2025-12-14-Stm32/index.html){.post-title} Попытка перенести проект с F1 на G0 заменой репозиториев HAL и CMSIS. [[stm32]{.tag} [hal]{.tag} [cmsis]{.tag} [cubemx]{.tag} [stm32g0]{.tag}]{.post-tags}
- [12 декабря 2025]{.post-date} [Почему после CubeMX прошивка загружалась только с Reset](blog/2025-12-12-Stm32/index.html){.post-title} Генерация проекта в CubeMX, настройки отладки и сравнение размеров прошивок HAL, SPL и CMSIS с -Og. [[stm32]{.tag} [cubemx]{.tag} [hal]{.tag} [ll]{.tag} [spl]{.tag} [cmsis]{.tag}]{.post-tags}
- [08 декабря 2025]{.post-date} [Мигалка на SPL и где искать документацию](blog/2025-12-08-Stm32/index.html){.post-title} Standard Peripheral Library для STM32F1. Модули GPIO и RCC, размер прошивки и частота тактирования. [[stm32]{.tag} [spl]{.tag} [cmsis]{.tag} [gpio]{.tag}]{.post-tags}
- [04 декабря 2025]{.post-date} [SourceCraft и подключение моделей в VS Code](blog/2025-12-04-Ai/index.html){.post-title} Как подключить к расширению Code Assistant модель из SourceCraft или Yandex Cloud. [[ai]{.tag}]{.post-tags}
- [06 ноября 2025]{.post-date} [Мигалка на STM32F1 с CMSIS](blog/2025-11-06-Cmsis/index.html){.post-title} CMSIS для STM32F1, структуры регистров, битовые маски и ошибка линкера при сборке мигалки. [[stm32]{.tag} [cmsis]{.tag} [stm32f103]{.tag}]{.post-tags}
- [04 ноября 2025]{.post-date} [Создание объектов в C++ и emplace_back](blog/2025-11-04-Cpp/index.html){.post-title} Что происходит при объявлении переменной на стеке и как создать объект прямо в векторе. [[cpp]{.tag}]{.post-tags}
- [19 октября 2025]{.post-date} [Как зажечь светодиод на STM32 через регистры](blog/2025-10-19-STM32-GPIO/index.html){.post-title} Карта памяти STM32F103C6, тактирование GPIOC и настройка PC13 через регистры. [[stm32]{.tag} [stm32f103]{.tag} [gpio]{.tag} [rcc]{.tag} [linux]{.tag}]{.post-tags}
- [18 октября 2025]{.post-date} [Первый модуль C++ и мой тренер для йоги на Qt](blog/2025-10-18-Cpp/index.html){.post-title} Первый модуль курса C++, работа с Qt, таймером и аудиоплеером в приложении для йоги. [[cpp]{.tag} [qt]{.tag} [yoga]{.tag}]{.post-tags}
- [15 сентября 2025]{.post-date} [Системный буфер обмена в Vim](blog/2025-09-15-Vim/index.html){.post-title} Поддержка буфера обмена в vim-gtk3 и копирование текста из терминала. [[vim]{.tag}]{.post-tags}
- [15 сентября 2025]{.post-date} [Неявные преобразования типов и explicit в C++](blog/2025-09-15-Cpp/index.html){.post-title} Преобразования в обе стороны на примере конструктора и оператора преобразования в int. [[cpp]{.tag}]{.post-tags}
- [10 сентября 2025]{.post-date} [Обратная связь в стабилизаторе напряжения](blog/2025-09-10-Electronics/index.html){.post-title} Как операционный усилитель сравнивает напряжения на входах и управляет транзистором. [[electronics]{.tag} [opamp]{.tag}]{.post-tags}
- [24 августа 2025]{.post-date} [Списки инициализации полей класса в C++](blog/2025-08-24-Initializer-List/index.html){.post-title} Чем инициализация поля отличается от присваивания в теле конструктора и что меняет const. [[cpp]{.tag}]{.post-tags}
- [24 августа 2025]{.post-date} [Диаграммы из текста — PlantUML, D2 и Mermaid](blog/2025-08-24-Documentation/index.html){.post-title} Связи классов и два сценария оформления заказа в PlantUML, D2 и Mermaid. Исходники и готовые диаграммы. [[documentation]{.tag}]{.post-tags}
- [16 августа 2025]{.post-date} [Земляные петли и рябь на мониторе](blog/2025-08-16-Ground_Loop/index.html){.post-title} Поиски причины ряби на старом мониторе, подключённом к ноутбуку через переходник HDMI–VGA. [[ground_loop]{.tag} [electronics]{.tag}]{.post-tags}
- [27 июля 2025]{.post-date} [Переход на PrusaSlicer и печать крепления для MAX7219](blog/2025-07-26-Tetris_C/index.html){.post-title} Переход с Slic3r на PrusaSlicer и примерка крепления для платы MAX7219. [[3dprinting]{.tag} [openscad]{.tag} [tetris_c]{.tag}]{.post-tags}
- [19 июля 2025]{.post-date} [Тетрис на AVR. Границы игрового поля](blog/2025-07-19-Tetris_C/index.html){.post-title} Вращение у стен, предпросмотр следующей фигуры и границы игрового поля в версиях для AVR и SDL2. [[tetris_c]{.tag} [avr]{.tag}]{.post-tags}
- [16 июля 2025]{.post-date} [Линейный стабилизатор на PNP-транзисторе](blog/2025-07-16-Эти_Ребята_Пали_Смертью_Храбрых_Чтобы_Я/index.html){.post-title} Линейный стабилизатор напряжения на транзисторе 2N5401 и стабилитроне. Принцип работы, расчёт выходного напряжения и сравнение результатов моделирования в EasyEDA с показаниями осциллографа. [[electronics]{.tag} [transistor]{.tag}]{.post-tags}
- [02 июля 2025]{.post-date} [Воспроизведение звука на AVR](blog/2025-07-02-AVR_Sound/index.html){.post-title} Что осталось от звона ложки о чашку после снижения частоты дискретизации и как воспроизвести запись с помощью двух таймеров. [[avr]{.tag} [sound]{.tag}]{.post-tags}
- [12 июня 2025]{.post-date} [MAX7219. Управление цепочкой светодиодных матриц](blog/2025-06-12-max7219/index.html){.post-title} Как передавать команды по цепочке MAX7219 и обновлять сразу несколько светодиодных матриц. [[avr]{.tag} [max7219]{.tag} [tetris_c]{.tag}]{.post-tags}
- [08 июня 2025]{.post-date} [AVR под Linux. Сборка и прошивка](blog/2025-06-08-Tetris_C/index.html){.post-title} Установка инструментов для разработки под AVR, сборка «мигалки» на C и прошивка ATmega328P через USBasp. Подборка материалов по AVR и MAX7219. [[avr]{.tag} [max7219]{.tag} [linux]{.tag} [atmega]{.tag} [tetris_c]{.tag}]{.post-tags}
- [01 июня 2025]{.post-date} [Моделирование фильтров в EasyEDA](blog/2025-06-01-EasyEDA-Filters/index.html){.post-title} Сравнение RC-, LC-, Т- и П-образных фильтров в EasyEDA. Влияние нагрузки и внутреннего сопротивления источника на работу фильтра. [[cad]{.tag} [electronics]{.tag} [simulation]{.tag} [filters]{.tag}]{.post-tags}
- [30 мая 2025]{.post-date} [Сглаживание ШИМ-сигнала с помощью RC-фильтра](blog/2025-05-30-Frequency-Filters/index.html){.post-title} Эксперимент с подбором сопротивления RC-фильтра. Как уменьшить пульсации выходного напряжения и сохранить скорость реакции на изменение коэффициента заполнения ШИМ. [[electronics]{.tag} [filters]{.tag} [pwm]{.tag}]{.post-tags}
- [18 мая 2025]{.post-date} [Тетрис на C и SDL2. Первый прототип](blog/2025-05-18-Tetris_C/index.html){.post-title} Первый прототип Тетриса на компьютере и планы по переносу игры на микроконтроллер с экраном из шести светодиодных матриц. [[tetris_c]{.tag}]{.post-tags}

<!-- BLOG_POSTS_END -->

[К началу страницы](#top)

<script src="tags.js" defer></script>
