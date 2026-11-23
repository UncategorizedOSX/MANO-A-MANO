-- =====================================================================
-- MANO A MANO — Fase 1
-- * Catálogo story_categories con las 10 categorías definitivas.
-- * Urgencia declarada, motivo y formas de ayuda en las historias.
-- * Tipos de actualización (novedad, recibí ayuda, resuelta, agradecimiento).
-- * Fecha de última actualización de lo recaudado (transparencia).
-- * Vista del feed con "necesita colaboración" para ordenar/filtrar.
-- =====================================================================

-- ---------- Categorías ----------
create table public.story_categories (
  slug        text primary key check (slug ~ '^[a-z_]{3,30}$'),
  name        text not null,
  icon        text not null,
  sort_order  smallint not null,
  is_active   boolean not null default true
);

insert into public.story_categories (slug, name, icon, sort_order) values
  ('salud',           'Salud',           'favorite',        1),
  ('alimentacion',    'Alimentación',    'restaurant',      2),
  ('vivienda',        'Vivienda',        'home',            3),
  ('emergencias',     'Emergencias',     'warning',         4),
  ('familia',         'Familia',         'family',          5),
  ('trabajo',         'Trabajo',         'work',            6),
  ('educacion',       'Educación',       'school',          7),
  ('infancia',        'Infancia',        'child',           8),
  ('adultos_mayores', 'Adultos mayores', 'elderly',         9),
  ('otros',           'Otros',           'more',           10);

alter table public.story_categories enable row level security;
create policy "categorías visibles" on public.story_categories
  for select to authenticated using (true);

-- Migrar categorías anteriores al nuevo catálogo
alter table public.stories drop constraint stories_category_check;
update public.stories set category = case category
  when 'emergencia' then 'emergencias'
  when 'otro' then 'otros'
  when 'discapacidad' then 'otros'
  when 'animales' then 'otros'
  else category end;
alter table public.stories
  add constraint stories_category_fk foreign key (category)
  references public.story_categories (slug) on update cascade;

-- ---------- Urgencia y formas de ayuda ----------
-- urgency_level: 1 = puede esperar, 2 = pronto, 3 = urgente (siempre DECLARADA por la persona)
alter table public.stories
  add column urgency_level smallint not null default 1 check (urgency_level between 1 and 3),
  add column urgency_reason text check (char_length(urgency_reason) <= 500),
  add column help_types text[] not null default '{}',
  add column help_description text check (char_length(help_description) <= 1000),
  add column funding_updated_at timestamptz;

update public.stories
   set help_types = case when payment_method <> 'none' then '{dinero}'::text[] else '{difusion}'::text[] end
 where help_types = '{}';

alter table public.stories
  add constraint stories_help_types_valid check (
    cardinality(help_types) between 1 and 9
    and help_types <@ array['dinero','alimentos','ropa','medicamentos','trabajo',
                            'vivienda','acompanamiento','difusion','otra']::text[]);

create index stories_urgency_idx on public.stories (status, urgency_level desc, created_at desc);
create index stories_supports_idx on public.stories (status, supports_count desc, created_at desc);

grant update (urgency_level, urgency_reason, help_types, help_description)
  on public.stories to authenticated;

-- El cliente no puede fijar la fecha de actualización de lo recaudado.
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
      new.funding_updated_at := null;
    else
      new.raised_amount := old.raised_amount;
      new.contributors_count := old.contributors_count;
      new.supports_count := old.supports_count;
      new.comments_count := old.comments_count;
      new.funding_updated_at := old.funding_updated_at;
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

create or replace function public.recalc_story_funding(p_story uuid) returns void
language sql security definer set search_path = public as $$
  update stories s set
    raised_amount = coalesce((select sum(amount) from contributions
                              where story_id = p_story and status = 'confirmed'), 0),
    contributors_count = (select count(distinct coalesce(contributor_id::text, id::text))
                          from contributions
                          where story_id = p_story and status = 'confirmed'),
    funding_updated_at = now()
  where s.id = p_story;
$$;

-- ---------- Tipos de actualización ----------
alter table public.story_updates
  add column kind text not null default 'novedad'
  check (kind in ('novedad', 'ayuda_recibida', 'resuelta', 'agradecimiento'));

-- ---------- Vista del feed ----------
-- Corrección de privacidad: la vista anterior incluía s.location_text (vía s.*) aun
-- cuando profiles.show_location era false, así que el ajuste no protegía nada.
-- La ubicación pasa a ser una decisión por historia: es opcional y sólo existe si la
-- persona la carga. profiles.show_location queda sin uso (se elimina más adelante).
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
revoke all on public.story_categories from anon;
