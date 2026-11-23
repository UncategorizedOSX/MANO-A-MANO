-- =====================================================================
-- MANO A MANO — Esquema inicial
-- Supabase / PostgreSQL. Todas las tablas expuestas tienen RLS activo.
-- =====================================================================

create extension if not exists citext;

-- ---------------------------------------------------------------------
-- Tipos
-- ---------------------------------------------------------------------
create type public.account_status as enum ('active', 'suspended');
create type public.story_status as enum ('active', 'completed', 'closed', 'hidden');
create type public.contribution_status as enum ('pending', 'confirmed', 'rejected');
create type public.payment_method as enum ('none', 'link', 'bank_alias');

-- ---------------------------------------------------------------------
-- Perfiles públicos (nunca contienen email ni datos sensibles)
-- ---------------------------------------------------------------------
create table public.profiles (
  id                uuid primary key references auth.users (id) on delete cascade,
  alias             citext not null unique
                    check (alias ~ '^[A-Za-z0-9_.áéíóúÁÉÍÓÚñÑ]{3,30}$'),
  avatar_url        text,
  avatar_path       text,
  bio               text check (char_length(bio) <= 500),
  account_status    public.account_status not null default 'active',
  show_location     boolean not null default true,
  allow_comments    boolean not null default true,
  alias_changed_at  timestamptz,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);

-- Datos privados: sólo los ve su dueño.
create table public.private_profiles (
  id          uuid primary key references public.profiles (id) on delete cascade,
  birth_date  date not null,
  accepted_terms_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- Historias
-- ---------------------------------------------------------------------
create table public.stories (
  id                  uuid primary key default gen_random_uuid(),
  author_id           uuid not null references public.profiles (id) on delete cascade,
  title               text not null check (char_length(title) between 5 and 120),
  body                text not null check (char_length(body) between 20 and 10000),
  category            text not null check (category in (
                        'salud','alimentacion','vivienda','trabajo','educacion',
                        'emergencia','discapacidad','animales','otro')),
  image_url           text,
  image_path          text,
  location_text       text check (char_length(location_text) <= 100),
  goal_amount         numeric(14,2) check (goal_amount is null or goal_amount > 0),
  currency            text not null default 'ARS' check (currency ~ '^[A-Z]{3}$'),
  payment_method      public.payment_method not null default 'none',
  payment_info        text check (char_length(payment_info) <= 300),
  raised_amount       numeric(14,2) not null default 0,
  contributors_count  integer not null default 0,
  supports_count      integer not null default 0,
  comments_count      integer not null default 0,
  status              public.story_status not null default 'active',
  completed_at        timestamptz,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  constraint payment_info_required check (
    payment_method = 'none' or payment_info is not null)
);
create index stories_feed_idx on public.stories (status, created_at desc);
create index stories_author_idx on public.stories (author_id, created_at desc);
create index stories_category_idx on public.stories (category, created_at desc);

-- Actualizaciones de la historia ("cómo sigue", desenlace)
create table public.story_updates (
  id          uuid primary key default gen_random_uuid(),
  story_id    uuid not null references public.stories (id) on delete cascade,
  author_id   uuid not null references public.profiles (id) on delete cascade,
  body        text not null check (char_length(body) between 1 and 5000),
  created_at  timestamptz not null default now()
);
create index story_updates_story_idx on public.story_updates (story_id, created_at desc);

-- Comentarios
create table public.comments (
  id          uuid primary key default gen_random_uuid(),
  story_id    uuid not null references public.stories (id) on delete cascade,
  author_id   uuid not null references public.profiles (id) on delete cascade,
  body        text not null check (char_length(body) between 1 and 1000),
  is_hidden   boolean not null default false,
  created_at  timestamptz not null default now()
);
create index comments_story_idx on public.comments (story_id, created_at);

-- "Acompañar" (apoyo emocional)
create table public.supports (
  story_id    uuid not null references public.stories (id) on delete cascade,
  user_id     uuid not null references public.profiles (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (story_id, user_id)
);

-- Historias guardadas
create table public.saved_stories (
  user_id     uuid not null references public.profiles (id) on delete cascade,
  story_id    uuid not null references public.stories (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (user_id, story_id)
);

-- Colaboraciones económicas.
-- El dinero NO pasa por la plataforma en esta versión: quien colabora paga
-- por el medio que indicó el autor y registra su aporte; el autor lo confirma.
-- Sólo los aportes confirmados suman al monto reunido.
create table public.contributions (
  id              uuid primary key default gen_random_uuid(),
  story_id        uuid not null references public.stories (id) on delete cascade,
  contributor_id  uuid references public.profiles (id) on delete set null,
  amount          numeric(14,2) not null check (amount > 0 and amount <= 100000000),
  message         text check (char_length(message) <= 500),
  is_anonymous    boolean not null default false,
  status          public.contribution_status not null default 'pending',
  created_at      timestamptz not null default now(),
  reviewed_at     timestamptz
);
create index contributions_story_idx on public.contributions (story_id, created_at desc);
create index contributions_contributor_idx on public.contributions (contributor_id);

-- Denuncias (moderación)
create table public.reports (
  id           uuid primary key default gen_random_uuid(),
  reporter_id  uuid references public.profiles (id) on delete set null,
  target_type  text not null check (target_type in ('story','comment','profile')),
  target_id    uuid not null,
  reason       text not null check (reason in (
                 'fraude','spam','odio','contenido_inapropiado','datos_personales','otro')),
  details      text check (char_length(details) <= 1000),
  created_at   timestamptz not null default now(),
  unique (reporter_id, target_type, target_id)
);

-- =====================================================================
-- Funciones y triggers
-- =====================================================================

create or replace function public.set_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

create trigger profiles_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();
create trigger stories_updated_at before update on public.stories
  for each row execute function public.set_updated_at();

-- Alta de usuario: crea perfil + datos privados y exige 18+ en el servidor.
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_alias text := trim(new.raw_user_meta_data ->> 'alias');
  v_birth date;
begin
  begin
    v_birth := (new.raw_user_meta_data ->> 'birth_date')::date;
  exception when others then
    raise exception 'Fecha de nacimiento inválida';
  end;
  if v_birth is null then
    raise exception 'La fecha de nacimiento es obligatoria';
  end if;
  if v_birth > (current_date - interval '18 years') then
    raise exception 'Tenés que ser mayor de 18 años para registrarte';
  end if;
  if v_alias is null or v_alias = '' then
    raise exception 'El alias es obligatorio';
  end if;

  insert into public.profiles (id, alias) values (new.id, v_alias);
  insert into public.private_profiles (id, birth_date) values (new.id, v_birth);
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Alias consultable antes del registro (sin exponer la tabla a anónimos).
create or replace function public.is_alias_available(p_alias text) returns boolean
language sql stable security definer set search_path = public as $$
  select not exists (select 1 from public.profiles where alias = p_alias::citext);
$$;

-- Protecciones del perfil: cambio de alias cada 30 días, estado no editable.
create or replace function public.guard_profile_update() returns trigger
language plpgsql as $$
begin
  if current_user in ('authenticated', 'anon') then
    if new.account_status is distinct from old.account_status then
      raise exception 'No podés modificar el estado de la cuenta';
    end if;
    if new.alias is distinct from old.alias then
      if old.alias_changed_at is not null
         and old.alias_changed_at > now() - interval '30 days' then
        raise exception 'Sólo podés cambiar tu alias una vez cada 30 días';
      end if;
      new.alias_changed_at := now();
    end if;
  end if;
  return new;
end $$;

create trigger profiles_guard before update on public.profiles
  for each row execute function public.guard_profile_update();

-- Protecciones de la historia: el autor no puede tocar contadores ni
-- desocultar una historia moderada.
create or replace function public.guard_story_write() returns trigger
language plpgsql as $$
begin
  if current_user in ('authenticated', 'anon') then
    if tg_op = 'INSERT' then
      new.raised_amount := 0;
      new.contributors_count := 0;
      new.supports_count := 0;
      new.comments_count := 0;
      new.status := 'active';
      new.completed_at := null;
    else
      new.raised_amount := old.raised_amount;
      new.contributors_count := old.contributors_count;
      new.supports_count := old.supports_count;
      new.comments_count := old.comments_count;
      new.author_id := old.author_id;
      if old.status = 'hidden' or new.status = 'hidden' then
        if new.status is distinct from old.status then
          raise exception 'Estado no permitido';
        end if;
      end if;
      if new.status = 'completed' and old.status <> 'completed' then
        new.completed_at := now();
      elsif new.status = 'active' then
        new.completed_at := null;
      end if;
    end if;
  end if;
  return new;
end $$;

create trigger stories_guard before insert or update on public.stories
  for each row execute function public.guard_story_write();

-- Contadores (security definer: los usuarios no pueden escribirlos directo)
create or replace function public.bump_supports() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    update stories set supports_count = supports_count + 1 where id = new.story_id;
  else
    update stories set supports_count = greatest(supports_count - 1, 0) where id = old.story_id;
  end if;
  return null;
end $$;
create trigger supports_count after insert or delete on public.supports
  for each row execute function public.bump_supports();

create or replace function public.bump_comments() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    update stories set comments_count = comments_count + 1 where id = new.story_id;
  else
    update stories set comments_count = greatest(comments_count - 1, 0) where id = old.story_id;
  end if;
  return null;
end $$;
create trigger comments_count after insert or delete on public.comments
  for each row execute function public.bump_comments();

-- Recalcula reunido/colaboradores a partir de aportes confirmados.
create or replace function public.recalc_story_funding(p_story uuid) returns void
language sql security definer set search_path = public as $$
  update stories s set
    raised_amount = coalesce((select sum(amount) from contributions
                              where story_id = p_story and status = 'confirmed'), 0),
    contributors_count = (select count(distinct coalesce(contributor_id::text, id::text))
                          from contributions
                          where story_id = p_story and status = 'confirmed')
  where s.id = p_story;
$$;

create or replace function public.on_contribution_change() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public.recalc_story_funding(coalesce(new.story_id, old.story_id));
  return null;
end $$;
create trigger contributions_funding after insert or update or delete on public.contributions
  for each row execute function public.on_contribution_change();

-- Reglas de aportes: quien colabora sólo crea "pending"; sólo el autor de la
-- historia cambia el estado; nadie modifica monto ni historia después.
create or replace function public.guard_contribution() returns trigger
language plpgsql set search_path = public as $$
declare v_author uuid; v_status public.story_status;
begin
  if current_user not in ('authenticated', 'anon') then
    return new;
  end if;
  select author_id, status into v_author, v_status from stories where id = new.story_id;
  if tg_op = 'INSERT' then
    if v_status <> 'active' then
      raise exception 'Esta historia no está recibiendo colaboraciones';
    end if;
    if v_author = auth.uid() then
      raise exception 'No podés colaborar con tu propia historia';
    end if;
    new.contributor_id := auth.uid();
    new.status := 'pending';
    new.reviewed_at := null;
  else
    if auth.uid() <> v_author then
      raise exception 'Sólo el autor puede revisar los aportes';
    end if;
    if new.amount <> old.amount or new.story_id <> old.story_id
       or new.contributor_id is distinct from old.contributor_id
       or new.message is distinct from old.message
       or new.is_anonymous <> old.is_anonymous then
      raise exception 'Sólo se puede cambiar el estado del aporte';
    end if;
    if new.status is distinct from old.status then
      new.reviewed_at := now();
    end if;
  end if;
  return new;
end $$;
create trigger contributions_guard before insert or update on public.contributions
  for each row execute function public.guard_contribution();

-- Eliminación de cuenta (los archivos de Storage los borra la app antes).
create or replace function public.delete_my_account() returns void
language plpgsql security definer set search_path = public, auth as $$
begin
  if auth.uid() is null then
    raise exception 'No autenticado';
  end if;
  delete from auth.users where id = auth.uid();
end $$;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- =====================================================================
-- Vistas (security_invoker: respetan el RLS de quien consulta)
-- =====================================================================

create view public.stories_feed with (security_invoker = true) as
select
  s.*,
  p.alias       as author_alias,
  p.avatar_url  as author_avatar_url,
  case when p.show_location then s.location_text end as public_location,
  exists (select 1 from public.supports su
          where su.story_id = s.id and su.user_id = auth.uid()) as supported_by_me,
  exists (select 1 from public.saved_stories ss
          where ss.story_id = s.id and ss.user_id = auth.uid()) as saved_by_me
from public.stories s
join public.profiles p on p.id = s.author_id;

create view public.comments_with_author with (security_invoker = true) as
select c.*, p.alias as author_alias, p.avatar_url as author_avatar_url
from public.comments c
join public.profiles p on p.id = c.author_id;

-- Aportes visibles para el autor de la historia y para quien colaboró.
-- Si es anónimo, el alias sólo lo ve quien aportó.
create view public.contributions_with_alias with (security_invoker = true) as
select c.*,
  case when c.is_anonymous and c.contributor_id is distinct from auth.uid()
       then null else p.alias end as contributor_alias
from public.contributions c
left join public.profiles p on p.id = c.contributor_id;

-- =====================================================================
-- Row Level Security
-- =====================================================================
alter table public.profiles         enable row level security;
alter table public.private_profiles enable row level security;
alter table public.stories          enable row level security;
alter table public.story_updates    enable row level security;
alter table public.comments         enable row level security;
alter table public.supports         enable row level security;
alter table public.saved_stories    enable row level security;
alter table public.contributions    enable row level security;
alter table public.reports          enable row level security;

-- Anónimos no leen nada directamente.
revoke all on all tables in schema public from anon;

-- Columnas sensibles fuera del alcance del cliente
revoke update on public.stories from authenticated;
grant update (title, body, category, image_url, image_path, location_text,
              goal_amount, currency, payment_method, payment_info, status)
  on public.stories to authenticated;
revoke update on public.profiles from authenticated;
grant update (alias, avatar_url, avatar_path, bio, show_location, allow_comments)
  on public.profiles to authenticated;
revoke update on public.contributions from authenticated;
grant update (status) on public.contributions to authenticated;

-- profiles
create policy "perfiles visibles para usuarios" on public.profiles
  for select to authenticated using (account_status = 'active' or id = auth.uid());
create policy "editar mi perfil" on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- private_profiles
create policy "ver mis datos privados" on public.private_profiles
  for select to authenticated using (id = auth.uid());

-- stories
create policy "historias visibles" on public.stories
  for select to authenticated using (status <> 'hidden' or author_id = auth.uid());
create policy "crear historia propia" on public.stories
  for insert to authenticated with check (
    author_id = auth.uid()
    and exists (select 1 from public.profiles
                where id = auth.uid() and account_status = 'active'));
create policy "editar historia propia" on public.stories
  for update to authenticated using (author_id = auth.uid()) with check (author_id = auth.uid());
create policy "borrar historia propia" on public.stories
  for delete to authenticated using (author_id = auth.uid());

-- story_updates
create policy "ver actualizaciones" on public.story_updates
  for select to authenticated using (
    exists (select 1 from public.stories s where s.id = story_id
            and (s.status <> 'hidden' or s.author_id = auth.uid())));
create policy "publicar actualización propia" on public.story_updates
  for insert to authenticated with check (
    author_id = auth.uid()
    and exists (select 1 from public.stories s where s.id = story_id and s.author_id = auth.uid()));
create policy "borrar actualización propia" on public.story_updates
  for delete to authenticated using (author_id = auth.uid());

-- comments
create policy "ver comentarios" on public.comments
  for select to authenticated using (
    (not is_hidden or author_id = auth.uid())
    and exists (select 1 from public.stories s where s.id = story_id
                and (s.status <> 'hidden' or s.author_id = auth.uid())));
create policy "comentar" on public.comments
  for insert to authenticated with check (
    author_id = auth.uid()
    and exists (select 1 from public.stories s
                join public.profiles p on p.id = s.author_id
                where s.id = story_id and s.status <> 'hidden'
                  and (p.allow_comments or s.author_id = auth.uid()))
    and exists (select 1 from public.profiles me
                where me.id = auth.uid() and me.account_status = 'active'));
create policy "borrar mi comentario o en mi historia" on public.comments
  for delete to authenticated using (
    author_id = auth.uid()
    or exists (select 1 from public.stories s where s.id = story_id and s.author_id = auth.uid()));

-- supports
create policy "ver apoyos" on public.supports
  for select to authenticated using (true);
create policy "acompañar" on public.supports
  for insert to authenticated with check (user_id = auth.uid());
create policy "dejar de acompañar" on public.supports
  for delete to authenticated using (user_id = auth.uid());

-- saved_stories
create policy "ver mis guardadas" on public.saved_stories
  for select to authenticated using (user_id = auth.uid());
create policy "guardar" on public.saved_stories
  for insert to authenticated with check (user_id = auth.uid());
create policy "quitar guardada" on public.saved_stories
  for delete to authenticated using (user_id = auth.uid());

-- contributions
create policy "ver aportes propios o de mi historia" on public.contributions
  for select to authenticated using (
    contributor_id = auth.uid()
    or exists (select 1 from public.stories s where s.id = story_id and s.author_id = auth.uid()));
create policy "registrar aporte" on public.contributions
  for insert to authenticated with check (contributor_id = auth.uid());
create policy "autor revisa aportes" on public.contributions
  for update to authenticated using (
    exists (select 1 from public.stories s where s.id = story_id and s.author_id = auth.uid()));

-- reports
create policy "denunciar" on public.reports
  for insert to authenticated with check (reporter_id = auth.uid());
create policy "ver mis denuncias" on public.reports
  for select to authenticated using (reporter_id = auth.uid());

-- =====================================================================
-- Storage: imágenes de perfil e historias.
-- Cada usuario sólo escribe dentro de la carpeta {su uid}/...
-- =====================================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('avatars', 'avatars', true, 2097152, array['image/jpeg','image/png','image/webp']),
  ('story-images', 'story-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "subir a mi carpeta" on storage.objects
  for insert to authenticated with check (
    bucket_id in ('avatars','story-images')
    and (storage.foldername(name))[1] = auth.uid()::text);
create policy "actualizar mis archivos" on storage.objects
  for update to authenticated using (
    bucket_id in ('avatars','story-images')
    and (storage.foldername(name))[1] = auth.uid()::text);
create policy "borrar mis archivos" on storage.objects
  for delete to authenticated using (
    bucket_id in ('avatars','story-images')
    and (storage.foldername(name))[1] = auth.uid()::text);
