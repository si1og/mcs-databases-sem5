SELECT
    middle_name
FROM author
WHERE email = 'practice05-suite@example.test';

SELECT description, icon
FROM category
WHERE name = 'P05 Suite Category A';

SELECT year_created, description
FROM font_family
WHERE name = 'P05 Suite Family A';

SELECT year_released, description
FROM format
WHERE name = 'P05 Suite Format A';

ROLLBACK;
