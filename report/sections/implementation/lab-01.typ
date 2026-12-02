#import "@local/poly-report:0.1.1": *

== Лабораторная работа № 1
=== Задача
В ходе лабораторной работы необходимо:

+ создать представление, содержащее результат группировки данных с двумя
  агрегатными функциями #text(fill: rgb("#2938B0"), raw("COUNT", lang: "sql"))\;

+ составить простой запрос к созданному представлению с условием
  #raw(lang:"sql", "WHERE")\;

+ составить запрос, в котором представление используется совместно с
  операциями соединения #raw(lang:"sql", "JOIN").

=== Создание представления
Необходимо создать представление, которое для каждого начертания хранит
число поддерживаемых форматов и количество градаций насыщенности.

Одно начертание может храниться в таблице #raw(lang:"text", "Typeface")
в нескольких форматах и градациях насыщенности. Чтобы не выполнять
одинаковый подсчёт в каждом запросе, создаётся отдельное представление.

В нём для каждого начертания хранятся название, идентификатор гарнитуры,
число форматов и число градаций насыщенности. Определение представления
приведено в листинге~#ref(<lst:create-view>, supplement: none).

В формулах используются обозначения: $T$~--- таблица
#raw(lang:"text", "Typeface"), $F$~--- таблица
#raw(lang:"text", "Format"), $W$~--- таблица
#raw(lang:"text", "Weight"), #text(style: "italic")[FF]~--- таблица
#raw(lang:"text", "Font_family"), $C$~--- таблица
#raw(lang:"text", "Category"), $V$~--- созданное представление. Символ
$⋈_k$ обозначает соединение по полю $k$, $sigma$~--- выборку, $pi$~---
проекцию, $gamma$~--- группировку с агрегированием,
$rho$ – переименование атрибутов,
$op("top")_n^K$ – выбор первых $n$ записей
после сортировки по ключам $K$.

Стрелки $arrow.t$ и $arrow.b$ обозначают
сортировку по возрастанию и убыванию соответственно.
#code-listing(read("../../../practice-01/src/create.sql"), [Создание представления], lang: "sql") <lst:create-view>

Агрегатная функция #text(fill: rgb("#2938B0"), raw("COUNT(DISTINCT ...)", lang: "sql")) подсчитывает
количество различных значений. Поэтому повторяющиеся форматы и градации
насыщенности учитываются только один раз. Для получения фактических
форматов и градаций насыщенности таблица #raw(lang:"text", "Typeface")
соединяется с таблицами #raw(lang:"text", "Format") и
#raw(lang:"text", "Weight").

Создание представления описывается формулой

#align(center)[
  #text(size: 12pt)[
$
  V = limits(rho)_("name" arrow.r "typeface_name")
  (
    limits(gamma)_(
      #math.vec(
        delim: none,
        align: left,
        $"T.id_font_family, T.name;"$,
        $op("count_distinct")("F.id_format")
          arrow.r "format_count,"$,
        $op("count_distinct")("W.id_weight")
          arrow.r "weight_count"$
      )
    )
    ((T ⋈_"id_format" F) ⋈_"id_weight" W)
  ).
$  ]
]

=== Проверка представления
#emph[Текст запроса:] Вывести первые десять начертаний из созданного
представления вместе с числом поддерживаемых форматов и градаций
насыщенности.

Запрос приведён в листинге~#ref(<lst:query-01>, supplement: none).

#code-listing(read("../../../practice-01/src/query-01.sql"), [Проверка содержимого представления], lang: "sql") <lst:query-01>

Реляционная формула имеет вид

#align(center)[
$
  R_1 = op("top")_10^(vec(
    delim: #none,
    align: #left,
    "id_font_family" arrow.t,
    "typeface_name" arrow.t
  ))(V).
$
]

Планы выполнения запросов получены командой #raw(lang: "sql", "EXPLAIN")
и визуализированы с помощью сервиса Dalibo Explain [7, 8]. План и результат
первого запроса показаны на рисунках~#ref(<fig:query-01-plan>, supplement: none)
и~#ref(<fig:query-01-result>, supplement: none).

#image-figure(image("../../img/pr-01-query-01-plan.png", width: 85%), [План выполнения запроса 1]) <fig:query-01-plan>

PostgreSQL читает таблицы #raw(lang:"text", "Typeface"),
#raw(lang:"text", "Format") и #raw(lang:"text", "Weight"), затем
соединяет их по полям #raw(lang:"sql", "id_format") и
#raw(lang:"sql", "id_weight"). Полученные строки сортируются по полям
группировки, после чего узел #raw(lang:"text", "GroupAggregate")
рассчитывает количество различных форматов и градаций насыщенности
каждого начертания.

#image-figure(image("../../img/pr-01-query-01-result.png", width: 80%), [Результат выполнения запроса 1]) <fig:query-01-result>

#pagebreak()

=== Запрос с условием
#emph[Текст запроса:] Найти число начертаний, у которых количество
поддерживаемых форматов больше $A$.

В запросе значение $A$ принято равным 2. Сначала условие
#raw(lang:"sql", "format_count > 2") оставляет подходящие начертания,
затем #text(fill: rgb("#2938B0"), raw("COUNT", lang: "sql")) подсчитывает их. Запрос приведён в
листинге~#ref(<lst:query-02>, supplement: none).

#code-listing(read("../../../practice-01/src/query-02.sql"), [Подсчёт начертаний с числом форматов больше $A$], lang: "sql") <lst:query-02>

Запрос описывается формулой

#align(center)[
  $
  R_2 = limits(gamma)_(
    op("count")("id_font_family") arrow.r "count"
  )(
    sigma_("format_count" > A)(V)
  ), quad A = 2.
$
]

План и результат выполнения показаны на рисунках~#ref(<fig:query-02-plan>, supplement: none)
и~#ref(<fig:query-02-result>, supplement: none).

#image-figure(image("../../img/pr-01-query-02-plan.png", width: 80%), [План выполнения запроса 2]) <fig:query-02-plan>

Сначала PostgreSQL соединяет таблицу начертаний с таблицами форматов и
насыщенностей, после чего вычисляет строки представления с помощью
сортировки и #raw(lang:"text", "GroupAggregate"). Во время агрегирования
отбрасываются начертания, у которых число форматов не больше $A$. Затем
узел #raw(lang:"text", "Aggregate") подсчитывает оставшиеся строки.

#image-figure(image("../../img/pr-01-query-02-result.png", width: 70%), [Результат выполнения запроса 2]) <fig:query-02-result>

Условию соответствует 39 начертаний.

=== Охват форматов по категориям
#emph[Текст запроса:] Найти пять категорий с наибольшим суммарным
охватом поддерживаемых форматов.

Представление содержит идентификатор гарнитуры, поэтому его можно
соединить с таблицами #raw(lang:"text", "Font_family") и
#raw(lang:"text", "Category"). После соединения значения
#raw(lang:"sql", "format_count") суммируются отдельно для каждой
категории. Запрос приведён в листинге~#ref(<lst:query-03>, supplement: none).

#code-listing(read("../../../practice-01/src/query-03.sql"), [Первые пять категорий по охвату поддерживаемых форматов], lang: "sql") <lst:query-03>

Агрегирование по категориям и выбор первых пяти строк описываются
формулой

#align(center)[
  #text(size: 12pt)[
    $
  R_3 = op("top")_5^(vec(
    delim: #none,
    align: #left,
    "format_count" arrow.b,
    "name" arrow.t
  ))(
    limits(gamma)_(vec(
      delim: #none,
      align: #left,
      "C.id_category, C.name;",
      op("sum")("V.format_count") arrow.r "format_count"
    ))(
      (V ⋈_"id_font_family" "FF") ⋈_"id_category" C
    )
  ).
$
  ]
]

Представление уже содержит число форматов каждого начертания, поэтому
повторно считать их в запросе не требуется. План и результат выполнения
показаны на рисунках~#ref(<fig:query-03-plan>, supplement: none) и~#ref(<fig:query-03-result>, supplement: none).

#image-figure(image("../../img/pr-01-query-03-plan.png", width: 65%), [План выполнения запроса 3]) <fig:query-03-plan>

PostgreSQL вычисляет представление, соединяя начертания с форматами и
насыщенностями. Полученные строки дополнительно соединяются с
гарнитурами и категориями. Затем значения
#raw(lang:"sql", "format_count") суммируются по категориям. Завершающие
сортировка и ограничение оставляют пять категорий с наибольшим охватом.

#image-figure(image("../../img/pr-01-query-03-result.png", width: 75%), [Результат выполнения запроса 3]) <fig:query-03-result>

После группировки категории сортируются по убыванию охвата. Оператор
#raw(lang:"sql", "LIMIT 5") оставляет первые пять строк. Наибольший
охват в полученном результате имеет категория
#raw(lang:"text", "Neo-grotesque").
