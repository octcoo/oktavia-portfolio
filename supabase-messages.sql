-- Notes sent from /contact, so /admin#email can list them and suggest a reply.
-- Run once in Supabase: SQL Editor → New query → paste → Run. Safe to run again.

create table if not exists public.contact_messages (
  id         uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  topic      text not null check (char_length(topic) between 1 and 120),
  name       text not null check (char_length(name) between 1 and 80),
  email      text not null check (char_length(email) between 5 and 200),
  company    text check (company is null or char_length(company) <= 120),
  message    text not null check (char_length(message) between 1 and 4000),
  replied_at timestamptz
);

alter table public.contact_messages enable row level security;

-- Visitors: may only add a note. There is no read policy for them, so nobody can read these from the site.
drop policy if exists "visitors send notes" on public.contact_messages;
create policy "visitors send notes" on public.contact_messages
  for insert to anon
  with check (replied_at is null);

-- You (signed in on /admin): read, mark as replied and delete.
-- Keep "Allow new users to sign up" OFF in Authentication → Sign In / Providers:
-- any signed-in user can read these notes.
drop policy if exists "owner manages notes" on public.contact_messages;
create policy "owner manages notes" on public.contact_messages
  for all to authenticated
  using (true) with check (true);

revoke all on public.contact_messages from anon;
grant insert (topic, name, email, company, message) on public.contact_messages to anon;
grant select, update, delete on public.contact_messages to authenticated;
