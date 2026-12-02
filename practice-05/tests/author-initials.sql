BEGIN;

INSERT INTO author (
    last_name,
    first_name,
    middle_name,
    organization,
    email
)
VALUES
    ('Taylor', 'Morgan', 'Lee', 'Practice Foundry',
     'practice05@example.test'),
    ('Smith', 'Alex', NULL, 'Practice Foundry',
     'practice05-no-middle@example.test');

\ir ../src/select-author-initials.sql

ROLLBACK;
