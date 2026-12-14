-- ============================================================================
-- CONTROLE 45 — Referentiel des cours : Ref facultative, unique dans l'ecole (14/12)
--
-- E1 : direction ; E2 : autre ecole.
-- Verifie :
--   - une Ref saisie est unique sur l'ENSEMBLE du referentiel de l'ecole (unite,
--     module, cours), insensible a la casse et aux espaces de bord ;
--   - une Ref vide est enregistree NULL, plusieurs elements peuvent n'en avoir aucune ;
--   - un element garde sa propre Ref en modification ;
--   - une autre ecole peut reprendre la meme Ref ;
--   - le message nomme l'element qui porte deja la Ref ;
--   - le declencheur passe pour un compte de l'application (sans droit EXECUTE).
-- Migration : supabase/migrations/referentiel-ref-unique.sql.
-- LECTURE SEULE : exception volontaire finale, tout est annule.
-- ============================================================================

CREATE OR REPLACE FUNCTION pg_temp.ctl45(p_compte uuid, p_sql text)
RETURNS text
LANGUAGE plpgsql
AS $f$
DECLARE
  v text;
BEGIN
  BEGIN
    PERFORM set_config('role', 'authenticated', true);
    PERFORM set_config('request.jwt.claims', json_build_object('sub', p_compte, 'role', 'authenticated')::text, true);
    EXECUTE p_sql INTO v;
    RESET ROLE;
    PERFORM set_config('request.jwt.claims', NULL, true);
    RETURN 'ok' || coalesce(':' || nullif(v, ''), '');
  EXCEPTION
    WHEN unique_violation THEN
      RESET ROLE;
      PERFORM set_config('request.jwt.claims', NULL, true);
      RETURN 'doublon' || CASE WHEN SQLERRM LIKE '%«%»%«%»%' THEN '' ELSE ' (message sans nom)' END;
    WHEN others THEN
      RESET ROLE;
      PERFORM set_config('request.jwt.claims', NULL, true);
      RETURN SQLERRM;
  END;
END
$f$;

DO $ctl$
DECLARE
  e1 uuid := gen_random_uuid();  e2 uuid := gen_random_uuid();
  dir uuid := gen_random_uuid();
  u1 uuid := gen_random_uuid();  m1 uuid := gen_random_uuid();
  c1 uuid := gen_random_uuid();  c2 uuid := gen_random_uuid();  c3 uuid := gen_random_uuid();
  sx text := left(e1::text, 8);
  ins_ue  text := 'WITH i AS (INSERT INTO unites_enseignement (id, etablissement_id, nom_fr, code) VALUES (%L, %L, %L, %L) RETURNING code) SELECT coalesce(code, ''NULL'') FROM i';
  ins_mod text := 'WITH i AS (INSERT INTO cours_modules (id, unite_enseignement_id, nom_fr, code) VALUES (%L, %L, %L, %L) RETURNING code) SELECT coalesce(code, ''NULL'') FROM i';
  ins_crs text := 'WITH i AS (INSERT INTO cours (id, unite_enseignement_id, nom_fr, code) VALUES (%L, %L, %L, %L) RETURNING code) SELECT coalesce(code, ''NULL'') FROM i';
  maj     text := 'WITH u AS (UPDATE %I SET code = %L WHERE id = %L RETURNING code) SELECT coalesce(code, ''NULL'') FROM u';
  i integer;
  rapport text := '';
  nb_ko integer := 0;
  attendus constant integer := 15;
  essais text[][] := '{}';
BEGIN
  INSERT INTO etablissements (id, slug, nom, is_active) VALUES
    (e1, 'ctl-ref-1-' || sx, 'CONTROLE REF 1', true),
    (e2, 'ctl-ref-2-' || sx, 'CONTROLE REF 2', true);
  INSERT INTO auth.users (id, email, aud, role)
  VALUES (dir, 'ctl45-' || sx || '@exemple.invalid', 'authenticated', 'authenticated');
  INSERT INTO profiles (id, email, role, first_name, last_name, etablissement_id, is_active)
  VALUES (dir, 'ctl45-' || sx || '@exemple.invalid', 'direction', 'Compte', 'CTL45', e1, true);

  essais := essais || ARRAY[['droit EXECUTE retire a authenticated', 'non',
    CASE WHEN has_function_privilege('authenticated', 'public.fn_referentiel_ref_unique()', 'EXECUTE') THEN 'oui' ELSE 'non' END]];

  -- ── Creations ─────────────────────────────────────────────────────────────
  essais := essais || ARRAY[['unite AB', 'ok:AB', pg_temp.ctl45(dir, format(ins_ue, u1, e1, 'Unite', 'AB'))]];
  essais := essais || ARRAY[['module « ab  » (casse, espaces)', 'doublon', pg_temp.ctl45(dir, format(ins_mod, m1, u1, 'Module', ' ab  '))]];
  essais := essais || ARRAY[['module CD', 'ok:CD', pg_temp.ctl45(dir, format(ins_mod, m1, u1, 'Module', 'CD'))]];
  essais := essais || ARRAY[['cours AB (Ref de l''unite)', 'doublon', pg_temp.ctl45(dir, format(ins_crs, c1, u1, 'Cours 1', 'AB'))]];
  essais := essais || ARRAY[['cours cd (Ref du module)', 'doublon', pg_temp.ctl45(dir, format(ins_crs, c1, u1, 'Cours 1', 'cd'))]];
  essais := essais || ARRAY[['cours sans Ref', 'ok:NULL', pg_temp.ctl45(dir, format(ins_crs, c1, u1, 'Cours 1', NULL))]];
  essais := essais || ARRAY[['second cours sans Ref', 'ok:NULL', pg_temp.ctl45(dir, format(ins_crs, c2, u1, 'Cours 2', NULL))]];
  essais := essais || ARRAY[['cours Ref « » (vide = NULL)', 'ok:NULL', pg_temp.ctl45(dir, format(ins_crs, c3, u1, 'Cours 3', '   '))]];

  -- ── Modifications ─────────────────────────────────────────────────────────
  essais := essais || ARRAY[['module garde CD (lui-meme)', 'ok:CD', pg_temp.ctl45(dir, format(maj, 'cours_modules', 'CD', m1))]];
  essais := essais || ARRAY[['cours 1 passe a EF', 'ok:EF', pg_temp.ctl45(dir, format(maj, 'cours', 'EF', c1))]];
  essais := essais || ARRAY[['cours 2 passe a ef', 'doublon', pg_temp.ctl45(dir, format(maj, 'cours', 'ef', c2))]];
  essais := essais || ARRAY[['unite passe a EF (Ref d''un cours)', 'doublon', pg_temp.ctl45(dir, format(maj, 'unites_enseignement', 'EF', u1))]];
  essais := essais || ARRAY[['cours 1 vide sa Ref', 'ok:NULL', pg_temp.ctl45(dir, format(maj, 'cours', '', c1))]];

  -- ── Autre ecole (maintenance directe : le declencheur s'applique aussi) ───
  INSERT INTO unites_enseignement (etablissement_id, nom_fr, code) VALUES (e2, 'Unite E2', 'AB');
  essais := essais || ARRAY[['autre ecole : AB', 'oui',
    CASE WHEN EXISTS (SELECT 1 FROM unites_enseignement WHERE etablissement_id = e2 AND code = 'AB') THEN 'oui' ELSE 'non' END]];

  FOR i IN 1 .. array_length(essais, 1) LOOP
    IF essais[i][2] IS DISTINCT FROM essais[i][3] THEN nb_ko := nb_ko + 1; END IF;
    rapport := rapport || E'\n[' || CASE WHEN essais[i][2] IS NOT DISTINCT FROM essais[i][3] THEN 'OK' ELSE 'KO' END || '] '
      || rpad(essais[i][1], 44) || coalesce(essais[i][3], '(null)')
      || CASE WHEN essais[i][2] IS DISTINCT FROM essais[i][3] THEN E'\n     attendu' || repeat(' ', 40) || essais[i][2] ELSE '' END;
  END LOOP;
  IF array_length(essais, 1) IS DISTINCT FROM attendus THEN
    nb_ko := nb_ko + 1;
    rapport := rapport || E'\n[KO] ' || coalesce(array_length(essais, 1), 0) || ' essais menes, ' || attendus || ' attendus';
  END IF;

  RAISE EXCEPTION 'CONTROLE 45 : % KO (tout est annule)%', nb_ko, rapport;
END
$ctl$;
