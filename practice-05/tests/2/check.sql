SELECT
    (SELECT count(*) FROM author
     WHERE email = 'practice05-suite@example.test') AS author_count,
    (SELECT count(*) FROM category
     WHERE name = 'P05 Suite Category A') AS category_count,
    (SELECT count(*) FROM font_family
     WHERE name = 'P05 Suite Family A') AS font_family_count,
    (SELECT count(*) FROM typeface
     WHERE name = 'P05 Suite Regular') AS typeface_count;

SELECT name, font_family_count
FROM category
WHERE name = 'P05 Suite Category A';

SELECT name, typeface_count
FROM font_family
WHERE name = 'P05 Suite Family A';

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
