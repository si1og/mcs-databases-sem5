SELECT
    (SELECT count(*) FROM author
     WHERE email = 'practice05-suite@example.test') AS author_count,
    (SELECT count(*) FROM category
     WHERE name = 'P05 Suite Category A') AS category_count,
    (SELECT count(*) FROM font_family
     WHERE name = 'P05 Suite Family A') AS font_family_count,
    (SELECT count(*) FROM typeface
     WHERE name = 'P05 Suite Regular') AS typeface_count;

SELECT name, font_family_count
FROM category
WHERE name = 'P05 Suite Category A';

SELECT name, typeface_count
FROM font_family
WHERE name = 'P05 Suite Family A';

ROLLBACK;
