---
title: "Правило трёх и лишние копирования"
date: 2025-12-30
author: Eugene
tags: ['cpp', 'memory', 'move_semantics']
series: cpp-memory
summary: "Глубокое копирование массива, правило трёх и примеры copy elision в C++17."
---

## Правило трёх

[Пример на GitHub Gist — `rule_of_three.cpp`](https://gist.github.com/bakineugene/4d493b8ad4f3f189bcfb5247a43544b1/fe89feb342672363af412a5b3b430baa77eb6677#file-rule_of_three-cpp)

Итак, у нас есть класс для управления памятью с помощью паттерна RAII.

Однако сейчас он небезопасен для использования. При присваивании или использовании конструктора копирования произойдёт поверхностное копирование. Во второй объект просто будет скопирован тот же указатель на память. И при разрушении обоих объектов произойдёт двойное освобождение памяти.

```c++
SimpleArray<int> array(100);
SimpleArray<int> array_2{array};
```
или
```c++
SimpleArray<int> array(100);
SimpleArray<int> array_2;
array_2 = array;
```

В обоих случаях можно получить такую ошибку.

```shell
free(): double free detected in tcache 2
Aborted (core dumped)
```

По этой причине сформулировано [«правило трёх»](https://en.cppreference.com/w/cpp/language/rule_of_three.html) (на самом деле — правило пяти, но об этом позже).

Если определён деструктор, скорее всего, также нужно определить [конструктор копирования](https://en.cppreference.com/w/cpp/language/copy_constructor.html) и [оператор копирующего присваивания](https://en.cppreference.com/w/cpp/language/as_operator.html). Итого 3!

Копирование в нашем случае должно быть «глубоким», с выделением нового блока памяти и копированием всех данных.

```c++
    SimpleArray(const SimpleArray<T>& other):
        memory_{new T[other.size_]},
        size_{other.size_} {

        std::copy(other.memory_, other.memory_ + size_, memory_);
    }

    ~SimpleArray() {
        delete[] memory_;
    }

    SimpleArray& operator=(const SimpleArray<T>& other) {
        if (this == &other) {
            return *this;
        }

        T* memory_copy = new T[other.size_];
        std::copy(other.memory_, other.memory_ + other.size_, memory_copy);

        size_ = other.size_;
        delete[] memory_;
        memory_ = memory_copy;

        return *this;
    }
```

**Примечание.** Если при копировании элементов внутри `std::copy` оператор присваивания типа `T` выбросит исключение, то и в конструкторе копирования, и в операторе присваивания выделенный под копию массив утечёт. С `int` такой проблемы нет.

## Лишние копирования

[Пример на GitHub Gist — `copy_elision.cpp`](https://gist.github.com/bakineugene/4d493b8ad4f3f189bcfb5247a43544b1/fe89feb342672363af412a5b3b430baa77eb6677#file-copy_elision-cpp)

Теперь класс ведёт себя корректно при присваивании и копировании. Однако мы получаем лишние копирования в ситуациях, когда задействованы «временные» короткоживущие объекты.

Это должно было быть начало следующей части, но я подзастрял с демонстрацией лишних копирований. Оказалось, что добиться их не так просто из-за [copy elision](https://en.cppreference.com/w/cpp/language/copy_elision.html) — оптимизации, позволяющей избежать копирования.

Я хотел продемонстрировать лишнее копирование, добавив оператор `+`, объединяющий два массива, а также добавив логирование в конструктор копирования и оператор копирующего присваивания.

```cpp
    SimpleArray<T> operator+(const SimpleArray<T>& other) const {
        SimpleArray<T> result(size_ + other.size_);
        std::copy(memory_, memory_ + size_, result.memory_);
        std::copy(other.memory_, other.memory_ + other.size_, result.memory_ + size_);
        return result;
    }
```

А вот и место вызова.

```c++
    SimpleArray<int> array_4 = array_2 + array_3;
```

Однако в этом случае ни того, ни другого в логе нет.

Несмотря на знак `=`, здесь происходит инициализация `array_4`, так что оператор присваивания и не должен вызываться.

А куда делся вызов конструктора копирования? Здесь сработала NRVO (Named Return Value Optimization). Компилятор сконструировал локальный объект `result` из `operator+` сразу на месте `array_4`. При этом элементы двух исходных массивов по-прежнему копируются в `result` двумя вызовами `std::copy`.

```
In a return statement in a function with a class return type, when the operand is the name of a non-volatile object obj with automatic storage duration (other than a function parameter or a handler parameter), the copy-initialization of the result object can be omitted by constructing obj directly into the function call’s result object. This variant of copy elision is known as named return value optimization (NRVO).
```

При этом отдельно выделяется URVO — оптимизация для возвращения безымянного значения. Начиная с C++17 в таком случае отсутствие копирования гарантировано!

```
When a class object target is copy-initialized with a temporary class object obj that has not been bound to a reference, the copy-initialization can be omitted by constructing obj directly into target. This variant of copy elision is known as unnamed return value optimization (URVO). Since C++17, URVO is mandatory and no longer considered a form of copy elision;
```

Например, при возврате безымянного объекта того же типа.

```c++
    SimpleArray<int> array_6 = [](){ return SimpleArray<int>(100); }();
```

В C++17 это уже часть семантики `prvalue`. Выражение `SimpleArray<int>(100)` сразу инициализирует `array_6`. Отдельного временного объекта, который нужно было бы скопировать, здесь вообще не возникает. То же самое происходит и в такой цепочке выражений одного типа.

```c++
    SimpleArray<int> array_5(SimpleArray<int>(SimpleArray<int>(100)));
```

Наконец, удалось добиться копирования. В этой лямбде одновременно живут два локальных объекта, и в зависимости от условия возвращается то один, то другой.

```c++
    auto maybe_fun = [](bool what){
        auto temp1 = SimpleArray<int>(100);
        auto temp2 = SimpleArray<int>();
        if (what) return temp1;
        else return temp2;
    };

    cout << "create array_7" << endl;
    SimpleArray<int> array_7 = maybe_fun(true);
```

```
create array_4
create array_5
create array_6
create array_7
constructor copy
```

Вот наконец оно — лишнее копирование!
Для борьбы с ним и существует семантика перемещения.

## UPD. Как отключить NRVO

Оказывается, у GCC есть флаг [`-fno-elide-constructors`](https://gcc.gnu.org/onlinedocs/gcc/C_002b_002b-Dialect-Options.html#index-fno-elide-constructors). Одного `-O0` для отключения NRVO в этом примере недостаточно.

Чтобы повторить эксперимент, скачайте [`copy_elision.cpp`](https://gist.github.com/bakineugene/4d493b8ad4f3f189bcfb5247a43544b1/fe89feb342672363af412a5b3b430baa77eb6677#file-copy_elision-cpp) и соберите его тремя способами.

```bash
g++ -std=c++14 -O0 -fno-elide-constructors copy_elision.cpp -o cpp14-no-elide && ./cpp14-no-elide
g++ -std=c++17 -O0 -fno-elide-constructors copy_elision.cpp -o cpp17-no-elide && ./cpp17-no-elide
g++ -std=c++17 -O0 copy_elision.cpp -o cpp17 && ./cpp17
```

Сколько раз в логе появляется `constructor copy` при создании каждого массива (GCC 13.3, везде `-O0`).

| Массив | C++14 с `-fno-elide-constructors` | C++17 с `-fno-elide-constructors` | C++17 без флага |
|:---|---:|---:|---:|
| `array_4` | 2 | 1 | 0 |
| `array_5` | 2 | 0 | 0 |
| `array_6` | 2 | 0 | 0 |
| `array_7` | 4 | 1 | 1 |

На `array_4` видна разница. В C++14 с этим флагом сначала копируется `result` в возвращаемый объект, а потом возвращаемый объект в `array_4`. В C++17 второе копирование исчезает даже с флагом. А если разрешить NRVO, то в этой сборке исчезает и первое.
