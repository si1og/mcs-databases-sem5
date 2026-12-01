#import "@preview/fletcher:0.6.0": diagram, node, edge

#let add-typeface-flowchart = {
  set text(size: 9pt, hyphenate: false)
  set par(justify: false, first-line-indent: 0pt)

  let step = node.with(width: 40mm, height: 13mm, inset: 3pt)
  let decision = node.with(shape: "diamond", width: 34mm, inset: 3pt)
  let terminal = node.with(shape: "ellipse", width: 25mm, height: 9mm)
  let junction = node.with(
    shape: "ellipse",
    inset: 0pt,
    width: 1mm,
    height: 1mm,
    fill: black,
  )

  // Все позиции задаются относительно соседних узлов.
  let x-of(point) = point.at(0)
  let y-of(point) = point.at(1)
  let shift(point, dx: 0, dy: 0) = (x-of(point) + dx, y-of(point) + dy)
  let right-of(point, by: 1) = shift(point, dx: by)
  let left-of(point, by: 1) = shift(point, dx: -by)
  let above(point, by: 1) = shift(point, dy: -by)
  let below(point, by: 1) = shift(point, dy: by)
  let with-x(point, x) = (x, y-of(point))
  let with-y(point, y) = (x-of(point), y)

  let arrow(..vertices) = edge(..vertices, "-|>")
  let branch(from, to, label, pos: 50%, side: auto) = edge(
    from,
    to,
    "-|>",
    label: (body: label, pos: pos, side: side, sep: 4pt),
  )
  let yes(from, to) = edge(
    from,
    to,
    label: (body: [Да], pos: 30%, side: top, sep: 4pt),
  )

  // Возврат из блока действия к общей точке слияния.
  let merge-action(action, merge) = edge(
    action,
    with-x(action, x-of(merge)),
    merge,
  )

  // Следующее последовательное условие получает единственный вход сверху.
  let connect-above(from, to, lift) = arrow(
    from,
    above(from, by: lift),
    with-y(to, y-of(above(from, by: lift))),
    to,
  )

  // Первая строка условий.
  let start = (0, 0)
  let file-size-valid = below(start, by: 15)
  let extension-found = right-of(file-size-valid)
  let format-found = right-of(extension-found)
  let format-matches = right-of(format-found)
  let weight-found = right-of(format-matches)
  let slope-found = right-of(weight-found)

  let extension-search = above(extension-found, by: 1.7)
  let format-search = above(format-found, by: 1.7)
  let weight-search = above(weight-found, by: 1.7)
  let slope-search = above(slope-found, by: 1.7)

  let create-extension = below(extension-found, by: 2.2)
  let create-format = below(format-found, by: 2.2)
  let update-format = below(format-matches, by: 2.2)
  let create-weight = below(weight-found, by: 2.2)
  let create-slope = below(slope-found, by: 2.2)

  let extension-merge = right-of(extension-found, by: 0.5)
  let format-merge = right-of(format-found, by: 0.5)
  let format-match-merge = right-of(format-matches, by: 0.5)
  let weight-merge = right-of(weight-found, by: 0.5)
  let slope-merge = right-of(slope-found)

  // Вторая строка условий идёт справа налево.
  let author-found = below(slope-found, by: 8)
  let author-matches = left-of(author-found)
  let category-found = left-of(author-matches)
  let family-found = left-of(category-found)

  let author-search = above(author-found, by: 1.8)
  let category-search = above(category-found, by: 1.8)
  let family-search = above(family-found, by: 1.8)

  let create-author = below(author-found, by: 2.5)
  let update-author = below(author-matches, by: 2.5)
  let create-category = below(category-found, by: 2.5)
  let create-family = below(family-found, by: 2.5)

  let author-merge = left-of(author-found, by: 0.5)
  let author-match-merge = left-of(author-matches, by: 0.5)
  let category-merge = left-of(category-found, by: 0.5)
  let family-merge = left-of(family-found, by: 0.5)

  // Завершающие проверки продолжают второй ряд условий.
  let typeface-found = left-of(family-found)
  let file-size-matches = left-of(typeface-found)
  let typeface-search = above(typeface-found, by: 1.8)
  let add-typeface = below(typeface-found, by: 2.5)
  let update-file-size = below(file-size-matches, by: 2.5)
  let final-merge = left-of(file-size-matches, by: 0.8)
  let lower-merge = below(final-merge, by: 2.5)
  let finish = below(lower-merge, by: 3.5)

  // Общая обработка ошибок.
  let rollback = below(file-size-valid, by: 3.2)

  let parameters = block(
    stroke: (left: 0.6pt),
    inset: (left: 5pt),
    width: 125mm,
    {
      set text(size: 8pt)
      [
        Фамилия автора: строка, #raw("NOT NULL") \
        Имя автора: строка, #raw("NOT NULL") \
        Отчество автора: строка или #raw("NULL") \
        Организация автора: строка, #raw("NOT NULL") \
        Электронная почта автора: строка, #raw("NOT NULL") \
        Название категории: строка, #raw("NOT NULL") \
        Описание категории: строка или #raw("NULL") \
        Иконка категории: строка или #raw("NULL") \
        Название гарнитуры: строка, #raw("NOT NULL") \
        Год создания гарнитуры: целое число или #raw("NULL") \
        Описание гарнитуры: строка или #raw("NULL") \
        Название начертания: строка, #raw("NOT NULL") \
        Размер файла начертания: целое число, #raw("NOT NULL") \
        Название формата: строка, #raw("NOT NULL") \
        Год выпуска формата: целое число или #raw("NULL") \
        Описание формата: строка или #raw("NULL") \
        Поддержка веба: логическое значение, #raw("NOT NULL") \
        Расширение файла: строка, #raw("NOT NULL") \
        Насыщенность: строка, #raw("NOT NULL") \
        Наклон: строка, #raw("NOT NULL")
      ]
    },
  )

  diagram(
    spacing: (9mm, 6mm),
    node-stroke: 0.6pt,
    edge-stroke: 0.6pt,

    terminal(start, [Начало]),
    decision(file-size-valid, [Размер файла задан\ и положителен?]),

    step(extension-search, [Найти расширение]),
    decision(extension-found, [Расширение\ найдено?]),
    step(create-extension, [Создать расширение]),
    junction(extension-merge),
    step(format-search, [Найти формат]),
    decision(format-found, [Формат\ найден?]),
    step(create-format, [Создать формат]),
    junction(format-merge),
    decision(format-matches, [Обязательные поля\ формата совпадают?]),
    step(update-format, [Обновить расширение и\ веб-поддержку формата]),
    junction(format-match-merge),
    step(weight-search, [Найти насыщенность]),
    decision(weight-found, [Насыщенность\ найдена?]),
    step(create-weight, [Создать насыщенность]),
    junction(weight-merge),
    step(slope-search, [Найти наклон]),
    decision(slope-found, [Наклон\ найден?]),
    step(create-slope, [Создать наклон]),
    junction(slope-merge),

    step(rollback, [Сообщить об ошибке и откатить изменения]),

    step(author-search, [Найти автора\ по электронной почте]),
    decision(author-found, [Автор найден\ по почте?]),
    step(create-author, [Создать автора]),
    junction(author-merge),
    decision(author-matches, [Обязательные поля\ автора совпадают?]),
    step(update-author, [Обновить фамилию, имя\ и организацию автора]),
    junction(author-match-merge),
    step(category-search, [Найти категорию\ по названию]),
    decision(category-found, [Категория найдена\ по названию?]),
    step(create-category, [Создать категорию]),
    junction(category-merge),
    step(family-search, [Найти гарнитуру]),
    decision(family-found, [Гарнитура\ найдена?]),
    step(create-family, [Создать гарнитуру и увеличить\ счётчик категории]),
    junction(family-merge),

    step(typeface-search, [Найти начертание]),
    decision(typeface-found, [Начертание\ найдено?]),
    step(add-typeface, [Добавить начертание и увеличить\ счётчик гарнитуры]),
    decision(file-size-matches, [Размер файла\ совпадает?]),
    step(update-file-size, [Обновить размер файла]),
    junction(final-merge),
    junction(lower-merge),
    terminal(finish, [Конец]),

    // Параметры — выноска, а не узел алгоритма.
    edge(
      below(start, by: 6.5),
      right-of(below(start, by: 6.5)),
      stroke: (paint: black, thickness: 0.6pt, dash: "dotted"),
      label: (body: parameters, pos: 100%, side: end, sep: 0pt),
    ),

    arrow(start, file-size-valid),
    edge(
      file-size-valid,
      right-of(file-size-valid, by: 0.5),
      above(right-of(file-size-valid, by: 0.5), by: 2.7),
      above(extension-search, by: 1),
      extension-search,
      "-|>",
      label: (body: [Да], pos: 0.16, side: top, sep: 4pt),
    ),
    branch(file-size-valid, rollback, [Нет]),
    arrow(extension-search, extension-found),

    yes(extension-found, extension-merge),
    branch(extension-found, create-extension, [Нет]),
    merge-action(create-extension, extension-merge),
    connect-above(extension-merge, format-search, 2.7),
    arrow(format-search, format-found),

    yes(format-found, format-merge),
    branch(format-found, create-format, [Нет]),
    merge-action(create-format, format-merge),
    connect-above(format-merge, format-matches, 2),

    yes(format-matches, format-match-merge),
    branch(format-matches, update-format, [Нет]),
    merge-action(update-format, format-match-merge),
    connect-above(format-match-merge, weight-search, 2.7),
    arrow(weight-search, weight-found),

    yes(weight-found, weight-merge),
    branch(weight-found, create-weight, [Нет]),
    merge-action(create-weight, weight-merge),
    connect-above(weight-merge, slope-search, 2.7),
    arrow(slope-search, slope-found),

    yes(slope-found, slope-merge),
    branch(slope-found, create-slope, [Нет]),
    merge-action(create-slope, slope-merge),

    // Внешний переход на обратную строку.
    arrow(
      slope-merge,
      with-y(slope-merge, y-of(above(author-search, by: 1))),
      above(author-search, by: 1),
      author-search,
    ),
    arrow(author-search, author-found),

    yes(author-found, author-merge),
    branch(author-found, create-author, [Нет]),
    merge-action(create-author, author-merge),
    connect-above(author-merge, author-matches, 2),

    yes(author-matches, author-match-merge),
    branch(author-matches, update-author, [Нет]),
    merge-action(update-author, author-match-merge),
    connect-above(author-match-merge, category-search, 2.8),
    arrow(category-search, category-found),

    yes(category-found, category-merge),
    branch(category-found, create-category, [Нет]),
    merge-action(create-category, category-merge),
    connect-above(category-merge, family-search, 2.8),
    arrow(family-search, family-found),

    yes(family-found, family-merge),
    branch(family-found, create-family, [Нет]),
    merge-action(create-family, family-merge),
    connect-above(family-merge, typeface-search, 2.8),
    arrow(typeface-search, typeface-found),

    edge(
      typeface-found,
      left-of(typeface-found, by: 0.4),
      above(left-of(typeface-found, by: 0.4), by: 2),
      above(file-size-matches, by: 2),
      file-size-matches,
      "-|>",
      label: (body: [Да], pos: 0.15, side: top, sep: 4pt),
    ),
    branch(typeface-found, add-typeface, [Нет]),

    yes(file-size-matches, final-merge),
    branch(file-size-matches, update-file-size, [Нет]),
    edge(update-file-size, lower-merge),
    edge(
      add-typeface,
      left-of(add-typeface, by: 0.5),
      below(left-of(add-typeface, by: 0.5), by: 2),
      with-x(below(left-of(add-typeface, by: 0.5), by: 2), x-of(lower-merge)),
      lower-merge,
    ),
    edge(final-merge, lower-merge),

    edge(rollback, with-x(rollback, x-of(final-merge)), final-merge),
    arrow(lower-merge, finish),
  )
}
