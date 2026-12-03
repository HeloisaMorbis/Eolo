-- ============================================================
-- ÉOLO — SUPORTE À PÁGINA PERFIL E FOTO DO USUÁRIO
-- Execute uma única vez no SQL Editor do Supabase.
-- ============================================================

-- Campo para guardar a URL pública da foto do perfil.
alter table public.usuarios
  add column if not exists foto_perfil text;

-- Bucket público para exibir a foto do perfil no site.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', true, 3145728, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set
  public = true,
  file_size_limit = 3145728,
  allowed_mime_types = array['image/jpeg','image/png','image/webp'];

-- Cada usuário só pode enviar, alterar e excluir arquivos dentro da pasta com seu UUID.
drop policy if exists "Éolo: visualizar fotos de perfil" on storage.objects;
create policy "Éolo: visualizar fotos de perfil"
on storage.objects for select
using (bucket_id = 'avatars');

drop policy if exists "Éolo: enviar própria foto" on storage.objects;
create policy "Éolo: enviar própria foto"
on storage.objects for insert to authenticated
with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Éolo: atualizar própria foto" on storage.objects;
create policy "Éolo: atualizar própria foto"
on storage.objects for update to authenticated
using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text)
with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "Éolo: excluir própria foto" on storage.objects;
create policy "Éolo: excluir própria foto"
on storage.objects for delete to authenticated
using (bucket_id = 'avatars' and (storage.foldername(name))[1] = auth.uid()::text);
