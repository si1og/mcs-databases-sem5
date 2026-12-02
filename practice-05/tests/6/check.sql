SELECT
    last_name,
    first_name,
    middle_name,
    organization
FROM author
WHERE email = 'practice05-suite@example.test';

SELECT name, description, icon, font_family_count
FROM category
WHERE name = 'P05 Suite Category A';

SELECT name, year_created, description, typeface_count
FROM font_family
WHERE name = 'P05 Suite Family A';

SELECT name, year_released, description, web_support, id_extension
FROM format
WHERE name = 'P05 Suite Format A';

SELECT id_extension, name
FROM extension
WHERE name = 'p05b';

SELECT
    t.name AS typeface_name,
    w.name AS weight_name,
    t.file_size
FROM typeface AS t
JOIN weight AS w USING (id_weight)
WHERE t.name = 'P05 Suite Regular'
ORDER BY w.name;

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
