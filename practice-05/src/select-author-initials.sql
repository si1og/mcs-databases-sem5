SELECT a.last_name, a.first_name, a.middle_name,
  author_initials(a.last_name, a.first_name, a.middle_name) AS initials
FROM author AS a
ORDER BY a.middle_name NULLS LAST
LIMIT 40;
