---
title: "Правило трёх и лишние копирования"
date: 2025-12-30
author: Eugene
tags: ['cpp', 'memory', 'move_semantics']
series: cpp-memory
summary: "Глубокое копирование массива, правило трёх и примеры copy elision в C++17."
---

## Правило трёх

[Gist](https://gist.github.com/bakineugene/4d493b8ad4f3f189bcfb5247a43544b1/8557ce0d466cac525a28e26a66cae34a78a650a6)

Итак, у нас есть класс для управления памятью с помощью RAII паттерна.

Однако сейчас он небезопасен для использования. При присваивании или использовании конструктора копирования произойдет поверхностное копирование: во второй объект просто будет скопирован тот же указатель на память. И при разрушении обоих объектов произойдет двойное освобождение памяти.

```cpp
SimpleArray<int> array(100);
SimpleArray<int> array_2{array};
```

или

```cpp
SimpleArray<int> array(100);
SimpleArray<int> array_2;
array_2 = array;
```

Двойное освобождение памяти приводит к неопределённому поведению. Пример сообщения об ошибке

```text
free(): double free detected in tcache 2
Aborted (core dumped)
```

По этой причине сформулировано "правило трех" (на самом деле - правило пяти, но об этом позже).
[rule_of_three](https://en.cppreference.com/w/cpp/language/rule_of_three.html)

Если определен деструктор - скорее всего, также нужно определить конструктор копирования ([copy_constructor](https://en.cppreference.com/w/cpp/language/copy_constructor.html)) и оператор копирования ([as_operator](https://en.cppreference.com/w/cpp/language/as_operator.html)). Итого 3!
Копирование в таких классах должно быть "глубоким", с выделением нового блока памяти и копированием всех данных.

```cpp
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

## Лишние копирования

Теперь класс ведет себя корректно при присваивании и копировании. Однако мы получаем лишние копирования в ситуациях, когда задействованы "временные" короткоживущие объекты.

Я подзастрял с демонстрацией лишних копирований. Оказалось, что добиться их не так просто из-за оптимизаций, избегающих копирования - copy elision ([copy_elision](https://en.cppreference.com/w/cpp/language/copy_elision.html))

Я хотел продемонстрировать лишнее копирование, добавив оператор `+`, объединяющий два массива, а также добавив логирование в конструктор копирования и оператор копирующего присваивания:

```cpp
SimpleArray<T> operator+(const SimpleArray<T>& other) const {
    SimpleArray<T> result(size_ + other.size_);
    std::copy(memory_, memory_ + size_, result.memory_);
    std::copy(other.memory_, other.memory_ + other.size_, result.memory_ + size_);
    return result;
}
```

Место вызова

```cpp
SimpleArray<int> array_4 = array_2 + array_3;
```

В этом примере компилятор применил NRVO (Named Return Value Optimization). Объект `result` конструируется сразу в памяти, зарезервированной для результата вызова.

В C++17 в следующих примерах с безымянными объектами того же типа промежуточные копии не создаются.

```cpp
SimpleArray<int> array_5(SimpleArray<int>(SimpleArray<int>(100)));
SimpleArray<int> array_6 = [](){ return SimpleArray<int>(100); }();
```

Наконец, удалось добиться копирования в примере с двумя локальными массивами.

```cpp
auto maybe_fun = [](bool what){
    auto temp1 = SimpleArray<int>(100);
    auto temp2 = SimpleArray<int>();
    if (what) return temp1;
    else return temp2;
};

cout << "create array_7" << endl;
SimpleArray<int> array_7 = maybe_fun(true);
```

```text
create array_4
create array_5
create array_6
create array_7
constructor copy
```

Вот наконец оно - лишнее копирование!
Для борьбы с ним и существует семантика перемещения.
