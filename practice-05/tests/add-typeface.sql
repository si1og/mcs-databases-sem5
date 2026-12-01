BEGIN;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM public.author
        WHERE email = 'practice05@example.test'
    ) OR EXISTS (
        SELECT 1
        FROM public.category
        WHERE name = 'Practice 05'
    ) THEN
        RAISE EXCEPTION 'Practice 05 fixture already exists';
    END IF;
END;
$$;

CREATE TEMP VIEW practice05_result AS
SELECT
    a.last_name,
    a.first_name,
    a.organization,
    c.name AS category_name,
    c.font_family_count,
    ff.name AS font_family_name,
    ff.typeface_count,
    t.name AS typeface_name,
    t.file_size,
    fmt.name AS format_name,
    ext.name AS extension_name,
    fmt.web_support,
    w.name AS weight_name,
    s.name AS slope_name,
    stats.format_count,
    stats.weight_count
FROM public.author AS a
JOIN public.font_family AS ff USING (id_author)
JOIN public.category AS c USING (id_category)
JOIN public.typeface AS t USING (id_font_family)
JOIN public.format AS fmt USING (id_format)
JOIN public.extension AS ext USING (id_extension)
JOIN public.weight AS w USING (id_weight)
JOIN public.slope AS s USING (id_slope)
LEFT JOIN public.typeface_format_weight_stats_view AS stats
  ON stats.id_font_family = ff.id_font_family
 AND stats.typeface_name = t.name
WHERE a.email = 'practice05@example.test'
  AND ff.name = 'Practice Serif'
  AND t.name = 'Practice Regular';

------------------------------------------------------------------------
-- 1. Все связанные записи отсутствуют
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result;

CALL public.add_typeface(
    'Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', true,
    'practice05-a', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 2. Точный повтор вызова не создаёт дубликаты
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL public.add_typeface(
    'Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', true,
    'practice05-a', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 3. Обязательные поля найденного автора обновляются
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL public.add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', true,
    'practice05-a', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 4. Расширение и веб-поддержка найденного формата обновляются
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL public.add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', false,
    'practice05-b', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 5. Размер найденного начертания обновляется
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL public.add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 145000,
    'Practice Format A', 2026, 'Format created by routine', false,
    'practice05-b', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 6. Новый вариант того же начертания расширяет статистику представления
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL public.add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 80000,
    'Practice Format B', 2026, 'Second format created by routine', true,
    'practice05-c', 'Practice Weight B', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

ROLLBACK;
