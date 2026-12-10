-- Exécuter dans Supabase > SQL Editor > New query, une seule fois.
-- Ce script est réexécutable. Les contributions sont privées; aucune politique de lecture publique n'est créée.
-- Ne mettez jamais de clé service_role dans le site.

create extension if not exists pgcrypto;

-- Album public des mariés (conservé et géré depuis l'espace privé).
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
create policy "Public can view published memories" on public.memories for select to anon, authenticated
  using (published = true or (auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');
drop policy if exists "Wedding admin can insert memories" on public.memories;
create policy "Wedding admin can insert memories" on public.memories for insert to authenticated
  with check ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com' and created_by = auth.uid());
drop policy if exists "Wedding admin can update memories" on public.memories;
create policy "Wedding admin can update memories" on public.memories for update to authenticated
  using ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com')
  with check ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');
drop policy if exists "Wedding admin can delete memories" on public.memories;
create policy "Wedding admin can delete memories" on public.memories for delete to authenticated
  using ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');

-- Contributions privées. Les visiteurs peuvent seulement envoyer; seul l'admin peut lire/modifier/supprimer.
create table if not exists public.contributions (
  id uuid primary key,
  full_name text not null check (char_length(btrim(full_name)) between 2 and 120),
  relationship text not null check (char_length(btrim(relationship)) between 1 and 80),
  message text not null check (char_length(btrim(message)) between 1 and 3000),
  audio_path text,
  photo_paths text[] not null default '{}',
  created_at timestamptz not null default now(),
  constraint contributions_max_eight_photos check (cardinality(photo_paths) <= 8),
  constraint contributions_audio_under_id check (audio_path is null or split_part(audio_path, '/', 1) = id::text),
  constraint contributions_photos_under_id check (not exists (select 1 from unnest(photo_paths) p where split_part(p, '/', 1) <> id::text))
);
alter table public.contributions enable row level security;
revoke all on public.contributions from anon, authenticated;
grant insert (id, full_name, relationship, message, audio_path, photo_paths) on public.contributions to anon, authenticated;
grant select, delete on public.contributions to authenticated;
drop policy if exists "Visitors can submit private contributions" on public.contributions;
create policy "Visitors can submit private contributions" on public.contributions for insert to anon, authenticated
  with check (char_length(btrim(full_name)) between 2 and 120 and char_length(btrim(relationship)) between 1 and 80
    and char_length(btrim(message)) between 1 and 3000 and cardinality(photo_paths) <= 8
    and (audio_path is null or split_part(audio_path, '/', 1) = id::text)
    and not exists (select 1 from unnest(photo_paths) p where split_part(p, '/', 1) <> id::text));
drop policy if exists "Only wedding admin can read contributions" on public.contributions;
create policy "Only wedding admin can read contributions" on public.contributions for select to authenticated
  using ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');
drop policy if exists "Only wedding admin can delete contributions" on public.contributions;
create policy "Only wedding admin can delete contributions" on public.contributions for delete to authenticated
  using ((auth.jwt() ->> 'email') = 'gloirekamundu@gmail.com');

-- Album du couple : public en lecture, admin uniquement en écriture.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('wedding-photos','wedding-photos',true,8388608,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=true,file_size_limit=8388608,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists "Wedding admin can upload photos" on storage.objects;
create policy "Wedding admin can upload photos" on storage.objects for insert to authenticated
  with check (bucket_id='wedding-photos' and (select auth.jwt() ->> 'email')='gloirekamundu@gmail.com');
drop policy if exists "Wedding admin can delete photos" on storage.objects;
create policy "Wedding admin can delete photos" on storage.objects for delete to authenticated
  using (bucket_id='wedding-photos' and (select auth.jwt() ->> 'email')='gloirekamundu@gmail.com');

-- Fichiers des invités : buckets privés. Visiteurs peuvent déposer, aucun accès public en lecture;
-- les fichiers ne sont lisibles que par l'admin connecté via des URL signées temporaires.
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('private-contribution-photos','private-contribution-photos',false,8388608,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false,file_size_limit=8388608,allowed_mime_types=array['image/jpeg','image/png','image/webp'];
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('private-contribution-audio','private-contribution-audio',false,10485760,array['audio/webm','audio/ogg','audio/mp4','audio/aac','audio/mpeg'])
on conflict (id) do update set public=false,file_size_limit=10485760,allowed_mime_types=array['audio/webm','audio/ogg','audio/mp4','audio/aac','audio/mpeg'];

drop policy if exists "Visitors can upload private contribution photos" on storage.objects;
create policy "Visitors can upload private contribution photos" on storage.objects for insert to anon, authenticated
  with check (bucket_id='private-contribution-photos' and array_length(storage.foldername(name),1)=1
    and (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
drop policy if exists "Admin can read private contribution photos" on storage.objects;
create policy "Admin can read private contribution photos" on storage.objects for select to authenticated
  using (bucket_id='private-contribution-photos' and (select auth.jwt() ->> 'email')='gloirekamundu@gmail.com');
drop policy if exists "Admin can delete private contribution photos" on storage.objects;
create policy "Admin can delete private contribution photos" on storage.objects for delete to authenticated
  using (bucket_id='private-contribution-photos' and (select auth.jwt() ->> 'email')='gloirekamundu@gmail.com');

drop policy if exists "Visitors can upload private contribution audio" on storage.objects;
create policy "Visitors can upload private contribution audio" on storage.objects for insert to anon, authenticated
  with check (bucket_id='private-contribution-audio' and array_length(storage.foldername(name),1)=1
    and (storage.foldername(name))[1] ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');
drop policy if exists "Admin can read private contribution audio" on storage.objects;
create policy "Admin can read private contribution audio" on storage.objects for select to authenticated
  using (bucket_id='private-contribution-audio' and (select auth.jwt() ->> 'email')='gloirekamundu@gmail.com');
drop policy if exists "Admin can delete private contribution audio" on storage.objects;
create policy "Admin can delete private contribution audio" on storage.objects for delete to authenticated
  using (bucket_id='private-contribution-audio' and (select auth.jwt() ->> 'email')='gloirekamundu@gmail.com');
