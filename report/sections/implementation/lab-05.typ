#import "@local/poly-report:0.1.1": *
#import "../../figures/add-typeface-flowchart.typ": add-typeface-flowchart
#import "../../figures/db-schema.typ": db-schema

#pagebreak()
== Лабораторная работа № 5
=== Задача
Необходимо реализовать функцию, которая по фамилии, имени и отчеству
автора гарнитуры формирует фамилию с инициалами. При отсутствии отчества
результат должен содержать только инициал имени.

Необходимо также реализовать процедуру добавления начертания. Она должна
получать исходные данные автора, категории, гарнитуры и начертания,
находить соответствующие записи в связанных таблицах и создавать
отсутствующие записи. Повторный вызов с теми же данными не должен
порождать дубликаты.

=== Схема базы данных
Для хранения данных об авторе добавлена таблица #raw(lang: "text", "Author")
с фамилией, именем, необязательным отчеством, организацией и адресом
электронной почты. Один автор может создать несколько гарнитур;
каждая гарнитура ссылается на одного автора через
#raw(lang: "text", "Font_family.id_Author"). Обновлённая схема
представлена на рисунке~#ref(<fig:db-schema-author>, supplement: none).

#a3-page[
  #figure(
    db-schema(with-author: true),
    caption: [Схема базы данных с таблицей авторов гарнитур],
    kind: image,
  ) <fig:db-schema-author>
]

=== Блок-схема процедуры
Процедура принимает 20 параметров со сведениями об авторе, категории,
гарнитуре и начертании. Полный список параметров приведён на
рисунке~#ref(<fig:add-typeface-flowchart>, supplement: none). В блоках поиска
дополнительно указаны используемые естественные ключи.

Для каждой таблицы процедура ищет подходящую запись. Если записи нет, она
создаётся, а её идентификатор используется на следующих шагах. Поэтому
повторный вызов с теми же данными не создаёт дубликаты.
Если поиск по естественному ключу возвращает несколько записей, процедура
завершается с ошибкой и выполненные изменения откатываются.

У найденных записей обязательные поля обновляются, если их значения
изменились. Необязательное поле обновляется только тогда, когда для него
передано значение, отличное от #raw("NULL"); сам #raw("NULL") сохраняет
данные из таблицы. Для выбора между новым и текущим значением используется
функция #raw("coalesce").

Счётчики категории и гарнитуры увеличиваются только при добавлении новой
гарнитуры или нового начертания. Неположительный размер файла считается
ошибкой.

Полный исходный текст процедуры вынесен в приложение Б и приведён в
листинге~#ref(<lst:pr-05-add-typeface>, supplement: none).

#a3-page(landscape: true)[
  #align(center + horizon)[
    #image-figure(
      scale(65%, reflow: true, add-typeface-flowchart),
      [Алгоритм добавления начертания],
    ) <fig:add-typeface-flowchart>
  ]
]

=== Функция формирования инициалов
Функция #raw(lang: "text", "author_initials") принимает фамилию, имя
и отчество из таблицы #raw(lang: "text", "Author"). Первые буквы имени
и отчества переводятся в верхний регистр, после каждой ставится точка.
Если отчество отсутствует или состоит из пробелов, возвращается фамилия
с одним инициалом.

Полный исходный текст функции вынесен в приложение А и приведён в
листинге~#ref(<lst:pr-05-author-initials>, supplement: none).

Для последующей проверки подготовлен запрос к таблице авторов. Он выводит
исходные поля и результат функции в отдельной колонке.

#code-listing(
  read("../../../practice-05/src/select-author-initials.sql"),
  [Проверка функции формирования инициалов],
  lang: "sql",
) <lst:pr-05-select-initials>

Результат выполнения запроса представлен на
рисунке~#ref(<fig:pr-05-author-initials-result>, supplement: none). Для
авторов с отчеством функция формирует два инициала. Если отчество не задано,
в результате остаётся только инициал имени без дополнительной точки.

#image-figure(
  image("../../img/pr-05-author-initials-result.png", width: 60%),
  [Результат проверки функции формирования инициалов],
) <fig:pr-05-author-initials-result>

#pagebreak()
=== Проверка процедуры
Для проверки процедуры подготовлено восемь наборов тестовых запросов.
В случаях, где требуется сравнить два состояния, процедура вызывается
последовательно с исходными и изменёнными данными. После каждого вызова
выполняются запросы, которые выводят изменённые строки и состояние представления
#raw(lang: "text", "typeface_format_weight_stats_view").
Проверяемые свойства приведены в
таблице~#ref(<table:pr-05-add-typeface-tests>, supplement: none).

#figure(
  table(
    columns: (12mm, 1.35fr, 2fr),
    stroke: 0.5pt,
    inset: 4pt,
    align: (center, left, left),
    table.header([*№*], [*Исходное состояние*], [*Проверяемые свойства*]),
    [1],
    [Связанные записи отсутствуют.],
    [Создаются автор, категория, гарнитура, начертание, формат, расширение,
    насыщенность и наклон. Счётчики категории и гарнитуры, а также счётчики
    представления равны единице.],
    [2],
    [Начертание существует в одном формате.],
    [Добавляется вариант начертания во втором формате. В представлении
    `format_count` увеличивается с одного до двух, а `weight_count` остаётся
    равным единице.],
    [3],
    [Связанные записи существуют, насыщенность и начертание отсутствуют.],
    [Создаются только новая насыщенность и вариант начертания. В представлении
    `weight_count` увеличивается с одного до двух, а `format_count` остаётся
    равным единице.],
    [4],
    [Автор существует, категория и гарнитура отсутствуют.],
    [Используется существующий автор; создаются категория, гарнитура и
    начертание. В представлении появляется строка со счётчиками, равными
    единице.],
    [5],
    [Категория существует, автор и гарнитура отсутствуют.],
    [Используется существующая категория; создаются автор, гарнитура и
    начертание; в представлении появляется новая строка статистики.],
    [6],
    [Все записи существуют, переданы новые значения полей.],
    [Обновляются обязательные и переданные необязательные поля, расширение
    формата и размер файла. Счётчики представления не изменяются.],
    [7],
    [Все записи существуют, необязательные параметры равны `NULL`.],
    [Ранее записанные необязательные значения и счётчики представления
    сохраняются.],
    [8],
    [В тестовой транзакции временно снято ограничение уникальности; в таблице
    авторов существуют две записи с одинаковым адресом электронной почты.],
    [Поиск автора возвращает несколько строк, поэтому процедура завершается
    ошибкой и не сохраняет выполненные внутри вызова изменения.],
  ),
  caption: [Наборы тестовых запросов для процедуры добавления начертания],
  kind: table,
) <table:pr-05-add-typeface-tests>

Исходные состояния и результаты восьми наборов запросов приведены в
таблице~#ref(<table:pr-05-test-results>, supplement: none). Исходные тексты
запросов вынесены в приложение В; в ячейках таблицы указаны соответствующие
листинги вызовов и проверок.

#a3-page(landscape: true)[
  #set text(size: 12pt)
  #align(center + horizon)[
    #figure(
      table(
        columns: (12mm, 1fr, 1fr),
        stroke: 0.5pt,
        inset: 4pt,
        align: (center + horizon, center + horizon, center + horizon),
        table.header(
          [*№*],
          [*Исходное состояние*],
          [*Результат применения процедуры*],
        ),
        [1],
        [#ref(<lst:pr-05-test-01-check>) \ #image("../../img/pr-05-test-01-before.png", width: 100%, height: 184mm, fit: "contain")],
        [#ref(<lst:pr-05-test-01-call1>), #ref(<lst:pr-05-test-01-check>) \ #image("../../img/pr-05-test-01-after.png", width: 100%, height: 184mm, fit: "contain")],
      ),
      caption: [Исходные состояния и результаты применения процедуры],
      kind: table,
    ) <table:pr-05-test-results>
  ]
]

#a3-page(landscape: true)[
  #set text(size: 12pt)
  #align(center + horizon)[
    #block[
      #align(right)[_Продолжение таблицы~#ref(<table:pr-05-test-results>, supplement: none)_]
      #v(3mm)
      #table(
        columns: (12mm, 1fr, 1fr),
        stroke: 0.5pt,
        inset: 4pt,
        align: (center + horizon, center + horizon, center + horizon),
        table.header(
          [*№*],
          [*Исходное состояние*],
          [*Результат применения процедуры*],
        ),
        [2],
        [#ref(<lst:pr-05-test-02-call1>), #ref(<lst:pr-05-test-02-check>) \ #image("../../img/pr-05-test-02-before.png", width: 100%, height: 76mm, fit: "contain")],
        [#ref(<lst:pr-05-test-02-call2>), #ref(<lst:pr-05-test-02-check>) \ #image("../../img/pr-05-test-02-after.png", width: 100%, height: 76mm, fit: "contain")],
        [3],
        [#ref(<lst:pr-05-test-03-call1>), #ref(<lst:pr-05-test-03-check>) \ #image("../../img/pr-05-test-03-before.png", width: 100%, height: 76mm, fit: "contain")],
        [#ref(<lst:pr-05-test-03-call2>), #ref(<lst:pr-05-test-03-check>) \ #image("../../img/pr-05-test-03-after.png", width: 100%, height: 76mm, fit: "contain")],
      )
    ]
  ]
]

#a3-page(landscape: true)[
  #set text(size: 12pt)
  #align(center + horizon)[
    #block[
      #align(right)[_Продолжение таблицы~#ref(<table:pr-05-test-results>, supplement: none)_]
      #v(3mm)
      #table(
        columns: (12mm, 1fr, 1fr),
        stroke: 0.5pt,
        inset: 4pt,
        align: (center + horizon, center + horizon, center + horizon),
        table.header(
          [*№*],
          [*Исходное состояние*],
          [*Результат применения процедуры*],
        ),
        [4],
        [#ref(<lst:pr-05-test-04-call1>), #ref(<lst:pr-05-test-04-check>) \ #image("../../img/pr-05-test-04-before.png", width: 100%, height: 94mm, fit: "contain")],
        [#ref(<lst:pr-05-test-04-call2>), #ref(<lst:pr-05-test-04-check>) \ #image("../../img/pr-05-test-04-after.png", width: 100%, height: 94mm, fit: "contain")],
        [5],
        [#ref(<lst:pr-05-test-05-call1>), #ref(<lst:pr-05-test-05-check>) \ #image("../../img/pr-05-test-05-before.png", width: 100%, height: 94mm, fit: "contain")],
        [#ref(<lst:pr-05-test-05-call2>), #ref(<lst:pr-05-test-05-check>) \ #image("../../img/pr-05-test-05-after.png", width: 100%, height: 94mm, fit: "contain")],
      )
    ]
  ]
]

#a3-page(landscape: true)[
  #set text(size: 12pt)
  #align(center + horizon)[
    #block[
      #align(right)[_Продолжение таблицы~#ref(<table:pr-05-test-results>, supplement: none)_]
      #v(3mm)
      #table(
        columns: (12mm, 1fr, 1fr),
        stroke: 0.5pt,
        inset: 4pt,
        align: (center + horizon, center + horizon, center + horizon),
        table.header(
          [*№*],
          [*Исходное состояние*],
          [*Результат применения процедуры*],
        ),
        [6],
        [#ref(<lst:pr-05-test-06-call1>), #ref(<lst:pr-05-test-06-check>) \ #image("../../img/pr-05-test-06-before.png", width: 100%, height: 98mm, fit: "contain")],
        [#ref(<lst:pr-05-test-06-call2>), #ref(<lst:pr-05-test-06-check>) \ #image("../../img/pr-05-test-06-after.png", width: 100%, height: 98mm, fit: "contain")],
        [7],
        [#ref(<lst:pr-05-test-07-call1>), #ref(<lst:pr-05-test-07-check>) \ #image("../../img/pr-05-test-07-before.png", width: 100%, height: 98mm, fit: "contain")],
        [#ref(<lst:pr-05-test-07-call2>), #ref(<lst:pr-05-test-07-check>) \ #image("../../img/pr-05-test-07-after.png", width: 100%, height: 98mm, fit: "contain")],
      )
    ]
  ]
]

#a3-page(landscape: true)[
  #set text(size: 12pt)
  #align(center + horizon)[
    #block[
      #align(right)[_Продолжение таблицы~#ref(<table:pr-05-test-results>, supplement: none)_]
      #v(3mm)
      #table(
        columns: (12mm, 1fr, 1fr),
        stroke: 0.5pt,
        inset: 4pt,
        align: (center + horizon, center + horizon, center + horizon),
        table.header(
          [*№*],
          [*Исходное состояние*],
          [*Результат применения процедуры*],
        ),
        [8],
        [#ref(<lst:pr-05-test-08-call1>), #ref(<lst:pr-05-test-08-check>) \
          #image("../../img/pr-05-test-08-before.png", width: 100%, height: 110mm, fit: "contain")],
        [#ref(<lst:pr-05-test-08-call2>), #ref(<lst:pr-05-test-08-check>) \
          #image("../../img/pr-05-test-08-after.png", width: 100%, height: 110mm, fit: "contain")],
      )
    ]
  ]
]
