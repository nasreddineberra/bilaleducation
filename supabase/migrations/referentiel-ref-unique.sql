-- ============================================================================
-- Referentiel des cours : Ref facultative, UNIQUE dans l'etablissement (14/12)
--
-- Decision utilisateur du 14/12 : la Ref (colonne `code`) n'est plus obligatoire
-- dans les modales ; si elle est saisie, elle est unique sur l'ENSEMBLE du
-- referentiel de l'etablissement (une unite, un module et un cours ne partagent
-- jamais une Ref). Comparaison insensible a la casse et aux espaces de bord ;
-- une Ref vide est enregistree NULL et n'entre pas dans la comparaison.
--
-- Pourquoi un declencheur et pas un index : la regle traverse TROIS tables, et
-- modules et cours n'ont pas de colonne `etablissement_id` (ils la tiennent de
-- leur unite). Verrou consultatif par etablissement : deux enregistrements
-- simultanes de la meme Ref passent l'un apres l'autre, le second est refuse.
-- SECURITY DEFINER : le controle voit tout le referentiel de l'ecole, quelle que
-- soit la RLS du compte qui ecrit (le message ne revele qu'un nom de SA propre ecole).
--
-- Doublons existants : aucun (verifie le 14/12 apres correction par l'utilisateur).
-- Le code accepte deja une Ref vide (NULL) : l'ordre migration / code est libre.
-- Controle : supabase/controles/45-referentiel-ref-unique.sql.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.fn_referentiel_ref_unique()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $fn$
DECLARE
  v_etab   uuid;
  v_ref    text;
  v_id     uuid := NEW.id;
  v_nature text;
  v_nom    text;
BEGIN
  -- Ref vide = pas de Ref.
  NEW.code := nullif(btrim(NEW.code), '');
  IF NEW.code IS NULL THEN RETURN NEW; END IF;
  v_ref := upper(NEW.code);

  -- Colonnes lues par to_jsonb : la fonction sert a trois tables de formes differentes.
  IF TG_TABLE_NAME = 'unites_enseignement' THEN
    v_etab := (to_jsonb(NEW) ->> 'etablissement_id')::uuid;
  ELSE
    SELECT ue.etablissement_id INTO v_etab
    FROM unites_enseignement ue
    WHERE ue.id = (to_jsonb(NEW) ->> 'unite_enseignement_id')::uuid;
  END IF;
  -- Unite introuvable : la cle etrangere refusera l'ecriture, rien a comparer.
  IF v_etab IS NULL THEN RETURN NEW; END IF;

  PERFORM pg_advisory_xact_lock(hashtextextended('referentiel-ref:' || v_etab::text, 0));

  SELECT x.nature, x.nom INTO v_nature, v_nom
  FROM (
    SELECT 'l''unité' AS nature, ue.nom_fr AS nom, ue.id, 'unites_enseignement' AS t, upper(btrim(ue.code)) AS ref
    FROM unites_enseignement ue
    WHERE ue.etablissement_id = v_etab
    UNION ALL
    SELECT 'le module', m.nom_fr, m.id, 'cours_modules', upper(btrim(m.code))
    FROM cours_modules m JOIN unites_enseignement ue ON ue.id = m.unite_enseignement_id
    WHERE ue.etablissement_id = v_etab
    UNION ALL
    SELECT 'le cours', c.nom_fr, c.id, 'cours', upper(btrim(c.code))
    FROM cours c JOIN unites_enseignement ue ON ue.id = c.unite_enseignement_id
    WHERE ue.etablissement_id = v_etab
  ) x
  WHERE x.ref = v_ref
    AND NOT (x.t = TG_TABLE_NAME AND x.id = v_id)
  LIMIT 1;

  IF FOUND THEN
    RAISE EXCEPTION 'La référence « % » est déjà utilisée par % « % ».', NEW.code, v_nature, v_nom
      USING ERRCODE = '23505';
  END IF;

  RETURN NEW;
END;
$fn$;

-- Fonction de declencheur : jamais appelee directement (controle 25).
REVOKE ALL ON FUNCTION public.fn_referentiel_ref_unique() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER trg_referentiel_ref_unique
  BEFORE INSERT OR UPDATE OF code, etablissement_id ON public.unites_enseignement
  FOR EACH ROW EXECUTE FUNCTION public.fn_referentiel_ref_unique();

CREATE TRIGGER trg_referentiel_ref_unique
  BEFORE INSERT OR UPDATE OF code, unite_enseignement_id ON public.cours_modules
  FOR EACH ROW EXECUTE FUNCTION public.fn_referentiel_ref_unique();

CREATE TRIGGER trg_referentiel_ref_unique
  BEFORE INSERT OR UPDATE OF code, unite_enseignement_id ON public.cours
  FOR EACH ROW EXECUTE FUNCTION public.fn_referentiel_ref_unique();

SELECT enregistrer_migration('referentiel-ref-unique.sql', 'bb907d4e83b1fe183361feaf1d8cdaef4c385615647e8eed23b100ac47001972');
