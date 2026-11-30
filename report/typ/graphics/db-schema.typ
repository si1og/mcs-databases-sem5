#import "@preview/cetz:0.5.3"

#let db-schema(with-author: false) = cetz.canvas(length: 1cm, {
  import cetz.draw: *

  let ink = rgb("#222222")
  let muted = rgb("#555555")
  let rule = (paint: ink, thickness: 0.55pt)
  let row = 0.52

  // Table geometry is shared by the headers, field rows, and relationship endpoints.
  let entity(x, top, width, title, note, fields) = (x: x, top: top, width: width, title: title, note: note, fields: fields)
  let symbol = entity(5.5, 21, 5.6, "Symbol", "4; 2–5 и 33–45; 568476", (
    ("PK", "id_Symbol"), ("", "Value"), ("", "Unicode_code"),
    ("FK", "id_Typeface"), ("FK", "id_Language"),
  ))
  let family = entity(14, 21, 6, "Font_family", "2; 15–20; 208", (
    ("PK", "id_Font_family"), ("", "Name"), ("", "Year_created"),
    ("", "Description"), ("", "Typeface_count"),
    ..(if with-author { (("FK", "id_Author"),) } else { () }),
    ("FK", "id_Category"),
  ))
  let author = entity(22, 21, 5.5, "Author", "1; —; 40–50", (
    ("PK", "id_Author"), ("", "Last_name"), ("", "First_name"),
    ("", "Middle_name"), ("", "Organization"), ("UQ", "Email"),
  ))
  let category = entity(if with-author { 29 } else { 25 }, 21, 5.8, "Category", "1; —; 12", (
    ("PK", "id_Category"), ("", "Name"), ("", "Description"),
    ("", "Icon"), ("", "Font_family_count"),
  ))
  let writing = entity(0.6, 10.65, 4.3, "Writing_direction", "1; —; 2", (
    ("PK", "id_Writing_direction"), ("", "Name"),
  ))
  let script = entity(0.6, 8.35, 4.3, "Script_type", "1; —; 3", (
    ("PK", "id_Script_type"), ("", "Name"),
  ))
  let language = entity(5.8, 10.9, 5.3, "Language", "2; —; 40", (
    ("PK", "id_Language"), ("", "Name"), ("", "ISO_code"),
    ("FK", "id_Writing_direction"), ("FK", "id_Script_type"),
  ))
  let stats = entity(14, 13.45, 6.8, "Typeface_format_weight_stats", none, (
    ("PK", "id_Font_family"), ("PK", "Typeface_name"),
    ("", "Format_count"), ("", "Weight_count"),
  ))
  let typeface = entity(14, 6.25, 6, "Typeface", "3; 18–22; 4148", (
    ("PK", "id_Typeface"), ("", "Name"), ("FK", "id_Weight"),
    ("FK", "id_Slope"), ("", "File_size"), ("FK", "id_Font_family"),
    ("FK", "id_Format"),
  ))
  let weight = entity(21.8, 7.65, 3, "Weight", "1; —; 9", (
    ("PK", "id_Weight"), ("", "Name"),
  ))
  let slope = entity(26.1, 14.2, 3.8, "Slope", "1; —; 3", (
    ("PK", "id_Slope"), ("", "Name"),
  ))
  let format = entity(26.1, 9.75, 5.7, "Format", "2; —; 5", (
    ("PK", "id_Format"), ("", "Name"), ("FK", "id_Extension"),
    ("", "Year_released"), ("", "Description"), ("", "Web_support"),
  ))
  let extension = entity(33.15, 8.71, 3.4, "Extension", "1; —; 5", (
    ("PK", "id_Extension"), ("", "Name"),
  ))

  let label(at, value, size: 9pt, font: "CM Super 1440", color: ink, anchor: "center", background: false) = {
    let body = text(size: size, font: font, fill: color, value)
    content(at, anchor: anchor, if background {
      box(fill: white, inset: (x: 2pt, y: 1pt), body)
    } else { body })
  }
  let field-y(top, index) = top - (index + 1.5) * row
  let bottom(t) = t.top - (t.fields.len() + 1) * row
  let port(t, field, side) = {
    let index = t.fields.position(pair => pair.at(1) == field)
    (if side == left { t.x } else { t.x + t.width }, field-y(t.top, index))
  }
  let draw-table(t) = {
    rect((t.x, bottom(t)), (t.x + t.width, t.top), stroke: rule, fill: white)
    line((t.x, t.top - row), (t.x + t.width, t.top - row), stroke: rule)
    line((t.x + 0.76, bottom(t)), (t.x + 0.76, t.top - row), stroke: rule)
    label((t.x + t.width / 2, t.top - row / 2), emph(t.title), size: 10pt)
    for (i, (key, field)) in t.fields.enumerate() {
      let y = field-y(t.top, i)
      label((t.x + 0.38, y), key, size: 8pt)
      label((t.x + 0.9, y), field, size: 9pt,
        font: "CM Super Typewriter 1200", anchor: "west")
    }
    if t.note != none {
      label((t.x + t.width / 2, t.top + 0.28), t.note, color: muted, size: 8pt)
    }
  }
  let bend-x(a, b, x) = ((x, a.at(1)), (x, b.at(1)))
  let relation(one, many, via: (), note: none, note-at: none) = {
    let points = (one,) + via + (many,)
    line(..points, stroke: rule)
    for (end, adjacent, value) in ((one, points.at(1), [1]), (many, points.at(-2), $infinity$)) {
      let direction = if adjacent.at(0) > end.at(0) { 1 } else { -1 }
      label((end.at(0) + 0.23 * direction, end.at(1) + 0.23), value, size: 8pt)
    }
    if note != none { label(note-at, note, size: 8pt, color: muted, background: true) }
  }
  let connect(a, b, x) = relation(a, b, via: bend-x(a, b, x))
  let action(points, operation, at) = {
    line(..points, stroke: (paint: muted, thickness: 0.55pt, dash: "dashed"),
      mark: (end: ">", scale: 0.56))
    label(at, operation, size: 7.5pt, color: muted)
  }
  let trigger-box(x, top, width, names) = {
    rect((x, top - 0.48 * (names.len() + 1)), (x + width, top),
      radius: 0.12, stroke: rule, fill: white)
    for (i, name) in ("triggers:", ..names).enumerate() {
      label((x + 0.2, top - 0.24 - i * 0.48), name,
        font: "CM Super Typewriter 1200", anchor: "west", size: 8pt)
    }
  }

  // Keep the canvas opaque when previewed on a dark background.
  rect((0, 1.55), (36.85, 22.8), fill: white, stroke: none)

  let category-pk = port(category, "id_Category", left)
  let family-category = port(family, "id_Category", right)
  if with-author {
    connect(port(author, "id_Author", left), port(family, "id_Author", right), 21.1)
    label((21.52, 17.52), "3–7", size: 8pt, color: muted)
    relation(category-pk, family-category,
      via: ((28.25, category-pk.at(1)), (28.25, 16.55),
            (20.85, 16.55), (20.85, family-category.at(1))),
      note: "15–20", note-at: (22.2, 16.28))
  } else {
    relation(category-pk, family-category,
      via: bend-x(category-pk, family-category, 23.7),
      note: "15–20", note-at: (22.75, 17.25))
  }

  let family-pk = port(family, "id_Font_family", left)
  let typeface-family = port(typeface, "id_Font_family", left)
  relation(family-pk, typeface-family,
    via: ((12.7, family-pk.at(1)), (12.7, 22.15), (0.35, 22.15),
          (0.35, typeface-family.at(1))),
    note: "18–22", note-at: (13.05, typeface-family.at(1) - 0.26))

  let typeface-pk = port(typeface, "id_Typeface", left)
  let symbol-typeface = port(symbol, "id_Typeface", right)
  relation(typeface-pk, symbol-typeface,
    via: bend-x(typeface-pk, symbol-typeface, 11.85),
    note: "2–5 языков на начертание", note-at: (11.85, 14.2))

  let language-pk = port(language, "id_Language", left)
  let symbol-language = port(symbol, "id_Language", left)
  relation(language-pk, symbol-language,
    via: bend-x(language-pk, symbol-language, 5.15),
    note: "33–45 символов на пару", note-at: (5.15, 15.05))

  connect(port(writing, "id_Writing_direction", right),
    port(language, "id_Writing_direction", left), 5.1)
  connect(port(script, "id_Script_type", right),
    port(language, "id_Script_type", left), 5.3)
  connect(port(weight, "id_Weight", left), port(typeface, "id_Weight", right), 21)
  connect(port(slope, "id_Slope", left), port(typeface, "id_Slope", right), 24.95)
  connect(port(format, "id_Format", left), port(typeface, "id_Format", right), 25.48)
  relation(port(extension, "id_Extension", left), port(format, "id_Extension", right))

  // Solid lines associate a set of triggers with its table. Dashed arrows
  // indicate the operations performed by the triggers.
  line((17, bottom(family)), (17, 16.25), stroke: rule)
  line((19.3, typeface.top), (19.3, 7.05), stroke: rule)
  action(((15.35, 14.81), (15.35, stats.top)), "UPDATE", (14.6, 14.05))
  action(((18.3, 14.81), (18.3, stats.top)), "DELETE", (19.05, 14.05))
  action(((15.05, 8.97), (15.05, bottom(stats))), "INSERT", (14.35, 10.05))
  action(((17.1, 8.97), (17.1, bottom(stats))), "UPDATE", (17.85, 9.75))
  action(((19.25, 8.97), (19.25, bottom(stats))), "DELETE", (20.0, 10.05))
  action(((14.4, 15.42), (13.2, 15.42), (13.2, 6.55), (14.65, 6.55), (14.65, 6.25)),
    "UPDATE", (12.65, 12.35))
  action(((14.4, 15.06), (13.65, 15.06), (13.65, 6.83), (15.55, 6.83), (15.55, 6.25)),
    "DELETE", (14.23, 9.15))

  let tables = (symbol, family, category, writing, script, language,
    stats, typeface, weight, slope, format, extension)
  for t in tables { draw-table(t) }
  if with-author { draw-table(author) }
  trigger-box(14.4, 16.25, 5.3, ("font_family_updated", "font_family_deleted"))
  trigger-box(14.4, 8.97, 5.3, ("typeface_inserted", "typeface_updated", "typeface_deleted"))
})
