---
title: "Диаграммы из текста — PlantUML, D2 и Mermaid"
date: 2025-08-24
author: Eugene
tags: ['documentation']
summary: "Связи классов и два сценария оформления заказа в PlantUML, D2 и Mermaid. Исходники и готовые диаграммы."
---

Некоторое время назад осознал полезность всяческих диаграмм и для их рисования использовал софт типа [draw.io](https://www.drawio.com/) и [LibreOffice Draw](https://www.libreoffice.org/discover/draw/).

Однако со временем понял, что мне важнее не графическая часть, а структурная. И наткнулся на решения, генерирующие диаграммы из кода.

| Инструмент | Язык реализации | Онлайн-редактор |
|---|---|---|
| [PlantUML](https://plantuml.com/ru/) | Java | [PlantUML Editor](https://editor.plantuml.com/uml/SoWkIImgAStDuNBAJrBGjLDmpCbCJbMmKiX8pSd9vt98pKi1IW80) |
| [D2](https://d2lang.com/) | Go | [D2 Playground](https://play.d2lang.com/) |
| [Mermaid](https://mermaid.js.org/) | JavaScript | [Mermaid Live Editor](https://mermaid.live/) |

Для генерации диаграмм Mermaid из командной строки есть [Mermaid CLI](https://github.com/mermaid-js/mermaid-cli).

Посмотрим, как во всех трёх вариантах изобразить [связи между классами](#classes) и [прохождение запроса через сервисы](#request). Для примера возьмём оформление заказа в интернет-магазине.

## Диаграмма классов {#classes}

Разобьём классы на две группы. В `Orders` попадут сам заказ (`Order`), позиция заказа (`OrderLine`) и сервис оформления заказов (`OrderService`). В `Inventory` пока будет один класс — `StockService`. Он отвечает за резервирование товара на складе.

Пунктирные стрелки показывают зависимости. `OrderService` вызывает `StockService` и создаёт `Order`.

А вот связь заказа с его позициями интереснее. Допустим, в корзине два одинаковых резистора и один конденсатор. Сколько в заказе позиций? Две. У первой `quantity` равно 2, у второй — 1.

Число позиций в заказе обозначим как `1..*` — хотя бы одна. Каждая позиция принадлежит ровно одному заказу и отдельно от него не существует. Такая связь называется **композицией**. Закрашенный ромб ставится со стороны целого, в нашем случае — заказа.

### PlantUML {#classes-plantuml}

Группы задаются через `package`. В записи `Order "1" *-- "1..*" OrderLine` звёздочка перед линией задаёт ромб, а звёздочка в кавычках означает, что верхнего ограничения на число позиций нет.

[![PlantUML. Классы Orders и Inventory. Заказ содержит одну или несколько позиций.](images/classes-plantuml.png){loading=lazy}](images/classes-plantuml.png){.photo title="Увеличить"}

<details>
<summary>Исходник на PlantUML</summary>

```plantuml
@startuml
package Orders {
  class OrderService {
    +create(items) : Order
  }
  class Order {
    +total() : int
  }
  class OrderLine {
    +String sku
    +int quantity
  }
  OrderService ..> Order : создаёт
  Order "1" *-- "1..*" OrderLine
}

package Inventory {
  class StockService {
    +reserve(items) : bool
  }
}
OrderService .right.> StockService : вызывает
@enduml
```

</details>

### D2 {#classes-d2}

Здесь классы вложены в контейнеры. Для связи между группами нужно указать полный путь к каждому классу. Форму концов линии можно настроить отдельно. У `Order` рисуем закрашенный ромб, у `OrderLine` оставляем только подпись.

[![D2. Классы Orders и Inventory. Заказ содержит одну или несколько позиций.](images/classes-d2.png){loading=lazy}](images/classes-d2.png){.photo title="Увеличить"}

<details>
<summary>Исходник на D2</summary>

```d2
Orders: {
  OrderService: {
    shape: class
    +create(items): Order
  }
  Order: {
    shape: class
    +total(): int
  }
  OrderLine: {
    shape: class
    +sku: String
    +quantity: int
  }
  OrderService -> Order: создаёт {style.stroke-dash: 4; style.font-size: 19}
  Order <-> OrderLine: {
    source-arrowhead: 1 {
      shape: diamond
      style.filled: true
    }
    target-arrowhead: 1..* {shape: none}
  }
}
Inventory: {
  StockService: {
    shape: class
    +reserve(items): bool
  }
}
Orders.OrderService -> Inventory.StockService: вызывает {
  style.stroke-dash: 4; style.font-size: 19
}
```

</details>

### Mermaid {#classes-mermaid}

В Mermaid классы группируются с помощью `namespace`. А строку с композицией можно целиком скопировать из примера на PlantUML.

[![Mermaid. Классы Orders и Inventory. Заказ содержит одну или несколько позиций.](images/classes-mermaid.png){loading=lazy}](images/classes-mermaid.png){.photo title="Увеличить"}

<details>
<summary>Исходник на Mermaid</summary>

```mermaid
classDiagram
namespace Orders {
  class OrderService {
    +create(items) Order
  }
  class Order {
    +total() int
  }
  class OrderLine {
    +String sku
    +int quantity
  }
}
namespace Inventory {
  class StockService {
    +reserve(items) bool
  }
}
OrderService ..> Order : создаёт
Order "1" *-- "1..*" OrderLine
OrderService ..> StockService : вызывает
```

</details>

## Диаграмма последовательности {#request}

Что произойдёт, если два покупателя одновременно захотят купить последний конденсатор?

Клиент отправляет `POST /orders`. Прежде чем создавать заказ, `OrderService` просит `StockService` зарезервировать все позиции. Допустим, склад резервирует либо весь список сразу, либо ничего.

- Первому покупателю конденсатора хватило. Склад вернул `true`, сервис создал заказ и ответил `201 Created`.
- Второму конденсатора уже не хватило. Склад вернул `false`, заказ не создали. В нашем примере клиент получит `409 Conflict`.

На каждой диаграмме показан **один запрос**. Читать её нужно сверху вниз, выбрав одну из двух веток.

### PlantUML {#request-plantuml}

Ветки задаются через `alt` и `else`. Стрелка от `OrderService` к самому себе показывает, где создаётся заказ.

[![PlantUML. Запрос от клиента к OrderService и StockService с ответом 201 или 409.](images/request-plantuml.png){loading=lazy}](images/request-plantuml.png){.photo title="Увеличить"}

<details>
<summary>Исходник на PlantUML</summary>

```plantuml
@startuml
participant Клиент
participant OrderService
participant StockService

Клиент -> OrderService : POST /orders
OrderService -> StockService : reserve(items)
alt Товара хватает
  StockService --> OrderService : true
  OrderService -> OrderService : Создать заказ
  OrderService --> Клиент : 201 Created
else Товара не хватает
  StockService --> OrderService : false
  OrderService --> Клиент : 409 Conflict
end
@enduml
```

</details>

### D2 {#request-d2}

В [D2](https://d2lang.com/tour/sequence-diagrams/#branches) обе ветки помещаются в группу с параметром `branched: true`. Если добавить `numbered: true`, шаги внутри веток получат номера `3a`, `4a`, `5a` в первой ветке и `3b`, `4b` во второй.

[![D2. Запрос от клиента к OrderService и StockService с ответом 201 или 409.](images/request-d2.png){loading=lazy}](images/request-d2.png){.photo title="Увеличить"}

<details>
<summary>Исходник на D2</summary>

```d2
layout: sequence
Клиент
OrderService
StockService

Клиент -> OrderService: POST /orders
OrderService -> StockService: reserve(items)
result: Резервирование {
  shape: edge-group {branched: true; numbered: true}
  ok: Товара хватает {
    StockService -> OrderService: true {style.stroke-dash: 3}
    OrderService -> OrderService: Создать заказ
    OrderService -> Клиент: 201 Created {style.stroke-dash: 3}
  }
  fail: Товара не хватает {
    StockService -> OrderService: false {style.stroke-dash: 3}
    OrderService -> Клиент: 409 Conflict {style.stroke-dash: 3}
  }
}
```

</details>

### Mermaid {#request-mermaid}

Как и в PlantUML, здесь есть `alt`, `else` и `end`. А вот стрелка с наконечником записывается как `->>`, для ответа пунктиром — `-->>`.

[![Mermaid. Запрос от клиента к OrderService и StockService с ответом 201 или 409.](images/request-mermaid.png){loading=lazy}](images/request-mermaid.png){.photo title="Увеличить"}

<details>
<summary>Исходник на Mermaid</summary>

```mermaid
sequenceDiagram
participant Клиент
participant OrderService
participant StockService

Клиент->>OrderService: POST /orders
OrderService->>StockService: reserve(items)
alt Товара хватает
  StockService-->>OrderService: true
  OrderService->>OrderService: Создать заказ
  OrderService-->>Клиент: 201 Created
else Товара не хватает
  StockService-->>OrderService: false
  OrderService-->>Клиент: 409 Conflict
end
```

</details>

Диаграммы сгенерированы в PlantUML 1.2025.10, D2 0.12.2 и Mermaid 11.17.2.

<script src="/photos.js" defer></script>
