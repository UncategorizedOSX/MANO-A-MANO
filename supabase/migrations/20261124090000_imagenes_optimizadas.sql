-- =====================================================================
-- MANO A MANO — Imágenes optimizadas
-- La app procesa cada foto en el teléfono (sin EXIF/GPS) y sube:
--   * versión de detalle (≤1600 px)  -> image_url / image_path
--   * miniatura para el feed (≤720 px) -> image_thumb_url / image_thumb_path
--   * blurhash (vista previa difuminada) y proporción ancho/alto
-- =====================================================================
alter table public.stories
  add column image_thumb_url  text,
  add column image_thumb_path text,
  add column image_blurhash   text check (image_blurhash ~ '^[0-9A-Za-z#$%*+,.:;=?@\[\]^_{|}~-]{6,100}$'),
  add column image_aspect     numeric(4,3) check (image_aspect between 0.5 and 2.0);

grant update (image_thumb_url, image_thumb_path, image_blurhash, image_aspect)
  on public.stories to authenticated;

-- Las rutas de Storage deben estar dentro de la carpeta del autor.
alter table public.stories
  add constraint stories_image_paths_owned check (
    (image_path is null or split_part(image_path, '/', 1) = author_id::text)
    and (image_thumb_path is null or split_part(image_thumb_path, '/', 1) = author_id::text));

-- La vista se recrea para incluir las columnas nuevas (s.* se fija al crearla).
drop view public.stories_feed;
create view public.stories_feed with (security_invoker = true) as
select
  s.*,
  p.alias       as author_alias,
  p.avatar_url  as author_avatar_url,
  (s.status = 'active'
     and s.payment_method <> 'none'
     and (s.goal_amount is null or s.raised_amount < s.goal_amount)) as needs_funding,
  exists (select 1 from public.supports su
          where su.story_id = s.id and su.user_id = auth.uid()) as supported_by_me,
  exists (select 1 from public.saved_stories ss
          where ss.story_id = s.id and ss.user_id = auth.uid()) as saved_by_me
from public.stories s
join public.profiles p on p.id = s.author_id;

revoke all on public.stories_feed from anon;
