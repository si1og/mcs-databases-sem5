BEGIN;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM public.author
        WHERE email IN (
            'practice05@example.test',
            'practice05-no-middle@example.test'
        )
    ) THEN
        RAISE EXCEPTION 'Practice 05 author fixture already exists';
    END IF;
END;
$$;

INSERT INTO public.author (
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
