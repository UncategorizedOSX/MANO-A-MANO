-- =====================================================================
-- MANO A MANO — Storage: cada persona puede listar sus propios archivos
-- Supabase exige permiso SELECT sobre storage.objects para listar y para
-- borrar archivos. Sin esta política, "Eliminar cuenta" y el reemplazo de
-- fotos no podían borrar las imágenes anteriores (fallaba en silencio).
-- Las imágenes siguen siendo públicas por URL (buckets públicos); esto sólo
-- permite a cada persona VER EL LISTADO de su propia carpeta.
-- =====================================================================
create policy "listar mis archivos" on storage.objects
  for select to authenticated using (
    bucket_id in ('avatars', 'story-images')
    and (storage.foldername(name))[1] = auth.uid()::text);
