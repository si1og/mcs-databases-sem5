CREATE OR REPLACE FUNCTION public.author_initials(
    p_last_name text,
    p_first_name text,
    p_middle_name text
)
RETURNS text
LANGUAGE sql
IMMUTABLE
AS $$
    SELECT trim(p_last_name) || ' ' ||
           upper(left(trim(p_first_name), 1)) || '.' ||
           coalesce(upper(left(nullif(trim(p_middle_name), ''), 1))
                    || '.', '');
$$;
