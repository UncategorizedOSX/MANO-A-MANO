-- =====================================================================
-- MANO A MANO — Permisos explícitos (mínimo privilegio)
-- Los proyectos nuevos de Supabase ya no otorgan SELECT/INSERT/UPDATE/DELETE
-- automáticamente sobre las tablas de "public" (sí otorgaban TRUNCATE, que
-- saltea RLS). Acá se definen los permisos exactos que usa la app; RLS sigue
-- decidiendo QUÉ filas puede tocar cada persona.
-- =====================================================================

revoke all on all tables in schema public from anon, authenticated;

-- Lectura (RLS filtra las filas)
grant select on
  public.profiles, public.private_profiles, public.story_categories,
  public.stories, public.story_updates, public.comments, public.supports,
  public.saved_stories, public.contributions, public.reports,
  public.stories_feed, public.comments_with_author, public.contributions_with_alias
to authenticated;

-- Altas
grant insert on
  public.stories, public.story_updates, public.comments, public.supports,
  public.saved_stories, public.contributions, public.reports
to authenticated;

-- Bajas
grant delete on
  public.stories, public.story_updates, public.comments, public.supports, public.saved_stories
to authenticated;

-- Modificaciones sólo en las columnas permitidas
grant update (alias, avatar_url, avatar_path, bio, show_location, allow_comments)
  on public.profiles to authenticated;
grant update (title, body, category, image_url, image_path, image_thumb_url, image_thumb_path,
              image_blurhash, image_aspect, location_text, goal_amount, currency,
              payment_method, payment_info, status, urgency_level, urgency_reason,
              help_types, help_description)
  on public.stories to authenticated;
grant update (status) on public.contributions to authenticated;

-- Funciones expuestas
grant execute on function public.is_alias_available(text) to anon, authenticated;
grant execute on function public.delete_my_account() to authenticated;
