DROP PROCEDURE IF EXISTS add_typeface(
    text, text, text, text, text, text,
    text, text, text, text, text, integer
);

CREATE OR REPLACE PROCEDURE add_typeface(
    IN p_author_last_name text,
    IN p_author_first_name text,
    IN p_author_middle_name text,
    IN p_author_organization text,
    IN p_author_email text,
    IN p_category_name text,
    IN p_category_description text,
    IN p_category_icon text,
    IN p_font_family_name text,
    IN p_font_family_year_created integer,
    IN p_font_family_description text,
    IN p_typeface_name text,
    IN p_typeface_file_size integer,
    IN p_format_name text,
    IN p_format_year_released integer,
    IN p_format_description text,
    IN p_format_web_support boolean,
    IN p_extension_name text,
    IN p_weight_name text,
    IN p_slope_name text
)
LANGUAGE plpgsql
SET search_path TO public, pg_temp
AS $$
DECLARE
    v_extension_id integer;
    v_format_id integer;
    v_weight_id integer;
    v_slope_id integer;
    v_author_id integer;
    v_category_id integer;
    v_font_family_id integer;
    v_typeface_id integer;
BEGIN
    IF p_typeface_file_size IS NULL OR p_typeface_file_size <= 0 THEN
        RAISE EXCEPTION 'Размер файла должен быть больше нуля'
            USING ERRCODE = '22023';
    END IF;

    IF p_author_last_name IS NULL
        OR p_author_first_name IS NULL
        OR p_author_organization IS NULL
        OR p_author_email IS NULL
        OR p_category_name IS NULL
        OR p_font_family_name IS NULL
        OR p_typeface_name IS NULL
        OR p_format_name IS NULL
        OR p_format_web_support IS NULL
        OR p_extension_name IS NULL
        OR p_weight_name IS NULL
        OR p_slope_name IS NULL
    THEN
        RAISE EXCEPTION 'Обязательные параметры не могут быть NULL'
            USING ERRCODE = '22004';
    END IF;

    -- блокируем параллельные вызовы
    PERFORM pg_advisory_xact_lock(5, 1);

    v_extension_id := (
        SELECT id_extension
        FROM extension
        WHERE name = p_extension_name
    );

    IF v_extension_id IS NULL THEN
        INSERT INTO extension (name)
        VALUES (p_extension_name)
        RETURNING id_extension INTO v_extension_id;
    END IF;

    v_format_id := (
        SELECT id_format
        FROM format
        WHERE name = p_format_name
    );

    IF v_format_id IS NULL THEN
        INSERT INTO format (
            name,
            id_extension,
            year_released,
            description,
            web_support
        )
        VALUES (
            p_format_name,
            v_extension_id,
            p_format_year_released,
            p_format_description,
            p_format_web_support
        )
        RETURNING id_format INTO v_format_id;
    ELSE
        UPDATE format AS f
        SET id_extension = v_extension_id,
            year_released = coalesce(
                p_format_year_released,
                f.year_released
            ),
            description = coalesce(
                p_format_description,
                f.description
            ),
            web_support = p_format_web_support
        WHERE f.id_format = v_format_id;
    END IF;

    v_weight_id := (
        SELECT id_weight
        FROM weight
        WHERE name = p_weight_name
    );

    IF v_weight_id IS NULL THEN
        INSERT INTO weight (name)
        VALUES (p_weight_name)
        RETURNING id_weight INTO v_weight_id;
    END IF;

    v_slope_id := (
        SELECT id_slope
        FROM slope
        WHERE name = p_slope_name
    );

    IF v_slope_id IS NULL THEN
        INSERT INTO slope (name)
        VALUES (p_slope_name)
        RETURNING id_slope INTO v_slope_id;
    END IF;

    v_author_id := (
        SELECT id_author
        FROM author
        WHERE email = p_author_email
    );

    IF v_author_id IS NULL THEN
        INSERT INTO author (
            last_name,
            first_name,
            middle_name,
            organization,
            email
        )
        VALUES (
            p_author_last_name,
            p_author_first_name,
            nullif(trim(p_author_middle_name), ''),
            p_author_organization,
            p_author_email
        )
        RETURNING id_author INTO v_author_id;
    ELSE
        UPDATE author AS a
        SET last_name = p_author_last_name,
            first_name = p_author_first_name,
            middle_name = coalesce(
                nullif(trim(p_author_middle_name), ''),
                a.middle_name
            ),
            organization = p_author_organization
        WHERE a.id_author = v_author_id;
    END IF;

    v_category_id := (
        SELECT id_category
        FROM category
        WHERE name = p_category_name
    );

    IF v_category_id IS NULL THEN
        INSERT INTO category (name, description, icon)
        VALUES (
            p_category_name,
            p_category_description,
            p_category_icon
        )
        RETURNING id_category INTO v_category_id;
    ELSE
        UPDATE category AS c
        SET description = coalesce(
                p_category_description,
                c.description
            ),
            icon = coalesce(p_category_icon, c.icon)
        WHERE c.id_category = v_category_id;
    END IF;

    v_font_family_id := (
        SELECT id_font_family
        FROM font_family
        WHERE name = p_font_family_name
          AND id_author = v_author_id
          AND id_category = v_category_id
    );

    IF v_font_family_id IS NULL THEN
        INSERT INTO font_family (
            name,
            year_created,
            description,
            id_category,
            id_author
        )
        VALUES (
            p_font_family_name,
            p_font_family_year_created,
            p_font_family_description,
            v_category_id,
            v_author_id
        )
        RETURNING id_font_family INTO v_font_family_id;

        UPDATE category
        SET font_family_count = font_family_count + 1
        WHERE id_category = v_category_id;
    ELSE
        UPDATE font_family AS ff
        SET year_created = coalesce(
                p_font_family_year_created,
                ff.year_created
            ),
            description = coalesce(
                p_font_family_description,
                ff.description
            )
        WHERE ff.id_font_family = v_font_family_id;
    END IF;

    v_typeface_id := (
        SELECT id_typeface
        FROM typeface
        WHERE name = p_typeface_name
          AND id_font_family = v_font_family_id
          AND id_format = v_format_id
          AND id_weight = v_weight_id
          AND id_slope = v_slope_id
    );

    IF v_typeface_id IS NULL THEN
        INSERT INTO typeface (
            name,
            id_weight,
            id_slope,
            file_size,
            id_font_family,
            id_format
        )
        VALUES (
            p_typeface_name,
            v_weight_id,
            v_slope_id,
            p_typeface_file_size,
            v_font_family_id,
            v_format_id
        );

        UPDATE font_family
        SET typeface_count = typeface_count + 1
        WHERE id_font_family = v_font_family_id;
    ELSE
        UPDATE typeface
        SET file_size = p_typeface_file_size
        WHERE id_typeface = v_typeface_id;
    END IF;
END;
$$;
