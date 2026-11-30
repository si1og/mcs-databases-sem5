SELECT a.last_name, a.first_name, a.middle_name,
       public.author_initials(a.last_name, a.first_name, a.middle_name)
           AS initials
FROM public.author AS a
WHERE a.email IN ('practice05@example.test',
                  'practice05-no-middle@example.test')
ORDER BY a.middle_name NULLS LAST;
