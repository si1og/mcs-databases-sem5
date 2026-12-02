// Титульный лист воспроизводит расположение блоков исходного отчёта.
#import "@local/poly-report:0.1.1": large, latex-size
#page(
  paper: "a4",
  margin: 0pt,
  numbering: none,
  header: none,
  footer: none,
)[
  #image(
    "../figures/20261202192319869.pdf",
    page: 1,
    width: 100%,
    height: 100%,
    fit: "contain",
  )
]
#pagebreak()
