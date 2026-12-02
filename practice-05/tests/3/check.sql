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

ROLLBACK;
