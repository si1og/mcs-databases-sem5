BEGIN;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM public.author
        WHERE email IN ('practice05@example.test',
                        'practice05-no-middle@example.test')
    ) OR EXISTS (
        SELECT 1 FROM public.category WHERE name = 'Practice 05'
    ) THEN
        RAISE EXCEPTION 'Practice 05 fixture already exists';
    END IF;
END;
$$;

CREATE TEMP VIEW practice05_result AS
SELECT c.font_family_count AS families, f.typeface_count AS typefaces,
       t.file_size, v.format_count AS formats, v.weight_count AS weights
FROM public.author AS a
JOIN public.font_family AS f USING (id_author)
JOIN public.category AS c USING (id_category)
JOIN public.typeface AS t USING (id_font_family)
JOIN public.typeface_format_weight_stats_view AS v
  ON v.id_font_family = f.id_font_family AND v.typeface_name = t.name
WHERE a.email = 'practice05@example.test'
  AND f.name = 'Practice Serif' AND t.name = 'Practice Regular';

CREATE TEMP TABLE practice05_checks (
    step integer,
    families integer,
    typefaces integer,
    file_sizes integer[],
    formats bigint,
    weights bigint
);

SELECT * FROM practice05_result;

CALL public.add_typeface('Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test', 'Practice 05', 'Practice Serif',
    'Practice Regular', 'TrueType', 'Regular', 'Upright', 120000);
INSERT INTO practice05_checks
SELECT 1, max(families), max(typefaces), array_agg(file_size),
       max(formats), max(weights) FROM practice05_result;

CALL public.add_typeface('Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test', 'Practice 05', 'Practice Serif',
    'Practice Regular', 'TrueType', 'Regular', 'Upright', 120000);
INSERT INTO practice05_checks
SELECT 2, max(families), max(typefaces), array_agg(file_size),
       max(formats), max(weights) FROM practice05_result;

CALL public.add_typeface('Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test', 'Practice 05', 'Practice Serif',
    'Practice Regular', 'TrueType', 'Regular', 'Upright', 145000);
INSERT INTO practice05_checks
SELECT 3, max(families), max(typefaces), array_agg(file_size),
       max(formats), max(weights) FROM practice05_result;

CALL public.add_typeface('Taylor', 'Morgan', 'Lee', 'Practice Foundry',
    'practice05@example.test', 'Practice 05', 'Practice Serif',
    'Practice Regular', 'WOFF2', 'Bold', 'Upright', 80000);
INSERT INTO practice05_checks
SELECT 4, max(families), max(typefaces), array_agg(file_size ORDER BY file_size),
       max(formats), max(weights) FROM practice05_result;

INSERT INTO public.author (last_name, first_name, organization, email)
VALUES ('Smith', 'Alex', 'Practice Foundry', 'practice05-no-middle@example.test');

\ir select-author-initials.sql
SELECT * FROM practice05_checks ORDER BY step;

DO $$
BEGIN
    IF public.author_initials('Taylor', 'Morgan', 'Lee') IS DISTINCT FROM 'Taylor M.L.'
       OR public.author_initials('Smith', 'Alex', NULL) IS DISTINCT FROM 'Smith A.'
       OR public.author_initials('Smith', 'Alex', ' ') IS DISTINCT FROM 'Smith A.' THEN
        RAISE EXCEPTION 'Unexpected initials';
    END IF;

    IF EXISTS (
        SELECT * FROM (
            VALUES (1, 1, 1, ARRAY[120000], 1, 1),
                   (2, 1, 1, ARRAY[120000], 1, 1),
                   (3, 1, 1, ARRAY[145000], 1, 1),
                   (4, 1, 2, ARRAY[80000,145000], 2, 2)
        ) AS expected
        EXCEPT SELECT * FROM practice05_checks
    ) THEN
        RAISE EXCEPTION 'Unexpected counters or duplicate typefaces';
    END IF;

    BEGIN
        CALL public.add_typeface('Taylor', 'Morgan', NULL, 'Practice Foundry',
            'practice05@example.test', 'Practice 05 invalid', 'Unused',
            'Unused', 'Unknown format', 'Regular', 'Upright', 120000);
        RAISE EXCEPTION 'An unknown format was accepted';
    EXCEPTION
        WHEN invalid_parameter_value THEN
            RAISE NOTICE 'Unknown format rejected';
    END;

    INSERT INTO public.typeface
        (name, id_font_family, id_format, id_weight, id_slope, file_size)
    SELECT t.name, t.id_font_family, t.id_format, t.id_weight, t.id_slope,
           t.file_size
    FROM public.typeface AS t
    JOIN public.font_family AS f USING (id_font_family)
    JOIN public.author AS a USING (id_author)
    WHERE a.email = 'practice05@example.test' AND t.file_size = 145000;

    BEGIN
        CALL public.add_typeface('Taylor', 'Morgan', 'Lee', 'Practice Foundry',
            'practice05@example.test', 'Practice 05', 'Practice Serif',
            'Practice Regular', 'TrueType', 'Regular', 'Upright', 150000);
        RAISE EXCEPTION 'An ambiguous typeface was accepted';
    EXCEPTION
        WHEN cardinality_violation THEN
            RAISE NOTICE 'Ambiguous typeface rejected';
    END;
END;
$$;

ROLLBACK;
