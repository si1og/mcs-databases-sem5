-- Временно снимаем ограничение, чтобы проверить защиту самой процедуры
ALTER TABLE author DROP CONSTRAINT author_email_key;

-- Ручное добавление автора с тем же естественным ключом
INSERT INTO author (
    last_name,
    first_name,
    middle_name,
    organization,
    email
)
VALUES (
    'Ambiguous',
    'Author',
    NULL,
    'P05 Ambiguous Foundry',
    'practice05-ambiguous@example.test'
);

SAVEPOINT before_ambiguous_call;

-- Поиск автора должен завершиться ошибкой из-за двух совпадений
CALL add_typeface(
    p_author_last_name => 'Ambiguous',
    p_author_first_name => 'Author',
    p_author_middle_name => NULL,
    p_author_organization => 'P05 Ambiguous Foundry',
    p_author_email => 'practice05-ambiguous@example.test',
    p_category_name => 'P05 Ambiguous Category',
    p_category_description => NULL,
    p_category_icon => NULL,
    p_font_family_name => 'P05 Ambiguous Family',
    p_font_family_year_created => NULL,
    p_font_family_description => NULL,
    p_typeface_name => 'P05 Ambiguous Regular',
    p_typeface_file_size => 100000,
    p_format_name => 'P05 Ambiguous Format',
    p_format_year_released => NULL,
    p_format_description => NULL,
    p_format_web_support => true,
    p_extension_name => 'p05x',
    p_weight_name => 'P05 Ambiguous Weight',
    p_slope_name => 'P05 Ambiguous Slope'
);

ROLLBACK TO SAVEPOINT before_ambiguous_call;
