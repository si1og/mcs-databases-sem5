BEGIN;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM author
        WHERE email = 'practice05@example.test'
    ) OR EXISTS (
        SELECT 1
        FROM category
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
FROM author AS a
JOIN font_family AS ff USING (id_author)
JOIN category AS c USING (id_category)
JOIN typeface AS t USING (id_font_family)
JOIN format AS fmt USING (id_format)
JOIN extension AS ext USING (id_extension)
JOIN weight AS w USING (id_weight)
JOIN slope AS s USING (id_slope)
LEFT JOIN typeface_format_weight_stats_view AS stats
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

CALL add_typeface(
    'Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', true,
    'p05-a', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 2. Точный повтор вызова не создаёт дубликаты
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL add_typeface(
    'Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', true,
    'p05-a', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 3. Обязательные поля найденного автора обновляются
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', true,
    'p05-a', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 4. Расширение и веб-поддержка найденного формата обновляются
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 120000,
    'Practice Format A', 2026, 'Format created by routine', false,
    'p05-b', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 5. Заданные необязательные поля обновляются, NULL их не стирает
------------------------------------------------------------------------

CALL add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Quinn', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Updated category', 'updated.svg',
    'Practice Serif', 2025, 'Updated family',
    'Practice Regular', 120000,
    'Practice Format A', 2025, 'Updated format', false,
    'p05-b', 'Practice Weight A', 'Practice Slope'
);

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM author AS a
        JOIN font_family AS ff USING (id_author)
        JOIN category AS c USING (id_category)
        JOIN typeface AS t USING (id_font_family)
        JOIN format AS fmt USING (id_format)
        WHERE a.email = 'practice05@example.test'
          AND a.middle_name = 'Quinn'
          AND c.description = 'Updated category'
          AND c.icon = 'updated.svg'
          AND ff.year_created = 2025
          AND ff.description = 'Updated family'
          AND fmt.year_released = 2025
          AND fmt.description = 'Updated format'
    ) THEN
        RAISE EXCEPTION 'Optional fields were not updated';
    END IF;
END;
$$;

CALL add_typeface(
    'Taylor-Updated', 'Morgan-Updated', NULL, 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', NULL, NULL,
    'Practice Serif', NULL, NULL,
    'Practice Regular', 120000,
    'Practice Format A', NULL, NULL, false,
    'p05-b', 'Practice Weight A', 'Practice Slope'
);

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM author AS a
        JOIN font_family AS ff USING (id_author)
        JOIN category AS c USING (id_category)
        JOIN typeface AS t USING (id_font_family)
        JOIN format AS fmt USING (id_format)
        WHERE a.email = 'practice05@example.test'
          AND a.middle_name = 'Quinn'
          AND c.description = 'Updated category'
          AND c.icon = 'updated.svg'
          AND ff.year_created = 2025
          AND ff.description = 'Updated family'
          AND fmt.year_released = 2025
          AND fmt.description = 'Updated format'
    ) THEN
        RAISE EXCEPTION 'NULL parameters erased optional fields';
    END IF;
END;
$$;

------------------------------------------------------------------------
-- 6. Размер найденного начертания обновляется
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 145000,
    'Practice Format A', 2026, 'Format created by routine', false,
    'p05-b', 'Practice Weight A', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 7. Новый вариант того же начертания расширяет статистику представления
------------------------------------------------------------------------

-- До вызова -----------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

CALL add_typeface(
    'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
    'practice05@example.test',
    'Practice 05', 'Category created by routine', 'practice.svg',
    'Practice Serif', 2026, 'Family created by routine',
    'Practice Regular', 80000,
    'Practice Format B', 2026, 'Second format created by routine', true,
    'p05-c', 'Practice Weight B', 'Practice Slope'
);

-- После вызова --------------------------------------------------------
SELECT * FROM practice05_result ORDER BY format_name, weight_name;

------------------------------------------------------------------------
-- 8. Неположительный размер файла отклоняется
------------------------------------------------------------------------

DO $$
BEGIN
    BEGIN
        CALL add_typeface(
            'Taylor-Updated', 'Morgan-Updated', 'Lee', 'Updated Foundry',
            'practice05@example.test',
            'Practice 05', 'Category created by routine', 'practice.svg',
            'Practice Serif', 2026, 'Family created by routine',
            'Practice Regular', 0,
            'Practice Format A', 2026, 'Format created by routine', false,
            'p05-b', 'Practice Weight A', 'Practice Slope'
        );

        RAISE EXCEPTION 'Procedure accepted a non-positive file size';
    EXCEPTION
        WHEN SQLSTATE '22023' THEN
            NULL;
    END;
END;
$$;

ROLLBACK;
