-- =====================================================================
-- MANO A MANO — Acceso sólo con alias
-- * Se puede entrar sin email ni contraseña (usuarios anónimos de Supabase
--   Auth). La cuenta es real: RLS sigue atando cada dato a su autor.
-- * La mayoría de edad pasa a ser una declaración explícita ("soy mayor de
--   18"); la fecha de nacimiento queda opcional.
-- * Límites anti-spam, porque crear una cuenta ahora es inmediato.
-- REQUIERE: Authentication → Sign In / Providers → "Allow anonymous sign-ins".
-- =====================================================================

alter table public.private_profiles
  alter column birth_date drop not null,
  add column adult_declared_at timestamptz;

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_alias text := trim(new.raw_user_meta_data ->> 'alias');
  v_adult boolean := coalesce((new.raw_user_meta_data ->> 'adult_confirmed')::boolean, false);
  v_birth date;
begin
  if new.raw_user_meta_data ? 'birth_date' then
    begin
      v_birth := (new.raw_user_meta_data ->> 'birth_date')::date;
    exception when others then
      raise exception 'Fecha de nacimiento inválida';
    end;
    if v_birth > (current_date - interval '18 years') then
      raise exception 'Tenés que ser mayor de 18 años para registrarte';
    end if;
    v_adult := true;
  end if;
  if not v_adult then
    raise exception 'Tenés que declarar que sos mayor de 18 años';
  end if;
  if v_alias is null or v_alias = '' then
    raise exception 'El alias es obligatorio';
  end if;

  insert into public.profiles (id, alias) values (new.id, v_alias);
  insert into public.private_profiles (id, birth_date, adult_declared_at)
    values (new.id, v_birth, now());
  return new;
end $$;

-- ---------- Límites anti-spam ----------
create or replace function public.enforce_rate_limit() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_count int;
  v_max int;
  v_window interval;
  v_label text;
begin
  -- Dentro de una función security definer current_user es el dueño de la
  -- función; por eso se identifica a la persona con auth.uid(). Sin sesión
  -- (procesos del servidor / administración) no hay límite.
  if auth.uid() is null then
    return new;
  end if;
  case tg_table_name
    when 'stories' then
      v_max := 3; v_window := interval '24 hours'; v_label := 'historias por día';
      select count(*) into v_count from stories
       where author_id = auth.uid() and created_at > now() - v_window;
    when 'comments' then
      v_max := 30; v_window := interval '1 hour'; v_label := 'comentarios por hora';
      select count(*) into v_count from comments
       where author_id = auth.uid() and created_at > now() - v_window;
    when 'story_updates' then
      v_max := 10; v_window := interval '24 hours'; v_label := 'novedades por día';
      select count(*) into v_count from story_updates
       where author_id = auth.uid() and created_at > now() - v_window;
    when 'contributions' then
      v_max := 20; v_window := interval '24 hours'; v_label := 'aportes registrados por día';
      select count(*) into v_count from contributions
       where contributor_id = auth.uid() and created_at > now() - v_window;
    when 'reports' then
      v_max := 20; v_window := interval '24 hours'; v_label := 'denuncias por día';
      select count(*) into v_count from reports
       where reporter_id = auth.uid() and created_at > now() - v_window;
    else
      return new;
  end case;
  if v_count >= v_max then
    raise exception 'Llegaste al límite de % %. Probá más tarde.', v_max, v_label;
  end if;
  return new;
end $$;

create trigger stories_rate_limit before insert on public.stories
  for each row execute function public.enforce_rate_limit();
create trigger comments_rate_limit before insert on public.comments
  for each row execute function public.enforce_rate_limit();
create trigger story_updates_rate_limit before insert on public.story_updates
  for each row execute function public.enforce_rate_limit();
create trigger contributions_rate_limit before insert on public.contributions
  for each row execute function public.enforce_rate_limit();
create trigger reports_rate_limit before insert on public.reports
  for each row execute function public.enforce_rate_limit();
