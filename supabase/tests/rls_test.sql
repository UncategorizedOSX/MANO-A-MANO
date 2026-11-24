-- Pruebas de reglas de negocio y RLS. Ejecutar sobre stub + migración.
\set ON_ERROR_STOP on
\set QUIET on

create or replace function pg_temp.expect_error(p_sql text, p_like text) returns void
language plpgsql as $$
begin
  execute p_sql;
  raise exception 'ESPERABA ERROR (%): %', p_like, p_sql;
exception when others then
  if sqlerrm like 'ESPERABA ERROR%' then raise; end if;
  if sqlerrm not ilike '%' || p_like || '%' then
    raise exception 'Error inesperado para %: %', p_sql, sqlerrm;
  end if;
end $$;
grant execute on function pg_temp.expect_error(text, text) to authenticated;

-- Registro: menor de edad rechazado
select pg_temp.expect_error($q$insert into auth.users(id,email,raw_user_meta_data) values
  ('00000000-0000-0000-0000-00000000000f','kid@x.com','{"alias":"nene","birth_date":"2015-01-01"}')$q$,
  'mayor de 18');
-- Registro válido de dos usuarios
insert into auth.users(id,email,raw_user_meta_data) values
 ('00000000-0000-0000-0000-00000000000a','ana@x.com','{"alias":"ana","birth_date":"1990-05-01"}'),
 ('00000000-0000-0000-0000-00000000000b','beto@x.com','{"alias":"beto","birth_date":"1985-01-01"}');
select pg_temp.expect_error($q$insert into auth.users(email,raw_user_meta_data) values
  ('ana2@x.com','{"alias":"ANA","birth_date":"1990-05-01"}')$q$, 'duplicate');
-- Acceso sólo con alias (usuario anónimo): requiere declarar mayoría de edad
select pg_temp.expect_error($q$insert into auth.users(email,raw_user_meta_data) values
  (null,'{"alias":"sin_declarar"}')$q$, 'mayor de 18');
insert into auth.users(id,email,raw_user_meta_data) values
 ('00000000-0000-0000-0000-00000000000c',null,'{"alias":"carla_anonima","adult_confirmed":true}');
do $$ begin
  if not exists (select 1 from profiles where alias='carla_anonima') then raise exception 'no creó perfil anónimo'; end if;
  if (select adult_declared_at from private_profiles where id='00000000-0000-0000-0000-00000000000c') is null then
    raise exception 'no registró la declaración de edad'; end if;
end $$;
\echo 'OK registro y edad mínima'

-- ===== Como ANA =====
set role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000a',false);

do $$ begin
  if (select count(*) from private_profiles) <> 1 then raise exception 've datos privados ajenos'; end if;
end $$;

insert into stories(id,author_id,title,body,category,payment_method,payment_info,goal_amount,
                    raised_amount,funding_updated_at,urgency_level,urgency_reason,help_types)
values ('11111111-1111-1111-1111-111111111111','00000000-0000-0000-0000-00000000000a',
 'Ayuda con tratamiento','Necesito ayuda para pagar un tratamiento médico urgente.','salud',
 'link','https://mpago.la/abc',100000, 999999, now(), 3, 'Turno en 10 días', '{dinero,difusion}');
do $$ begin
  if (select funding_updated_at from stories) is not null then raise exception 'fijó fecha de recaudación'; end if;
  if (select count(*) from story_categories) <> 10 then raise exception 'categorías'; end if;
  if not (select needs_funding from stories_feed) then raise exception 'needs_funding'; end if;
end $$;
-- Validaciones de Fase 1
select pg_temp.expect_error($q$insert into stories(author_id,title,body,category,help_types) values
 (auth.uid(),'Titulo valido','Cuerpo suficientemente largo aqui.','animales','{difusion}')$q$, 'foreign key');
select pg_temp.expect_error($q$insert into stories(author_id,title,body,category,help_types) values
 (auth.uid(),'Titulo valido','Cuerpo suficientemente largo aqui.','otros','{bitcoin}')$q$, 'help_types');
select pg_temp.expect_error($q$insert into stories(author_id,title,body,category,help_types) values
 (auth.uid(),'Titulo valido','Cuerpo suficientemente largo aqui.','otros','{}')$q$, 'help_types');
select pg_temp.expect_error($q$insert into stories(author_id,title,body,category,help_types,urgency_level) values
 (auth.uid(),'Titulo valido','Cuerpo suficientemente largo aqui.','otros','{difusion}',5)$q$, 'urgency_level');
insert into story_updates(story_id,author_id,body,kind) values
 ('11111111-1111-1111-1111-111111111111',auth.uid(),'¡Conseguí el turno!','ayuda_recibida');
select pg_temp.expect_error($q$insert into story_updates(story_id,author_id,body,kind) values
 ('11111111-1111-1111-1111-111111111111',auth.uid(),'x','inventado')$q$, 'kind');
do $$ begin
  if (select raised_amount from stories) <> 0 then raise exception 'pudo falsear el monto'; end if;
end $$;
-- No puede crear historias en nombre de otro
select pg_temp.expect_error($q$insert into stories(author_id,title,body,category,help_types) values
 ('00000000-0000-0000-0000-00000000000b','Titulo falso','Cuerpo suficientemente largo aqui.','otros','{difusion}')$q$, 'row-level security');
-- No puede actualizar contadores (privilegio de columna)
select pg_temp.expect_error($q$update stories set raised_amount = 5 where true$q$, 'permission denied');
-- No puede colaborar con su propia historia
select pg_temp.expect_error($q$insert into contributions(story_id,contributor_id,amount) values
 ('11111111-1111-1111-1111-111111111111','00000000-0000-0000-0000-00000000000a',10)$q$, 'propia historia');
-- No puede cambiar su estado de cuenta
select pg_temp.expect_error($q$update profiles set account_status='suspended' where id=auth.uid()$q$, 'permission denied');
-- Cambio de alias: primero sí, segundo no
update profiles set alias='ana_maria' where id=auth.uid();
select pg_temp.expect_error($q$update profiles set alias='ana_otra' where id=auth.uid()$q$, '30 días');
-- Imágenes: blurhash válido, proporción razonable, rutas dentro de su carpeta
update stories set image_path='00000000-0000-0000-0000-00000000000a/1.jpg',
  image_thumb_path='00000000-0000-0000-0000-00000000000a/1_t.jpg',
  image_blurhash='LEHV6nWB2yk8pyo0adR*.7kCMdnj', image_aspect=1.333
 where id='11111111-1111-1111-1111-111111111111';
select pg_temp.expect_error($q$update stories set image_aspect=9 where true$q$, 'image_aspect');
select pg_temp.expect_error($q$update stories set image_blurhash='<script>' where true$q$, 'image_blurhash');
select pg_temp.expect_error($q$update stories set image_thumb_path='00000000-0000-0000-0000-00000000000b/x.jpg' where true$q$, 'image_paths_owned');
do $$ begin
  if (select image_blurhash from stories_feed) is null then raise exception 'vista sin blurhash'; end if;
end $$;
\echo 'OK reglas del autor'

-- ===== Como BETO =====
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000b',false);
-- No ve email en ningún lado / no puede editar historia ajena
update stories set title='hackeado' where id='11111111-1111-1111-1111-111111111111';
do $$ begin
  if (select title from stories) = 'hackeado' then raise exception 'editó historia ajena'; end if;
end $$;
select pg_temp.expect_error($q$insert into story_updates(story_id,author_id,body) values
 ('11111111-1111-1111-1111-111111111111',auth.uid(),'falsa novedad')$q$, 'row-level security');
insert into supports(story_id,user_id) values ('11111111-1111-1111-1111-111111111111',auth.uid());
insert into saved_stories(story_id,user_id) values ('11111111-1111-1111-1111-111111111111',auth.uid());
insert into comments(story_id,author_id,body) values ('11111111-1111-1111-1111-111111111111',auth.uid(),'¡Fuerza!');
select pg_temp.expect_error($q$insert into supports(story_id,user_id) values
 ('11111111-1111-1111-1111-111111111111','00000000-0000-0000-0000-00000000000a')$q$, 'row-level security');
-- Aporte: se fuerza a pending aunque intente confirmarlo
insert into contributions(id,story_id,contributor_id,amount,status,is_anonymous) values
 ('22222222-2222-2222-2222-222222222222','11111111-1111-1111-1111-111111111111',auth.uid(),5000,'confirmed',true);
do $$ begin
  if (select status from contributions) <> 'pending' then raise exception 'autoconfirmó aporte'; end if;
  if (select raised_amount from stories) <> 0 then raise exception 'pending sumó'; end if;
end $$;
-- No puede confirmar su propio aporte
update contributions set status='confirmed' where id='22222222-2222-2222-2222-222222222222';
do $$ begin
  if (select status from contributions) <> 'pending' then raise exception 'confirmó su propio aporte'; end if;
end $$;
do $$ declare r record; begin
  select * into r from stories_feed;
  if not r.supported_by_me or not r.saved_by_me or r.supports_count <> 1 or r.comments_count <> 1 then
    raise exception 'vista/contadores incorrectos: %', row_to_json(r);
  end if;
end $$;
-- Nadie puede vaciar tablas (TRUNCATE saltea RLS)
select pg_temp.expect_error($q$truncate stories cascade$q$, 'permission denied');
-- Acompañar/guardar dos veces no falla (insert que ignora duplicados)
insert into supports(story_id,user_id) values ('11111111-1111-1111-1111-111111111111',auth.uid()) on conflict do nothing;
\echo 'OK interacciones del lector'

-- ===== ANA confirma =====
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000a',false);
do $$ begin
  if (select contributor_alias from contributions_with_alias) is not null then
    raise exception 'anónimo expuesto al autor';
  end if;
end $$;
update contributions set status='confirmed' where id='22222222-2222-2222-2222-222222222222';
select pg_temp.expect_error($q$update contributions set amount=1 where true$q$, 'permission denied');
do $$ begin
  if (select raised_amount from stories) <> 5000 or (select contributors_count from stories) <> 1 then
    raise exception 'no sumó aporte confirmado';
  end if;
  if (select funding_updated_at from stories) is null then raise exception 'sin fecha de recaudación'; end if;
end $$;
-- Ana puede borrar comentario en su historia
delete from comments where story_id='11111111-1111-1111-1111-111111111111';
do $$ begin
  if (select comments_count from stories) <> 0 then raise exception 'contador comentarios'; end if;
end $$;
-- Completar historia: ya no recibe aportes; no puede autodesocultarse
update stories set status='completed' where true;
select pg_temp.expect_error($q$update stories set status='hidden' where true$q$, 'no permitido');
do $$ begin
  if (select needs_funding from stories_feed) then raise exception 'resuelta sigue necesitando'; end if;
end $$;
\echo 'OK revisión del autor'

select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000b',false);
select pg_temp.expect_error($q$insert into contributions(story_id,contributor_id,amount) values
 ('11111111-1111-1111-1111-111111111111',auth.uid(),10)$q$, 'no está recibiendo');
-- Storage: sólo su carpeta
insert into storage.objects(bucket_id,name) values ('avatars','00000000-0000-0000-0000-00000000000b/a.jpg');
select pg_temp.expect_error($q$insert into storage.objects(bucket_id,name) values
 ('avatars','00000000-0000-0000-0000-00000000000a/x.jpg')$q$, 'row-level security');
do $$ begin
  if (select count(*) from storage.objects) <> 1 then raise exception 'no puede listar sus archivos'; end if;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000a',false);
do $$ begin
  if (select count(*) from storage.objects) <> 0 then raise exception 've archivos ajenos'; end if;
end $$;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000b',false);
\echo 'OK storage'

-- Límites anti-spam: Carla (anónima) puede publicar 3 historias por día
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000c',false);
set role authenticated;
insert into stories(author_id,title,body,category,help_types)
  select auth.uid(),'Historia número '||g,'Cuerpo suficientemente largo para validar.','otros','{difusion}'
  from generate_series(1,3) g;
select pg_temp.expect_error($q$insert into stories(author_id,title,body,category,help_types) values
 (auth.uid(),'Cuarta historia','Cuerpo suficientemente largo para validar.','otros','{difusion}')$q$, 'límite');
\echo 'OK límites anti-spam'

-- Anónimo no lee nada
reset role;
set role anon;
select pg_temp.expect_error($q$select * from stories$q$, 'permission denied');
do $$ begin if not public.is_alias_available('libre') then raise exception 'alias'; end if; end $$;
\echo 'OK anon'

-- Eliminar cuenta (cascada)
reset role;
set role authenticated;
select set_config('request.jwt.claim.sub','00000000-0000-0000-0000-00000000000a',false);
select public.delete_my_account();
reset role;
do $$ begin
  if exists (select 1 from stories where author_id='00000000-0000-0000-0000-00000000000a')
     or exists (select 1 from profiles where alias='ana_maria') then
    raise exception 'no se eliminó en cascada';
  end if;
end $$;
\echo 'OK eliminar cuenta'
\echo 'TODAS LAS PRUEBAS PASARON'
