SELECT
    middle_name
FROM author
WHERE email = 'practice05-suite@example.test';

SELECT description, icon
FROM category
WHERE name = 'P05 Suite Category A';

SELECT year_created, description
FROM font_family
WHERE name = 'P05 Suite Family A';

SELECT year_released, description
FROM format
WHERE name = 'P05 Suite Format A';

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
