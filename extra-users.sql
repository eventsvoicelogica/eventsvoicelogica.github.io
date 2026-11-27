-- Πρόσβαση και σε χρήστες ΕΚΤΟΣ @voicelogica.ai (συνεργάτες, freelancers κ.λπ.)
-- Τρέξε το μία φορά: Supabase → SQL Editor → New query → Paste → Run.

-- 1. Λίστα με επιπλέον επιτρεπόμενα emails
create table if not exists public.allowed_emails (
  email text primary key,
  note text,
  added_at timestamptz not null default now()
);
alter table public.allowed_emails enable row level security;
-- (χωρίς policies: τη λίστα τη βλέπεις και την αλλάζεις μόνο εσύ από το Supabase dashboard)

-- 2. Ο κανόνας πρόσβασης: email @voicelogica.ai Ή email που υπάρχει στη λίστα
create or replace function public.is_team() returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(
    lower(auth.jwt() ->> 'email') like '%@voicelogica.ai'
    or exists (select 1 from public.allowed_emails a
               where lower(a.email) = lower(auth.jwt() ->> 'email')),
    false)
$$;

-- 3. Πρόσθεσε εδώ όσα emails θέλεις (ένα ανά γραμμή, με κόμμα ανάμεσα):
insert into public.allowed_emails (email, note) values
  ('onoma@example.com', 'π.χ. συνεργάτης για περίπτερα')
on conflict (email) do nothing;
