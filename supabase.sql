-- Testimonials for oktavia's portfolio.
-- Run once in Supabase: SQL Editor → New query → paste → Run.

create table if not exists public.testimonials (
  id          uuid primary key default gen_random_uuid(),
  created_at  timestamptz not null default now(),
  name        text not null check (char_length(name) between 1 and 60),
  role        text not null check (char_length(role) between 1 and 60),
  company     text not null check (char_length(company) between 1 and 60),
  message     text not null check (char_length(message) between 20 and 240),
  photo_url   text check (photo_url is null or char_length(photo_url) <= 300),
  highlight   text check (highlight is null or char_length(highlight) <= 120),
  status      text not null default 'pending' check (status in ('pending','approved','hidden')),
  approved_at timestamptz
);

alter table public.testimonials enable row level security;

-- Visitors: may only add a pending note, and may only read approved ones.
drop policy if exists "visitors add pending" on public.testimonials;
create policy "visitors add pending" on public.testimonials
  for insert to anon
  with check (status = 'pending' and highlight is null and approved_at is null);

drop policy if exists "visitors read approved" on public.testimonials;
create policy "visitors read approved" on public.testimonials
  for select to anon
  using (status = 'approved');

-- You (signed in on /admin.html): read, approve, hide and delete everything.
-- Keep "Allow new users to sign up" OFF in Authentication → Sign In / Providers,
-- so your account is the only signed-in user.
drop policy if exists "owner manages" on public.testimonials;
create policy "owner manages" on public.testimonials
  for all to authenticated
  using (true) with check (true);

-- Make sure the API roles can reach the table (some new projects don't expose new tables by default).
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.testimonials to authenticated;

-- Visitors cannot choose their own id or date.
revoke insert on public.testimonials from anon;
grant insert (name, role, company, message, photo_url) on public.testimonials to anon;
grant select (name, role, company, message, photo_url, highlight, approved_at, created_at, status) on public.testimonials to anon;

-- Photos: public bucket, small webp/jpeg/png only, visitors may only upload into pending/.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('testimonial-photos', 'testimonial-photos', true, 1048576, array['image/webp','image/jpeg','image/png'])
on conflict (id) do update set public = true, file_size_limit = 1048576,
  allowed_mime_types = array['image/webp','image/jpeg','image/png'];

drop policy if exists "visitors upload pending photo" on storage.objects;
create policy "visitors upload pending photo" on storage.objects
  for insert to anon
  with check (bucket_id = 'testimonial-photos' and (storage.foldername(name))[1] = 'pending');

drop policy if exists "owner manages photos" on storage.objects;
create policy "owner manages photos" on storage.objects
  for all to authenticated
  using (bucket_id = 'testimonial-photos') with check (bucket_id = 'testimonial-photos');
