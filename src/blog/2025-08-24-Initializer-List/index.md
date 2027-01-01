---
title: "Списки инициализации полей класса в C++"
date: 2025-08-24
author: Eugene
tags: ['cpp']
summary: "Чем инициализация поля отличается от присваивания в теле конструктора и что меняет const."
---

*15:07*  
Рубрика TIL

В процессе изучения c++. Интересный синтаксис инициализации полей класса.

При подходе "в лоб" поле a будет проинициализировано дважды. Перед конструктором и в самом конструкторе

```c++
#include <iostream>

class Example2 {
public:
    Example2() {
        std::cout << "Example2" << std::endl;
    }
};

class Example {
    Example2 a;

public:
    Example(Example2 value) {
        a = value; // Regular assignment
    }
};

int main() {
    Example example{Example2()};
}
```

```shell
$ g++ init.cpp && ./a.out 
Example2
Example2
```

А если объявить поле константным - и вовсе не скомпилируется.

```
$ g++ init.cpp && ./a.out 
init.cpp: In constructor ‘Example::Example(Example2)’:
init.cpp:15:13: error: passing ‘const Example2’ as ‘this’ argument discards qualifiers [-fpermissive]
   15 |         a = value; // Regular assignment
      |             ^~~~~
init.cpp:3:7: note:   in call to ‘constexpr Example2& Example2::operator=(const Example2&)’
    3 | class Example2 {
      |       ^~~~~~~~
```

И на помощь приходят списки инициализации - инструкция как инициализировать поля до вызова конструктора.
Присвоение в конструкторе уже не нужно.
[https://cppscripts.com/cpp-initializer-list](https://cppscripts.com/cpp-initializer-list)

```c
class Example {
    const Example2 a;

public:
    Example(Example2 value): a(value) {
    }
};
```

#cpp