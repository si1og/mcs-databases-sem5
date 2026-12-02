SELECT
    id_author,
    email
FROM author
WHERE email = 'practice05-suite-second@example.test';

SELECT id_category, name, font_family_count
FROM category
WHERE name = 'P05 Suite Category A';

SELECT id_font_family, name, typeface_count
FROM font_family
WHERE name = 'P05 Suite Family C';

SELECT id_typeface, name, file_size
FROM typeface
WHERE name = 'P05 Suite Italic';

-- Статистика представления
SELECT
    ff.name AS font_family_name,
    v.typeface_name,
    v.format_count,
    v.weight_count
FROM typeface_format_weight_stats_view AS v
JOIN font_family AS ff USING (id_font_family)
WHERE ff.name = 'P05 Suite Family C'
  AND v.typeface_name = 'P05 Suite Italic';
