-- Второй вызов: NULL в необязательных параметрах
CALL add_typeface(
    p_author_last_name => 'Testov-Updated',
    p_author_first_name => 'Alex-Updated',
    p_author_middle_name => NULL,
    p_author_organization => 'P05 Updated Foundry',
    p_author_email => 'practice05-suite@example.test',
    p_category_name => 'P05 Suite Category A',
    p_category_description => NULL,
    p_category_icon => NULL,
    p_font_family_name => 'P05 Suite Family A',
    p_font_family_year_created => NULL,
    p_font_family_description => NULL,
    p_typeface_name => 'P05 Suite Regular',
    p_typeface_file_size => 150000,
    p_format_name => 'P05 Suite Format A',
    p_format_year_released => NULL,
    p_format_description => NULL,
    p_format_web_support => false,
    p_extension_name => 'p05b',
    p_weight_name => 'P05 Suite Weight A',
    p_slope_name => 'P05 Suite Slope A'
);
