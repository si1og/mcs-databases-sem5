#import "@preview/cetz:0.5.3"

// Native CeTZ database diagrams. Coordinates are in PDF points on an A3 canvas;
// table ports and trigger boundaries are derived from the declared entities so
// that connections stay aligned when fields or table heights change.
#let db-schema(with-author: false) = {
  let drawing = cetz.canvas(length: 1pt, {
  import cetz.draw: *

  let page-width = 1190.551
  let page-height = 841.89
  let row-height = 17.4758
  let key-width = 26.916
  let grid-rule = (paint: black, thickness: 0.326pt)
  let link-rule = (paint: black, thickness: 0.653pt)
  let action-rule = (
    paint: black,
    thickness: 0.327pt,
    dash: "dashed",
  )

  let entity(left, top, right, title, note, fields, breaks: ()) = (
    left: left,
    top: page-height - top,
    right: right,
    title: title,
    note: note,
    fields: fields,
    breaks: breaks,
  )

  let symbol = entity(237.14, 147.89, 408.83, "Symbol",
    "4; 2–5 и 33–45; 568476", (
      ("PK", "id_Symbol"), ("", "Value"), ("", "Unicode_code"),
      ("FK", "id_Typeface"), ("FK", "id_Language"),
    ))
  let family = entity(516.98, 147.89, 688.67, "Font_family",
    "2; 15–20; 208", (
      ("PK", "id_Font_family"), ("", "Name"), ("", "Year_created"),
      ("", "Description"), ("", "Typeface_count"),
      ..(if with-author { (("FK", "id_Author"),) } else { () }),
      ("FK", "id_Category"),
    ))
  let author = entity(735.25, 147.89, 884.55, "Author",
    "1; –; 40–50", (
      ("PK", "id_Author"), ("", "Last_name"), ("", "First_name"),
      ("", "Middle_name"), ("", "Organization"), ("UQ", "Email"),
    ))
  let category = entity(
    if with-author { 931.13 } else { 819.20 },
    147.89,
    if with-author { 1102.83 } else { 990.89 },
    "Category", "1; –; 12", (
      ("PK", "id_Category"), ("", "Name"), ("", "Description"),
      ("", "Icon"), ("", "Font_family_count"),
    ),
  )
  let writing = entity(41.25, 394.15, 183.00, "Writing_direction",
    "1; –; 2", (("PK", "id_Writing_direction"), ("", "Name")))
  let script = entity(41.25, 483.70, 183.00, "Script_type",
    "1; –; 3", (("PK", "id_Script_type"), ("", "Name")))
  let language = entity(237.14, 461.32, 408.83, "Language",
    "2; –; 40", (
      ("PK", "id_Language"), ("", "Name"), ("", "ISO_code"),
      ("FK", "id_Writing_direction"), ("FK", "id_Script_type"),
    ))
  let stats = entity(494.59, 394.15, 711.05,
    "Typeface_format_weight_stats", none, (
      ("PK", "id_Font_family"), ("PK", "Typeface_name"),
      ("", "Format_count"), ("", "Weight_count"),
    ), breaks: (2,))
  let typeface = entity(516.98, 595.64, 688.67, "Typeface",
    "3; 18–22; 4148", (
      ("PK", "id_Typeface"), ("", "Name"), ("FK", "id_Weight"),
      ("FK", "id_Slope"), ("", "File_size"),
      ("FK", "id_Font_family"), ("FK", "id_Format"),
    ))
  let weight = entity(612.12, 506.09, 727.84, "Weight",
    "1; –; 9", (("PK", "id_Weight"), ("", "Name")))
  let slope = entity(802.41, 338.19, 918.14, "Slope",
    "1; –; 3", (("PK", "id_Slope"), ("", "Name")))
  let format = entity(819.20, 461.32, 990.89, "Format",
    "2; –; 5", (
      ("PK", "id_Format"), ("", "Name"), ("FK", "id_Extension"),
      ("", "Year_released"), ("", "Description"), ("", "Web_support"),
    ))
  let extension = entity(1048.67, 496.02, 1164.39, "Extension",
    "1; –; 5", (("PK", "id_Extension"), ("", "Name")))

  let bottom(table) = table.top - (table.fields.len() + 1) * row-height
  let field-y(table, index) = table.top - (index + 1.5) * row-height
  let port(table, field, side) = {
    let index = table.fields.position(pair => pair.at(1) == field)
    (
      if side == "left" { table.left } else { table.right },
      field-y(table, index),
    )
  }

  let label(
    at,
    value,
    size: 8.34pt,
    font: "CM Super 1440",
    style: "normal",
    anchor: "center",
    angle: 0deg,
    background: false,
  ) = {
    let body = text(font: font, size: size, style: style, fill: black, value)
    content(
      at,
      anchor: anchor,
      angle: angle,
      if background {
        box(fill: white, inset: (x: 1.1pt, y: 0.5pt), body)
      } else {
        body
      },
    )
  }

  let draw-table(table) = {
    let table-bottom = bottom(table)
    rect((table.left, table-bottom), (table.right, table.top),
      stroke: grid-rule, fill: white)
    line((table.left, table.top - row-height),
      (table.right, table.top - row-height), stroke: grid-rule)
    line((table.left + key-width, table-bottom),
      (table.left + key-width, table.top - row-height), stroke: grid-rule)
    for break-after in table.breaks {
      let y = table.top - (break-after + 1) * row-height
      line((table.left, y), (table.right, y), stroke: grid-rule)
    }

    label(
      ((table.left + table.right) / 2, table.top - row-height / 2),
      table.title,
      size: 8.43pt,
      style: "italic",
    )
    for (index, (key, field)) in table.fields.enumerate() {
      let y = field-y(table, index)
      label((table.left + key-width / 2, y), key,
        size: 8.55pt, style: "italic")
      // Every attribute uses the same declared text column.
      label((table.left + 32.35, y), field,
        size: 8.34pt, font: "CM Super Typewriter 1200", anchor: "west")
    }
    if table.note != none {
      label(((table.left + table.right) / 2, table.top + 10.53),
        table.note, size: 7.31pt)
    }
  }

  let relation(points) = line(..points, stroke: link-rule)
  let relation-via-x(start, finish, x) = relation((
    start,
    (x, start.at(1)),
    (x, finish.at(1)),
    finish,
  ))
  let cardinality(at, value) = label(at, value, size: 7.31pt, background: true)
  let left-cardinality(table, y, value) = cardinality(
    (table.left - 8, y + 4.5), value,
  )
  let right-cardinality(table, y, value) = cardinality(
    (table.right + 8, y + 4.5), value,
  )
  let annotation(at, value, background: false) = label(
    at, value, size: 7.31pt, background: background,
  )
  let action-line(points, operation, at, angle) = {
    line(..points, stroke: action-rule, mark: (end: ">", scale: 0.45))
    label(at, operation, size: 6.75pt, font: "CM Super Typewriter 1200",
      angle: angle, background: true)
  }
  let action-curve(start, ctrl-0, ctrl-1, end, operation, at, angle) = {
    bezier(start, end, ctrl-0, ctrl-1, stroke: action-rule,
      mark: (end: ">", scale: 0.45))
    label(at, operation, size: 6.75pt, font: "CM Super Typewriter 1200",
      angle: angle, background: true)
  }
  let trigger(left, top, right, bottom-y, names) = (
    left: left,
    top: top,
    right: right,
    bottom: bottom-y,
    names: names,
  )
  let trigger-side-port(item, side, y) = (
    if side == "left" { item.left } else { item.right },
    y,
  )
  let trigger-top-port(item) = (
    (item.left + item.right) / 2,
    item.top,
  )
  let trigger-bottom-port(item) = (
    (item.left + item.right) / 2,
    item.bottom,
  )
  let draw-trigger(item) = {
    rect((item.left, item.bottom), (item.right, item.top), radius: 4.9pt,
      stroke: (paint: black, thickness: 0.327pt), fill: white)
    for (index, value) in ("triggers:", ..item.names).enumerate() {
      label((item.left + 5.78, item.top - 8.3 - index * 7.76), value,
        size: 6.75pt, font: "CM Super Typewriter 1200", anchor: "west")
    }
  }

  // Keep previews opaque and preserve the intended A3 drawing area.
  rect((0, 0), (page-width, page-height), fill: white, stroke: none)

  // Foreign-key relationships are attached to semantic field ports. Routing
  // corridors are expressed relative to table borders wherever possible.
  if with-author {
    let author-pk = port(author, "id_Author", "left")
    let family-author = port(family, "id_Author", "right")
    let author-lane = author.left - 14
    relation-via-x(author-pk, family-author, author-lane)
    left-cardinality(author, author-pk.at(1), [1])
    let author-range-y = (author-pk.at(1) + family-author.at(1)) / 2
    cardinality((author-lane, author-range-y + 6.5), $infinity$)
    annotation((author-lane, author-range-y - 6.5), "3–7", background: true)

    let family-category = port(family, "id_Category", "right")
    let category-pk = port(category, "id_Category", "left")

    let family-lane = family.right + 12
    let category-lane = category.left - 11.34
    let category-corridor-y = bottom(family)
    relation((family-category, (family-lane, family-category.at(1)),
      (family-lane, category-corridor-y),
      (category-lane, category-corridor-y),
      (category-lane, category-pk.at(1)), category-pk))
    cardinality((family-lane + 10, family-category.at(1) - 2), $infinity$)
    annotation((family-lane + 10, family-category.at(1) - 15), "15–20")
    left-cardinality(category, category-pk.at(1), [1])
  } else {
    let family-category = port(family, "id_Category", "right")
    let category-pk = port(category, "id_Category", "left")
    let category-lane = category.left - 23.05
    relation-via-x(family-category, category-pk, category-lane)
    cardinality((707.98, family-category.at(1) - 2.1), $infinity$)
    annotation((707.98, family-category.at(1) - 12.2), "15–20")
    left-cardinality(category, category-pk.at(1), [1])
  }

  let family-pk = port(family, "id_Font_family", "left")
  let typeface-family = port(typeface, "id_Font_family", "left")
  let family-typeface-lane = family.left - 30
  let family-typeface-outer-x = 20
  let family-typeface-top = family-pk.at(1) + 60
  relation((
    family-pk,
    (family-typeface-lane, family-pk.at(1)),
    (family-typeface-lane, family-typeface-top),
    (family-typeface-outer-x, family-typeface-top),
    (family-typeface-outer-x, typeface-family.at(1)),
    (family-typeface-lane, typeface-family.at(1)),
    typeface-family,
  ))
  left-cardinality(family, family-pk.at(1), [1])
  cardinality((494.66, typeface-family.at(1) - 2.3), $infinity$)
  annotation((494.66, typeface-family.at(1) - 12.5), "18–22")

  let symbol-typeface = port(symbol, "id_Typeface", "right")
  let typeface-pk = port(typeface, "id_Typeface", "left")
  let symbol-typeface-lane = symbol.right + 19.05
  relation-via-x(symbol-typeface, typeface-pk, symbol-typeface-lane)
  cardinality((428.04, symbol-typeface.at(1) - 34.5), $infinity$)
  annotation((427.88, symbol-typeface.at(1) - 46.5),
    "2–5 languages per typeface", background: true)
  left-cardinality(typeface, typeface-pk.at(1), [1])

  let symbol-language = port(symbol, "id_Language", "left")
  let language-pk = port(language, "id_Language", "left")
  let symbol-language-lane = symbol.left - 20.82
  relation-via-x(symbol-language, language-pk, symbol-language-lane)
  cardinality((216.40, symbol-language.at(1) - 19.5), $infinity$)
  annotation((216.40, symbol-language.at(1) - 29.4),
    "33–45 symbols per pair", background: true)
  left-cardinality(language, language-pk.at(1), [1])

  let typeface-format = port(typeface, "id_Format", "right")
  let format-pk = port(format, "id_Format", "left")
  relation-via-x(typeface-format, format-pk, format.left - 35.36)
  right-cardinality(typeface, typeface-format.at(1), $infinity$)
  left-cardinality(format, format-pk.at(1), [1])

  let typeface-weight = port(typeface, "id_Weight", "right")
  let weight-pk = port(weight, "id_Weight", "right")
  relation-via-x(typeface-weight, weight-pk, weight.right + 17.94)
  right-cardinality(typeface, typeface-weight.at(1), $infinity$)
  right-cardinality(weight, weight-pk.at(1), [1])

  let typeface-slope = port(typeface, "id_Slope", "right")
  let slope-pk = port(slope, "id_Slope", "left")
  relation-via-x(typeface-slope, slope-pk, slope.left - 37.61)
  right-cardinality(typeface, typeface-slope.at(1), $infinity$)
  left-cardinality(slope, slope-pk.at(1), [1])

  let format-extension = port(format, "id_Extension", "right")
  let extension-pk = port(extension, "id_Extension", "left")
  relation((format-extension, extension-pk))
  right-cardinality(format, format-extension.at(1), $infinity$)
  left-cardinality(extension, extension-pk.at(1), [1])

  let language-writing = port(language, "id_Writing_direction", "left")
  let writing-pk = port(writing, "id_Writing_direction", "right")
  relation-via-x(language-writing, writing-pk, writing.right + 23.80)
  left-cardinality(language, language-writing.at(1), $infinity$)
  right-cardinality(writing, writing-pk.at(1), [1])

  let language-script = port(language, "id_Script_type", "left")
  let script-pk = port(script, "id_Script_type", "right")
  relation-via-x(language-script, script-pk, script.right + 14.29)
  left-cardinality(language, language-script.at(1), $infinity$)
  right-cardinality(script, script-pk.at(1), [1])

  // Trigger groups are first-class layout objects. Every association starts on
  // the actual group border instead of relying on nearly matching coordinates.
  let family-trigger = if with-author {
    trigger(483.40, 531.84, 560.52, 499.69,
      ("font_family_updated", "font_family_deleted"))
  } else {
    trigger(483.40, 548.99, 560.52, 516.84,
      ("font_family_updated", "font_family_deleted"))
  }
  let typeface-trigger = trigger(483.40, 313.57, 553.58, 273.66,
    ("typeface_inserted", "typeface_updated", "typeface_deleted"))

  draw-trigger(family-trigger)
  line(trigger-top-port(family-trigger), (family.left, bottom(family)),
    stroke: grid-rule)
  if with-author {
    action-line((
      trigger-side-port(family-trigger, "right", family-trigger.top - 18.96),
      (623.13, stats.top),
    ), "UPDATE", (591.5, 481.5), -44.9deg)
    action-line((
      trigger-side-port(family-trigger, "right", family-trigger.top - 26.72),
      (579.45, stats.top),
    ), "DELETE", (570.5, 477.5), -70.3deg)
    action-curve(
      trigger-side-port(family-trigger, "left", family-trigger.top - 18.96),
      (410.96, 425.96), (429.90, 297.12),
      (typeface.left, typeface.top - row-height * 1.15),
      "UPDATE", (444.5, 348.0), -76deg)
    action-curve(
      trigger-side-port(family-trigger, "left", family-trigger.top - 26.72),
      (415.75, 423.91), (435.60, 303.53),
      (typeface.left, typeface.top - row-height * 0.5),
      "DELETE", (445.0, 380.0), -74deg)
  } else {
    action-line((
      trigger-side-port(family-trigger, "right", family-trigger.top - 18.96),
      (623.38, stats.top),
    ), "UPDATE", (591.7, 489.8), -51.5deg)
    action-line((
      trigger-side-port(family-trigger, "right", family-trigger.top - 26.72),
      (579.66, stats.top),
    ), "DELETE", (570.8, 485.8), -74.6deg)
      action-curve(
        trigger-side-port(family-trigger, "left", family-trigger.top - 18.96),
        (406.63, 437.95), (424.73, 301.45),
        (typeface.left, typeface.top - row-height * 1.15),
        "UPDATE", (442.7, 356.0), -77deg)
      action-curve(
        trigger-side-port(family-trigger, "left", family-trigger.top - 26.72),
        (411.42, 435.89), (430.44, 307.86),
        (typeface.left, typeface.top - row-height * 0.5),
        "DELETE", (444.0, 389.0), -75deg)
    }

  draw-trigger(typeface-trigger)
  line(trigger-bottom-port(typeface-trigger), (typeface.left, typeface.top),
    stroke: grid-rule)
  action-line((
    trigger-side-port(typeface-trigger, "right", typeface-trigger.top - 13.19),
    (590.15, bottom(stats)),
  ), "INSERT", (572.5, 329.6), 59.8deg)
  action-line((
    trigger-side-port(typeface-trigger, "right", typeface-trigger.top - 20.95),
    (612.09, bottom(stats)),
  ), "UPDATE", (585.7, 327.2), 48.8deg)
  action-line((
    trigger-side-port(typeface-trigger, "right", typeface-trigger.top - 28.70),
    (634.25, bottom(stats)),
  ), "DELETE", (596.0, 323.5), 42.9deg)

  // Tables form the foreground layer so relationship lines stop cleanly at
  // their borders even where routes pass behind another entity.
  for table in (symbol, family, category, writing, script, language,
    stats, typeface, weight, slope, format, extension) {
    draw-table(table)
  }
    if with-author { draw-table(author) }
  })

  // Scale the full A3 drawing to the report page while retaining safe margins
  // around the outermost relationships.
  box(
    width: 100%,
    height: 248.71mm,
    align(
      top + center,
      move(
        dy: -3.43mm,
        scale(x: 83%, y: 83%, reflow: true, drawing),
      ),
    ),
  )
}
