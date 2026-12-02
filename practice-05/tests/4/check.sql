SELECT
    id_author,
    email
FROM author
WHERE email = 'practice05-suite@example.test';

SELECT id_category, name, font_family_count
FROM category
WHERE name = 'P05 Suite Category B';

SELECT id_font_family, name, typeface_count
FROM font_family
WHERE name = 'P05 Suite Family B';

SELECT id_typeface, name, file_size
FROM typeface
WHERE name = 'P05 Suite Book';

ROLLBACK;
