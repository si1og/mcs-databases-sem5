#let procedure-listing(source, caption, lang: none) = figure(
  block(
    width: 100%,
    breakable: true,
    inset: (x: 10pt, y: 8pt),
    radius: 9pt,
    fill: luma(170).transparentize(82%),
    align(left, {
      set text(size: 15pt)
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
  Приложение. Исходный текст процедуры
]

#procedure-listing(
  read("../../practice-05/src/add-typeface.sql"),
  [Процедура добавления начертания],
  lang: "sql",
) <lst:pr-05-add-typeface>
