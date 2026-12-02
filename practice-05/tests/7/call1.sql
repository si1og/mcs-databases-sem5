BEGIN;

-- Первый вызов: заполнение необязательных полей
CALL add_typeface(
    p_author_last_name => 'Testov-Updated',
    p_author_first_name => 'Alex-Updated',
    p_author_middle_name => 'Middle',
    p_author_organization => 'P05 Updated Foundry',
    p_author_email => 'practice05-suite@example.test',
    p_category_name => 'P05 Suite Category A',
    p_category_description => 'Updated category',
    p_category_icon => 'updated.svg',
    p_font_family_name => 'P05 Suite Family A',
    p_font_family_year_created => 2025,
    p_font_family_description => 'Updated family',
    p_typeface_name => 'P05 Suite Regular',
    p_typeface_file_size => 150000,
    p_format_name => 'P05 Suite Format A',
    p_format_year_released => 2025,
    p_format_description => 'Updated format',
    p_format_web_support => false,
    p_extension_name => 'p05b',
    p_weight_name => 'P05 Suite Weight A',
    p_slope_name => 'P05 Suite Slope A'
);
