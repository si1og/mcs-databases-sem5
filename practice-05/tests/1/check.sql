SELECT
    id_author,
    last_name,
    first_name,
    email
FROM author
WHERE email = 'practice05-suite@example.test';

SELECT id_category, name, font_family_count
FROM category
WHERE name = 'P05 Suite Category A';

SELECT id_font_family, name, typeface_count
FROM font_family
WHERE name = 'P05 Suite Family A';

SELECT id_typeface, name, file_size
FROM typeface
WHERE name = 'P05 Suite Regular';

SELECT id_format, name
FROM format
WHERE name = 'P05 Suite Format A';

SELECT id_extension, name
FROM extension
WHERE name = 'p05a';

SELECT id_weight, name
FROM weight
WHERE name = 'P05 Suite Weight A';

SELECT id_slope, name
FROM slope
WHERE name = 'P05 Suite Slope A';

-- Статистика представления
SELECT
    ff.name AS font_family_name,
    v.typeface_name,
    v.format_count,
    v.weight_count
FROM typeface_format_weight_stats_view AS v
JOIN font_family AS ff USING (id_font_family)
WHERE ff.name = 'P05 Suite Family A'
  AND v.typeface_name = 'P05 Suite Regular';
