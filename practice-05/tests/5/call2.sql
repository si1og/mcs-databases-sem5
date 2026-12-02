-- Второй вызов: создание автора и гарнитуры в существующей категории
CALL add_typeface(
    p_author_last_name => 'Second',
    p_author_first_name => 'Author',
    p_author_middle_name => NULL,
    p_author_organization => 'P05 Suite Foundry',
    p_author_email => 'practice05-suite-second@example.test',
    p_category_name => 'P05 Suite Category A',
    p_category_description => NULL,
    p_category_icon => NULL,
    p_font_family_name => 'P05 Suite Family C',
    p_font_family_year_created => NULL,
    p_font_family_description => NULL,
    p_typeface_name => 'P05 Suite Italic',
    p_typeface_file_size => 130000,
    p_format_name => 'P05 Suite Format A',
    p_format_year_released => NULL,
    p_format_description => NULL,
    p_format_web_support => true,
    p_extension_name => 'p05a',
    p_weight_name => 'P05 Suite Weight A',
    p_slope_name => 'P05 Suite Slope A'
);
