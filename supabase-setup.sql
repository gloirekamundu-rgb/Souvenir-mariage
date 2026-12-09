-- Exécuter ce script une seule fois dans Supabase > SQL Editor > New query.
-- L'accès admin est limité à gloirekamundu@gmail.com. N'ajoutez jamais une clé service_role au site.

create table if not exists public.memories (
  id uuid primary key default gen_random_uuid(),
  image_path text not null,
  caption text not null check (char_length(caption) between 1 and 180),
  published boolean not null default false,
  created_by uuid not null default auth.uid(),
  created_at timestamptz not null default now()
);

alter table public.memories enable row level security;
grant select on public.memories to anon, authenticated;
grant insert, update, delete on public.memories to authenticated;

drop policy if exists "Public can view published memories" on public.memories;
create policy "Public can view published memories" on public.memories
  for select to anon, authenticated
  using (published = true or (auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');

drop policy if exists "Wedding admin can insert memories" on public.memories;
create policy "Wedding admin can insert memories" on public.memories
  for insert to authenticated
  with check ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com' and created_by = auth.uid());

drop policy if exists "Wedding admin can update memories" on public.memories;
create policy "Wedding admin can update memories" on public.memories
  for update to authenticated
  using ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');

drop policy if exists "Wedding admin can delete memories" on public.memories;
create policy "Wedding admin can delete memories" on public.memories
  for delete to authenticated
  using ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('wedding-photos', 'wedding-photos', true, 8388608, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 8388608, allowed_mime_types = array['image/jpeg','image/png','image/webp'];

drop policy if exists "Wedding admin can upload photos" on storage.objects;
create policy "Wedding admin can upload photos" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'wedding-photos' and (select auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');

drop policy if exists "Wedding admin can delete photos" on storage.objects;
create policy "Wedding admin can delete photos" on storage.objects
  for delete to authenticated
  using (bucket_id = 'wedding-photos' and (select auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');
