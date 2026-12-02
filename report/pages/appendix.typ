#let appendix-listing(source, caption, lang: none, breakable: true) = figure(
  block(
    width: 100%,
    breakable: breakable,
    inset: 0pt,
    align(left, {
      set text(size: 9pt)
      raw(source.trim(at: end), lang: lang, block: true)
    }),
  ),
  caption: caption,
  kind: "listing",
  gap: 14.5pt,
  supplement: [Листинг],
  placement: none,
)

#pagebreak()
#heading(level: 1, numbering: none, outlined: true)[
  Приложение А. Исходный текст функции
]

#appendix-listing(
  read("../../practice-05/src/author-initials.sql"),
  [Формирование фамилии с инициалами],
  lang: "sql",
) <lst:pr-05-author-initials>

#pagebreak()
#heading(level: 1, numbering: none, outlined: true)[
  Приложение Б. Исходный текст процедуры
]

#appendix-listing(
  read("../../practice-05/src/add-typeface.sql"),
  [Процедура добавления начертания],
  lang: "sql",
) <lst:pr-05-add-typeface>

#pagebreak()
#heading(level: 1, numbering: none, outlined: true)[
  Приложение В. Тестовые запросы для процедуры
]

#show figure.where(kind: "listing"): it => block(breakable: false, it)

#let test-listing(source, caption) = appendix-listing(
  source,
  caption,
  lang: "sql",
  breakable: false,
)

#test-listing(
  read("../../practice-05/tests/1/call1.sql"),
  [Набор 1: вызов процедуры],
) <lst:pr-05-test-01-call1>

#test-listing(
  read("../../practice-05/tests/1/check.sql"),
  [Набор 1: запросы проверки],
) <lst:pr-05-test-01-check>

#test-listing(
  read("../../practice-05/tests/2/call1.sql"),
  [Набор 2: формирование исходного состояния],
) <lst:pr-05-test-02-call1>

#test-listing(
  read("../../practice-05/tests/2/call2.sql"),
  [Набор 2: проверяемый вызов процедуры],
) <lst:pr-05-test-02-call2>

#test-listing(
  read("../../practice-05/tests/2/check.sql"),
  [Набор 2: запросы проверки],
) <lst:pr-05-test-02-check>

#test-listing(
  read("../../practice-05/tests/3/call1.sql"),
  [Набор 3: формирование исходного состояния],
) <lst:pr-05-test-03-call1>

#test-listing(
  read("../../practice-05/tests/3/call2.sql"),
  [Набор 3: проверяемый вызов процедуры],
) <lst:pr-05-test-03-call2>

#test-listing(
  read("../../practice-05/tests/3/check.sql"),
  [Набор 3: запросы проверки],
) <lst:pr-05-test-03-check>

#test-listing(
  read("../../practice-05/tests/4/call1.sql"),
  [Набор 4: формирование исходного состояния],
) <lst:pr-05-test-04-call1>

#test-listing(
  read("../../practice-05/tests/4/call2.sql"),
  [Набор 4: проверяемый вызов процедуры],
) <lst:pr-05-test-04-call2>

#test-listing(
  read("../../practice-05/tests/4/check.sql"),
  [Набор 4: запросы проверки],
) <lst:pr-05-test-04-check>

#test-listing(
  read("../../practice-05/tests/5/call1.sql"),
  [Набор 5: формирование исходного состояния],
) <lst:pr-05-test-05-call1>

#test-listing(
  read("../../practice-05/tests/5/call2.sql"),
  [Набор 5: проверяемый вызов процедуры],
) <lst:pr-05-test-05-call2>

#test-listing(
  read("../../practice-05/tests/5/check.sql"),
  [Набор 5: запросы проверки],
) <lst:pr-05-test-05-check>

#test-listing(
  read("../../practice-05/tests/6/call1.sql"),
  [Набор 6: формирование исходного состояния],
) <lst:pr-05-test-06-call1>

#test-listing(
  read("../../practice-05/tests/6/call2.sql"),
  [Набор 6: проверяемый вызов процедуры],
) <lst:pr-05-test-06-call2>

#test-listing(
  read("../../practice-05/tests/6/check.sql"),
  [Набор 6: запросы проверки],
) <lst:pr-05-test-06-check>

#test-listing(
  read("../../practice-05/tests/7/call1.sql"),
  [Набор 7: формирование исходного состояния],
) <lst:pr-05-test-07-call1>

#test-listing(
  read("../../practice-05/tests/7/call2.sql"),
  [Набор 7: проверяемый вызов процедуры],
) <lst:pr-05-test-07-call2>

#test-listing(
  read("../../practice-05/tests/7/check.sql"),
  [Набор 7: запросы проверки],
) <lst:pr-05-test-07-check>

#test-listing(
  read("../../practice-05/tests/8/call1.sql"),
  [Набор 8: формирование исходного состояния],
) <lst:pr-05-test-08-call1>

#test-listing(
  read("../../practice-05/tests/8/call2.sql"),
  [Набор 8: проверка неоднозначного поиска автора],
) <lst:pr-05-test-08-call2>

#test-listing(
  read("../../practice-05/tests/8/check.sql"),
  [Набор 8: запрос проверки],
) <lst:pr-05-test-08-check>
