SELECT
    t.name AS typeface_name,
    t.file_size,
    w.name AS weight_name,
    ff.typeface_count
FROM typeface AS t
JOIN font_family AS ff USING (id_font_family)
JOIN weight AS w USING (id_weight)
WHERE ff.name = 'P05 Suite Family A'
  AND t.name = 'P05 Suite Regular'
ORDER BY w.name;

SELECT id_weight, name
FROM weight
WHERE name = 'P05 Suite Weight B';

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
