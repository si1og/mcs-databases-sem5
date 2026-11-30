# Отчёт по практике в Typst

Исходник: [`report.typ`](report.typ). Структура повторяет LaTeX-отчёт:
`tex/pages/` содержит титульный лист, содержание, введение, постановку задачи
и заключение; `sections/implementation/` — основную часть и разделы
лабораторных работ. Иллюстрации хранятся в `img/`, диаграммы Typst —
в `typ/graphics/`. Листинги читаются из каталогов `practice-01`—`practice-05`.

Обе схемы БД строит компонент [`db-schema()`](typ/graphics/db-schema.typ)
на CeTZ. В пятой лабораторной включена таблица авторов параметром
`with-author: true`. Схемы собираются вместе с отчётом командой Typst.
Общие стили импортируются из локального пакета Typst `@local/poly-report:0.1.0`.

Один раз зарегистрируйте локальный пакет и установите CM-Super в пользовательский
каталог. Для конвертации нужны TeX Live с CM-Super и FontForge.

```sh
make -C /Users/ilyasemenov/poly/poly-report install-package install-fonts
```

Сборка из корня `practice-sem5` (Typst 0.15.1):

```sh
typst compile --root . report-new/report.typ report-new/report.pdf
```

Для пересборки при изменениях используйте `typst watch` с теми же аргументами.
Корень проекта включает каталоги практик, откуда отчёт читает SQL.
Основной текст, заголовки и код используют те же контуры
CM-Super, что и исходный LaTeX-отчёт; цветовая тема SQL-листингов находится в
`poly-report/themes/lovelace.tmTheme`.

Исходный LaTeX-отчёт остаётся в `../report/`.

SQL пятой лабораторной находится в [`practice-05/src/`](../practice-05/src/).
После подключения к базе выполните по порядку `author-initials.sql`,
`add-typeface.sql` и `check.sql`. Для запуска проверки используйте
`psql`: сценарий подключает соседний SQL-файл через `\ir` и завершает
транзакцию командой `ROLLBACK`.
