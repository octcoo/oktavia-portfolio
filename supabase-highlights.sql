-- Allows several highlighted phrases per testimonial (separated by commas). Run once in Supabase SQL Editor.
alter table public.testimonials drop constraint if exists testimonials_highlight_check;
alter table public.testimonials add constraint testimonials_highlight_check
  check (highlight is null or char_length(highlight) <= 400);
