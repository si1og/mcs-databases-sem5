CREATE OR REPLACE PROCEDURE public.add_typeface(
    p_last_name text,
    p_first_name text,
    p_middle_name text,
    p_organization text,
    p_email text,
    p_category text,
    p_family text,
    p_typeface text,
    p_format text,
    p_weight text,
    p_slope text,
    p_file_size integer
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_format integer;
    v_weight integer;
    v_slope integer;
    v_author integer;
    v_category integer;
    v_family integer;
    v_typeface integer;
BEGIN
    IF p_file_size IS NULL OR p_file_size <= 0 THEN
        RAISE EXCEPTION 'File size must be positive'
            USING ERRCODE = '22023';
    END IF;

    v_format := (SELECT id_format FROM public.format WHERE name = p_format);
    v_weight := (SELECT id_weight FROM public.weight WHERE name = p_weight);
    v_slope := (SELECT id_slope FROM public.slope WHERE name = p_slope);
    IF v_format IS NULL OR v_weight IS NULL OR v_slope IS NULL THEN
        RAISE EXCEPTION 'Unknown format, weight or slope: %, %, %',
            p_format, p_weight, p_slope USING ERRCODE = '22023';
    END IF;

    -- Serialize calls while checking keys that lack UNIQUE constraints.
    PERFORM pg_advisory_xact_lock(5, 1);

    SELECT id_author INTO v_author
    FROM public.author WHERE email = p_email;
    IF v_author IS NULL THEN
        INSERT INTO public.author (last_name, first_name, middle_name,
                                   organization, email)
        VALUES (p_last_name, p_first_name, nullif(trim(p_middle_name), ''),
                p_organization, p_email)
        RETURNING id_author INTO v_author;
    END IF;

    v_category := (SELECT id_category FROM public.category
                   WHERE name = p_category);
    IF v_category IS NULL THEN
        INSERT INTO public.category (name) VALUES (p_category)
        RETURNING id_category INTO v_category;
    END IF;

    v_family := (SELECT id_font_family FROM public.font_family
                 WHERE name = p_family AND id_author = v_author
                   AND id_category = v_category);
    IF v_family IS NULL THEN
        INSERT INTO public.font_family (name, id_author, id_category)
        VALUES (p_family, v_author, v_category)
        RETURNING id_font_family INTO v_family;

        UPDATE public.category
        SET font_family_count = font_family_count + 1
        WHERE id_category = v_category;
    END IF;

    BEGIN
        SELECT id_typeface INTO STRICT v_typeface
        FROM public.typeface
        WHERE name = p_typeface AND id_font_family = v_family
          AND id_format = v_format AND id_weight = v_weight
          AND id_slope = v_slope;
    EXCEPTION
        WHEN no_data_found THEN v_typeface := NULL;
        WHEN too_many_rows THEN
            RAISE EXCEPTION 'Ambiguous typeface % in font family %',
                p_typeface, p_family USING ERRCODE = '21000';
    END;

    IF v_typeface IS NULL THEN
        INSERT INTO public.typeface (name, id_font_family, id_format,
                                     id_weight, id_slope, file_size)
        VALUES (p_typeface, v_family, v_format, v_weight, v_slope, p_file_size);

        UPDATE public.font_family
        SET typeface_count = typeface_count + 1
        WHERE id_font_family = v_family;
    ELSE
        UPDATE public.typeface
        SET file_size = p_file_size
        WHERE id_typeface = v_typeface AND file_size <> p_file_size;
    END IF;
END;
$$;
