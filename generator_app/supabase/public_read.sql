-- Public can read ALL columns and ALL rows in generators.
-- This exposes serial numbers, locations, maintenance notes, and any other data in this table.
-- Run only if you intentionally want all generator information public.
alter table public.generators enable row level security;
grant usage on schema public to anon;
grant select on public.generators to anon;
revoke insert, update, delete, truncate, references, trigger on public.generators from anon;
drop policy if exists "Public can view generators" on public.generators;
create policy "Public can view generators" on public.generators for select to anon using (true);
-- Existing authenticated administrator write policies remain in place.
