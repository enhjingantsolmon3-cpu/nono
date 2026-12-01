# Class Trip Color Wheel (Supabase + GitHub Pages)

1. supabase.com -> New project (remember the database password it asks for; it is not the teacher password).
2. SQL Editor -> New query -> paste all of `supabase.sql` -> Run.
3. Set the teacher password (run this alone in the SQL Editor, with YOUR password; do not save it in any file):
   insert into settings(key, value) values ('teacher_hash', extensions.crypt('YOUR-PASSWORD', extensions.gen_salt('bf')))
   on conflict (key) do update set value = excluded.value;
4. Project Settings -> API: copy the Project URL and the public (anon / publishable) key into `config.js`.
5. Upload everything in this folder to a GitHub repo, then Settings -> Pages -> Deploy from branch -> main / root.
