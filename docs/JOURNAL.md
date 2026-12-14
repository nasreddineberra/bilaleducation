# BILAL EDUCATION · Journal de developpement (archive)

> Journal complet des travaux, deplace de CLAUDE.md le 15 octobre 2026. Il n est plus charge a chaque seance :
> on le consulte pour retrouver le POURQUOI d une decision. Les regles qui en decoulent sont resumees dans CLAUDE.md.
> Les nouvelles entrees s ajoutent EN FIN de fichier.

# BILAL EDUCATION

Application de gestion scolaire complete.

## Reprise v1.0 (en cours — juin 2026)

Le projet compte ~26 modules / 45 pages, trop pour une premiere mise en ligne.
Objectif : reduire le perimetre a une **v1.0 deployable** et ameliorer chaque
fonctionnalite gardee (technique + graphique), module par module.

- **Approche retenue** : garder la base technique existante (Next.js + Supabase + auth +
  layout), elaguer / mettre en suspens les modules hors v1.0, refondre ceux qu'on garde.
- **Methode** : revue module par module avec l'utilisateur. Ne rien modifier sans son
  accord : presenter le plan, attendre le « go ».
- **Perimetre v1.0** : non fige, decide module par module.

### Travaux v1.0 realises
- **Apprenants (liste)** : densite reduite pour supprimer le scroll ; colonne « Classe »
  (jointure `enrollments` → `classes`, badge « Non affecte » si aucune inscription active) ;
  ligne entiere cliquable vers la fiche.
- **Apprenants (fiche)** : les freres/soeurs inactifs s'affichent (badge « inactif », grises)
  au lieu d'etre masques.
- Seed `supabase/seed-parents-students-bulk.sql` : 30 parents + 45 eleves (numeros dynamiques).

#### 29 juin 2026
- **Coherence des listes** : meme densite (police, espacement des lignes) et memes cartes
  statistiques sur les 4 listes principales (Apprenants, Parents, Enseignants, Classes).
- **Apprenants (liste)** : colonne « Discipline » (absences / retards / avertissements de
  l'annee scolaire en cours, couleurs de l'onglet discipline, actifs uniquement) ; avatar
  genre neutre (gris beige) avec lisere bleu/rose ; carte « actifs » et icones d'autorisation
  passees au turquoise (`primary-600`).
- **Parents (liste)** : densite alignee ; ligne cliquable vers la fiche ; colonne « Situation
  familiale » (centree) ; carte « Inscrits aux cours » avec lisere assorti aux chiffres.
- **Enseignants (liste)** : densite + cartes identiques (filtres cliquables, compteur
  « actifs » corrige en global) ; ligne cliquable vers la fiche ; style « inactif » aligne
  sur les apprenants.
- **Classes (liste)** : densite/typo et carte alignees sur le style commun.
- **Centralisation UI** : classes `.list-th` / `.list-td` / `.list-name` (globals.css) +
  composant `src/components/ui/ListStatCard.tsx` ; les 4 listes refactorisees (sans
  changement visuel). Point d'extension pour les autres listes globales.
- **Fix etablissement** : le changement de nom/logo se reflete desormais immediatement dans
  la sidebar (invalidation du cache via `updateTag`, server action
  `src/app/dashboard/etablissement/actions.ts`). Next 16 : `revalidateTag` a 1 argument est
  deprecie, utiliser `updateTag`.
- Seed `supabase/seed-teachers-bulk.sql` cree (10 enseignants) puis abandonne : la creation
  passe par le formulaire (compte auth + profil + fiche via RPC `create_profile_and_teacher`),
  ce qu'un seed SQL ne fait pas.

#### 1er juillet 2026 — Parametres Financiers (`/dashboard/cotisations`)
Refonte de la page (`src/components/cotisations/CotisationsClient.tsx`).
- **Harmonisation** : tableau des cotisations passe aux classes centralisees `.list-th` /
  `.list-td` / `.list-name` ; en-tetes de meme hauteur que le tableau (`py-1.5`, `leading-4`).
- **Grille taux** : `grid-cols-8` fixe remplace par `grid-cols-[repeat(auto-fill,minmax(130px,1fr))]`.
- **Formulaire d'ajout/edition** : champs en flex (largeurs reduites, `Type de scolarite` en
  MAJUSCULES a la volee), boutons sur la meme ligne, champs obligatoires marques `*` +
  mention « champs obligatoires », bouton valider grise tant que les champs requis sont vides.
  `Frais de dossier` / `Reduction fratrie` non pre-remplis a l'ajout.
- **Saisie numerique** : fleches +/-10 sur les champs tarifaires, +/-0.10 sur les taux ;
  affichage force a 2 decimales partout (formatage `onBlur` + `fmtEur` a `minimumFractionDigits: 2`).
- **Taux horaires** : le(s) type(s) `is_absence` en tete de liste, champ force a 0 et desactive ;
  bouton « Enregistrer » grise si aucun taux modifie (comparaison avec les valeurs BDD).
- **Historique** : l'ancienne colonne globale a droite est eclatee en une sous-colonne
  « Historique » (1/3) dans chaque encadre (tableau/champs = 2/3), toujours cote a cote
  (`flex-row`) pour que le formulaire ne pousse que le tableau et non l'historique.
  Cotisations : memes colonnes que le tableau ; taux : grille 2 colonnes type + taux.
- **Seed** `supabase/seed-cotisations-history.sql` : simulation d'historique (annees 2024-2025
  et 2025-2026) pour les 2 encadres — idempotent, ne touche pas l'annee en cours.

#### 3 juillet 2026 — Audits accessibilite / UX (skills `ui-ux-pro-max` + `make-interfaces-feel-better`)
Methode : audit lecture seule d'un module, puis corrections par lots apres accord.
- **Sidebar + logo** (`DashboardSidebar.tsx`, `globals.css`, `dashboard/layout.tsx`) :
  focus clavier visible (`.sidebar-item` + toggle), skip-link « Aller au contenu » +
  `<main id="main-content">`, `aria-label` sur `<nav>`, hit-area du toggle (32px),
  accordeons animes (`grid-rows 0fr→1fr` + `inert` quand fermes), scrollbar fine
  (`.sidebar-scroll`) au lieu de `scrollbar-hide`, `prefers-reduced-motion`, contraste du
  footer, tooltip au focus, transitions scopees, logo cliquable vers `/dashboard`, accent
  actif unifie (`amber-400`).
- **Apprenants (liste + fiche)** (`StudentsTable.tsx`, `StudentDetail.tsx`) :
  nom = vrai `<Link>` (clavier), `aria-label` + focus sur les boutons d'action, `amber-700`
  pour « retards ». Fiche : **bandeau d'en-tete** (avatar + NOM + N° + classe + badges),
  onglets **ARIA** (`role=tab/tablist/tabpanel`, roving tabindex, fleches ← →) + **deep-link
  `?tab=`** (via `history.replaceState`, sans refetch), contraste onglet actif (`primary-700`).
- **Parents (liste + fiche)** (`ParentsTable.tsx`, `ParentForm.tsx`) : nom Tuteur 1 = `<Link>`,
  **pastille de statut** enfant accessible (hit-area elargie, `aria-label`, focus), focus sur
  tous les boutons, `aria-expanded` sur « Enfants », icone cours adultes `primary-700`.
  Fiche : bandeau d'en-tete (`h1` NOM + situation + badge cours adultes).
- **Tooltips homogeneises** (Apprenants + Parents + Sidebar) : tout passe par le composant
  `ui/Tooltip.tsx` (+ **declenchement au focus clavier**) ; `SidebarTooltip` aligne ;
  suppression des `title=` natifs et bulles inline sur ces modules.
- **Skills installes** (`~/.claude/skills/`) : `ui-ux-pro-max` (scripts Python — `python3.exe`
  cree dans l'install Python 3.14) et `make-interfaces-feel-better`. `npx skillsadd` est casse,
  installation manuelle depuis les repos GitHub.

#### 5 juillet 2026 — Enseignants (audit + Notes + Documents)
- **Audit accessibilite liste + fiche** (`TeachersTable.tsx`, `TeacherForm.tsx`) : nom = `<Link>`
  clavier, Modifier/Supprimer en `<Tooltip>` + `aria-label` + focus, bandeau d'en-tete de fiche
  (avatar + `h1` NOM + N° emp + specialisation + badge inactif).
- **Champ Notes** (remarques internes) sur la fiche enseignant : colonne `teachers.notes`
  (migration `add-teacher-notes.sql`), encadre « Remarques » (FloatTextarea), cable dans
  `updateTeacher` + `createTeacherWithAccount` (update apres le RPC) + `CreateTeacherSchema`.
- **Documents lies a la fiche** : la fiche passe en **onglets Identite / Documents**
  (`TeacherDetail.tsx`, memes onglets ARIA + deep-link `?tab=` que la fiche eleve ; le bandeau
  d'en-tete est deplace de TeacherForm vers TeacherDetail). Nouveau composant
  `TeacherDocuments.tsx` : upload (bucket prive `teacher-documents`, URL signees, **1 Mo max**
  cote client ET cote Storage via `storage.buckets.file_size_limit`),
  **tableau** trie par categorie (colonnes Categorie / Document / Fichier / Expiration / actions),
  compteur en direct dans le libelle de l'onglet « Documents (N) » (etat remonte dans TeacherDetail).
  - Categories en dur : Contrat / Diplome / Identite / Autre. Champ **« Document »** (colonne
    `label`) **toujours visible + obligatoire** (precise le diplome / type de contrat / type de
    piece), 1ere lettre en majuscule auto.
  - Migration `add-teacher-documents.sql` : table `teacher_documents` + RLS (tenant, calquee sur
    `student_documents`) + bucket + policies storage + colonne `label` (ajout idempotent).
  - Garde anti-double-clic (`uploadingRef`) + `router.refresh()` apres ajout/suppression.
- **Regle UI (memoire)** : les selects demarrent **vides** (`value=''` + option placeholder
  `disabled hidden`, jamais de quadratin `—`), obligatoires si pertinent.
- **Debug** : requetes directes en base via script service-role (`.env.local`) pour lever un
  doute (lignes reelles vs cache) ; ne jamais confondre suppression Storage et suppression table.

#### 6 juillet 2026 — Cotisations, Types de presence (par annee), Ressources
- **Parametres Financiers (audit a11y + FloatFields)** (`CotisationsClient.tsx`) : boutons
  Modifier/Supprimer en `<Tooltip>` + `aria-label` + focus ; helper `InfoHint` (bouton focusable
  au lieu de `title=` natif) ; `aria-label` sur les tableaux ; `aria-live` sur « Taux enregistres ».
  Formulaire de cotisation converti en `FloatInput` (label flottant + `*` auto), suffixe **€**
  (au lieu de « EUR ») centre via wrapper relatif, labels courts (« Cotis. annuelle »,
  « Reduc. fratrie ») pour eviter le chevauchement label/symbole ; « Max echeances » **vide par
  defaut** (meme police au repos que les autres champs).
- **Encadre « Taux horaires generalises — {annee} »** (renomme) : **bandeau de statut**
  (`role=status`) 3 etats — vert « Tous les taux sont enregistres » / ambre « N type(s) sans taux
  enregistre » / bleu « Modifications non enregistrees » ; **indice ambre par champ** pour le type
  sans taux en base ; bouton Enregistrer debloque quand il manque un taux (cas taux = 0).
- **Types de presence (audit a11y)** (`TypesPresenceClient.tsx`) : Valider/Annuler + Modifier/
  Supprimer en `<Tooltip>` + `aria-label` + focus ; **selecteur de couleur** en `role=radiogroup`
  (par pastille `role=radio` + `aria-checked` + `aria-label` + focus, **`<Tooltip>` et non `title=`**) ;
  `role=alert` sur les erreurs ; en-tetes en `.list-th` ; « Reserve » en `warm-500`. **Pas de
  couleur pre-selectionnee** a la creation (pastille pointillee, couleur obligatoire).
- **Types de presence rattaches a l'annee scolaire** (modele par annee) : migration
  `add-school-year-to-presence-types.sql` (colonne `school_year_id` + backfill vers l'annee en
  cours de chaque etablissement + unicite **`(etablissement, annee, code)`** + `NOT NULL` + index).
  Page filtree sur l'annee en cours (message si aucune) ; en-tete « Types de presence — {annee} » ;
  bouton **« Copier depuis {annee precedente} »** (copie les types absents) ; controle de suppression
  = **etablissement (RLS) + annee en cours** ; libelle en MAJUSCULES.
  - **Consommateurs filtres par annee** (`.eq('school_year_id', currentYear.id)`) : cotisations
    (encadre Taux, historique intact), temps-presence, financements. Evite l'ambiguite code→taux
    quand un code se repete d'une annee a l'autre. EDT non impacte (n'utilise pas la table de config).
- **Ressources (audit + refonte design-system)** (`ResourcesClient.tsx`) : conversion complete en
  `FloatInput`/`FloatSelect`/`FloatTextarea`/`FloatCheckbox`/`FloatButton` ; Modifier/Supprimer en
  `<Tooltip>` + `aria-label` + focus ; `role=alert` sur erreurs ; recherche via `SearchField`
  (nouveau prop `ariaLabel`) ; selects sans quadratin `—` (placeholder `disabled hidden`, « Aucune »
  pour la salle) ; **Etat** vide + obligatoire ; boutons « Ajouter/Creer » passes de amber → `submit` ;
  `<h1>` « Ressources » ajoute ; listes en `<ul>/<li>`.
- **Regle UI (memoire)** : **ne jamais mettre d'icone « + » (Plus) sur les boutons** (libelle seul).
  Applique sur Cotisations/Types de presence/Ressources ; reste ~22 fichiers a nettoyer au fil des audits.

#### 7 juillet 2026 — Audits Journal / Etablissement / Utilisateurs / Annee scolaire / Cours + tracabilite
- **Journal d'activite** (`AuditLogsClient.tsx`, `logs/page.tsx`) : audit a11y (modale de purge accessible
  `role=dialog`+Echap+fond, filtres avec `aria-label`, pagination `aria-label`+`aria-current`, onglets
  `aria-current`, table `aria-label`, erreur `role=alert`, detail `title=`→`<Tooltip>`). **Bug corrige** :
  classe inexistante `input-field`→`.input` (filtres non styles). Libelle bouton « Purger (> 1 mois) ».
  Les logs de **documents** affichent l'enseignant/apprenant concerne (resolution `teacher_id`/`student_id`→nom
  cote page) + libelle du doc en detail.
- **Tracabilite utilisateur du journal** : `updateTeacher` / `createTeacherWithAccount` / `createParentAccount`
  ecrivaient via le **client admin** (service-role) → trigger `fn_audit_log()` sans `auth.uid()` → logs **sans
  utilisateur**. Correctif : ecritures de tables via le **client session** ; RPC de creation passees en
  **`SECURITY DEFINER`** + garde de role (migration `fix-audit-user-tracking.sql`, nouveau `create_parent_login_profile`).
  Migration `add-audit-triggers-documents.sql` : triggers d'audit sur `teacher_documents` + `student_documents`.
- **Etablissement** (`EtablissementForm.tsx`, `DocumentTypesConfig.tsx`) : refonte design-system (FloatFields/
  FloatButton/Tooltip), modale de recadrage logo accessible (Echap/fond/focus, slider labellise), poignee
  `GripVertical` trompeuse retiree (pas de DnD), inputs diag `aria-label`, selects sans quadratin.
- **Utilisateurs** (liste + fiche) : a11y + design-system (FloatFields, `SearchField`, `.list-th/td`), **ligne
  cliquable**, actions Tooltip+`aria-label`. **Bug corrige** : `export type { UserRole }` dans un fichier
  `'use server'` → 500 sur toute modif (Next 16). Retour a la liste + message distinct apres save.
- **Annee scolaire** (`SchoolYearsClient.tsx`, `SchoolYearForm.tsx`) : liste ligne cliquable + actions
  accessibles + `.list-th/td` ; modale vacances accessible (Echap/fond/focus). Fiche deja conforme.
- **Referentiel des cours** (`CoursTree.tsx`) : a11y complet (Tooltip+`aria-label`+focus sur toutes les
  actions et poignees DnD, InlineForm `aria-label`, modale suppression accessible, `SearchField`), plus d'icones
  sur les boutons. **REF en MAJUSCULES**, **Nom (FR) 1re lettre majuscule**. Recherche etendue aux **REF** et
  rendue **insensible aux accents ET a la casse** (helper `norm()` = NFD + `\p{Diacritic}`, filtre + surlignage).
  **L'arbre reste deroule** apres creation/modification (effet recherche via `prevSearchRef`, ne reagit qu'aux
  vrais changements de recherche).
- **Regles UI (memoire)** ajoutees : aucune icone sur les boutons a libelle (exception icone-seule) ; pas de
  `<h1>` de titre de page (DashboardNav le rend deja) ; **lignes de liste cliquables** vers la fiche ; **retour a
  la liste** apres create/modif (+ message distinct) ; **couleur du bouton** `variant={isEditing ? 'edit' : 'submit'}`.

#### 7 juillet 2026 (suite) — Classes (audit + refonte mono-mode), copie mdp, cycle de vie enseignant/compte
- **Classes — audit a11y liste + fiche** (`ClassesClient.tsx`, `ClassForm.tsx`) : lignes cliquables + nom `<Link>`,
  actions Tooltip+`aria-label`+focus, `role=alert`/vrai `X` sur erreurs, `aria-label` tables, retrait des icones
  `Plus`, modales accessibles (`role=dialog`/`aria-modal`/Escape/fond/focus) pour la clôture d'affectation et
  `SlotFormModal`, **retour a la liste apres modif** (messages distincts).
- **Abandon du Secondaire (mode `multi`) en V1** — decision utilisateur. **Aucune consequence BDD** (colonnes
  conservees, `teaching_mode` deja `DEFAULT 'single'`). Refonte **mono-mode Primaire** de la fiche classe :
  suppression du selecteur de mode (force `single`), colonne **Enseignant principal** unique (clôture datée +
  historique conservés via `class_teachers.effective_from/until`), Planning EDT toujours affiche, cascade
  submit ciblant le **principal actif**, nettoyage (`ues`/`UEOption`/`weekStartDay`/`DAY_NAMES` retires, pages
  `new`/`[id]` allegees). Page EDT : `isDndActive = false` (palette `SubjectPalette` neutralisee, composant
  conserve dans le repo, recuperable si le Secondaire revient).
- **Bouton copie du mot de passe temporaire** (`TeacherForm.tsx`) : sur l'ecran « Enseignant et compte cree »,
  icone `Copy`→`Check` (« Copié » 2 s) via `navigator.clipboard`, Tooltip + `aria-label` + focus, fallback toast.
- **Cycle de vie enseignant ↔ compte de connexion** :
  - **Suppression** (`TeachersTable.tsx` + server action `deleteTeacher`) : comptage des dependances (classes /
    EDT = slots+exceptions+schedules / evaluations / notes) dans une `ConfirmModal`. Si dependances → pas de
    suppression, **« Rendre inactif »** (ambre) ; sinon **« Supprimer definitivement »** (rouge) qui supprime
    fichiers Storage + fiche (client session, tracé) + **compte auth** (profil en cascade).
  - **Sync actif/inactif** : basculer la fiche bascule le compte (RPC `set_teacher_profile_active` + `setTeacherActive`
    + sync dans `updateTeacher`). Message explicatif sous le switch ACTIF/INACTIF.
  - **Login** (`auth.ts` + `login/page.tsx`) : si `profiles.is_active = false` → `signOut` + message « compte desactive ».
- **Securite RPC** : la garde `IF get_user_role() NOT IN (...)` ne bloque PAS un role NULL (anonyme), car
  `NULL NOT IN (...)` vaut NULL. Correctif **`coalesce(get_user_role(), '')`** applique sur `set_teacher_profile_active`,
  `create_profile_and_teacher`, `create_parent_login_profile`. **Regle** : toujours `coalesce` dans les gardes
  de RPC SECURITY DEFINER.
- **Debug BDD** : scripts service-role jetables (`.env.local`) dans le dossier projet (resolution `node_modules`),
  supprimes apres usage — utilises pour verifier l'absence de classes `multi` et le comportement des gardes RPC.
- **Classes (liste)** : `card p-0` (tableau a ras des bords, standard des autres listes ; corrige un tableau en retrait).
- **Ressources (`page.tsx` + `ResourcesClient.tsx`)** :
  - **Bug corrige** : `profile!.etablissement_id` plantait quand la requete RLS `profiles` renvoyait `null` →
    la page lit desormais l'etablissement depuis le **header `x-etablissement-id`** (pose par le middleware,
    fiable). **Regle** : preferer ce header a une requete `profiles` fragile pour l'etablissement courant.
  - **Refonte densite** : listes Salles/Materiels converties de cartes 2 lignes en **tableaux compacts**
    (`.list-th/.list-td/.list-name`, `card p-0`) → une dizaine d'items sans scroll. Type de salle **« Autre »**
    affiche le debut de la description. **Lignes cliquables** → ouvrent le formulaire d'edition (pas de fiche
    separee ici). Bouton **`edit`** (ambre) + **grise si aucune modification** (comparaison au formulaire d'origine).
    En-tete condense : titre + recherche (largeur fixe, collee a gauche du bouton) + « Ajouter » sur une seule ligne.
- **Fiche classe — modale « Nouveau creneau »** : le select **Jour** respecte le parametrage etablissement
  (`week_start_day` + `working_days`) via `buildWorkingDayNames` (memes regles que l'EDT : N jours consecutifs a
  partir du 1er jour ; Lun+5 → Lun-Ven, Mar+5 → Mar-Sam). `weekStartDay`/`workingDays` recharges dans les pages
  `new`/`[id]` et transmis a `ClassForm` → `SlotFormModal`.

#### 8 juillet 2026 — Profil / compte utilisateur connecte + securite + divers parametrage
- **Page « Mon compte »** (`/dashboard/mon-compte`, tous roles ; `MonCompteClient.tsx` + `actions.ts`) :
  ordre Mes informations → **Compte** → Mot de passe → 2FA. Edition civilite/prenom/nom/telephone
  (`updateOwnProfile`, client session, colonnes non sensibles) ; **mot de passe** self-service
  (`auth.updateUser`, checklist `PASSWORD_RULES`, pas de re-auth pour ne pas casser le 2FA) ;
  **2FA** self-service (`TwoFactorCard`, statut + reinitialisation, masque pour parent) ;
  **email** editable **uniquement admin/direction** (`updateOwnEmail`, changement direct auth+profil
  + modale de confirmation). Rible/etablissement en lecture seule. L'avatar du top-nav pointe desormais ici.
- **Securite — anti auto-escalade** (migration `add-profile-sensitive-columns-guard.sql`) : trigger
  `BEFORE UPDATE` sur `profiles` interdisant la modif de `role`/`is_active`/`etablissement_id` sauf
  service-role (`auth.jwt()->>'role'='service_role'`) ou admin/direction. **Regle** : la policy RLS
  « update own profile » n'a pas de restriction de colonnes → sans ce trigger, un non-admin pouvait
  s'auto-promouvoir admin (`get_user_role()` pilote la RLS).
- **Gardes de route** (`utilisateurs` liste + `[id]` + `new`) : reservees admin/direction ; l'edition
  de **son propre** compte redirige vers Mon compte (empeche le changement de son propre role).
- **Email d'un utilisateur** (`UtilisateurForm.tsx`) : champ Email **toujours editable** sur la fiche
  (etait verrouille a tort pour les non-admin/direction) → l'admin peut changer l'email de n'importe qui.
- **Statut 2FA cote admin** (migration `add-get-verified-totp-user-ids-rpc.sql` — RPC SECURITY DEFINER,
  garde admin/direction, lit `auth.mfa_factors`) : **colonne 2FA** dans la liste Utilisateurs
  (Activee/Non/— parent) + **reinitialisation admin** (`resetUserTwoFactor` via `admin.auth.admin.mfa.deleteFactor`,
  tracee) en **liste** (bouton `ShieldX`) et **fiche** (sous-bloc dans la carte « Informations du compte »).
- **Login / session** (`login/page.tsx`, `proxy.ts`, `useInactivityLogout.ts`, `lib/session-config.ts`) :
  `role="alert"` sur l'erreur, message **« session expiree »** (`?reason=session` pose par le middleware),
  a11y du bouton oeil (aria-label/aria-pressed/focus), constante **30 min centralisee**.
- **Liste Utilisateurs triee** par **role** (ordre hierarchique) puis nom puis prenom.
- **Comptes parents suspendus (V1)** (`parents/actions.ts`) : flag `CREATE_PARENT_ACCOUNTS = false` →
  la creation d'une fiche parents ne cree plus de comptes de connexion (note du formulaire retiree).
  Reversible. Les comptes deja crees restent fonctionnels.
- **Suppression d'un type de presence** (`TypesPresenceClient.tsx`) : un **taux horaire** parametre mais
  non utilise ne bloque plus (on supprime d'abord `presence_type_rates` puis le type) ; la vraie barriere
  reste l'usage dans `staff_time_entries` de l'annee. Message convivial en repli sur FK (`23503`).
- **Standardisation listes** (`card p-0` + `.list-th/.list-td/.list-name`, `text-xs`) : Annee scolaire,
  Types de presence. **Regle** : tableau de liste = `card p-0` (jamais `card` seul → sinon retrait de 24px).
- **Sidebar** (`DashboardSidebar.tsx`) : ordre revu — Affectations puis Evaluations places sous Parents.

#### 9 juillet 2026 — Statuts apprenants en lot + refonte des affectations (apprenants & adultes)
- **Mise a jour des statuts apprenants en lot** (`students/actions.ts` + `StudentsStatusSyncModal.tsx`,
  bouton dans la liste) : modale listant TOUS les apprenants avec **classe (si affecte cette annee)** +
  **interrupteur actif/inactif** par ligne ; **verrouille actif** si l'apprenant est inscrit dans une classe
  de l'annee (garde aussi cote serveur). Boutons **Tout actif / Tout inactif** (icones, excluent les affectes)
  + **Recharger depuis la base** ; recherche ; compteur. Server actions `getStudentsForStatusModal` +
  `saveStudentsActive` (garde admin/direction, tracees). Regle « inscrit ⟹ non desactivable » appliquee aussi
  sur la fiche eleve (`StudentDetail` : `hasActiveEnrollment` restreint a l'annee en cours).
- **Tooltip classe standardise** (liste apprenants + modale) : `Prof (NOM Prenom) · Cotisation · Niveau · Jour HH:MM–HH:MM`,
  **une seule ligne** (`maxWidth="max-w-none"` + `whitespace-nowrap`), construit cote serveur.
- **Affectation apprenants** (`AffectationClient.tsx` + `affectation/actions.ts`) :
  - **Clic pour affecter** (dnd-kit **retire**) : carte du vivier = `<button>` (clavier + `aria-label`), croix pour retirer.
  - Densite : vivier `py-0.5` (20 sans scroll), lignes classe compactes, **liseret retire** quand la classe est peuplee.
  - **Bouton recharger** en haut a droite de l'encadre classe (= reclic de la selection).
  - Filtre **« Non affectes »** + en-tete **« Eleves (N actifs · X non affectes) »**.
  - **Tracabilite** : sauvegarde via server action `saveStudentEnrollments` (garde admin/direction/resp. pedagogique,
    `logAudit`), plus d'ecriture client directe.
  - Nettoyage : `page.tsx` ne requete plus les classes 2 fois.
- **Affectation adultes** (`AffectationAdultesClient.tsx`) : **memes** changements repliques (clic, densite, recharger,
  filtre, compteur « Participants (N inscrits · X non affectes) », tracabilite `saveParentEnrollments` sur
  `parent_class_enrollments`, tooltip une ligne). **Pas d'avatar** (contrairement aux apprenants) : hauteur de ligne
  compensee par `py-1` ; badge sexe M/F conserve.
- **Regle UI (memoire)** : **jamais de tiret quadratin `—`** dans l'UI (utiliser `·` / `-` / parentheses) ; plages
  horaires en demi-cadratin `–` tolerees. **Passe globale de nettoyage prevue en FIN DE V1** (ne pas la faire avant).

#### 10 juillet 2026 — Montee Next 16.2.10 + React 19 + fix build (sanitisation isomorphe)
- **Bump Next** `16.1.6` → `16.2.10` (+ `eslint-config-next`), montee mineure sans rupture. Verifie que le
  build echouait **a l'identique en 16.1.6** → le bump n'etait pas en cause.
- **Fix build de production (bug preexistant)** : `next build` cassait (« Module not found: Can't resolve 'fs' »)
  car `src/lib/security/sanitize.ts` importait **jsdom** en statique, tire dans le **bundle navigateur** de 4
  Client Components (`CahierTexteDetail`, `NotificationDetailClient`, `StaffMessageClient`, `NewMessageClient`).
  Correctif : `sanitize.ts` rendu **isomorphe** (window natif au navigateur, jsdom uniquement au SSR via `require`
  paresseux + instance mise en cache) ; jsdom exclu du bundle client via **`"browser": {"jsdom": false}`**
  (package.json) et garde externe serveur via **`serverExternalPackages: ['jsdom']`** (next.config.js).
  **0 composant touche**, API `sanitize()` toujours synchrone. Sanitisation serveur re-testee (XSS neutralise).
  **Regle** : ne jamais importer jsdom statiquement dans un module atteignable par un Client Component (il est
  SSR-rendu cote serveur ET bundle cote client).
- **React `18.2` → `19.2`** (+ `@types/react`/`@types/react-dom` en 19) : **aucune reecriture**. Audit prealable
  = 0 usage d'API supprimees/depreciees (forwardRef, defaultProps, findDOMNode, useFormState, propTypes) et 0
  motif a friction de types (`useRef()` no-arg, `JSX.Element` global, `React.FC`). Toutes les libs tierces
  declaraient deja React 19 (dnd-kit, TipTap 3, react-easy-crop, supabase/ssr), seule friction = **lucide-react**
  bumpe `0.312` → `1.24.0` (saut majeur, 0 icone cassee au type-check).
- Verifs : `type-check` vert, `build` complet vert, dev `/login` 200, sanitize serveur OK.
- **Leviers React 19 disponibles pour la suite** (non encore exploites) : `useActionState`/`useFormStatus`
  (formulaires), `useOptimistic` (affectations au clic, statuts en lot), `ref` en prop directe.

#### 10 juillet 2026 (suite) — Audits Evaluations (Gabarits + Saisie notes + Bulletins) + Notation des adultes
- **Audits a11y des 3 modules Evaluations** (Gabarits `EvaluationsClient`, Saisie notes `GradesClient`,
  Bulletins `BulletinsClient`) : `aria-label` sur tous les boutons icone, `group-focus-within` (actions
  revelees au clavier), `role=alert`, `aria-pressed` sur les onglets periode, tableaux `aria-label`, tooltip
  de troncature maison remplace par le `Tooltip` standard (nouvelle prop `className`), quadratins `—` → `·`,
  `error.tsx` sans icones. **StarInput** (saisie etoilee) en `role=group` + `aria-label`/`aria-pressed` par
  demi-etoile. **Garde-fou anti-perte de saisie** (Saisie notes) : navigation classe/periode/eval via
  `navigate()` + `ConfirmModal` si notes non enregistrees. Bulletins : desarchivage (destructif) en
  `ConfirmModal`, echec d'appreciation rendu visible, **fix calcul moyennes de classe** (rattachement par
  `ev.id` au lieu d'un matching fragile par nom, helper `weightedAvg` + `Map coursById`). Fallbacks migration
  morts retires des 3 `page.tsx`.
- **Notation des adultes (cours adultes) — chaine complete** : une classe est « adulte » si sa cotisation a
  `is_adult = true` ; ses participants sont des **tuteurs** (`parent_class_enrollments`, cle composite
  `parentId-tutorNumber`), pas des `students`. Comme `grades`/`bulletin_*` sont FK vers `students`, on ajoute
  un **flux parallele** via 3 tables miroir (migration `add-adult-grading.sql`) : `adult_grades`,
  `adult_bulletin_appreciations`, `adult_bulletin_archives` (RLS calquees + audit ; bucket `bulletins`
  reutilise, chemin `adultes/`). **Les gabarits `evaluations` sont partages** (rattaches a `class_id`).
  Les 3 pages (Gabarits/Saisie notes/Bulletins) **branchent** sur `cotisation.is_adult` : participants depuis
  `parent_class_enrollments`, notes/bulletins dans les tables `adult_*`. PDF adulte : « Participant : » au lieu
  de « Eleve : », matricule masque, bloc absences conserve (0). Cle participant unifiee cote client :
  `student_id` = uuid eleve **ou** `parentId-tutorNumber` (parse via `lastIndexOf('-')`, l'uuid contient des `-`).
- **Regle (memoire)** : classe adulte (`cotisation.is_adult`) ⟹ participants = `parent_class_enrollments`
  (tuteurs), notes/bulletins dans les tables `adult_*`. Ne jamais ecrire une note d'adulte dans `grades`
  (FK `students`).

#### 10 juillet 2026 (suite) — Audit Emploi du temps (module jamais audite : 0 aria a l'origine)
- **a11y (6 fichiers)** : capsules (`SlotCapsule`, `MonthGrid`/`MonthSlotCapsule`) rendues focusables/activables
  au clavier (`role="button"` **si `canEdit`**, `aria-label` descriptif, Entree/Espace) ; boutons Valider/Annuler/
  Supprimer en `Tooltip` + `aria-label` contextualise (fin des `title=` natifs) ; toolbar : `aria-pressed` sur les
  toggles (Globale/Classe/Enseignant, Semaine/Mois, filtre jour), `aria-label` sur nav/outils, dropdowns
  classe/enseignant en `role="listbox"/option` + `aria-expanded` + Echap ; `SlotFormModal` en `role="dialog"` +
  `aria-modal` + Echap + fond cliquable + X `aria-label`, toggles Type/Frequence `aria-pressed`+`role="group"`,
  conflits/vacances en `role="alert"`.
- **Regles UI** : icones retirees des boutons a libelle (Ajouter sans Plus, Semaine/Mois, `error.tsx`) ;
  quadratins `—` nettoyes (placeholders, libelle semaine, option classe) ; format de donnees `CODE — Nom`
  (`class_teachers.subject`) laisse (lie aux donnees + UI DnD inerte).
- **Menu d'actions du creneau** (remplace l'ouverture de fiche au clic) : **le clic sur le corps d'un creneau
  existant ne fait plus rien** (ni fiche, ni menu) ; on agit **uniquement via le bouton « ⋯ »** (visible au
  survol/focus, en haut a droite de la capsule), present sur **tous** les creneaux existants (recurrents ET
  ponctuels). Le menu est **accessible** (`role="menu"/menuitem`, Echap, focus auto, fleches). Contenu adapte :
  recurrent → sections « Ce creneau » / « Toute la serie » ; **ponctuel → Modifier / Supprimer**. La suppression
  au survol (ancien bouton corbeille des ponctuels) est retiree → elle passe par le menu.
  **Vue mois** : pas de place pour un « ⋯ » lisible → le **clic ouvre le menu** (et non la fiche). Clic droit
  conserve comme accelerateur (meme menu). Menu **redesign** (variante « groupe + contexte ») : en-tete date +
  sections, icones Pencil/Trash2, danger rouge, hover doux. **Calque de fermeture** plein ecran (`z-[99]`) : un
  clic hors du menu **ferme juste le menu** sans atteindre le creneau en dessous. **Surbrillance** de la capsule
  dont le menu est ouvert (anneau turquoise + elevation), utile quand des creneaux se chevauchent (scindes cote a cote).
- **Fix positionnement Tooltip** : boutons en `position:absolute` → porter l'absolu sur le **wrapper** du
  `Tooltip` (prop `className`), sinon le wrapper mesure une zone nulle et la bulle est mal placee.
- **Bug corrige — faux conflit horaire** (`SlotFormModal`) : la detection ne regardait que jour + horaire et
  **ignorait les dates d'effet** (`effective_from`/`effective_until`). Deux creneaux recurrents qui se succedent
  (ex. clotures au 11/09 vs a partir du 12/09) etaient signales en conflit a tort. Correctif : pour deux
  recurrents, ignorer si les periodes **Du → Au** sont **disjointes** (`A.from > B.until` ou `B.from > A.until`,
  null = borne ouverte). Nouveau creneau = periode ouverte (alertes conservees). Type `SlotData` du modal enrichi
  des colonnes d'effet (deja presentes au runtime).
- **Dette** : `schedule_exceptions` desormais filtrees sur les creneaux de l'annee (`in schedule_slot_id`),
  fin du `select('*')` non filtre. DnD reste monte mais inerte (`isDndActive = false`, futur Secondaire).
- **Bug corrige — « duplicate key » + creneau incoherent au changement d'horaire** : (1) l'index d'unicite
  `idx_schedule_no_class_overlap_recurring` ignorait les dates d'effet → deux creneaux recurrents de memes
  horaires a periodes DISJOINTES etaient rejetes. Migration `fix-schedule-overlap-effective-dates.sql` :
  remplacement par une contrainte `EXCLUDE USING gist` (classe/jour/debut/fin `=` + `daterange(from,until,'[]')`
  `&&`, `WHERE is_active AND is_recurring`, extension `btree_gist`) ; garde `'empty'::daterange` si `from > until`
  (evite l'erreur « range lower bound must be ... »). (2) Flux « Modifier toute la serie » : il **cloturait
  toujours** l'ancien creneau a la veille du pivot, ce qui inversait la plage (`from > until`) quand l'ancien
  commencait pile au pivot. Correctif : si `effective_from >= pivot` (rien a conserver avant), on **supprime**
  l'ancien au lieu de le cloturer (cascade exceptions/validations) ; sinon cloture la veille (historique conserve).
- **Parcours enseignant sur l'EDT (2 fixes)** : (1) **vue par defaut vide** — `selectedTeacherId` etait initialise
  a `currentUserId` (id du profil) alors que le filtre compare `slot.teacher_id` (= `teachers.id`) → jamais de
  match. Corrige : `ownTeacherId = teachers.find(t => t.user_id === currentUserId)?.id` (init + re-clic « Par
  enseignant »). (2) **validation de la presence d'autrui** — le bouton ✓ s'affichait pour tout enseignant sur
  n'importe quel creneau. Corrige : `showValidation = canEdit || (isTeacher && isOwnSlot)` (prop `isOwnSlot` =
  `slot.teacher_id === ownTeacherId`, plombee via `DayColumn`). **Durcissement BDD** (migration
  `harden-time-tracking-rls.sql`) : RLS de `staff_time_entries` + `schedule_validations` — SELECT reste tenant ;
  ECRITURE = gestionnaires (admin/direction/resp.pedago/secretaire) tout, enseignant uniquement `profile_id =
  auth.uid()`. Un enseignant ne peut plus ecrire une presence/validation au nom d'un autre, meme par API.

#### 10 juillet 2026 (suite) — Audit Feuille d'appel (module jamais audite : 0 aria a l'origine)
- **a11y** : modales Saisie + Justification en `role="dialog"` + `aria-modal` + `aria-labelledby` + Echap + fond
  cliquable + X `aria-label` ; **trombinoscope** (cœur de l'appel) avec `aria-label` annoncant le statut
  (« NOM Prenom : Absent… ») car il etait distingue par la **couleur seule** ; **ligne eleve** depliable au
  clavier (`tabIndex`/`aria-expanded`/Entree-Espace) ; `aria-pressed` periodes, `aria-label` table, `role=alert`
  erreurs, `aria-label` boutons icone (Supprimer, X commentaire).
- **Regles UI** : icones retirees des boutons a libelle (Ajouter/Imprimer/Importer), quadratins `—` → `·`,
  `error.tsx` sans icones.
- **Bug corrige — justificatif inaccessible** : le bucket `absence-justificatifs` est **prive** mais le code
  stockait `getPublicUrl()` (URL publique → 403 sur bucket prive). Correctif : on stocke le **chemin** et on
  genere une **URL signee** (`createSignedUrl`, 60 s) a la consultation ; ajout du lien **« Voir »** dans l'etat
  justifie (qui manquait). \+ **validation** a l'upload (PDF/image, max 5 Mo) et `accept` sur l'input.
  **Regle** : justificatifs/documents sensibles = bucket prive + URL signee, jamais `getPublicUrl`.
- **Role `secretaire`** desormais inclus dans l'acces feuille d'appel (`page.tsx`) — il voyait 0 classe avant.

#### 10 juillet 2026 (suite) — Audit Cahier de texte + implementation edition + regle admin=direction
- **a11y** (module jamais audite) : onglets Journal/Devoirs en **ARIA tabs** (`role=tab`/`aria-selected`/`tabpanel`),
  retours (ArrowLeft) `aria-label`, toggles Vu/Effectue `aria-pressed`, tableau de suivi `aria-label`, statuts
  Vu/Effectue en `Tooltip` + `aria-label` (« Vu le … ») au lieu de `title=` natif, placeholders `—` → `·` +
  `aria-label` (« Non vu »), `SearchField` `ariaLabel`.
- **Regles UI** : icones retirees des boutons a libelle (Ajouter, Ajouter un devoir, Retirer, Modifier),
  quadratins `—` → `·`, imports lucide nettoyes, **`error.tsx` cree** (manquait).
- **Bug corrige — edition non implementee** : le bouton « Modifier » pointait vers `[id]/edit` **inexistant**
  (404) et `CahierTexteForm.handleSubmit` faisait **toujours un `insert`**. Correctif : **nouvelle route
  `[id]/edit/page.tsx`** (garde auteur ou direction/resp-pedago, charge seance + devoir + classes) ; le formulaire
  **met a jour** en edition (seance + devoir : create/update/delete selon l'etat), prerempli ; notification parent
  seulement sur **nouveau** devoir. \+ doublon d'`<option value="">` du select Matiere corrige. Le formulaire ne
  gere **qu'un seul devoir par seance**.
- **Regle (memoire) — `admin` = droits `direction` partout** : tout controle de permission autorisant `direction`
  doit aussi autoriser `admin`. Trou corrige dans le cahier de texte (canCreate/isStaff/gardes/canEdit). Ne PAS
  confondre avec les attributions de role et les **requetes de destinataires** (« envoyer a la direction »
  **n'inclut pas** l'admin — decision utilisateur).
- **Cahier de texte — creation/edition en modale verrouillee** (remaniement, **peaufinage affichage a finir**) :
  `CahierTexteForm` reecrit en **modale** (creation depuis la liste, edition depuis le detail), fermable
  **uniquement** par X / Annuler / Valider (pas de clic sur le fond ni Echap — volontaire, pas de perte de saisie).
  **Classe + Enseignant pre-remplis et verrouilles** (`LockedField`, lecture seule ; enseignant = prof principal,
  un seul prof par classe). Bouton « Ajouter » **grise tant qu'aucune classe** filtree. Select **Matiere** : option
  « General » avec valeur sentinelle `__general__` (→ `null` en base) pour que le label flottant monte. **Routes
  `new/` et `[id]/edit/` supprimees.** Prof principal + matieres derives du prop `classes` (select page enrichi
  `class_teachers(..., teachers(id, ...))`). NB : des **bugs d'affichage restent a corriger** (repris le 11/07).

#### 11 juillet 2026 — Cahier de texte (fix modale + scission seance/devoir) + Remplacant enseignant
- **Fix affichage modale** (`SeanceForm`/`DevoirForm`) : la modale etait rognee par le haut. Cause = la modale
  etait rendue dans `.animate-fade-in` qui **garde un `transform: translateY(0)`** (fill `both`) → devient le bloc
  conteneur du `position: fixed`. Correctif : rendu via **`createPortal(..., document.body)`** (comme `Tooltip`) +
  `min-h-0` sur le corps scrollable. **Regle** : une modale `fixed` doit sortir de tout ancetre transforme (portail).
- **Scission Seance / Devoir** (decision : devoir **totalement autonome**, jamais rattache a une seance) :
  `CahierTexteForm` remplace par **`SeanceForm`** (`class_journal` seul) + **`DevoirForm`** (`homework`,
  `journal_entry_id = null`). Bouton **« Ajouter »** contextuel a l'onglet (« Ajouter une seance » / « … un devoir »).
  Nouvelle **fiche devoir** `devoir/[id]/page.tsx` + `DevoirDetail.tsx` (consignes + suivi parent/staff + Modifier) ;
  la fiche seance n'affiche plus de devoir embarque. Lien liste devoir → `/dashboard/cahier-texte/devoir/[id]`.
- **Gating par classe** : tant qu'aucune classe n'est selectionnee, les onglets affichent une invite
  « Selectionnez une classe … » et le filtre Matiere est masque. **Selection de classe memorisee dans l'URL**
  (`?class=`) : liens « Retour » des fiches + restauration au montage (marche avec le bouton Precedent).
- **Matiere forcee « General » en V1** (mono-mode Primaire) : champ **verrouille** (`LockedField`) dans les 2 modales
  ET filtre Matiere de la barre verrouille/grise sur « General ». Le select reviendra en Secondaire.
- **Libelle « Lecon » → « Leçon »** partout dans l'affichage (badges liste/fiche, option formulaire, dashboard parent,
  texte notification). La valeur BDD `homework_type = 'lecon'` (CHECK) reste inchangee.
- **Envoi devoir par email aux tuteurs** : deja en place via `createNotification` (`tutor1_email` + `tutor2_email`).
  Ajout de `responsable_pedagogique` a la garde de `/api/notifications/homework` (il peut creer des devoirs).
  Seance = **consultation interne** (aucun envoi). Parcours parent **entierement code** (on active plus tard via
  `CREATE_PARENT_ACCOUNTS`). **Reste** : classes adultes (participants via `parent_class_enrollments`) → 0 email
  (pas d'`enrollments`) — a traiter.
- **IMPORTANT — tables cahier de texte absentes** : `class_journal` / `homework` / `homework_status` n'existaient
  **pas** en base (migration `create-cahier-texte.sql` jamais jouee) ; le code avalait l'erreur (`data ?? []`) → listes
  vides. Migration **executee** le 11/07. Seeds `seed-seances-test.sql` / `seed-homework-test.sql` reecrits :
  **contenu par classe** (adultes / maternelles), matiere « General » uniquement, idempotents.
- **Remplacant enseignant — Phase A (fiche classe)** (`ClassForm.tsx`) : nouveau bloc **« Remplaçant(s) »** sous le
  prof principal = ligne `class_teachers` **`is_main_teacher = false`** + `effective_from`/`until` (**aucune migration**,
  colonnes deja presentes). « Au » facultatif = **remplacement ouvert** (retour inconnu). Action **« Terminer »**
  (retour de l'enseignant) → pose `effective_until` via la modale de cloture → bascule en **« Historique des
  remplacements »** (borne `<= aujourd'hui`). **« Retirer »** (corbeille) = suppression physique (erreur de saisie).
  **Garde-fou anti-chevauchement** : un seul remplacant par periode (message si chevauchement + « fin >= debut »).
  Le tableau « Enseignant principal » est scope aux principaux ; cascade EDT non impactee.
  - **Phase B a faire** : RLS **par classe** (SELECT `class_journal`/`homework`/`homework_status` = classes ou je suis
    affecte aujourd'hui via `class_teachers` + dates) au lieu de « par auteur » ; **attribution** de l'auteur dans la
    modale = enseignant connecte (et non le prof principal) ; filtrage `class_teachers` par dates cote page.
  - **Test en base** : 2 remplacants inseres sur MAT-SM-BD1 (script service-role) — **a supprimer** apres verif visuelle.

#### 12 juillet 2026 — Auth : double login apres inactivite + delai 1h + message dedie
- **Bug « double login » corrige** : apres une deconnexion pour inactivite, la 1re reconnexion echouait (retour
  sur `/login` « session expiree »), il fallait se connecter 2 fois. Cause : le cookie **httpOnly `app-session`**
  (qui stocke `lastActivity`, gere par le middleware `proxy.ts`) ne peut **pas** etre efface par le logout client
  (`window.location.href='/login'`, hard-nav) → il restait avec un `lastActivity` perime → au retour sur `/dashboard`
  le middleware detectait `inactive` et re-deconnectait aussitot. **Fix** : le middleware **purge `app-session` sur
  chaque `/login`** (`proxy.ts`, avant `return response`). **Regle** : un cookie httpOnly ne se nettoie que
  cote serveur (middleware), jamais via JS client.
- **Delai d'inactivite 30 min → 1h** (`src/lib/session-config.ts`, `INACTIVITY_SECONDS` = source unique middleware
  + hook `useInactivityLogout`). Duree max de session inchangee (24h).
- **Message dedie inactivite** : la deconnexion par inactivite redirige vers `/login?reason=inactivity` →
  « Votre session a expire pour inactivite. Veuillez vous reconnecter. » (`login/page.tsx`). L'expiration 24h garde
  `?reason=session` ; la **deconnexion manuelle** n'affiche aucun message. Cote client, `DashboardNav` distingue
  `handleLogout()` (manuel, `/login`) et le hook inactivite (`doLogout('inactivity')`) ; cote middleware, le motif
  est `inactivity` si inactif, `session` si duree max depassee.

#### 13 juillet 2026 — Remplacant (refonte fiche + liste) + Phase B RLS cahier de texte + modales detail + suivi adulte
- **Session (correctif securite)** : le cookie `app-session` (tracker inactivite/duree max) avait un `maxAge` de 24h →
  passe 24h d'inactivite il disparaissait, et son absence etait prise pour une session neuve → **la protection
  d'inactivite s'auto-desactivait** (Supabase gardant la session). Fix : `SESSION_COOKIE_MAX_AGE = 30 jours`
  (`session-config.ts`, utilise dans `proxy.ts`). **Regle** : le cookie tracker doit vivre plus longtemps que la
  fenetre surveillee, sinon son absence = fausse session neuve.
- **Sidebar** (`DashboardSidebar.tsx`) : accordeon — un clic sur un item **frere** d'un sous-groupe (ex. items de
  Parametres a cote de Pedagogie) referme le sous-groupe (`setOpenSubGroup(null)`). Pedagogie ne restait plus deplie.
- **Fiche classe — encadre Enseignant redeveloppe** (`ClassForm.tsx`) : un seul encadre **Titulaire + Remplacement +
  Historique**. Convention **`effective_until` = dernier jour de remplacement (INCLUS)** : « en cours » =
  `effective_until >= aujourd'hui`, historique = `< aujourd'hui`. **Titulaire** : une ligne + « Changer » (cloture
  date + trace « Ancien titulaire »). **Remplacement en cours** : « Declarer » (Du + Au facultatif = ouvert),
  « Terminer » (modale = **dernier jour**, defaut aujourd'hui, ajustable) → historique le lendemain ; un remplacant
  **pas encore commence** n'affiche que « Retirer » (pas « Terminer », evite plage inversee). **Historique des
  remplacements** toujours deplie, **trie date decroissante**, correction dates (niveau B : editer/supprimer,
  confirme). Toute suppression **confirmee** (`ConfirmModal`). `availableTeachers` n'exclut que les affectations
  **actives** (un enseignant d'historique reste selectionnable).
- **Liste des classes** (`ClassesClient.tsx`, `classes/page.tsx`) : colonne « Enseignants » → **« Titulaire »**
  (actif seul) + nouvelle colonne **« Remplacements »** (NOM Prenom · du — au / en cours), **triee date
  decroissante**, hauteur de ligne = contenu (tous les remplacements affiches). Requete enrichie
  (`class_teachers(..., effective_from, effective_until)`).
- **Phase B — visibilite cahier de texte PAR CLASSE** (migration `cahier-texte-rls-par-classe.sql`) : les policies
  **enseignant** de `class_journal`/`homework`/`homework_status` passent de « par auteur » a « par classe » :
  - **Lecture** : classes ou je suis affecte, avec **fenetre de preparation 7 j** (`effective_from − 7j <=
    aujourd'hui <= effective_until`) → un remplacant lit le cahier de texte du titulaire 7 j avant sa prise de poste.
  - **Ecriture** : seulement mes propres entrees, sur une classe affectee **periode stricte** (`effective_from <=
    aujourd'hui <= effective_until`). Auteur = enseignant connecte.
  - `admin` ajoute a `journal_staff_crud`/`homework_staff_crud` (regle admin = direction).
  - App : `cahier-texte/page.tsx` filtre les classes de l'enseignant sur la fenetre 7 j ; `CahierTexteClient`
    attribue l'auteur d'une creation a l'**enseignant connecte** (titulaire OU remplacant), plus le titulaire par defaut.
  - **Resp. pedagogique / direction / admin** = visibilite **complete** (staff_crud FOR ALL), non limitee.
- **Cahier de texte — « Toutes les classes »** (`CahierTexteClient.tsx`) : option staff dans le filtre Classe →
  affiche toutes les classes, **triees date puis classe**. Bas de carte enrichi : « **Enseignant · Cotisation ·
  Jour HH:MM–HH:MM** ». « Ajouter » desactive en mode « Toutes les classes ». Choix memorise en URL (`?class=__all__`).
- **Cartes → modales verrouillees** (option B, pages detail supprimees) : clic sur une carte ouvre
  `SeanceDetailModal` / `DevoirDetailModal` (portail, **non fermable hors** — X / Fermer). « Modifier » enchaine sur
  la modale d'edition. Pages `[id]` et `devoir/[id]` **supprimees** + composants `CahierTexteDetail`/`DevoirDetail`.
- **Suivi devoir — classes adultes** (migration `add-adult-homework-status.sql`) : table parallele
  `adult_homework_status` (cle `homework_id + parent_id + tutor_number`) car un adulte n'est pas un `student`.
  `DevoirDetailModal` **generalise** (cle participant unifiee) : classe enfants → « Suivi des familles » (eleves,
  `homework_status`) ; classe adulte → « Suivi des participants » (tuteurs `parent_class_enrollments`,
  `adult_homework_status`). Le suivi (vu/effectue) n'apparait que si la classe a des participants.
- **Debug** : scripts SQL `inspect-class-teachers.sql` (etat derive actif/historique) + `delete-test-substitutes.sql`.

#### 14 juillet 2026 — Auth (message session) + email devoir adultes + audit Temps de presence
- **Auth — message d'inactivite au demarrage a froid** (`proxy.ts`, `login/page.tsx`) : le message « session
  expiree pour inactivite » s'affichait a tort quand on **rouvrait le navigateur** (PC eteint) — le cookie
  `app-session` (persistant 30 j) survit, le middleware voyait un `lastActivity` perime et redirigeait en
  `?reason=inactivity`. Correctif : **marqueur de session navigateur `app-open`** (cookie httpOnly **sans
  maxAge** → supprime a la fermeture du navigateur), pose a chaque requete `/dashboard` valide. En inactivite/
  expiration : `?reason=` ajoute **seulement si `app-open` present** (navigateur reste ouvert = vraie inactivite) ;
  sinon (demarrage a froid) redirection `/login` **nue, sans message**. Marqueur purge partout ou `app-session`
  l'etait. **Regle** : un cookie de session (sans maxAge) distingue « navigateur reste ouvert » de « rouvert ».
  Limite : navigateur regle sur « reprendre la session » restaure les cookies de session (message reapparait, cas rare).
- **Email devoir — classes adultes** (`lib/notifications.ts`, `api/notifications/homework/route.ts`) : un devoir de
  classe adulte n'envoyait **0 email** (destinataires pris via `enrollments` eleves). Ajout de `emailsOverride?` a
  `createNotification` ; la route detecte `isAdult` (via `cotisation_types.is_adult`) → **classe enfant** = 2 tuteurs
  du foyer (inchange), **classe adulte** = email au **seul tuteur inscrit** (`parent_class_enrollments` actif,
  `tutor1/2_email` selon `tutor_number`, override toujours force meme vide). Push/in-app inchange (comptes parents
  suspendus). Suivi adulte deja fait le 13/07.
- **Audit module Temps de presence** (`temps-presence/`) — jamais audite. Voir memoire `temps-presence-audit.md`.
  - **P1 permissions & correctness** : bug **`resp_pedagogique`** (role inexistant, le vrai = `responsable_pedagogique`)
    a 2 endroits → le resp. pedago ne voyait ni le recap ni les saisies des enseignants. Modele de permissions
    **decide** : admin/direction/**comptable**/secretaire gerent tout le staff ; **responsable_pedagogique** gere
    **uniquement les enseignants** (+ soi), voit le recap, pas les couts ; enseignant = sa propre presence.
    Client aligne (`canManageAll`, `canManage`, `assignableStaff`, `canEdit` par ligne) + migration
    **`adjust-time-tracking-roles.sql`** (policy manage → `admin/direction/comptable/secretaire` ; nouvelle policy
    `resp_pedago` = ecriture enseignants ou soi). Detection d'absence uniformisee sur **`is_absence`** (fin du
    `entry_type === 'absence'` en dur). Recap absences comptees en **jours distincts**.
  - **P2 a11y** : toolbar `aria-pressed`, nav `aria-label`, cellules jour `aria-label`/`aria-pressed`/`aria-current`,
    actions Modifier/Supprimer en `Tooltip`+`aria-label`+focus, `TimeEntryModal` en `role=dialog`/`aria-modal`/
    `aria-labelledby`/focus initial, erreur `role=alert`, table recap `aria-label`. **Modale de saisie = fermeture
    X / Annuler uniquement** (pas de clic hors ni Echap : evite la perte de saisie, comme cahier de texte).
  - **P3 charte** : quadratins `—` → `·` (plage semaine en `–`), icone `Plus` retiree de « Ajouter »,
    suppression via `ConfirmModal` standard, `FloatSelect label=""` → « Personne remplacee », accents
    (« Recapitulatif » → Récapitulatif, « Cout » → Coût, mois, messages).
  - **P4 export PDF** : nouveau `staffTimePdf.ts` (jsPDF + autoTable, **import dynamique** hors bundle SSR, paysage
    A4, en-tete logo + nom etab, TOTAL, respecte `canSeeCosts`) ; bouton « Exporter PDF » (label-only) dans l'en-tete
    du recap ; `page.tsx` recupere l'etab (nom/logo via `x-etablissement-id`).
  - **P4 garde « aucun type configure »** : `Ajouter` grise + Tooltip si aucune annee OU aucun type de presence ;
    banniere ambre avec lien vers `Parametres → Types de presence` (evite une modale de saisie sans aucun type a choisir).
  - **Reste P4 (a la carte)** : filtre par membre, demi-journees d'absence.

#### 14 juillet 2026 (suite) — Temps de presence P4 (complet) + exclusivite absence/presence + ergonomie
- **P4 termine** (module Temps de presence) :
  - **Filtre par membre** : select « Membre » dans la toolbar (roles gestionnaires + resp. pedago), filtre calendrier +
    recaps. `staffList` (page.tsx) **exclut admin** (parent/super_admin deja exclus) : membres pointables = direction/
    comptable/secretaire/resp.pedago/enseignant.
  - **Enseignant voit ses couts** : `canSeeRecap`/`canSeeCosts` incluent `enseignant` (ne voit que sa propre ligne ;
    RLS `presence_type_rates` = tenant, lecture OK).
  - **Recaps = 2 modales SEPAREES** : boutons « Recap. mensuel » (a droite du selecteur de mois) + « Recap. annuel »
    (groupe droite). Chaque modale = 1 tableau pleine largeur (`renderRecapTable`), en-tete titre + Export PDF + X,
    legende des taux 1 ligne, `tabular-nums`, fermable X/fond/Echap. `buildRecap` mutualise mensuel/annuel ; annuel =
    requete `start_date→end_date` de l'annee (`yearEntries`, rafraichi apres save/delete). PDF : `periodLabel` +
    **taux horaires en haut a droite** (si couts) + **colonnes centrees**.
  - **Demi-journees d'absence** (migration `add-absence-period.sql`) : colonne `absence_period ('full'|'am'|'pm')`.
    Modale = toggle Journee/Matin/Apres-midi (si absence). Recap compte en **fractions** (journee=1, demi=0,5,
    matin+aprem meme jour=1), affiche « 1,5j » (`fmtDays`) ; panneau du jour affiche Matin/Apres-midi.
  - **Garde « aucun type configure »** : Ajouter grise + Tooltip + banniere ambre (lien Types de presence).
- **Exclusivite absence / presence** (`TimeEntryModal`) : **Type choisi en premier** (membre grise tant qu'aucun type),
  liste des membres filtree — saisie d'**absence** = exclure toute personne ayant **deja une entree ce jour** (une seule
  absence/jour) ; saisie de **presence** = exclure les **absents**. **Personne remplacee** = uniquement les **absents** du
  jour (message si aucun). **Blocage suppression** d'une absence tant que des **remplacements du jour la referencent**
  (`replaced_profile_id`) : modale « Suppression impossible » (Supprimer grise) + garde-fou dans `handleDelete`.
  La modale de suppression **normale** affiche un **recap de la saisie** (membre, type colore, date, horaire ou
  periode+motif, remplacement) via le prop `children` de `ConfirmModal` → confirmer la bonne donnee.
- **Ergonomie panneau du jour** : chaque personne en **2 colonnes** (identite avatar+nom a gauche sur une ligne,
  saisies a droite) ; `TruncatedText` (tooltip **uniquement si tronque**, mesure `scrollWidth`) sur nom/notes/rempl/motif ;
  filet `divide-y divide-warm-100` entre personnes ; panneau `self-start` (hauteur = contenu, `max-h-[65vh]` scroll) ;
  en-tete du panneau `h-9` **aligne sur la bande de jours du calendrier**.
- **Calendrier** : badges en **wrap horizontal dans une 2e colonne** a droite du numero ; **plafond +N supprime**
  (tous les badges affiches).
- **Fix decalage de date** : `dateKey` en composantes **locales** (plus `toISOString`/UTC) → « aujourd'hui » + badges
  sur le bon jour.
- **Fix badge « ABS » en dur** : le badge d'absence affichait `'ABS'` en dur → `pt?.code ?? data.type` (vrai code BDD).
  Voir memoire `temps-presence-audit.md` : **passe fin de V1** pour traquer les valeurs en dur (`'ABS'`, `'cours'`…).
- **Migrations executees** : `adjust-time-tracking-roles.sql`, `add-absence-period.sql`.

#### 15 juillet 2026 — Couplage EDT ↔ Temps de presence : types de presence RESERVES
- **Bug de fond corrige** (latent, 0 validation en base au moment du fix) : `handleValidate` (EDT) inserait
  `staff_time_entries.entry_type = schedule_slots.slot_type` = **`cours`/`activite`**, alors que le recap Temps de
  presence regroupe par **CODE** de `presence_types` (ici `CRS`/`ACT`). Aucune correspondance → l'heure validee
  etait comptee en base mais **invisible** dans le recap (pas de colonne). **Confusion code / libelle** a l'origine.
- **Migration `add-presence-type-reserved-kind.sql`** (idempotente) :
  - colonne **`reserved_kind`** (`absence`|`cours`|`activite`) : marque le type **RESERVE** ET sert de
    **correspondance EDT** (aucune valeur en dur cote app) ; backfill des types existants ; unicite partielle
    `(etablissement, annee, reserved_kind)`.
  - **`CHECK (char_length(code) = 3)`** : code de type = exactement 3 caracteres (`AB.`/`CRS`/`ACT`/`MEN`).
  - **`fn_ensure_reserved_presence_types(etab, annee)`** idempotente (`IF NOT EXISTS`) : cree les 3 types manquants
    en **reprenant code/libelle/couleur de l'annee precedente**, sinon defauts. Backfill de toutes les annees.
  - **Trigger `school_years` AFTER INSERT** → toute nouvelle annee recoit les 3 types reserves (annees saisies a
    l'avance incluses, rejeu sans effet).
  - **Trigger `presence_types` BEFORE UPDATE/DELETE** → suppression interdite, `code`/`reserved_kind`/`is_absence`/
    `is_active` non modifiables. **La garde DELETE ne mord que si l'annee existe encore** → la CASCADE de suppression
    d'une annee/etablissement passe (FK `ON DELETE CASCADE`).
  - **Consequence** : les codes reserves sont toujours "pris" → **non reutilisables** par un autre type (unicite
    existante `presence_types_etab_year_code_key`).
- **EDT** (`EmploiDuTempsClient` + `page.tsx`) : `handleValidate` **resout** `slot_type` → type reserve de l'annee →
  ecrit son **vrai code**. Si aucun type reserve → **blocage + message** (« Configurez-le dans Parametres → Types de
  presence ») au lieu d'orpheliner l'heure. La page charge `reservedPresenceTypes` (code + reserved_kind).
- **Types de presence** (`TypesPresenceClient` + `page.tsx`) : « Reserve » pilote par **`reserved_kind`** (couvre les 3,
  au lieu de `is_absence`) ; les reserves gardent l'icone **Modifier** mais **seule la couleur** est editable
  (Libelle/Code en `locked`, Actif `disabled`) ; pas de suppression ; bandeau d'info reecrit (ABSENCE + COURS +
  ACTIVITE) ; code borne a 3 caracteres (`maxLength`, validation `!== 3`).
- **Piege UI (memoire)** : `FloatInput` n'a **pas** de prop `disabled` utilisable — il expose **`locked`** (et
  `disabled={locked}` est ecrit APRES le `{...props}`, donc un `disabled` passe en prop est **ecrase**). Utiliser
  `locked` (qui applique aussi le style grise).
- **Verifie en base** : backfill (3 types x 3 annees), DELETE/UPDATE code/is_active bloques, couleur autorisee,
  type normal (MEN) toujours modifiable/supprimable, nouvelle annee → 3 types crees avec les codes de l'etablissement,
  suppression d'annee → cascade OK, codes a 2 ou 4 caracteres rejetes (23514).
- **Migration executee** : `add-presence-type-reserved-kind.sql`.

#### 15 juillet 2026 (suite) — Audit module Utilisateurs + tracabilite du journal (profiles / parents)
- **P1 securite / correctness** :
  - **Lock-out corrige** : le toggle actif/inactif n'etait bloque que pour `admin` cote UI, et `toggleActive`
    n'avait **aucun controle du role cible** → une direction pouvait desactiver le **super_admin** (et l'admin via
    l'API). Desormais : garde **serveur** (refus si cible `admin`/`super_admin`) + UI grisee (`isCore`).
    NB : le super_admin (espace `/superadmin`, gestion des etablissements/licences) a `etablissement_id` NULL →
    la RLS tenant l'exclut deja de cet ecran ; la garde est de la defense en profondeur.
  - **Role du select vide a la creation** (etait pre-rempli a `enseignant`) + obligatoire (`vRole`) — regle projet.
  - **`parent` retire des roles creables** (comptes parents suspendus en V1). Role **verrouille** en edition pour
    `admin`/`super_admin`/`parent` (`LOCKED_ROLES`).
- **P2 charte / ergonomie** : **bandeau d'en-tete** sur la fiche (avatar + `h1` NOM Prenom + role · email + badges
  Inactif / 2FA), calque sur la fiche enseignant ; **`ListStatCard`** (fini le `card` maison en `text-2xl`) rendues
  **cliquables (filtres)** comme les autres listes ; bouton « Ajouter » au style charte `FloatButton` ; tableau en
  **`text-xs`**, email sans `font-mono`, quadratin `—` → `·` ; **vrais onglets ARIA** (`tablist/tab/tabpanel`,
  roving tabindex, fleches) + **deep-link `?tab=`** ; **`space-y-6` → `space-y-2`** (les 4 listes principales sont
  en `space-y-2`).
- **P3 confirmations** : **desactivation** d'un compte (perte d'acces) et **envoi du lien de reinitialisation**
  (email) passent par `ConfirmModal` — la reinit. 2FA en avait deja une.
- **Champ « Remarques »** (`profiles.notes`, migration `add-profile-notes.sql`) : affiche **uniquement** pour les
  roles **sans fiche metier** (direction / comptable / secretaire / responsable_pedagogique) — les enseignants
  (`teachers.notes`) et parents (`parents.notes`) ont deja le leur (evite deux champs concurrents). Suit le role
  choisi. Place en fin de carte, apres le mot de passe. Schemas Zod mis a jour (sinon rejet a la validation).
  A la creation, pose apres le RPC `create_profile_only` (signature fixe), echec non bloquant.
- **Checklist mot de passe** : ne s'affichait qu'au **blur** (d'ou l'impression qu'elle dependait de l'oeil, qui
  blure le champ). Desormais visible **pendant le focus** uniquement, et le bouton oeil ne vole plus le focus
  (`onMouseDown` neutralise).
- **TRACABILITE DU JOURNAL — cause generale** : le trigger `fn_audit_log()` lit `auth.uid()` ; une ecriture de
  **table** via `createAdminClient()` (service-role) n'a **pas de session** → `audit_logs.user_id` NULL →
  colonne « Utilisateur » vide. **Regle : les tables s'ecrivent avec le client SESSION ; le client admin est
  reserve aux comptes `auth`** (`auth.admin.*`, `resetPasswordForEmail`).
  - **`profiles`** : `createUser` / `updateProfile` / `toggleActive` / `updateEmail` passes en client session.
    Il **manquait la policy RLS UPDATE** pour admin/direction (seule « update own profile » existait) — c'est ce
    qui forcait le contournement en service-role → migration **`fix-profiles-audit-user.sql`** (policy scopee a
    l'etablissement, garde `coalesce(get_user_role(), '')`). N'elargit aucun pouvoir (les server actions etaient
    deja gardees par `requireRoleServer`). **Verifie : acteur capte.**
  - **`parents`** : `createParentAccount` (insert fiche) + `updateParent` passes en client session. **Aucune
    migration** : la policy « Admin, direction and secretaire can manage parents » (FOR ALL) existait deja.
    **Verifie : acteur capte.**
  - **`sendPasswordReset`** : n'etait **pas trace** (contrairement a la reinit. 2FA) → `logAudit` ajoute.
  - **Sains** (verifies) : `school_years`, `students`, `teachers`, `cotisation_types`, `staff_time_entries`.
  - **Piege de diagnostic** : les **scripts service-role jetables** produisent eux aussi des logs sans acteur
    (ex. test du trigger `school_years` du 15/07 13:42) — verifier l'**origine**, pas seulement la date.
  - **Passe globale « tracabilite » a faire en fin de V1** (voir memoire `audit-trail-actor.md`).
- **Piege UI (memoire)** : `FloatInput` n'a pas de prop `disabled` utilisable → utiliser **`locked`**.
- **Migrations executees** : `add-profile-notes.sql`, `fix-profiles-audit-user.sql`.

#### 15 juillet 2026 (fin) — Roles creables, synchro d'identite profiles/teachers
- **`enseignant` retire des roles creables** depuis la fiche utilisateur : le creer ici produisait un enseignant
  **FANTOME** (profil `role='enseignant'` **sans ligne `teachers`**) → absent de la liste Enseignants, non affectable
  a une classe (`class_teachers` → `teachers.id`), invisible pour la validation EDT (`teachers.user_id`), mais
  present dans Utilisateurs et Temps de presence. Les enseignants se creent depuis la **fiche enseignant**
  (`createTeacherWithAccount` : compte auth + profil + ligne `teachers`, atomique). Verifie : aucun fantome en base.
  → `enseignant` ajoute a `LOCKED_ROLES` (changer le role laisserait une ligne `teachers` orpheline).
  - **Modele resultant** : `ROLE_OPTIONS` (creables ici) = **direction / comptable / secretaire / resp. pedagogique**
    = exactement `ROLES_WITH_NOTES`. **L'ecran Utilisateurs gere les comptes des roles SANS fiche metier** ;
    enseignant → fiche enseignant, parent → fiche parents.
- **Synchro d'identite `profiles` ↔ `teachers`** (migration `sync-identity-profile-teacher.sql`) :
  `civilite / first_name / last_name` sont **dupliques** dans les 2 tables et **3 chemins** les modifiaient sans
  jamais synchroniser l'autre — **Mon compte** (`updateOwnProfile`) et **fiche utilisateur** (`updateProfile`) →
  `profiles` seul ; **fiche enseignant** (`updateTeacher`) → `teachers` seul. Un enseignant pouvait donc s'appeler
  « X » cote compte et « Y » cote fiche. Correctif : **triggers bidirectionnels** (couvre tous les chemins, y
  compris les scripts), **`SECURITY DEFINER`** — indispensable car la RLS `teachers` n'autorise l'ecriture qu'a
  admin/direction : sans cela, un enseignant se renommant depuis Mon compte aurait vu la synchro **echouer
  silencieusement**. Anti-recursion par `IS DISTINCT FROM` (la MAJ retour ne touche 0 ligne). Rattrapage inclus.
  **Teste** : synchro OK dans les 2 sens, sans recursion. **Parents non concernes** (comptes suspendus en V1,
  `tutor1/2_user_id` vides) → a traiter le jour de leur activation.
- **Message EDT corrige** : « *Veuillez d'abord lier un compte dans la fiche enseignant* » renvoyait vers une
  fonction **inexistante** (`TeacherForm` ne gere pas `user_id` ; aucun ecran de rattachement). Remplace par un
  message vrai. Cas defensif inatteignable aujourd'hui (les 3 fiches ont toutes un compte).
- **Cumul resp. pedagogique + enseignant** : impossible (role unique). Cas **absent aujourd'hui** → rien developpe.
  Si ca revient : privilegier `role='responsable_pedagogique'` + fiche enseignant **rattachee au meme compte**
  (necessite le rattachement + ajuster 2 tests `role === 'enseignant'`) ; **deux profils = depannage seulement**
  (2 emails, 2 logins, heures/journal eclates). Multi-roles = V2. Voir memoire `role-cumul-enseignant.md`.
- **Migration executee** : `sync-identity-profile-teacher.sql`.

#### 15 juillet 2026 (soir) — Communications : audit + refonte de l'envoi aux parents (LOT 1)
Module a 3 sous-menus (Parents / Staff-Enseignants / Messages envoyes), jamais audite. **Constat central : le
module affichait « envoye » sans envoyer.** Refonte en 4 lots ; seul le **lot 1 (socle d'envoi)** est fait.

- **DECOUVERTE MAJEURE — aucun email n'est JAMAIS parti de l'application** : `.env.local` ne contient que
  `DEFAULT_TENANT_SLUG` + les 3 cles Supabase. **Pas de `SMTP_HOST`** → `src/lib/email.ts` construit son
  transporteur uniquement si `SMTP_HOST` existe, sinon `null` → tout envoi retourne « Email non configure ».
  Concerne devoirs, absences, recus de paiement, annonces. (Les mails de reinit. mdp passent par Supabase Auth,
  d'ou l'illusion.) Explique pourquoi personne n'avait vu les bugs ci-dessous. **Prerequis prod ajoute.**
- **Perimetre decide** : la communication aux parents = **voix de l'etablissement** → `admin` / `direction` /
  `secretaire` / `responsable_pedagogique`. **L'enseignant ne communique que les devoirs** (cahier de texte) ;
  le **comptable** ecrit aux familles **depuis Financements** (transactionnel : recu, relance) — son historique
  d'envoi sera propre a ce module, `announcements` reste la table de la seule communication d'etablissement.
  - Matrice : `class` / `selected` / `all_active` = les 4 roles ; **`all_registered`** (toute la base,
    non-inscrits compris) = admin/direction/secretaire **seuls**. **« Parents choisis » = parents d'eleves
    inscrits** → `all_registered` est le seul mode qui atteint les non-inscrits.
  - NB : ce n'etait **pas** une decision d'origine mais un **accident** (la route API oubliait les autres roles).
- **P1 corriges (7)** : (1) sous-menu **Staff** n'appelait **aucune** route → messages jamais envoyes (reste a
  traiter a son tour) ; (2) route `/api/notifications/announcement` gardee `admin/direction/secretaire` alors que
  l'UI ouvrait a d'autres → **403 avale** par un `fetch` fire-and-forget → faux succes ; (3) **« Direction en CCI »
  etait une fiction** (`directionEmails` calcule, passe en prop, **jamais utilise** ; `bcc` inexistant dans tout le
  code) ; (4) **classes adultes = 0 destinataire** (ciblage via `enrollments`/students seulement) ; (5) **PJ jamais
  envoyees** (ni attachees, ni liees dans l'email) ; (6) **bucket public** + `getPublicUrl` + **aucune limite** ;
  (7) permissions de ciblage **client-only** (la policy RLS autorisait tout type a tout role staff).
- **Refonte** : **server action unique** `communications/actions.ts` (`sendParentMessage`) — garde de role **et**
  de mode, **resolution des destinataires cote serveur** (source unique : enfants `enrollments` + adultes
  `parent_class_enrollments` selon `cotisation.is_adult`, seul le tuteur inscrit servi), sanitisation **avant**
  stockage/envoi, envoi par lots, et **retour d'un vrai compte rendu** (`sent` / `failed` / `withoutEmail`) →
  fin du faux succes. **Route API supprimee** (morte + 2e point d'entree permettant de renvoyer un message).
- **Plomberie partagee** (Financements s'y branchera) : `sendNotificationEmail` gagne `bcc` / `replyTo` /
  `attachments` ; `createNotification` gagne `emailBcc` / `emailReplyTo` / `emailAttachments` et **retourne**
  desormais un statut (`NotificationResult`) au lieu d'avaler ses erreurs.
- **Regles d'envoi decidees** : **1 email par foyer** (`To` = adresses du foyer) → **aucune adresse d'un autre
  foyer n'est exposee**, et le decoupage est inherent (pas de blast CCI, qui serait un motif spam, tuerait le
  suivi par famille et buterait sur la limite ~100 dest./message). **CCI = role `direction` seul** (pas l'admin,
  conforme a la regle « ecrire a la direction n'inclut pas l'admin »). **`Reply-To` = `etablissements.contact`,
  OBLIGATOIRE** : si vide → **envoi refuse avant tout enregistrement** (pas de repli sur l'auteur, decision
  utilisateur). **PJ : 1 Mo au total**, garde client + action + Storage, **reellement attachees** au mail (une URL
  signee expirerait avant l'ouverture).
- **Migration `rework-communications-security.sql`** (executee) : type d'annonce **controle en RLS**
  (`announcements_insert_scoped`) ; bucket **prive** + `file_size_limit` 1 Mo + 8 types MIME ; policies storage
  **cloisonnees par etablissement** (chemin `{etablissement_id}/...`) ; `announcement_attachments.file_url`
  **remplacee** par `file_path` NOT NULL (URL signee a la consultation, meme regle que les justificatifs) ;
  statut **`skipped`** ajoute (foyer sans adresse : marquer `failed` mentirait).
- **Verifie en base** (scripts service-role jetables, supprimes) : bucket prive/1 Mo/8 types OK, `file_path`
  NOT NULL OK (`23502`), `file_url` absente OK, `skipped` accepte et statut invalide refuse (`23514`).
  **Module vierge** (0 annonce / 0 destinataire / 0 PJ / 0 fichier) → a permis de **durcir** la migration
  (aucune clause d'heritage, policy strictement cloisonnee) plutot que de trainer du legacy.
- **Bugs rattrapes par la verification en base, avant livraison** : **`etablissements.name` n'existe pas**
  (colonne = **`nom`**) → l'action aurait plante a chaque envoi ; **`file_url` etait NOT NULL** → violation a la
  1re PJ. Le pied de mail « Bilal Education » en dur devient le vrai `nom` de l'etablissement.
- **Volume reel : 200-300 foyers** (et non ~45 comme le laissait croire le seed) → **Gmail gratuit hors jeu**
  (~500 dest./jour : un envoi « tous les parents » = 60 % du quota). Workspace (~2 000/j) passe, mais a ce volume
  un **service transactionnel** (Brevo/Resend/Mailgun) est le bon outil (rebonds, delivrabilite, reputation).
  **Non bloquant pour l'architecture** : tous parlent SMTP → 4 champs de config, 0 ligne de code.
  **Regle delivrabilite** : le `From` doit rester l'adresse du **compte SMTP** (alignement SPF/DKIM) ; on met le
  **nom de l'etablissement en nom d'affichage**. Mettre `contact@mon-domaine` en `From` tout en passant par Gmail
  = indesirable/rejet.
- **Dettes constatees (non traitees)** : `current_etablissement_id()` est utilisee par des dizaines de migrations
  mais **sa definition n'est nulle part dans le depot** (la base la connait, pas le code) → bloquera une
  reconstruction d'environnement. `fn_audit_log()` prend l'etablissement dans le **profil de `auth.uid()`** et ne
  se rabat sur `NEW.etablissement_id` qu'a defaut → **toute ecriture service-role sur une table SANS colonne
  `etablissement_id` echoue** (`audit_logs.etablissement_id` NOT NULL) : piege pour le prochain script.
  `src/lib/auth/requireRole.ts` definit un `UserRole` local **qui oublie `comptable`**.
- **Reste a faire** : **lot Messagerie** (`Parametres → Etablissement → Messagerie` : config SMTP **par
  etablissement** en base — table dediee, secret **jamais renvoye au navigateur**, transporteur **en pool avec
  limite de debit**, bouton « Tester la connexion ») ; **lot 2 interface** (2/3 composition · 1/3 destinataires
  collant, compteur vivant, alerte familles sans email, apercu en modale, `ConfirmModal` avant envoi, bouton
  grise + banniere si contact etablissement absent) ; **lot 3 a11y + charte** ; **sous-menu Staff**.

#### 15 juillet 2026 (soir, suite) — Messagerie par etablissement (SOCLE) + refonte de l'ecran d'envoi (LOT 2)

**LOT MESSAGERIE — `Parametres → Etablissement → Messagerie`** (le vrai socle : sans lui, rien ne part).
- **Migration `add-etablissement-smtp.sql`** (executee) : table `etablissement_smtp` (host, port, secure,
  username, password, from_name, from_email ; PK = `etablissement_id`). **Config en base et non en variable
  d'environnement** : l'app est multi-etablissement, une variable est globale par nature.
- **Regime « serveur uniquement »** : RLS activee et **AUCUNE policy** + `REVOKE ALL ON ... FROM anon,
  authenticated` → meme un admin ne peut pas lire le mot de passe depuis la console du navigateur. Seul le
  service-role (donc le serveur) y accede. **Ne JAMAIS ajouter de policy de lecture** : ce serait exposer le
  secret. Consequence assumee : toute lecture/ecriture passe par une server action.
  - **Pas de trigger d'audit sur cette table** : `fn_audit_log()` copie `to_jsonb(NEW)` dans
    `audit_logs.new_data` → **le mot de passe SMTP y atterrirait en clair**. Tracabilite via un `logAudit`
    explicite (client session → acteur capte), qui note serveur/expediteur mais **jamais le secret**.
  - `getSmtpSettings()` est **le seul point de sortie** vers le navigateur : il **retire le mot de passe** et
    renvoie `hasPassword: boolean`. Champ **en ecriture seule** (vide a l'affichage, saisi seulement pour
    changer). Reserve **admin/direction** (la section ne s'affiche pas pour les autres).
- **Service email refondu** (`src/lib/email.ts`) : `sendNotificationEmail` prend desormais **`etablissementId`**
  et charge la config de l'etablissement ; transporteur **en pool avec limite de debit** (3 connexions,
  ~5 msg/s) **mis en cache par etablissement** avec invalidation par signature de config. A 200-300 foyers,
  envoyer d'un seul elan = blocage temporaire cote fournisseur. Seul appelant : `notifications.ts` (qui a deja
  `etablissement_id`) → changement contenu. \+ `hasSmtpConfig()` (existence sans toucher au secret).
- **« Tester la connexion »** : va jusqu'a l'**envoi reel** vers `etablissements.contact`. Une connexion qui
  repond ne prouve rien (quota, expediteur refuse, compte restreint). Teste la config **saisie**, pas
  enregistree → on valide avant de sauvegarder, sans jamais renvoyer le mot de passe au client.
- **Regle delivrabilite (rappel)** : `from_email` **doit** etre l'adresse du compte SMTP (alignement SPF/DKIM).
  `from_name` = nom d'affichage (defaut : nom de l'etablissement). **Distinction a retenir** :
  *Adresse d'expedition* (`From`, technique, imposee par le compte) ≠ *Email de contact*
  (`Reply-To`, humaine, choisie, destinataire du test). Elles peuvent etre identiques.
- **Fiche etablissement — mise en page** : **2 colonnes** (Identite + Messagerie a gauche, Documents requis a
  droite) separees d'un **filet vertical**, alignees en haut, **sans scrollbar de page** (`overflow-y-auto`
  retire). Titre **« Identite »** ajoute au 1er encadre (meme charte que « Messagerie »). Bouton **Valider
  rentre dans l'encadre** ; mention **« * obligatoire » commune**, sous la colonne gauche.

**LOT 2 — refonte de l'ecran d'envoi aux parents** (`NewMessageClient`) :
- **2 colonnes** : composition a gauche, **panneau destinataires collant** a droite. Les ciblages interdits
  **n'apparaissent plus** (au lieu d'etre grises) : on ne montre pas ce qu'on refuse.
- **Fin du mur d'adresses** (`<textarea>` de 300 emails) → **compteur vivant** : « N foyers cibles · N emails ·
  un envoi par foyer ». Familles injoignables **nommees** (alerte ambre) + modale « Voir le detail ».
- **Compteur exact pour les classes adultes** : `classParticipants` (page) porte `tutorNumber`
  (`null` = foyer, 1|2 = classe adulte) → le calcul client **reproduit la resolution serveur**. Libelle adapte
  (« participants » et non « foyers »). Sans ca l'ecran aurait affiche autre chose que ce qui part.
- **Apercu + detail en modales portees dans `<body>`** (`createPortal`) : rappel du piege `animate-fade-in`,
  dont le `transform` capture le `position: fixed` (deja rencontre sur le cahier de texte).
- **`ConfirmModal` avant envoi** (irreversible) : recap objet / cible / volume / PJ + avertissement explicite
  quand le ciblage inclut les non-inscrits.
- **Blocage en amont** : banniere + « Envoyer » grise si la **messagerie** ou l'**email de contact** manquent
  (lien vers les parametres) → on ne redige plus pour rien.
- **Libelles** : « Parents {annee en cours} » (dynamique, repli si aucune annee) et **« Tous les contacts »**
  (ex-« Tous les parents enregistres ») — **aligne aussi dans l'historique et la fiche message**, qui gardaient
  deux autres noms. **« Tout selectionner » supprime** (tout le monde = le bouton « Parents {annee} », pas une
  selection manuelle) ; recherche placee a droite de « Tout deselectionner ». Liste des familles a **hauteur
  fixe de 10 lignes** (fixe et non `max-h` : sinon le panneau saute au filtrage). **Mention « direction en copie
  invisible » retiree** du recap (l'info ne concerne qu'admin/direction) — la CCI part toujours.
- **Infos de classe sur 3 lignes** (`<dl>` Enseignant / Cotisation / Horaire), toujours affichees avec
  « Non affecte » / « Non renseigne » pour que la hauteur ne varie pas.
- **Nouvelle classe `.list-scroll`** (globals.css) : scrollbar fine sur **fond clair**, pendant de
  `.sidebar-scroll` (taillee pour la sidebar sombre, pouce blanc). Point d'extension pour les listes bornees.

**REGLE (memoire `name-before-firstname`) — le NOM vient TOUJOURS avant le prenom.** Enoncee par l'utilisateur
apres **3 inversions** introduites ici : prof principal construit en `${first_name} ${last_name}` (page), et
expediteur inverse dans l'historique **et** la fiche message. CLAUDE.md ne l'enoncait qu'en creux (« Fiche eleve
NOM Prenom »). Controle : `grep -rn "first_name}[^\`]*last_name}"` — toute occurrence en **affichage** est un bug.

- **Dette** : `npm run lint` casse par Next 16 — **REPARE le 16 septembre** (`eslint.config.mjs`).
- **Migration executee** : `add-etablissement-smtp.sql`.

#### 16 juillet 2026 — Communications LOT 3 (a11y + charte historique & fiche message)
- **P1 bug (introduit par le lot 1)** : le statut **`skipped`** (foyer sans adresse) etait invisible sur la
  fiche message — pas de badge (`STATUS_BADGE` s'arretait a pending/sent/delivered/failed) → affiche « En attente »
  a tort, et **absent des compteurs** (boucle sur 4 cles en dur). Correctif : badge « Sans email » (ambre),
  **compteurs derives des statuts reellement presents** (`reduce`, plus de liste figee). **`delivered` retire**
  (jamais pose par le code — pas d'accuse de reception ; le vert va a « Envoye »).
- **Historique (`SentMessagesClient`)** : `card p-0` + `.list-th/.list-td/.list-name` + `text-xs`, **ligne
  cliquable** (nom = `<Link>` avec `stopPropagation`), boutons **sans icone**, filtres `aria-pressed`, table
  `aria-label`, `th scope`, recherche `ariaLabel`, quadratins → `·`. **Bouton « Parents » masque** pour
  comptable/enseignant (via le `role`, qui etait passe mais inutilise).
- **Sous-filtre classe** : quand « Parents d'une classe » est actif, un **`FloatSelect`** (copie exacte
  d'« Affectations apprenants » : `wrapperClassName="w-fit"`, libelle « Nom · Civilite NOM Prenom », requete
  enrichie `class_teachers(teachers(...))`) place **a droite** (`ml-auto`), en `compact` (mini hauteur), option
  **« Toutes les classes »** avec sentinelle **`__all__`** (valeur NON vide, sinon le label flottant chevauche
  le texte de l'option — piege `FloatSelect`). Ne propose que les classes reellement presentes.
- **Filtres memorises** (recherche + type + classe) en **`sessionStorage`** : retrouves au retour d'une fiche
  (lien ou Precedent). **Piege corrige** : le flag d'hydratation doit etre un **`state`, pas un `ref`** — un ref
  passe a true des l'effet de restauration, et l'effet de persistance (meme commit) reecrit alors les defauts
  par-dessus le stockage AVANT que les valeurs restaurees s'appliquent. En `state`, il reste false durant le
  commit de montage → pas d'ecrasement.
- **Fiche message (`MessageDetailClient`)** : **condensee** (3 cartes serrees au lieu de 5), **labels**
  (capitales) sur chaque champ ; **Objet = 1er champ pleine largeur de la carte infos** (choix utilisateur),
  **Message** en label sur le corps. **Infos classe** ajoutees (Enseignant / Cotisation / Horaire — requete
  `[id]/page.tsx` enrichie). **Destinataires** : encadre a **hauteur figee** (320px, `.list-scroll`) + **champ
  de recherche** + entete collant. **« Retour a la liste »** rendu **au niveau page** (`ChevronLeft` + style
  commun), identique a classes/[id] et annee-scolaire/[id].
- **Lecon apprise (frustration utilisateur)** : « comme X » = aller **lire le composant X et le recopier**
  (mêmes classes Tailwind, mêmes infos affichees) au 1er coup, pas le reconstruire de memoire. Le `FloatSelect`
  a coute plusieurs allers-retours (largeur `w-56` au lieu de `w-fit` → tronque ; libelle sans l'enseignant).
- **Lecon apprise (recherche)** : ne pas elargir une recherche a l'email + au libelle de role sans y penser —
  domaine email commun + roles repetes → une chaine courte matche presque tout, la recherche « semble » ne
  filtrer qu'au 5e caractere. Rechercher sur **NOM Prenom** (comme « Parents choisis »), insensible aux accents.

#### 16 juillet 2026 (suite) — Communications sous-menu STAFF (refonte complete)
Le staff a des comptes ET une boite in-app (`/dashboard/notifications` lit `announcement_staff_recipients`) qui
**fonctionnait deja**. Ce qui etait casse : **l'email ne partait jamais** (aucune route/action), permissions
client-only, CCI fiction, PJ publiques. Meme traitement que le lot 1 parents.
- **Decisions utilisateur** : envoi reserve a l'**encadrement = tout staff SAUF enseignant** (le **comptable
  ecrit** : paie / sujets comptables ; l'enseignant reste **destinataire**). **3 canaux** au choix (Email /
  Notification / Les deux — reels car ils ont un compte). **Direction en CCI**. Selection en masse (Tous /
  Staff / Enseignants d'un clic).
- **Migration `rework-communications-staff.sql`** : insertion d'une annonce `staff` ET des destinataires staff
  **reservee a l'encadrement** en RLS (retire `enseignant` de `announcements_insert_scoped` ; remplace la policy
  `FOR ALL` des destinataires par une `staff_recipients_write_scoped`). SELECT/`marquer comme lu` inchanges
  (l'enseignant garde sa boite).
- **Server action `staff-actions.ts` (`sendStaffMessage`)** : garde encadrement, resolution serveur (union
  group `all|staff|teachers` + roles + ids), envoi email via `sendNotificationEmail` (**un envoi par
  destinataire**, aucune adresse de collegue exposee ; CCI direction sans doublon ; `Reply-To` = l'auteur car
  interne), PJ privees 1 Mo, vrai compte rendu (notifie / envoye / echec). Destinataires **toujours
  enregistres** (trace) ; `email_status = 'skipped'` si canal notification seul.
- **Canal in-app filtre** : un message **`channel = 'email'` n'apparait PAS dans la cloche** → jointure
  **`announcements!inner(channel)` + `.neq('announcements.channel','email')`** aux **3 endroits** qui comptent
  la boite : `layout.tsx` (badge), `dashboard/page.tsx` (badge + recents), `notifications/page.tsx`.
- **Page (`StaffMessageClient`)** refondue comme Parents : 2 colonnes, canal (`aria-pressed`), compteur vivant,
  aperçu + detail en modales portail, `ConfirmModal`, upload prive, blocage si canal email sans messagerie,
  a11y/charte. **Badges de role = memes couleurs que la liste utilisateurs** (`ROLE_COLORS` recopie). Liste
  **triee par role (hierarchie) puis NOM Prenom** (meme `ROLE_ORDER`/tri que la liste utilisateurs).
  **« Tout deselectionner »** a gauche de la recherche. Sidebar « Staff / Enseignants » masquee pour enseignant.
- **Reste** : configurer une messagerie et **tester un envoi reel** (canaux notif / email / les deux).

#### 16 juillet 2026 (suite) — Financements sous-menu REGLEMENTS : refonte en plan de travail + fix comptable
Audit puis refonte complete du cœur (`FinancementsClient`, 1000+ lignes) et de `PaymentModal`.
- **Bug comptable majeur (reporte par l'utilisateur)** : les **reductions / avoirs / remboursements** etaient
  retranches du **PERÇU** au lieu de reduire le **DÛ**. Consequence : payer toute sa cotisation + un remboursement
  de 20 → affiche « Partiel » (doit encore 20). Corrige : `totalDue = subtotal + adjustmentsTotal` (les
  ajustements < 0 reduisent le du), `netPercu = paiements seuls`. Helper unique **`feeStatus(paid, due)`**
  (pending/partial/paid/**overpaid**) partage par le calcul, l'affichage ET la persistance
  (`handlePaymentSaved`, `removePayment`, `add/removeAdjustment` persistent `total_due` = subtotal + ajustements
  + le statut). **« Trop perçu »** : carte du bas passe de « RESTE » a **« TROP PERÇU »** (rouge) avec le montant
  excedentaire ; ligne worklist affiche **« + 20 € » rouge** (plus « 0 € »).
- **Plan de travail (master-detail)** : la recherche-combobox devient une **liste de familles a gauche**
  (`w-fit` = largeur de la ligne de filtres, hauteur fixe + scroll interne `.list-scroll`), triee **alphabetique**,
  pastille de statut + reste du + barre de progression ; **bandeau tresorerie** en haut (Facture / Encaisse /
  Reste) + **compteurs-filtres cliquables** (En attente / Partiel / Solde, + **Trop perçu rouge** seulement s'il
  en existe) ; **filtres aussi sous la recherche** (Tous / En attente / Partiels / Soldes / Trop perçu, 1 ligne).
  Detail a droite : **bandeau famille** (avatar + NOM Prenom des tuteurs + situation familiale + statut, calque
  fiche parent ; requete enrichie `situation_familiale`). **Aucune nouvelle requete** : tout se calcule des
  donnees deja chargees (helper `computeFamilyFinancials`, `familyStats`, `kpi`, `worklist`).
- **Echeances (option A, sans blocage)** : max effectif = **plus grand `max_installments`** parmi les types de la
  famille (eleves **+** adultes ; `max_installments` ajoute a la requete adultes). Badge en-tete Paiements
  **« N echeances / max »** vert (≤) / orange (>), tooltip explicatif ; **numero « # » orange** sur les lignes au
  dela ; « Echeances max : X » sur la ligne Total cotisations du recap. **On ne grise pas** (cas exceptionnel de
  difficulte familiale). `max_installments` 0/absent = pas de limite → pas de badge.
- **Reçu supprime, remplace par attestation (lot 2 a venir)** : le `fetch('/api/notifications/payment')`
  fire-and-forget (casse : garde oubliait le comptable) est **retire de PaymentModal**. Boutons **Relancer**
  (impayes/partiels) et **Attestation** (solde) poses en **placeholder desactive** (tooltip « lot 2 »), a cabler
  avec PDF + relance + historique propre a Financements.
- **Charte + a11y + ergo** (maniaque assume) : `card p-0`/tables condensees `text-xs` `px-2`, quadratins `—` → `·`,
  `EUR` → `€`, accents (Especes/Cheque/Recapitulatif/Eleve...), modale paiement accessible (`role=dialog`,
  fermeture X/Annuler), methodes `aria-pressed`, boutons sans icone, messages en **toast** (`useToast`, plus de
  banniere qui pousse le contenu), **suppressions paiement ET reduction en `ConfirmModal`** (fini le 2-clics
  inline), **modale ajout reduction** (comme paiement), **Sous-total → Total cotisations**, cartes Paiements /
  Reductions **fusionnees en 1 carte** (en-tetes h-9 identiques, totaux « Total : X » centres), reference tronquee
  + tooltip (sinon poussait les icones hors cadre), **step des montants `any`** (fleches +/-1, decimales OK),
  **banque (cheque) en select** des principales banques triees + « Autre » saisie libre. Couleurs : « solde/
  encaisse/positif » = **primary** (turquoise, comme les cartes stat des listes), pas un vert generique.
  Changer de moyen de paiement en edition **reconstruit la reference** (les infos de l'ancien moyen sont effacees).
- **`step="any"`** applique aussi aux 2 champs montant de `SyntheseClient` (Situation financiere), par coherence.
- **Aucune migration** (tout applicatif + enrichissement de requetes). **Reste** : lot 2 (attestation PDF +
  relance + historique), et l'audit des 2 autres sous-menus (Stats reglements, Situation financiere — dont le
  **bucket `documents-expenses` public a passer en prive**, repere a l'audit).

#### 16 juillet 2026 (suite) — Financements LOT 2 : communication comptable (relance + attestation + historique)
Volet communication du comptable, propre au module (decision : ne vit PAS dans `announcements`).
- **Migration `create-financement-communications.sql`** (executee) : table `financement_communications`
  (etablissement, parent, annee, `type` relance|attestation, subject, body_html, recipients, sent_by, sent_at,
  status). **Append-only**, RLS finance (admin/direction/comptable). C'est LA table d'historique (relance ET
  attestation). Verifiee en base (CHECK type/status refuses).
- **Encadre « Communication comptable »** sous le Recapitulatif famille : historique des envois de la famille
  (date · badge Relance/Attestation · objet). L'historique se rafraichit apres chaque action (etat local).
- **Relance d'impayes** (`sendRelance`, `actions.ts`) : bouton « Relancer » (en attente/partiel) → modale
  **pre-remplie** (objet « Rappel de paiement · cotisation(s) {annee} », corps avec reste du / total / percu
  injectes, **accord singulier/pluriel** selon le nombre de cotisations du recap), envoi **aux deux tuteurs du
  foyer** via la messagerie (`sendNotificationEmail`, Reply-To = contact ecole), puis log dans l'historique.
  Bloque proprement si pas de messagerie / pas d'email.
- **Attestation de paiement** (`attestationPdf.ts` + `logAttestation`) : bouton « Attestation » (soldee) →
  **ouvre le PDF directement dans un nouvel onglet** (imprimable), PLUS d'email, PLUS de modale (le tuteur retire
  le document signe/cachete a l'ecole). Etablie pour le **foyer** (tuteur 1 + 2), accord « a/ont regle ». Le PDF
  (jsPDF, cote client) a le **meme en-tete que les bulletins** (logo gauche + nom/adresse, titre a droite, sans
  turquoise), corps « L'etablissement mentionne ci-dessus atteste que ... a regle l'integralite des cotisations
  ... activites culturelles et linguistiques ... pour un montant total de X », tableau des inscriptions +
  reduction eventuelle + total, « Fait le X · Pour faire valoir ce que de droit ». **Delivrance tracee** dans
  l'historique (`logAttestation`, insert seul, sans email/SMTP). **Piege gere** : ouvrir l'onglet AVANT le
  `await` de generation (`window.open('', '_blank')` puis `win.location.href = url`) sinon le popup est bloque.
- **Reste Financements** : audit des 2 autres sous-menus (Stats reglements, Situation financiere — bucket
  `documents-expenses` public a passer en prive) ; test d'un **envoi reel** de relance (depend du SMTP).

#### 17 juillet 2026 — Signature auto de mail + relance en editeur riche
- **Signature de mail automatique (editable) en fin de corps** — helper partage
  `src/lib/communications/signature.ts` (`buildSignatureHtml`) : « Cordialement, » + **nom / adresse /
  Tél : {telephone} / contact** de l'etablissement (seules les lignes renseignees). Rendue en HTML.
  - **Communications → Parents** (`NewMessageClient` + `new/page.tsx`) et **→ Staff** (`StaffMessageClient` +
    `staff/page.tsx`) : le corps (`RichTextEditor`) s'ouvre **pre-rempli** avec la signature (deux lignes vides
    au-dessus pour rediger), prop `signatureHtml` construite cote serveur depuis `etablissements`
    (nom, adresse, telephone, contact). NB Staff : la signature apparait aussi en canal Notification seule.
  - **Relance Financements** : signature integree au gabarit (voir ci-dessous). Cote serveur, aucune signature
    en dur (elle vit dans le corps edite).
- **Relance de paiement passee en editeur riche** (alignement sur Communications, decision utilisateur :
  « ca fait plus pro… le destinataire le recoit en HTML ») :
  - `FinancementsClient` : `FloatTextarea` → `RichTextEditor` (lazy + Suspense) dans la modale de relance ;
    gabarit `openRelance` reecrit en **HTML** avec le **montant restant du en gras** (`<strong>`) + signature
    HTML en fin de corps.
  - `sendRelance` (`actions.ts`) : le corps est **sanitise** (`sanitize()`, comme `sendParentMessage`) au lieu de
    `escapeHtml + nl2br` — sinon les balises seraient echappees ; c'est aussi la protection XSS. `body_html`
    stocke = HTML sanitise. L'historique/fiche n'affiche jamais le corps (date · type · objet), rien d'autre a
    ajuster. **Aucune migration.**
- **Financements Reglements — carte « Trop perçu » dans le bandeau tresorerie** : le trop-percu gonflait
  visuellement le RESTE (identite reelle : `FACTURE = ENCAISSE + RESTE − TROP-PERCU`). Choix utilisateur :
  garder ENCAISSE = cash recu (trop-percu inclus) et **expliciter le trop-percu par une carte dediee** (nombre +
  montant total, `kpi.overpaid`). Carte **cliquable** (filtre la worklist sur `overpaid`, comme les compteurs) ;
  n'apparait que si `kpi.counts.overpaid > 0` (meme condition que la puce worklist) → bandeau en 7 colonnes
  seulement dans ce cas. Nombre a gauche / montant a droite, meme police.

#### 17 juillet 2026 (suite) — Financements : helper comptable partage + Stats reglements + Situation financiere
- **BUG COMPTABLE EN 3 EXEMPLAIRES** : le calcul (remise fratrie + modele) etait **copie-colle dans les 3
  sous-menus**, et seul Reglements avait ete corrige le 16/07 → Stats reglements ET Situation financiere
  retranchaient encore les reductions du **percu** au lieu du **du**, affichant donc des chiffres differents de
  Reglements pour la meme famille. Nouveau **`src/lib/financements/compute.ts`** (source unique, isomorphe) :
  `feeStatus`, `computeFamilyFinancials(subtotal, fee|fee[])`, `siblingDiscounts(cotisations[])`, `lineTotal`.
  Les **3 pages** y sont branchees. Ecart supprime au passage : Reglements comptait un eleve sans cotisation dans
  l'ordre de la fratrie, les 2 autres le sautaient (`continue`). `countByType` (code mort) retire des 3 copies.
  **Regle** : ne jamais reimplementer le calcul dans une page.
- **`src/lib/financements/roles.ts`** (`FINANCE_ROLES` = admin/direction/comptable, `isFinanceRole`) : module
  ordinaire car `actions.ts` est `'use server'` et ne peut exporter **que des fonctions async** (piege deja paye
  sur Utilisateurs : `export type` → 500).

**STATS REGLEMENTS (`vue-globale`) — refonte en tableau de bord** (la page n'avait AUCUN graphique : 2 tableaux
faisant doublon avec la worklist de Reglements). **Recharts 3.9.2** ajoute (aucune lib de graphes n'existait).
- **Skill `dataviz` chargee avant d'ecrire la 1re ligne de chart** — elle a rattrape 2 erreurs :
  (1) « encaissements mensuels en barres + cumul en courbe » = **double axe**, l'anti-pattern n°1 → remplace par
  la **courbe de cumul seule + ligne de repere « Facture »** (meme unite, meme axe) ;
  (2) ma palette choisie a l'oeil **echouait** au script de validation. Les rampes **`secondary` (ardoise) et
  `warm` (beige) de la charte tombent sous le plancher de chroma → **inutilisables comme couleurs categorielles**
  (elles « lisent gris »). Palette retenue et **validee** (`scripts/validate_palette.js`, surface `#ffffff`) :
  marque en tete `#18aa99` + `#cc8200`, puis `#2a78d6` / `#e87ba4` / `#4a3aa7`.
- Contenu : bandeau **DOSSIERS · FACTURE · ENCAISSE · RESTE A ENCAISSER · TROP PERCU · TAUX DE RECOUVREMENT**
  (memes intitules que Reglements) ; encadre **« Repartitions »** (2 donuts : statut + moyens de paiement) ;
  **Facture par activite** ; **Top 10 debitrices** en **liste HTML** (et non Recharts : vrais `<button>`
  clavier + `Tooltip` du projet + troncature 1 ligne, impossible proprement dans un axe SVG) ; **Rythme de
  collecte** ; **tableau des dossiers** trie par reste du decroissant.
- **Limite assumee** : « Facture par activite » n'a **pas d'equivalent encaisse** — un paiement est enregistre au
  niveau du **foyer**, jamais rattache a une inscription. Ventiler supposerait un prorata = un chiffre invente.
- Ventilation par moyen de paiement corrigee : portait **seulement sur les familles soldees** (sous-estimait la
  caisse) → desormais sur tout l'encaisse.
- Titre header : « Stats reglements » → **« Statistiques sur reglements »** (`DashboardNav`, titre + fil d'Ariane).

**SITUATION FINANCIERE (`/dashboard/financements`) — audit + securisation** (migration
`secure-financements-situation.sql`, **executee et verifiee**) :
- **P1 SECURITE — RLS sans role** : `expenses` / `other_revenues` n'etaient filtrees que par tenant → **un
  ENSEIGNANT** pouvait lire ET ecrire le CA, le cout des salaires et les depenses. \+ **aucune page Financements
  n'avait de garde de role**. Corrige : policies `FOR ALL` reservees a **admin/direction/comptable**
  (`coalesce(get_user_role(), '')`) + garde sur les **3 pages**.
- **P1 SECURITE — bucket `documents-expenses` PUBLIC** (`getPublicUrl`) → factures et justificatifs lisibles
  **sans authentification** par toute personne ayant l'URL ; chemin `expenses/<ts>.<ext>` **non cloisonne** ;
  aucune validation type/taille. Corrige : bucket **prive**, 2 Mo, 4 types MIME, chemin **`{etablissement_id}/`**,
  policies storage cloisonnees, **URL signee** (60 s) a la consultation, gardes client type+taille.
  **`document_url` → `document_path`** (tables vides : 0 depense / 0 revenu → durci sans clause d'heritage).
- **PIEGE MIGRATION** : `DELETE FROM storage.objects` est **interdit** (`storage.protect_delete()` → 42501) ; le
  SQL Editor etant transactionnel, **toute la migration etait annulee**. Le menage des objets passe par l'**API
  Storage** (script service-role jetable). **Regle** : en SQL on touche `storage.buckets` et les policies, jamais
  les objets.
- **P1 PERTE DE DONNEES** : `deleteConfirmStep` etait un etat **partage entre toutes les lignes** → armer la
  ligne A puis cliquer la corbeille de la ligne **B** supprimait B **immediatement, sans confirmation**.
  Remplace par `ConfirmModal` (recap libelle/date/montant ; le justificatif part avec la depense).
- **P1 dates en dur** : `${label.split('-')[0]}-08-01` supposait un libelle « AAAA-AAAA » **et** une annee aout→aout
  → remplace par les vraies bornes `start_date`/`end_date`. Filtre `is_active` retire sur `presence_types` (un type
  desactive en cours d'annee a pu servir a des heures deja saisies).
- **P1 taux manquant silencieux** : `rateByCode[...] ?? 0` → les heures sans taux comptaient **0 € sans signal**.
  Desormais **banniere ambre** (code + heures non valorisees + lien vers le parametrage).
- **P3 charte** : modales refondues en coque **`FormModal`** partagee (`role=dialog`/`aria-modal`/`aria-labelledby`/
  **Echap**, fermeture X/Annuler/Echap **sans clic sur le fond**, **portee dans `<body>`** — `animate-fade-in` garde
  un `transform` qui capturerait le `fixed`) ; `card` → **`card p-0`** (les 4 encadres avaient le retrait de 24 px) ;
  `aria-label` sur les 3 tables ; `title=` → `Tooltip` ; quadratins des selects (« Loyer — Location » → « · ») ;
  `<h3>` → `<h2>` ; 2 decimales obligatoires ; « Montant (EUR) » → **€** ; `select('*')` remplace ; **palette**
  `success-*`/`danger-*`/`amber` → **primary/orange/red** de la charte (+ remise fratrie `green-600` → `primary-600`
  dans Reglements).
- **Saisie** : libelle en **1re lettre majuscule** (`capFirst`, motif du referentiel des cours) ; **categorie** et
  **source** rendues **obligatoires** ; categorie **« Maintenance »** ajoutee.
- **Stats discretes** sur les 3 encadres : **barre empilee 100 % (5 px) + legende avec %**, en **pied de carte
  epingle** (TOTAL sorti du `<tfoot>` ; la liste pousse en `flex-1` → les 3 pieds s'alignent). **Top 4 + « Autres »**.
  **Degrades d'UNE teinte** (rouge = sortie, turquoise = entree), valides `--ordinal` : une couleur categorielle
  doit suivre **l'entite, jamais son rang** (sinon « Loyer » changerait de couleur quand « Charges » le depasse).
  « Autres » en **gris neutre** hors degrade (un reliquat n'est pas une magnitude) — ce qui regle aussi le fait que
  le rouge ne peut pas produire 5 pas valides.

**CONTRASTE DES INTITULES (design system)** : mesure — `warm-400` = **2,06:1**, `warm-500` = 2,34:1,
`warm-600` = 3,20:1, **`warm-700` = 5,04:1**. Le seuil WCAG AA du **petit texte est 4,5:1** (le 3:1 ne vaut que
pour du texte ≥ 24 px) → les intitules etaient a **moins de la moitie du minimum**.
- **`.list-th` passe en `warm-700`** : 1 ligne dans `globals.css` → **tous les en-tetes de liste de l'app**
  deviennent conformes.
- **`.stat-label`** cree (`text-[10px] font-bold text-warm-700 uppercase tracking-wide`), pendant de `.list-th`
  pour les cartes ; adopte sur les **3 pages Financements** (15 intitules qui utilisaient **3 combinaisons
  concurrentes**). **Pas de `sed` sur les 146 lignes `warm-400/500 + uppercase`** de l'app : toutes ne sont pas
  des intitules.
- **Reste** : 24 occurrences dans Reglements (titres `<h3>` du panneau de detail + `<th>` maison en `px-2`, la
  ou `.list-th` impose `px-4`) → arbitrer entre `.stat-label` et une variante compacte `.list-th-compact`.

#### 18 juillet 2026 — Passe globale de LISIBILITE (beige clair → warm-700)
- **Constat** : `text-warm-400` = 2,06:1, `warm-500` = 2,34:1, `warm-600` = 3,20:1 sur blanc —
  tous **sous** le seuil WCAG AA petit texte (4,5:1). Decision utilisateur : **plus de beige
  clair**, tout le texte lisible en **`text-warm-700`** (5,04:1).
- **Module Apprenants (reference)** : liste + fiche + 3 onglets + composants partages. Regles
  fixees : texte/intitules/infos/**placeholders**/**icones accessoires** → warm-700 ; **grise
  d'etat preserve** (ligne inactive, valeur verrouillee) en warm-400 ; **3 niveaux de fond**
  (actif blanc / inactif `warm-50` / survol `warm-100`, survol toujours + fonce que l'inactif) ;
  age & « Non affecte » **conditionnels** (fonce si actif, grise si inactif) ; pas d'icone `+`
  sur « Ajouter ».
- **Champ de recherche** (`SearchField`) : placeholder + loupe + croix → warm-700 (le texte
  saisi est `secondary-800`, quasi-noir → placeholder warm-700 reste nettement plus clair,
  pas de confusion « champ pre-rempli »).
- **Composants partages** (impact toute l'app) : `FloatFields` (labels Input/Select/Textarea/
  Checkbox, chevron, hint, bouton « ? », **labels de champs verrouilles**), `ListStatCard`
  (libelle), `.list-th` (deja fait 17/07), `.stat-label`.
- **Passe GLOBALE** : bump `text-warm-300/400/500/600 → warm-700` sur les **114 fichiers** via
  sed (hors `FloatFields`, traite a la main). **Restauration ciblee** du grise semantique :
  branche INACTIVE des ternaires `is_active ?` (nom inactif → warm-400) sur ParentsTable,
  TeachersTable, UtilisateursTable, StudentsTable, StudentForm (freres/sœurs), StudentsStatusSyncModal ;
  valeur verrouillee + case decochee (FloatFields). **Piege** : le sed re-bumpe les branches
  inactives soigneusement mises a warm-400 → toujours restaurer APRES le bump global. **Regle
  (memoire `label-contrast-pass`)** : nouveau texte lisible = warm-700 ; warm-400 UNIQUEMENT
  pour un etat desactive/inactif.
- **Divers** : quadratins d'affichage `—` → `·` sur la fiche apprenant (enseignant frere/sœur,
  cartes « Pere · … », contact vide) + colonne « Situation familiale » (liste parents) ; ordre
  du bloc frere/sœur corrige (**classe · enseignant · horaires**) ; « Niveau » masque si vide
  (onglet Scolarite) ; icone `+` retiree de « Ajouter » (Apprenants + Parents).

#### 18 juillet 2026 (suite) — Tirets bannis, ordre enseignant, ergonomie EDT / temps de presence
- **AUCUN tiret long dans l'UI** (regle durcie) : ni quadratin `—` ni demi-cadratin `–` (le `–` etait
  tolere pour les horaires, il ne l'est plus). Sweep : **0 `–` restant** (22 fichiers ; plages → `-`,
  separateurs → `·`), **64 `—` UI corriges** (31 fichiers ; classifieur non-commentaire — les `—` en
  **commentaires** restent, non visibles). Voir memoire `dropdown-simple-dash`.
- **Enseignant = `Civilite NOM Prenom`** (memoire `name-before-firstname`) : ~13 constructeurs faisaient
  `${civ} ${first_name} ${last_name}` → corriges (cahier de texte, bulletins, absences, evaluations,
  notes, EDT, affectation, parents, notif devoir). Un `.select()` SQL n'est pas un affichage.
- **EDT** : en-tete de jour agrandi (abrev `text-sm`, date `text-xs`/opacite 80) ; horaire de la capsule
  `text-[8px] opacity-50` → **`text-[10px] font-bold`** (meme police/taille que le nom de classe).
- **Espacement des sous-titres de classe** (affectation, bulletins) : le rendu segment-par-segment
  (flex `gap` + `·` en `mx-1`) doublait l'espacement → un seul span `parts.join(' · ')`. « Niveau »
  masque si vide (affectation).
- **Temps de presence — boutons TYPE** : `flex flex-wrap` (largeurs inegales, libelles debordants) →
  **grille 2 colonnes** (boutons de largeur identique, `truncate`).

#### 19 juillet 2026 — Modales cahier de texte + refonte destinataires Communication Staff
- **Modales detail seance/devoir** (`SeanceDetailModal`/`DevoirDetailModal`) : date de rendu/seance
  **deplacee** du header vers le corps (a cote du badge type pour le devoir, sur la ligne
  « CONTENU DE LA SEANCE » pour la seance) ; badge type de devoir en **MAJUSCULES sans icone**,
  place juste au-dessus des consignes, espace reduit ; icones retirees des titres CONTENU/CONSIGNES ;
  accent « Exposé ».
- **Communication Staff — selection destinataires simplifiee** (`StaffMessageClient`) : suppression
  du double niveau (raccourcis groupes Tous/Staff/Enseignants + rôles) qui creait un **doublon
  « Enseignants »/« Enseignant »**. Desormais **une seule rangee** : bouton **« Tous »** (coche/decoche
  tous les roles) + chips de rôle. Etat `group` retire cote client (`group: null` au serveur, qui
  resout par roles — inchange). **Libelles des chips = SERVICE/groupe** (plusieurs personnes possibles) :
  Enseignants / Comptabilite / Secretariat (map `CHIP_LABELS`), tandis que le **badge d'un membre**
  garde son rôle au singulier (`ROLE_LABELS`).

#### 19 juillet 2026 (suite) — Periode « en cours » + verrouillage des annees non courantes
- **Migration `add-period-is-current.sql`** (a jouer) : `periods.is_current` (bool) + index d'unicite
  partiel (une seule periode courante par annee). Pas de backfill → sans marquage, les ecrans
  retombent sur la 1re periode (aucune regression) ; le code lit `is_current` de façon tolerante
  (marche avant/apres migration).
- **Feature « periode en cours »** : la direction choisit UNE periode courante (les periodes n'ont pas
  de dates → choix manuel). Sert de **defaut du selecteur de periode** sur Bulletins, Notes,
  Evaluations, Feuille d'appel, et le formulaire discipline de la fiche eleve
  (`(periods.find(p => p.is_current) ?? periods[0])`). Encadre autonome `CurrentPeriodCard` (radio +
  bouton) place **dans** `SchoolYearForm` via un slot (2e position, meme taille), editable **admin/
  direction** et **uniquement sur l'annee en cours**. Server action `annee-scolaire/actions.ts`
  (`setCurrentPeriod`, garde + trace). `Period.is_current` ajoute au type partage.
- **Verrouillage des annees NON courantes** (`SchoolYearForm`) : une annee qui n'est pas l'annee en
  cours est **en lecture seule** (dates, repartition, vacances, types d'eval verrouilles ; « Modifier »
  inactif ; banniere). **Seule exception** : la case « Annee en cours » (seul moyen d'activer une annee —
  la liste n'a pas d'action « activer »). Cette case est **desactivee si une AUTRE annee est deja en
  cours** (prop `anotherYearIsCurrent`, requetee page detail + creation). **Consequence assumee** :
  changer d'annee en cours = 2 etapes (desactiver A, activer B) avec un etat transitoire « aucune annee
  en cours ».
- **Fusion des encadres** : Identite + Repartition + Type d'evaluation + boutons Annuler/Modifier
  regroupes en **un seul encadre** (sous-blocs separes par un filet) ; « Periode en cours » en dessous.
- **RÉPARTITION en 1er = Semestriel** (avant Trimestriel). **Liste des annees** : titre header au
  **pluriel** (« Années scolaires » ; la fiche reste au singulier) ; badge de **periode en cours**
  colore en turquoise **uniquement** sur l'annee en cours (les autres restent en badge normal).

#### 25-26 juillet 2026 — Theme clair/sombre (choix utilisateur) + sidebar/header + passe modules
- **Bucket `bulletins` prive** (migration `secure-bulletins-bucket.sql`, jouee) : bucket prive, **1 Mo**,
  `application/pdf` seul, policies storage cloisonnees par `(storage.foldername(name))[1] = current_etablissement_id()`.
  **Lecture = 5 roles** (admin/direction/secretaire/responsable_pedagogique/enseignant), **comptable exclu**
  (decision utilisateur) ; ecriture admin/direction. `file_url` rendue nullable (URL signee a la consultation).
- **Revue securite des 6 phases de cloture d'annee** (corrigee point par point) : `purge_school_year` a recu une
  **garde de tenant** (`SECURITY DEFINER` contourne la RLS → l'annee d'un autre etablissement etait purgeable) et
  la purge finance **recalcule le reste du** au lieu de se fier a `status` ; `family-financials` borne desormais les
  inscriptions adultes a l'annee (`classes.academic_year`) ; `reopenStep` supprime les 2 tables de snapshot.
  Nouvelle colonne `year_closure.purge_intent` (`purge`|`keep`, migration `add-purge-intent.sql`) : **carte de choix
  en fin d'assistant** — l'utilisateur decide d'epurer ou non.
- **THEME CLAIR / SOMBRE, choix utilisateur** (clair = « Marque profonde » teal, sombre = « Ardoise premium ») :
  attribut `data-theme` sur `<html>`, `darkMode: ['selector', '[data-theme="dark"]']`, script anti-FOUC dans le
  layout racine (scope `/dashboard` + `/auth`). **Persiste par utilisateur** : colonne `profiles.theme`
  (migration `add-profile-theme.sql`) + `setOwnTheme` (avec `.select('id')` pour detecter un UPDATE filtre par RLS)
  + `updateTag('profile')` ; `ThemeContext` initialise depuis le profil et miroir `localStorage`. Le theme
  s'applique **des l'ecran 2FA** (pas seulement dans le dashboard).
  - **Tokens de contenu** dans `globals.css` : `--surface-page/-card/-sunken`, `--ink`, `--ink-muted`, `--line`,
    `--line-strong`, `--card-shadow`, `--brand-surface/-2/-accent/-text/-label/-icon/-muted`, `--silhouette-ink`.
  - **« PONT » theme sombre** : plutot que de retoucher 100+ fichiers, un jeu de selecteurs **plats** scopes
    `:root[data-theme="dark"] :is(#main-content, [role="dialog"])` remappe les classes Tailwind existantes
    (bg-white, warm-50/100/200/300 **avec toutes leurs variantes d'opacite et de hover**, textes secondary/warm,
    bordures, `divide-*`, et **8 teintes semantiques** red/orange/amber/green/blue/purple/primary/**pink**).
  - **PIEGES PAYES (a retenir)** : (1) le pipeline PostCSS = `tailwindcss` + `autoprefixer` **sans plugin de
    nesting** → tout bloc **imbrique est ignore en silence** : ecrire **plat** et **verifier le CSS SERVI**
    (curl du chunk). (2) Une utilitaire `hover:` **sans prefixe `dark:`** deborde sur le theme sombre (meme
    specificite, emise apres) → il faut un `dark:hover:*` explicite. (3) Les variantes d'opacite sont des
    **classes distinctes** (`bg-warm-100/70` != `bg-warm-100`) → la liste du pont doit etre exhaustive (grep).
    (4) `color-scheme` est le **seul** moyen de theminger les widgets natifs (icone de `input[type=time]`,
    pickers, `select`, scrollbars).
  - **`animate-fade-in` corrige a la racine** : le `transform` du keyframe final + `fill: both` faisait de
    l'element un **bloc conteneur pour `position: fixed`** → le haut des modales passait sous le header.
- **Sidebar + header refondus** : 5 sections **repliables** (Principal / Vie scolaire / Pedagogie / Gestion /
  Parametres), pastille active pleine + barre d'accent detachee, mode reduit en **grille d'icones 2 colonnes par
  section** (titre de section rappele sous chaque filet, tuile active = `ring` accent, icone non accentuee),
  sous-menus reprenant l'icone du parent, **tooltip sur chaque icone** au format `menu - sous-menu`.
  Header `h-[61px]` aligne sur le filet de la sidebar, fond `--brand-surface-2` en sombre (pour que les tooltips
  restent lisibles), bascule de theme segmentee (soleil/lune), ordre theme → notifications → **logout** (`Power`,
  copie conforme du style de la cloche) → separateur → avatar (rond, fond surface, anneau accent).
  `Tooltip` gagne `position="bottom"` + fleche a bordure accent.
- **2FA en 6 cases** : nouveau `ui/OtpInput.tsx` (6 caracteres, avance auto, Backspace, fleches, collage,
  **validation automatique a la 6e saisie**), propage a tous les ecrans 2FA.
- **Boutons** (`FloatFields`) : `submit` = surface marque (accent en sombre) avec `dark:hover:*` explicite ;
  **`edit` passe en contour marque** (l'ambre est abandonne) ; variante `print` **supprimee** ; le `?` des hints
  passe par `Tooltip`.
- **Passe theme sombre + ergonomie module par module** (methode : script d'audit → inventaire couleurs →
  extension du **pont partage** plutot que patch fichier par fichier → re-audit a 0 → verif du CSS servi) :
  **2 sections COMPLETES de la sidebar** : **Principal** (Tableau de bord, Notifications, Temps de presence)
  et **Vie scolaire** (Apprenants, Parents, Affectations apprenants + adultes, Feuille d'appel). Cartes **« Non affectes »** ajoutees (Apprenants + Parents) et **« Alertes discipline »**
  (Apprenants) : ensembles calcules **cote serveur** puis reutilises pour le filtrage (sentinelle UUID
  obligatoire pour un `.in()` sur tableau vide, sinon PostgREST renvoie tout).
- **Silhouettes d'avatar refaites** (`absences/AvatarSilhouette.tsx`) : silhouette **pleine d'une seule teinte**
  (`--silhouette-ink`, qui bascule avec le theme), sans rectangle de fond. Variante masculine validee = tete +
  cheveux en **un seul trace** (empiler un croissant de cheveux sur une ellipse donnait un rendu casse).
- **Feuille d'appel — impression fiabilisee** : (1) le meme nom de PDF servait a **deux documents differents**
  (feuille du jour vs periode) → renommes, et la feuille vierge datait en **UTC** (`toISOString`) donc pouvait
  afficher la veille → date **locale**. (2) Libelles clarifies : « Feuille vierge » / « Imprimer la saisie ».
  (3) **On n'imprime que ce qui est en base** : `canPrint = (isSaved || isEditMode) && !hasChanges`.
  **Cause reelle corrigee** : apres l'`insert`, `entries` gardait `existingId: null` sur les lignes creees, donc
  le diff comptait des « ajouts en attente » a vie — le code compensait en **masquant** le bouton via `isSaved`,
  ce qui **empechait toute correction** apres enregistrement. `entries` est desormais **reconstruit**
  (`buildEntries`) depuis la liste fraiche : le bouton Modifier reste visible et grise selon `hasChanges`,
  Imprimer se grise des qu'une modification est en attente, `setIsSubmitting(false)` ajoute au chemin de succes,
  et `isSaved` est **reinitialise au changement de date** (sinon impression d'une date vierge autorisee).
  Vert/`green-*` remplaces par le turquoise `primary` (present/justifie) ; 2 ecouteurs `Escape` retires des modales.

#### 2-3 aout 2026 — Sections Pedagogie, Gestion et debut Parametres + police arabe
- **Methode** : audit script (lecture seule) module par module, correction apres go, re-audit a 0,
  et **verification du CSS SERVI** (le fichier source ne prouve rien : le pont a ete casse deux fois).

**Section PEDAGOGIE (Evaluations / Notes / Bulletins, EDT, Cahier de texte)**
- **Pont sombre etendu** : teinte **`emerald`** complete (categorie « activite » de l'EDT), **`violet`**
  complete (badges de role Utilisateurs + Communication Staff, bandeau « Cours adultes »), `text-secondary-400`,
  et surtout les **textes colores en `-900`** (`text-blue-900` des capsules EDT) que le pont s'arretait a `-800`.
  \+ **106 `hover:text-*`** dans toute l'app : en clair le survol FONCE le texte, en sombre il devait
  l'eclaircir — sans mapping, l'icone survolee disparaissait.
- **EDT** : `SIDEBAR_COLOR = '#2e4550'` (couleur figee d'avant les themes) remplacee par les tokens de
  marque sur toutes les bascules ; `SlotFormModal` portalisee + Echap retire ; **creneaux repeints sur la
  palette de MARQUE** (choix utilisateur) en **aplats opaques** — cours = famille turquoise, activite =
  famille ardoise — via des classes dediees `.edt-slot-*` dans globals.css (les 3 definitions dupliquees de
  `SLOT_COLORS` sont supprimees, dont une **morte**) ; **validation** = liseré accent en ombre INTERNE et non
  plus un repeint complet (sinon la categorie serait perdue) ; **lignes de grille** `.edt-line-hour/half/quarter`
  (la hierarchie etait INVERSEE en sombre : `border-warm-100/60` et `/80` n'etaient pas dans le pont) ;
  **case de validation** = case VIDE quand non valide (un ✓ plein se lit « fait ») ; **densite adaptative**
  des capsules (1-2 : tout · 3-4 : sans salle · 5+ : cours + classe, detail en infobulle).
  - **PIEGES** : (1) les regles `.edt-slot-*` sont en **`:where()`** (specificite nulle) — sinon elles
    ecrasaient `border-orange-400` (prof non affecte) et `border-amber-400` (modifie), utilitaires de meme
    poids emis plus haut. (2) Le wrapper du `Tooltip` est **inline** : il reserve la place du jambage sous la
    ligne de base et decalait le contenu de la capsule → capsule passee en `flex`.
- **Verts d'ETAT → turquoise `primary`** (12 endroits) : badge « Notee », barres de progression, creneau
  valide, « Effectue » du cahier de texte. Les verts de **CATEGORIE** sont conserves (emerald « activite »,
  vert « Lecon ») : une categorie n'est pas un etat.

**Evaluations / Notes / Bulletins — corrections fonctionnelles**
- **Date du gabarit OBLIGATOIRE** (pre-remplie a aujourd'hui en LOCAL, Valider grise si vide) : c'est le
  prerequis du point suivant. Les gabarits sans date ont ete **supprimes en base** par l'utilisateur.
- **Absent automatique a la saisie des notes** : requete d'absences **ciblee** (`absence_type='absence'` ×
  classes eleves × **dates reellement portees par un gabarit**, aucune requete sans date). Case **cochee et
  verrouillee**, champ de note desactive, tooltip « Absent le JJ/MM (feuille d'appel) ».
  - **Conflit appel / note** : si une note est DEJA enregistree, le report est **suspendu** — on n'ecrase
    rien. Ligne en fond ambre + icone + bandeau ; l'utilisateur tranche (corriger l'appel, ou cocher
    l'absence, ce qui efface la note **parce qu'il l'a decide**). Sans ce garde-fou, pointer une absence
    apres coup **detruisait la note en silence**.
  - **Message honnete** : les absences reportees ne s'annoncent plus « Modifications non enregistrees »
    (l'utilisateur n'a rien saisi) mais « N absences reportees de la feuille d'appel · a enregistrer », et
    le garde-fou de navigation ne se declenche que sur de VRAIES saisies (marqueur `auto` sur l'entree).
  - **Compteurs vivants** : `getCompletion` compte l'ECRAN pour l'evaluation ouverte, et **base + absences
    connues** pour les autres (sinon l'arbre annonçait « 0/4 » alors qu'il ne restait que 2 notes).
    Moyenne et badge « Saisie complete » alignes sur la meme source.
  - **« Reinitialiser » renomme** « Supprimer toutes les notes » (c'est un DELETE definitif, pas un retour
    a l'etat initial) + `ConfirmModal` annonçant le volume ; la reinitialisation **respecte l'appel**.
- **Bulletins** : etat vide distinct « Selectionnez une classe » (la periode, elle, est presaisie) ;
  majuscule initiale sur l'appreciation.

**Section GESTION (Communications + Financements)**
- **Graphiques Recharts adaptes au theme** (charte `dataviz` chargee) : le SVG porte ses couleurs EN LIGNE,
  le pont ne l'atteint pas → tout est decline par theme (`VIZ` / `RAMPS`). **Le mode sombre est CHOISI puis
  REVALIDE** : le script a montre que la palette validee sur blanc **echoue** sur ardoise (rose hors bande,
  violet a 1,95:1). Palette sombre validee (5 controles) = `#18aa99 · #cc8200 · #2a78d6 · #d9628f · #7d6bd0`
  (seuls rose et violet bougent). Rampes ordinales **inversees en sombre** (clair → fonce) : sinon le poste
  le PLUS important, peint du pas le plus fonce, devenait invisible. Liseres de donut sur la surface,
  grille/axes/encre sur les tokens. Les memos de couleur ont reçu la palette **en dependance**.
- **Journal des communications comptables** : la table etait **append-only** ; ouverture de la suppression
  ligne par ligne (migration `add-financement-communications-delete.sql`, policy `fin_comm_delete`
  **roles finance**), confirmation **en ligne Oui/Non** (motif de « Documents requis par dossier »).
  La suppression est **tracee dans audit_logs AVANT** d'effacer : la valeur probante repose desormais sur
  l'audit, plus sur l'immuabilite. `.select()` apres DELETE — une suppression filtree par la RLS ne renvoie
  **pas d'erreur**, elle supprime 0 ligne.
- **Divers** : `bg-blue-50/40` des sous-encadres de paiement → neutre (le bleu n'est pas dans la charte et
  le pont en faisait un bloc franchement bleu) ; « bientot » en `bg-warm-400`+texte blanc = **2,06:1**,
  illisible dans les DEUX themes ; Echap retire de `FormModal`.
- **Avatar du bandeau famille rogne — 4 hypotheses fausses avant la bonne** : ce n'etait ni la marge, ni
  l'anneau, ni les tokens, mais le **defilement** : le bandeau etait le premier enfant du panneau
  `overflow-y-auto`, et l'avatar (40 px) depasse le texte (~20 px centre) — lui seul se faisait couper.
  Bandeau **sorti de la zone de defilement** (en-tete fige). L'anneau `ring-1 ring-warm-200` de la fiche
  parent est conserve **a l'identique**.
  - **Piege de tokens** : `bg-warm-100` → `--line-strong` et `border-warm-200` → `--line` : en sombre, la
    bordure devient **plus sombre que le fond qu'elle entoure**, donc invisible. Deux classes beiges voisines
    peuvent etre rapprochees ou inversees par le pont.

**Section PARAMETRES (en cours)**
- **Annee scolaire** : 2 tirets longs (dont un dans un `aria-label`, lu par les lecteurs d'ecran), Echap
  retire de la modale des vacances.
- **Pedagogie (Classes + Referentiel)** : 4 modales portalisees, Echap retire des 2 modales de saisie de
  `ClassForm`, gris de repli d'une UE sans couleur → token.
- **DOCTRINE VALIDEE — Echap** : **oui sur les modales de CONFIRMATION** (sans champ, rien a perdre, c'est
  le comportement de `ConfirmModal`), **jamais sur une modale de SAISIE**. Leve la contradiction entre la
  regle generale et le composant partage.

**POLICE ARABE (referentiel + evaluations + notes)**
- **Amiri abandonnee au profit de Noto Sans Arabic** : Amiri est une **naskh d'imprime** (traits fins,
  petite hauteur de caracteres), inadaptee aux tailles d'interface. Noto Sans Arabic est la sans arabe de
  reference et s'accorde a Inter. Variable renommee **`--font-arabic`** (`--font-amiri` devenait mensonger),
  repli `sans-serif`, sous-ensemble latin retire (Inter s'en charge).
  - **Bug de fond** : `CoursTree` demandait `'Amiri Typewriter'`, **une famille chargee nulle part** — le
    texte arabe retombait sur le serif systeme, et les CHAMPS n'avaient aucune police arabe.
  - **`dir="rtl"` et non `"auto"`** sur les champs : `auto` deduit la direction du CONTENU, or un champ vide
    n'en a pas → curseur a gauche.
  - Hauteur des champs figee (`h-8`) : sinon la taille de police pilote la hauteur de la boite et le champ
    AR depasse ses voisins. **Gras retire** de l'arabe (il compensait la finesse d'Amiri).
- **Affichage bilingue** : helper partage `refLabel()` (ligne « Nom FR · Nom AR », tronquee) + `refTooltip()`
  (les deux noms en entier, **une seule ligne** → `maxWidth="max-w-none"`, la bulle est bornee a `max-w-xs`
  par defaut). Applique aux **arbres du referentiel** (Gabarits + Saisie notes), a l'**encadre Evaluations**
  (ou les codes UE/module/cours etaient rendus de **3 façons differentes**) et a l'**en-tete de saisie**.
  Colonne « Referentiel des cours » elargie de 50 % (`w-72` → `w-[27rem]`).
- Page de test `src/app/test-polices/` (comparaison de 5 polices arabes) : creee puis **supprimee**
  le 3 aout apres validation de Noto Sans Arabic.

#### 3 aout 2026 (suite) — Fin de la section Parametres + doublons + suppression de comptes + bulletin bilingue

**Section PARAMETRES terminee** (les 5 sections de la sidebar sont donc traitees)
- **Enseignants** : icone `Plus` retiree du bouton « Ajouter » (le `<Link>` stylé a la main est le motif
  delibere d'Apprenants/Parents — `FloatButton` rend un `<button>`, il ne peut pas porter de `href`).
  **Colonne « Classe actuelle »** : classes de l'annee en cours dont l'affectation est active AUJOURD'HUI
  (requete `class_teachers` + `classes!inner` filtree sur `academic_year`, jamais de `.in()` sur tableau vide) ;
  titulaire en pastille neutre, **remplacant** en pastille ambre ; infobulle via le helper partage
  `classInfoWithTeacher(c, '')` (enseignant omis : inutile de repeter son nom sur sa propre ligne).
  Categorie de document **« CV »** (migration `add-teacher-document-category-cv.sql` : le CHECK etait ferme,
  l'ajout cote app seul aurait ete rejete en 23514). Onglet Documents : les 2 boutons descendent sur la ligne
  du « * champs obligatoires », largeurs figees (`max-w-5xl/4xl/3xl`) remplacees par `w-fit` + `w-full` — les
  deux encadres prennent AUTOMATIQUEMENT la meme largeur.
- **Utilisateurs** : 8 verts d'etat → turquoise (l'app melangeait `green` ET `emerald` pour la meme idee) ;
  **interrupteur ACTIF/INACTIF sur la fiche**, calque de la fiche enseignant (dans le formulaire, enregistre
  avec Valider) — masque pour enseignant (sa fiche synchronise fiche + compte), admin et super_admin ;
  `updateProfile` accepte `is_active` avec les memes gardes que `toggleActive`.
  **Liste allegee** : activer/desactiver, reinitialiser le mot de passe et reinitialiser la 2FA retires
  (tout est sur la fiche) → 271 lignes ramenees a 160, etats/handlers/modales devenus inatteignables supprimes.
- **Financiers** : 0 signalement.
- **Types de presence** : les 12 hex sont le NUANCIER stocke en base (faux positifs).
- **Ressources** : l'echelle d'etat du materiel (neuf/bon/usage/HS) est conservee ; en revanche **`sky`
  manquait au pont** (badge « Bon » clair-sur-clair en sombre).
- **Journal d'activite** : « Connexion » passe d'`emerald` a `secondary` (indiscernable du vert de
  « Creation » dans la meme colonne, ou la couleur est le seul repere) ; accents « Creation »/« Deconnexion » ;
  modale de purge portalisee.
- **Etablissement** : modale de recadrage portalisee, **fond cliquable ET Echap retires** (c'est une saisie) ;
  bouton Valider au turquoise ; **plaque BLANCHE volontaire** derriere le logo dans les deux themes
  (`bg-[#ffffff]` et non `bg-white`, que le pont remapperait) — un logo est dessine pour un fond blanc.

**SUPPRESSION DE COMPTES UTILISATEURS** (n'existait pas)
- Aucune action de suppression n'existait pour les roles hors enseignant, et **une quinzaine de tables
  referencent `profiles.id` SANS clause ON DELETE** : une corbeille naive aurait produit une erreur 23503 brute.
- `getUserDeleteDeps` + `deleteUser` (`utilisateurs/actions.ts`) : comptage des dependances (finance /
  scolarite / presence / rattachement parents), refus des roles geres ailleurs (admin, super_admin,
  enseignant, parent) et de SON PROPRE compte, trace `logAudit` AVANT effacement, compte auth supprime
  (profil en cascade). **Double confirmation** : recapitulatif puis **saisie du NOM** (motif de la
  suppression de classe). Si des donnees bloquent → « Rendre inactif » a la place.
- **Piege** : le type de retour de `getUserDeleteDeps` est declare EN LIGNE — un fichier `'use server'` ne
  peut exporter que des fonctions async, un `export interface` y provoque un 500 (deja paye sur ce module).

**DOUBLONS ENSEIGNANTS — les 3 niveaux**
- Le controle etait **client seul**, et son `ilike` sur le nom ignorait la casse mais **pas les accents** :
  « BERRA » et « BÉRRA » n'etaient meme pas rapproches.
- Nouveau `src/lib/normalize-name.ts` (`normalizeNom`, `sameName`), **pendant exact** de la fonction SQL.
- Controle refait dans `createTeacherWithAccount`, **AVANT** la creation du compte auth (sinon un refus
  laisserait un compte orphelin).
- Migration `add-teachers-unique-name.sql` : `norm_name()` IMMUTABLE (sans `unaccent`, qui est seulement
  STABLE donc inutilisable en index) + index unique `(etablissement, nom, prenom)`. **Consequence assumee** :
  deux homonymes reels doivent etre distingues. Verifie avant : 0 doublon existant.

**TYPES DE PRESENCE — les 2 faiblesses**
- Controle d'usage deplace en **server action** (`types-presence/actions.ts`) + migration
  `guard-presence-type-delete.sql` : trigger BEFORE DELETE refusant un type utilise dans les saisies de
  temps de son annee. Necessaire car `staff_time_entries.entry_type` est un **code texte sans FK** (l'unicite
  cote types est composite, les saisies n'ont pas de `school_year_id`). **Sortie de secours** : si l'annee
  n'existe plus, la garde laisse passer — sinon elle bloquerait une CASCADE legitime.

**PALETTES `success` / `danger` SUPPRIMEES**
- **Mon script d'audit ne pouvait pas les voir** : il inventoriait les couleurs avec une LISTE DE PALETTES
  ECRITE EN DUR. Remplace par un **controle de couverture** qui compare les classes utilisees a celles que
  le pont remappe, sans rien presupposer.
- Ces palettes etaient des **alias exacts** de `green`/`red` mais **incompletes** (ni 200 ni 700) :
  `text-danger-700` (10x), `border-danger-200` (9x) et `text-success-700` **ne peignaient RIEN**, dans les
  deux themes. 60 occurrences remplacees dans 18 fichiers, palettes retirees de `tailwind.config.ts`.
- **Incident** : j'avais exclu `globals.css`, qui contenait 5 `@apply` sur ces palettes → la compilation CSS
  a casse et `/login` est tombe en 500. Le `type-check` ne voit rien de tout cela (TypeScript ne connait pas
  Tailwind) : seule la verification page par page l'attrape.

**PASSE GLOBALE THEME SOMBRE** (script `theme-sweep` : 3 angles morts du pont)
- **Toasts** : rendus par le layout RACINE, donc **hors `#main-content`** — le pont ne les atteint jamais.
  Quatre variantes en fond clair, aucune `dark:`. Variantes sombres ajoutees, semantique conservee
  (vert succes / rouge erreur / ambre avertissement / bleu information, choix utilisateur).
- **4 modales sans `role="dialog"`** (StudentDocuments, StudentForm x3) : elles marchaient parce qu'elles
  sont rendues DANS `#main-content`, mais seraient devenues blanches le jour de leur portalisation.
- **Nuance 200 ajoutee au pont** pour les 11 teintes + `bg-gray-100` / `text-gray-600-700`.
- Liseres d'avatar de la liste apprenants et des affectations alignes sur la FICHE (`ring-*-500` au lieu de
  `-300`) : les `ring-*` ne sont pas remappes, une variante pale se delavait sur fond sombre.

**BULLETIN PDF BILINGUE FR / AR** (chantier note la veille, ouvert apres l'ergonomie)
- **Deux des trois obstacles annonces n'existaient pas.** jsPDF 4.2 embarque **`processArabic`** (liaison
  contextuelle) : **aucune dependance** de reshaping. Et le TTF Noto Sans Arabic **encode les formes de
  presentation** (U+FE70–U+FEFF), ligature lam-alif comprise — verifie dans sa cmap AVANT de s'engager,
  sinon on embarquait 188 Ko pour n'obtenir que des carres.
- **Piege non anticipe** : la police couvre le latin accentue, le point median et les chevrons, **mais pas
  les etoiles ★ ☆**. Elle est donc appliquee **cellule par cellule**, jamais au tableau entier.
- **Deux graisses obligatoires** : les en-tetes d'UE sont en `fontStyle: 'bold'` ; une graisse non
  enregistree fait retomber jsPDF sur une police absente → charabia (les lignes de cours, en normal,
  sortaient correctement — d'ou un diagnostic trompeur).
- Police chargee **a la demande depuis `/public`** (hors bundle), mise en cache ; repli en francais seul si
  le chargement echoue.
- **Presentation** : francais a GAUCHE, arabe aligne a DROITE dans la meme cellule — impossible par
  concatenation (autoTable n'aligne qu'un bloc), donc dessine dans `didDrawCell`. Separateur **inverse**
  cote arabe (`‹` au lieu de `›` : le chevron doit pointer dans le sens de lecture) et **indentation
  miroir** des cours. Appreciation : texte libre, bascule sur la police arabe des qu'elle en contient.
- **Mise en page revue** : colonne d'espacement supprimee (elle dessinait un filet vertical en theme
  `grid`) → indentation par marge interieure ; encadre d'identite a **hauteur ajustee au contenu** ;
  **une seule constante `GAP`** pour les 3 jointures du corps ; **un seul encadre** regroupant Appreciation
  (en tete), Moyenne et Absences, sur une ligne chacun et **deux tailles de police** au lieu de cinq ;
  moyenne generale **masquee** si aucune evaluation notee ; legende `ABS : Absence` a gauche et acronymes
  a droite (au-dessus de la colonne Note).
- **Nommage des fichiers** : individuel = `NOM_Prenom_Annee_Periode.pdf`, groupe =
  `Annee_Periode_Classe.pdf` ; helper `fileChunk()` qui retire les caracteres interdits (`\\ / : * ? " < > |`).
- Gabarits : coefficient masque en diagnostique ; dates **avec l'annee** sur Gabarits et Saisie notes,
  parsees en `T00:00` (sans quoi `new Date('2026-08-03')` est lu en UTC et peut afficher la veille).

#### 3 aout 2026 (fin) — Identite de l'application : titre d'onglet, icone, manifeste

- **Titre d'onglet unifie** : le gabarit `'%s | Bilal Education'` de la racine est remplace par un titre
  ABSOLU `'Bilal Education'`, et les 4 titres de page sont retires (Tableau de bord, Eleves, Enseignants,
  Connexion). `src/app/login/layout.tsx` supprime : il n'existait que pour porter ce titre.
  **Regle** : ne pas reintroduire de `template` ni de `title` dans une page, ils repasseraient devant.
- **Icone d'application** (l'app n'en avait AUCUNE) — convention de fichiers Next, aucun code de cablage :
  - `src/app/icon.png` : logo 512x512 **avec transparence** → s'adapte au fond de l'onglet dans les 2 themes ;
  - `src/app/apple-icon.png` : 180x180 genere avec `sharp`, **aplati sur BLANC**. iOS ne gere pas la
    transparence et remplirait de NOIR ; choix mesure et non devine (luminosite moyenne du dessin 128/255,
    couverture 30 % de la surface → il se lit mieux sur clair).
  - `src/app/manifest.ts` : l'application devient **installable** sur telephone — pertinent, le service
    worker et les notifications push existent deja. `theme_color` = surface de marque du theme clair (le
    manifeste ne connait qu'une valeur ; la bascule interne reste pilotee par `data-theme`).
- **Logo en pied de sidebar** (`DashboardSidebar`) : 32 px en mode deploye (texte centre entre le logo et le
  badge de version, qui tient le bord droit), 28 px en mode reduit **a la place du sigle ©**. Rendu en
  `unoptimized` (servi par la convention de metadonnees, pas depuis `/public`) et legerement attenue : c'est
  un element d'identite, il ne doit pas concurrencer la pastille de menu actif.

#### 3 aout 2026 (fin, suite) — Refonte de l'ecran de connexion

Point de depart : la page plaisait, l'utilisateur a demande « est-ce qu'on ne pourrait pas faire encore
mieux ? ». Trois axes proposes, traites dans l'ordre 1 → 3 → 2.

**Axe 1 — ergonomie du formulaire** (`login/page.tsx`)
- **Focus initial** sur le champ email (`autoFocus`) : on tape sans toucher la souris.
- **Verr. Maj** detecte (`getModifierState('CapsLock')` sur keyDown/keyUp, remis a zero au blur) et signale
  sous le champ. C'est la cause n°1 des echecs de connexion, et **la seule que l'utilisateur ne peut pas voir**
  puisque le champ est masque.
- **Bouton actif meme a vide** : `disabled={loading}` seul, la validation se fait dans `handleSubmit` avec un
  message qui NOMME ce qui manque. Un bouton grise n'explique rien.
- **Porte de sortie** sous les erreurs : « Contactez l'administration de votre etablissement. » Mention
  **generique, sans adresse** — la page est publique, une adresse y serait offerte aux robots. La route
  `api/public/etablissement` n'expose donc toujours que le nom et le logo (commentaire ajoute pour que
  personne n'y ajoute le contact par commodite).

**Axe 3 — couleurs** : `#f0f5f7` (n'appartenait a aucune palette du projet) et `#0c5b51 → #063a33` (recopie
de `--brand-surface` / `--brand-surface-2`) remplaces par les **tokens**. Une teinte de marque qui evolue doit
entrainer cette page avec elle (piege deja paye sur l'EDT).

**Axe 2 — identite du panneau de gauche**, prototype sur une page locale `src/app/test-login/` (3 variantes,
5 fonds, champs inertes) **a la demande de l'utilisateur** : ne rien toucher a la vraie page avant arbitrage.
Page **supprimee** apres le choix.
- **Fond : degrade SEUL.** Les 3 cercles blancs a 4 % etaient invisibles sur la plupart des ecrans et
  cassaient le degrade sur les autres. Motif geometrique (entrelacs a 8 branches) et logo en filigrane
  proposes puis ecartes.
- **`IllustrationB` supprimee** (75 lignes de SVG) : plus rien ne l'appelait. Les **points de pagination**
  partent avec elle — ils suggeraient un carrousel pilotable, ce que l'utilisateur a explicitement refuse
  (« je ne veux pas de carroussel mais un defilement automatique »).
- **Bloc de marque** : le logo seul ne NOMME pas l'application → `icon.png` 104 px + **BILAL EDUCATION** sur
  2 lignes a cote, 40 px, gras, `leading-[0.95]`. Les 2 lignes sont **strictement identiques** (meme corps,
  meme graisse, meme interlettrage) ; la difference percue vient de la longueur des mots, pas du corps.
- **Slogan defilant** (`SloganDefilant`) : 4 citations, rotation **15 s**, traversee horizontale de 1,2 s.
  Distance **MESUREE** (`ResizeObserver`) et jamais ecrite en dur — une valeur fixe traverserait tout un petit
  ecran et a peine un grand. **Trois phases** (`in`/`out`/**`pre`**) : entre la sortie et l'entree il faut
  repositionner le texte a droite **sans transition**, sinon il traverse l'ecran a l'envers ; d'ou `pre`,
  appliquee sur **deux `requestAnimationFrame`**. Opacite 1 / 0 / **0,15** a l'entree (a 0 le texte
  apparaitrait d'un coup au bord droit). Hauteur reservee + `overflow-hidden` (sinon le bloc sautille).

**Onde de lumiere sur le nom** — classe **`.nom-vague`** (`globals.css`), plusieurs iterations :
- Remplissage = **les 2 teintes du panneau en sens inverse** (fond 145°, nom 325°), decoupe aux lettres via
  `bg-clip-text` + `text-transparent`. **C'est la POSITION du degrade qui est animee, jamais ses couleurs.**
- **Piege 1 — un degrade peint dans les couleurs du fond ne se percoit pas** : il n'a rien contre quoi se
  reveler. C'est la vague qui rend le lettrage lisible, pas le degrade de base.
- **Piege 2 — couture VERTICALE** (reperee par l'utilisateur : « j'ai l'impression qu'il y a deux effets ») :
  un motif **repete** horizontalement, avec un degrade **oblique**, n'a pas la meme couleur aux deux bords a
  une hauteur donnee → la jointure defile comme un second effet. Correctif : `background-repeat: no-repeat`
  \+ motif **400 %** positionne en pourcentage → il couvre le bloc en permanence, plus de bord a raccorder.
- **Boucle invisible** : les 2 **extremites du motif sont unies** (surface pleine sur 0-30 % et 70-100 %),
  donc au raccord les deux bouts affichent la meme teinte. Corollaire : **plus on etale les couleurs, plus le
  motif doit etre grand** (les zones unies doivent rester plus larges que la fenetre visible).
- **Allure LINEAIRE** : un `ease-in-out` ferait ralentir la vague en bout de course et trahirait la boucle.
- **Sens percu = INVERSE du sens de la position** : pour une vague **descendante**, la position doit
  **remonter** (`from 100% 100%` → `to 0% 0%`).
- Cycle **5 s**, coupe par `prefers-reduced-motion` (meme regle que la sidebar).
- **Piege d'ecriture** : des **accents graves** dans un commentaire CSS ferment le gabarit de chaine JS qui
  porte la feuille de style (erreur TS1005). Pas d'accent grave dans un CSS ecrit en template literal.

**Proportions : 50/50 conservees.** Le 2/3 marque / 1/3 formulaire vu sur d'autres sites appartient aux
produits **en acquisition** (la page sert de vitrine a un prospect). Ici l'outil est interne : rien a vendre.
Surtout, le tiers ne prend pas de la place a du vide mais **au champ de saisie** — carte `max-w-sm` (384 px)
\+ 96 px de marges : un tiers de 1440 px laisse exactement 384 px (zero respiration), un tiers de 1280 px n'en
laisse que 330 (la carte passe sous sa largeur naturelle).

#### 4 aout 2026 — Audit complet du TABLEAU DE BORD (6 profils) + corrections

Demande utilisateur : « il y a des erreurs de donnees d'affichage, controle complet + rapport ».
Audit lecture seule des 6 tableaux de bord, **verifie en base** par scripts service-role jetables
(supprimes), puis correction des 6 profils apres accord.

**P1 — erreurs visibles**
- **Carte « Classes » figee a « 0 inscriptions »** : `getCachedAdminStats` filtrait `enrollments` sur
  **`etablissement_id`, colonne qui n'existe pas** sur cette table. PostgREST ne remonte pas d'erreur
  exploitable, `count` vaut `null`, et le `?? 0` transformait l'echec en zero affiche. **10 inscriptions
  actives en base.** Le cloisonnement est indispensable (ce cache tourne en **service-role, donc sans
  RLS**) : il passe desormais par **`classes!inner`**, qui porte `etablissement_id` ET `academic_year`
  → la requete gagne au passage un bornage a l'annee qu'elle n'avait pas.
  **Regle** : dans une fonction `unstable_cache` (service-role), toute requete doit porter son propre
  cloisonnement — colonne `etablissement_id` ou jointure `!inner` vers une table qui la porte.
- **Eleves et adultes distingues** (demande utilisateur) : sous-titre « N eleves · N adultes ».
  Les adultes vivent dans `parent_class_enrollments` et n'apparaissaient **nulle part**.
- **« Absences non justifiees » comptait depuis TOUJOURS, retards inclus** — affiche en sous-titre de
  « Absences ce mois » (0) et dans « A traiter ». Le sous-titre contredisait le titre. Desormais :
  sous-titre **borne au meme mois**, « A traiter » borne a l'**annee en cours** (un pense-bete ne
  s'efface pas au changement de mois). **Retards exclus** des deux (la table ne connait que
  `absence`/`retard`, la carte s'intitule « Absences », la liste et la courbe les excluaient deja).
- **Fenetres assumees et differentes** (choix utilisateur) : carte = **mois calendaire**,
  courbe = **30 jours glissants**.
- **Annee scolaire en cache 24 h JAMAIS invalidee** : le tag `school-year` n'etait appele nulle part —
  et ne pouvait pas l'etre, l'annee etant ecrite depuis un composant **CLIENT** (`SchoolYearForm`), ou
  aucun `updateTag` ne s'accroche. Apres un changement d'annee, tout le tableau de bord (periodes,
  calcul financier, compteurs d'evaluations/bulletins) travaillait 24 h sur l'ancienne.
  **Cache SUPPRIME** (requete d'UNE ligne : le cache n'economisait rien et coutait une journee de
  chiffres faux). **Benefice second** : hors `unstable_cache`, on peut utiliser le client **SESSION**,
  donc la RLS cloisonne l'etablissement — ce que la version service-role sans filtre ne faisait pas.
  `getCachedCurrentYear` → **`getCurrentYear`**, renvoie aussi `start_date`/`end_date` → les 2 requetes
  `school_years` de rappel (admin + comptable) supprimees.
- **Bandeau « N notifications non lues » avec liste vide** : le compteur etait filtre, la liste prenait
  les **3 plus recentes toutes confondues** puis le composant ecartait les lues. Filtre `is_read`
  porte **dans la requete**. \+ cas **parent** (meme classe de bug) : ses notifications vivent dans
  `announcement_recipients` (cle `parent_id`), table que la liste n'interrogeait jamais alors que le
  compteur les additionnait → les 2 sources sont fusionnees, triees, et le lien porte le bon `rt=`.

**P2 — perimetres faux (latents : 3 classes, toutes de l'annee en cours, 0 radie)**
- **Effectifs par classe** : `enrollments(count)` etait faux DEUX fois — il ignorait le **statut** (un
  radie restait dans l'effectif) et ne connaissait que les eleves (**classe ADULTE affichee 0/20**).
  Remplace par un comptage explicite sur les 2 tables, `status = 'active'`, borne a l'annee.
  **Regle** : ne jamais utiliser l'agregat imbrique `table(count)` quand un statut ou un type doit
  filtrer — il compte TOUTES les lignes liees.
- **Enseignant** : memes corrections d'effectif, \+ classes bornees a l'annee via `classes!inner`
  (une affectation ancienne restee ouverte, `effective_until` nul, ramenait une classe de l'an passe).
- **Pedagogique** : « Classes » comptait toutes les annees alors que ses 2 cartes voisines etaient
  bornees — a la rentree suivante elle aurait double.
- **Secretaire** : « Inscriptions ce mois » construisait sa borne avec `toISOString()`.
- **Bornes de date** : `new Date(y, m, 1).toISOString()` produit `2026-07-31T22:00:00Z` pour « debut
  aout » (UTC+2) — sans consequence en UTC/UTC+2 mais le 1er du mois disparait sur un fuseau **negatif**.
  Toutes les bornes passent en **composantes locales**, \+ **borne haute** (une saisie datee dans le
  futur comptait pour « ce mois »).
- Cache des statistiques 5 min → **1 min** (le tag `dashboard-stats` n'est invalide nulle part non plus,
  meme cause : ecritures depuis des composants clients).

**P3**
- **Tableau de bord PARENT — filtre ignore** : `.eq('students.parent_id', …)` **sans `!inner`** est
  **ignore par PostgREST**. Mesure avant correction : **12 notes renvoyees au lieu de 3**, soit les
  notes des enfants d'AUTRES familles. Idem absences. `!inner` ajoute.
  NB : toutes les policies parent sont **commentees** dans `policies.sql` (comptes dormants en V1), donc
  la RLS bloquait sans doute deja — mais on ne s'appuie pas sur la RLS pour rattraper une requete fausse.
  **Regle** : un filtre sur ressource imbriquee EXIGE `!inner`.
- `authorized_absence` retire des 2 tables de libelles : la contrainte n'autorise que `absence`/`retard`.
- Requetes mortes supprimees du cache (`parentsCount`, `announcementsMonth` n'etaient lues nulle part).
- **Ergonomie** « Effectifs par classe » : **3 colonnes** \+ hauteur plafonnee (`.list-scroll`) — a 15
  classes la carte depassait 250 px et imposait sa hauteur au graphique d'en face, qui se retrouvait
  avec du vide sous lui.

**« A traiter » — definition revue (demande utilisateur)** : la ligne comptait toutes les familles avec
`remaining > 0`, donc aussi celles qui echelonnent normalement leurs paiements et n'appellent aucune
action. Elle compte desormais les familles au statut **`pending`** (aucun versement, cf. `feeStatus`),
et le libelle passe de « Familles avec impaye » a **« Familles sans aucun paiement »** — un compteur
doit dire ce qu'il compte. **Propage au COMPTABLE** (profil le plus concerne, qui n'affichait pas du
tout l'information) : la carte « Reste a encaisser » gagne le sous-titre « N familles sans aucun
paiement ». Le « Top familles debitrices » garde `remaining > 0` : un classement par montant du doit
inclure les paiements partiels.

**Non traite** : `getCachedEtablissement` fait toujours un `.single()` sans filtre d'etablissement
(sans effet a 1 etablissement, leverait avec un second). Chantier multi-tenant a part.

**Verifie a l'ecran** : profil admin (retour utilisateur). Les 5 autres profils demandent un compte
de chaque role.

#### 4 aout 2026 (suite) — Feuille d'appel « toutes les classes » + rappel de bascule de periode

**FEUILLE D'APPEL — vue globale** (`AbsencesClient`, prop `role` ajoutee par `page.tsx`)
- Option **« Toutes les classes »** en tete du select (sentinelle **`__all__`**, valeur NON vide : sur un
  `FloatSelect` une valeur vide fait retomber le libelle flottant par-dessus le texte de l'option).
  **Visible pour l'ENCADREMENT seul** (admin/direction/resp. pedago/secretaire, `GLOBAL_VIEW_ROLES`) et
  seulement s'il y a plus d'une classe — l'enseignant fait l'appel, il n'arbitre pas entre classes.
- **Aucune requete ajoutee** : la page chargeait deja eleves et absences de TOUTES les classes, seul le
  filtrage etait restrictif.
- Contenu : **tableau par classe** (enseignant, effectif, Abs, Abs NJ, Ret, Total) **trie par absences
  decroissantes** (choix utilisateur : la lecture repond a « ou agir ? »), **lignes cliquables** (clavier
  inclus) vers le detail de la classe ; puis **« Eleves les plus absents · tous cours »** (top 10, tries
  par absences NJ, icone d'alerte au seuil, infobulle de classe).
- **Ajouter** et **Feuille vierge** sont **grises** (pas masques — un bouton qui disparait se lit comme un
  bug) avec une infobulle qui dit pourquoi ; garde ajoutee sur la modale de saisie (la sentinelle n'est
  pas un id de classe).
- **Infos de classe** : le constructeur inline local est remplace par le helper PARTAGE
  `classInfoWithTeacher`. Il ecrivait la plage horaire avec un point median (« 09:00·12:00 ») au lieu du
  tiret et gerait le niveau autrement — deux formats concurrents dans la meme app.
- **Bug corrige (introduit puis rattrape)** : la barre de resume sommait les compteurs PAR ELEVE, donc
  limitee aux inscrits actuels, alors que le nouveau tableau par classe compte les absences directement.
  Un eleve desinscrit en cours d'annee aurait produit **deux totaux contradictoires sur le meme ecran**.
  Le resume derive desormais des absences elles-memes.
- `whitespace-nowrap` \+ `w-16` sur « Abs NJ » (et les autres en-tetes numeriques) : la colonne `w-14`
  repliait le libelle sur deux lignes.
- **Note metier (utilisateur)** : un eleve n'est **jamais inscrit dans deux classes a la fois** — le
  dedoublonnage defensif du palmares a ete retire. **Mais aucune contrainte ne l'impose en base** (pas
  d'index unique sur `enrollments`) : un index unique partiel sur `student_id WHERE status='active'`
  reste a arbitrer.

**RAPPEL DE BASCULE DE PERIODE** (`src/lib/school-year/current-period-hint.ts`)
- **Decision prealable** : l'idee de **griser les periodes** dans les ecrans de saisie a ete etudiee puis
  **abandonnee**. Griser le selecteur bloquerait la CONSULTATION des periodes passees en meme temps que
  l'ecriture ; et une variante « griser seulement les periodes superieures » n'interdisait que l'erreur
  improbable (saisir dans le futur) en laissant passer la courante (saisir dans le passe apres bascule).
  Retenu : **aucun blocage**, seulement un **rappel** a admin/direction. L'action reste manuelle.
- **Decoupage (en dur** — les periodes n'ont pas de dates en base, c'est pourquoi le choix est manuel) :
  T1 sept.-dec. / T2 janv.-mars / T3 avril-juin ; S1 sept.-janv. / S2 fevr.-aout. Juillet-aout hors
  trimestres = aucun rappel (intersaison). Decoupage deduit du NOMBRE de periodes (2 ou 3).
- **Declenchement** : des le **dernier mois** de la periode en cours, et maintenu tant que la periode
  enregistree ne correspond pas au mois. Message : « Période en cours : X, pensez à passer en Y. »
  En cas de retard de plusieurs periodes, Y = la periode **attendue** (pas la suivante).
- **TOLERANCE indispensable** : pendant le dernier mois d'une periode, la **suivante est acceptee en
  silence**. Sans elle, basculer en decembre (ce que le message demande) redeclenchait le rappel — on
  aurait puni celui qui obeit.
- **Affichage** : bandeau ambre **en tete du bloc « A traiter »** du tableau de bord admin/direction,
  cliquable vers l'annee scolaire. Pas de compteur : ca ne se compte pas, ca se lit.
- **Fiche annee scolaire** (`CurrentPeriodCard`) : quand **aucune periode n'est en cours** (cas de l'annee
  qu'on vient d'activer), la **premiere est PRE-SELECTIONNEE** et le message passe en **rouge**
  (« validez pour l'enregistrer »). Le bouton s'active seul, la selection differant de la valeur
  enregistree. Rien n'est ecrit sans clic.
- **13 cas de logique testes** (script jetable) : dernier mois, bascule anticipee, retard d'une et de deux
  periodes, avance, fin d'annee sans suite, intersaison, aucune periode.

#### 5 aout 2026 — Securite RLS : le controle de ROLE manquait sur les tables centrales

Chantier ouvert comme « passe multi-etablissement ». L'audit a montre que le cloisonnement
tenant etait SAIN et que le vrai trou etait ailleurs.

**METHODE — le depot mentait.** `supabase/policies.sql` montrait des policies de ROLE sans
tenant. La base montrait l'inverse : des policies `*_tenant` sans role. **Le fichier du depot
est perime depuis longtemps** ; seule `pg_policies` fait foi. Toute conclusion sur la RLS doit
partir d'une requete en base, jamais du depot.

**CONSTAT** : les 10 tables centrales n'avaient qu'UNE policy, en `FOR ALL`, pour `{public}`,
dont l'unique condition etait l'etablissement. Le cloisonnement avait **remplace** le controle
de role au lieu de s'y ajouter → tout compte authentifie de l'etablissement avait les 4 droits.
Un enseignant pouvait supprimer un eleve ou reecrire les notes d'une autre classe ; un compte
parent aussi. Les gardes de l'application (sidebar, server actions) ne protegent rien : le
navigateur detient un jeton valide et peut appeler l'API REST directement.
C'est le defaut deja corrige le 17/07 sur `expenses`/`other_revenues`, jamais etendu au reste.

**AUCUNE page du dashboard n'a de garde de role.** Les `['admin','direction',...].includes(role)`
qu'on y trouve sont des **selecteurs de perimetre** (l'encadrement voit toutes les classes,
l'enseignant les siennes), pas des gardes. Les seuls controles reels sont la sidebar (qui masque
des liens) et les server actions qui portent `requireRoleServer`.

**Migrations executees (3)**
- `harden-security-definer-functions.sql` : `get_user_role()` passe **VOLATILE → STABLE** et
  plpgsql → sql (donc **inlinable** ; une fonction volatile dans une policy est rejouee A CHAQUE
  LIGNE) ; `search_path` fixe sur les deux fonctions (vecteur classique d'elevation sur un
  SECURITY DEFINER) ; et surtout **leurs definitions entrent enfin dans le depot** —
  `current_etablissement_id()` pilote 81 policies et n'existait nulle part dans le code.
- `add-role-checks-to-core-rls.sql` : 2 policies par table (`_select` / `_write` FOR ALL) portant
  tenant ET role. Matrice **decidee par l'utilisateur**. 3 fonctions de perimetre enseignant :
  `teaches_class` (respecte la fenetre `effective_from/until`), `teaches_student`, `teaches_parent`.
  Toutes en `STABLE SECURITY DEFINER` — sans l'elevation, la policy de `students` s'appellerait
  elle-meme.
- `drop-dead-tables-payments-schedules.sql` : les 2 tables etaient **vides et sans chemin
  d'ecriture** (remplacees par `fee_installments` et `schedule_slots`). `DROP` **sans CASCADE**
  volontairement : il echoue au lieu d'emporter une dependance.

**Matrice retenue** (lecture / ecriture) : `students`, `parents` = staff sauf enseignant (limite
a SES eleves) / admin+direction+resp.pedago+secretaire. `teachers` = idem / admin+direction+
secretaire. `classes` = tout le staff / admin+direction+resp.pedago+secretaire. `enrollments`,
`evaluations`, `grades`, `absences` = encadrement + enseignant sur SES CLASSES, ecriture idem
\+ secretaire. **`parent` absent de toutes les listes** (comptes suspendus V1 — la policy
`*_tenant` leur donnait pourtant les 4 droits).

**EXCEPTION assumee** : la matrice n'accordait pas la lecture de `teachers` a l'enseignant. Or
l'EDT resout l'utilisateur par `teachers.find(t => t.user_id === currentUserId)` : sans acces a
SA PROPRE ligne, `ownTeacherId` reste indefini et **son planning s'affiche vide** (bug deja paye
le 10/07). Il lit donc sa seule ligne.

**Alignement applicatif** (un droit sans ecran ne sert a rien, un ecran sans droit echoue en
silence) : ecrans ouverts au resp. pedagogique (Apprenants, Parents, Param. Classes) et a la
secretaire (Enseignants, Param. Classes, Evaluations, Saisie notes, Affectations) ; gardes de
server actions alignees (students, parents, teachers, affectation) ; **selecteurs de perimetre**
de `grades`/`evaluations` elargis a la secretaire, sans quoi elle serait tombee dans la branche
« enseignant » et aurait vu **zero classe**.

**PIEGE PostgREST (2e fois en 3 jours)** : sur un comptage `{ head: true }`, une requete
impossible — table supprimee, colonne inexistante — renvoie **204 / `count: null` / `error: null`**.
Le champ `error` reste VIDE. Mon script de verification a conclu « tables toujours presentes »
alors qu'elles etaient bien supprimees. **Regle : sur un comptage `head`, le signal est
`count === null`, jamais `error`.** Meme cause que le « 0 inscriptions » du tableau de bord
(4 aout), ou le `?? 0` transformait l'echec en zero affiche.

**Correctifs du meme jour** (`fix-teacher-delete-and-referentiel-rls.sql`, executee) :
- **`FOR ALL` designe les COMMANDES, pas les personnes** (SELECT+INSERT+UPDATE+DELETE). La policy
  `teachers_write` ecrite « pour l'ecriture » donnait donc aussi le DELETE a la secretaire.
  Eclatee en **une policy par commande** : INSERT/UPDATE = admin+direction+secretaire,
  **DELETE = admin+direction** (elle entraine le compte auth et les fichiers Storage).
  Aligne cote app : garde de `deleteTeacher` + **bouton masque** dans la liste (prop `canDelete`
  descendue page → client → table). Masque et non grise : la secretaire n'a AUCUN cas ou la
  suppression serait possible.
  - NB : la colonne `roles` de `pg_policies` affiche `{public}` = tous les roles BDD (`anon`,
    `authenticated`), valeur par defaut faute de clause `TO`. Ce n'est pas un trou : la condition
    exige `current_etablissement_id()`/`get_user_role()`, donc un `auth.uid()` nul ne passe pas.
- **Referentiel des cours** (`unites_enseignement`, `cours_modules`, `cours`) : defaut INVERSE des
  tables centrales — **le role sans le tenant**. Les policies d'origine (`get_user_role() IN (...)`)
  n'avaient aucun filtre d'etablissement alors que `unites_enseignement` porte la colonne. Corrige,
  cloisonnement en cascade pour les deux autres via `unite_enseignement_id`.
  - **Bug prealable revele** : l'enseignant n'avait AUCUN acces a ces tables, alors que Gabarits et
    Saisie des notes chargent l'arbre du referentiel avec le client SESSION → **son arbre etait
    vide**. Lecture ouverte a tout le personnel.
  - Ecriture (admin/direction/resp. pedago) inchangee : les policies l'autorisaient deja, seule la
    **sidebar** fermait l'ecran au responsable pedagogique. Ouverte.

**Reste du chantier multi-etablissement** (les chemins qui ne passent PAS par la RLS) :
le middleware ne verifie pas que l'utilisateur appartient au tenant du sous-domaine ; les
operations sur les comptes `auth` (email, 2FA, reinitialisation) n'ont aucune garde
d'etablissement ; les 3 routes `/api/notifications/*` recoivent `etablissement_id` **du corps de
la requete** ; `getCachedEtablissement` et `/api/public/etablissement` font un `.single()` sans
filtre (leveront au 2e etablissement).

#### 5 aout 2026 (suite) — Multi-etablissement : les chemins hors RLS + identite dans le jeton

Seconde moitie du chantier. La RLS etant saine, restaient les chemins qui ne passent PAS par elle.

**DECOUVERTE — le controle 2FA du middleware etait INERTE.** Il lit
`user.app_metadata?.role ?? 'parent'` : or **7 comptes sur 9 n'avaient AUCUNE `app_metadata`**
(seuls le super_admin et l'admin, crees par un autre chemin, en avaient). Tous les autres etaient donc
traites comme des parents — role absent de `rolesRequiring2FA` — et echappaient au TOTP. La liste
contenait pourtant tous les roles staff depuis toujours : l'intention existait, elle ne s'appliquait
pas. Meme cause que le tenant : **le jeton ne portait aucune identite fiable**.

**Correctif : `app_metadata = { role, etablissement_id }`**, pose aux 4 points de creation de compte
(utilisateurs, enseignant, tuteur, superadmin), synchronise par `updateProfile` quand le role change,
et **rattrape sur les 9 comptes existants** (script service-role jetable). L'AUTORITE reste `profiles` :
la RLS lit `get_user_role()`, jamais le jeton — la copie ne sert qu'au middleware.
- **Consequence** : un changement de role ne prend effet dans le jeton qu'au renouvellement (1 h au
  plus). Sans effet sur les droits reels, qui viennent de la RLS.
- **Consequence immediate** : la 2FA redevient active pour les 7 comptes. Un seul (admin) a un facteur
  configure ; les autres seront rediriges vers l'enrolement TOTP a leur prochaine connexion.

**Middleware — controle d'appartenance au tenant** : le tenant vient du SOUS-DOMAINE, l'identite de la
SESSION, et rien ne verifiait qu'ils designent le meme etablissement. La comparaison est desormais
**gratuite** (`app_metadata.etablissement_id` voyage dans le jeton). En cas de discordance : `signOut`
+ `/login?reason=etablissement` + message dedie. Super_admin exempt. Un compte **sans** la donnee est
**laisse passer** avec un avertissement en journal — refuser l'acces sur une information absente ferait
plus de degats que le risque couvert.

**3 routes `/api/notifications/*`** : l'etablissement venait du **corps de la requete**, donc du client.
Il vient maintenant du PROFIL de l'appelant (`requireRole` le remonte), et **chaque ligne recuperee est
verifiee** comme lui appartenant — le service-role ignore la RLS. `comptable` ajoute au type `UserRole`,
qui l'oubliait depuis toujours.

**3 operations sur les comptes auth** (`updateEmail`, `resetUserTwoFactor`, `sendPasswordReset`) :
elles s'executaient en service-role, donc hors RLS, gardees par le seul role. Elles lisent desormais
leur cible avec le **client SESSION** avant d'agir — motif de `deleteUser`. `sendPasswordReset`
acceptait auparavant **n'importe quelle adresse**.

**Les 2 `.single()` sans filtre** : `getCachedEtablissement` est parametree (le layout la lit APRES le
profil, donc en sequentiel — prix du cloisonnement) ; `/api/public/etablissement` s'appuie sur l'en-tete
du middleware, seule source possible puisqu'une page de connexion n'a pas de session.

**EMETTEUR TOTP** (`enroll-totp`) : Google Authenticator affichait « localhost:3000: 3000 ». Cause —
l'emetteur est deduit de l'URL du site, or le libelle d'une URI TOTP s'ecrit `emetteur:compte`, le
deux-points etant le SEPARATEUR : un emetteur qui en contient un casse l'analyse. Correctif : `issuer`
**explicite** (nom de l'etablissement, deux-points neutralises), lu **au moment de l'enrolement** et non
via un etat monte au chargement — il finit grave dans le telephone de l'utilisateur. `friendlyName`
passe de l'horodatage a l'email (etiquette interne Supabase, jamais affichee dans l'application).

#### 5 aout 2026 (fin) — En-tetes PDF homogeneises + limites de saisie + attestation partielle

**EN-TETES DES 4 PDF a 12 POINTS** (bulletin, feuille d'appel x2, attestation, temps de presence) :
nom d'etablissement ET titre du document a la meme taille et sur la **meme ligne de base** (`y + 7`) ;
la periode/annee passe de `y + 11` a `y + 12` pour s'aligner sur la ligne d'ADRESSE. Un ecart d'un
millimetre se lit comme une erreur, un ecart franc comme une intention.
- **Ce n'est pas cosmetique** : le nom partage sa ligne avec le titre aligne a droite, donc la LONGUEUR
  DU TITRE commande la place. Pire cas « ATTESTATION DE PAIEMENT ». A 16 pt il ne restait que 81 mm,
  soit 25 caracteres ; a 12 pt il reste 91 mm pour 76 mm consommes par 30 caracteres.
- Le recapitulatif de temps de presence fait exception de FORME (titre SOUS le nom, pas a sa droite) :
  seule la taille est alignee.

**LIMITES DE SAISIE ETABLISSEMENT** (migration `add-etablissement-length-limits.sql`, executee) :
nom **30**, adresse **80**, MESUREES sur l'en-tete des PDF.
- Le nom est un choix EDITORIAL, il se raccourcit (« Al-Firdaws Villeurbanne »). Une adresse postale
  abregee devient FAUSSE : la limite y est large a dessein. **60 avait ete propose puis ecarte —
  l'adresse REELLE en base en fait deja 64.** Mesurer sur des exemples inventes ne suffit pas.
- **Compteurs DANS le champ** (et non dessous) : `maxLength` bloque la frappe en SILENCE, il faut
  annoncer la limite d'avance — mais deux lignes de plus faisaient apparaitre la barre de defilement du
  navigateur, or cet ecran est concu sans. Motif du bouton oeil de la connexion : conteneur `relative`,
  compteur en absolu, `pr-14` sur le champ. `aria-hidden` : un compteur qui change a chaque frappe
  bavarderait au lecteur d'ecran, et `maxLength` est deja expose.
- Contraintes CHECK en base : ce formulaire ecrit **directement depuis le navigateur**, la limite se
  contournerait par un appel a l'API REST.

**ATTESTATION DE PAIEMENT — choix des inscriptions** : un foyer peut cumuler cours ENFANTS et ADULTES,
et l'attestation demandee ne couvre parfois qu'une partie (remboursement par un comite d'entreprise).
Le bouton ouvre desormais une **modale** listant les inscriptions, toutes cochees, avec raccourcis
Tout / Eleves seulement / Adultes seulement et total vivant.
- **La phrase de certification varie sur DEUX axes** : « l'integralite » disparait sur une attestation
  partielle (on ne peut pas attester du tout en n'en listant qu'une partie — le document part a un TIERS
  qui rembourse sur cette base), et le NOMBRE s'accorde (« la cotisation due au titre de l'inscription »).
  « listees ci-dessous » ne varie PAS : l'accord se fait sur « activites », toujours au pluriel.
  NB : « due / dues » ne prend **jamais** d'accent — le circonflexe de « du » ne sert qu'a le distinguer
  de l'article.
- **La reduction est enregistree au niveau du FOYER**, pas par inscription : aucune repartition honnete
  sur une selection partielle. Cochee par defaut quand tout est retenu, decochee sinon, mais **des que
  l'utilisateur y touche son choix prime** (`reductionTouched`) — sinon l'automatisme le contredirait.
- Ce qui rend une attestation partielle defendable : le bouton n'apparait que sur un dossier **solde**,
  donc toutes les lignes sont reellement payees.
- **Trace** : « Attestation de paiement partielle 2026-2027 · Adam · Yacine » — les prenoms des
  beneficiaires, et non « 1/2 inscriptions » qui n'apprend rien six mois plus tard.
- **`ui/TruncatedText.tsx`** extrait de `TempsPresenceClient` a son 2e usage : infobulle **uniquement
  si le texte est reellement coupe** (mesure `scrollWidth`). Une infobulle systematique s'ouvre sur un
  texte lisible et masque ce qui l'entoure.

#### 5 aout 2026 (menage) — Suppression des fichiers perimes

`src/` etait **propre** : aucun fichier mort sur 285 sources (verifie par script). Le menage
portait sur la documentation et les scripts SQL.

**Supprimes** (tout reste dans l'historique git) :
- `supabase/policies.sql` (fige au 3 mars) et `supabase/schema.sql` (7 avril). **C'est le point
  important** : `policies.sql` m'a fait conclure, lors de l'audit du 5 aout, que les tables centrales
  avaient des policies de ROLE sans cloisonnement — la base disait exactement l'inverse. Une
  documentation perimee inspire une confiance qu'elle ne merite pas ; elle est pire qu'absente.
  **La verite est en base** (`pg_policies`, `information_schema`) et l'historique dans
  `supabase/migrations/`.
- 5 rapports racine gelés entre mars et avril : `QWEN.md` (2 lignes), `AUDIT_QWEN.md`,
  `CORRECTIONS.md`, `QA_REPORT.md`, et **`PERMISSIONS.md`** — ce dernier decrivait la matrice des
  droits d'avant la refonte du 5 aout, sur le sujet le plus sensible du projet.
- Scripts de debogage que CLAUDE.md notait deja « a supprimer » : `delete-test-substitutes.sql`,
  `inspect-class-teachers.sql`, `seed-teachers-bulk.sql` (documente comme abandonne).
- Seeds de demonstration de mars, remplaces par les seeds bulk : `test-data.sql`,
  `seed-parents-demo.sql`, `seed-students-demo.sql`, `seed-teachers-demo.sql`.
- `.qwen/` (configuration d'un autre outil), desormais dans `.gitignore` comme `.claude/`.

**Consequence a connaitre** : `README.md`, `ARCHITECTURE.md` et `GUIDE_INSTALLATION.md` demandaient
d'executer `schema.sql` puis `policies.sql` pour installer le projet. Ils renvoient desormais vers
`supabase/migrations/`. **Le depot ne contient donc plus d'artefact de reconstruction depuis zero** :
il faut rejouer les migrations dans l'ordre. Si une reconstruction devient un besoin reel, la bonne
reponse est un dump REGENERE depuis la base, date, et non un fichier reecrit a la main.

**Conserves** : `clean-all-data.sql` (reset d'environnement de test), les seeds bulk et thematiques,
`README.md`, `ARCHITECTURE.md`, `GUIDE_INSTALLATION.md`.

#### 6 aout 2026 (suite) — Acces support de l'editeur (super-admin dans une ecole)

Le `super_admin` ne peut pas depanner un client : aucun ecran ne connait son role, et la RLS ne lui
donne aucune ligne (`etablissement_id` NULL). Il se **RATTACHE** donc temporairement a l'ecole.

- **Migration `add-superadmin-support-access.sql`** (executee, verifiee) : `get_user_role()` repond
  **`admin`** quand l'appelant est super-admin ET rattache. **Une seule fonction change, aucune des
  155 politiques n'est touchee.** Deux autres voies ecartees : changer son ROLE l'enfermerait dans
  l'ecole si la session s'interrompait (plus d'acces a sa console pour se rattraper) ; ajouter
  `super_admin` a toutes les policies, c'est beaucoup de surface sensible pour rien.
  - `fn_audit_log()` gagne un repli sur l'ANCIENNE valeur (UPDATE) : sans lui, vider
    `etablissement_id` echoue en **23502** et **le detachement devient impossible**.
- **L'INTERRUPTEUR est le rattachement, pas le role.** La colonne `profiles.role` ne change JAMAIS :
  c'est ce qui garantit la sortie.
- **Ou se prend le rattachement** : **dans la console uniquement** (server action `enterSchool`).
  C'est une ecriture, elle doit invalider le cache du profil (`updateTag`) — interdit pendant un
  rendu de page. Le layout du tableau de bord ne fait que **verifier** que le rattachement designe
  l'ecole du **sous-domaine**, et renvoie a la console sinon (**adresse absolue** : `/superadmin`
  n'existe pas sur le domaine d'une ecole, le relatif rejouerait l'impasse de connexion).
- **Exclusif** : entrer dans une 2e ecole est refuse tant que la 1re n'est pas quittee. Un profil ne
  porte qu'un etablissement — sinon le 1er onglet travaillerait **silencieusement** sur l'autre.
- **`src/lib/auth/effective-role.ts`** — `effectiveRole()` / `isSupportSession()`, miroir applicatif
  de la fonction SQL. **26 fichiers** lisaient le role en direct : sans cette passe, la base ouvrait
  tout et **chaque enregistrement echouait** — l'editeur aurait pu regarder sans rien reparer.
  Passe appliquee a `requireRoleServer`, `requireRole`, la route de purge et 23 pages/actions.
- **DEUX gardes restent sur la colonne BRUTE, deliberement** : le layout `(protected)` de la console
  et `support-actions.ts` (`requireEditor`). Traduites, elles refuseraient `leaveSchool` **au moment
  precis ou il faut sortir**. Le role en base est l'identite, le role effectif un costume.
- **Trace de FIN d'intervention ecrite AVANT le detachement** : `logAudit` prend l'etablissement dans
  le profil de l'appelant et **abandonne en silence** s'il est nul — le journal aurait montre des
  interventions jamais refermees.
- **Middleware** : la redirection super-admin → console (posee la veille pour lever l'impasse de
  connexion) est **retiree** ; sur le domaine d'une ecole, `/` renvoie toujours `/dashboard` (y
  diriger `/superadmin` refabriquait la boucle). Le compteur d'utilisateurs de la console **exclut**
  le super-admin rattache.

#### 6 aout 2026 (fin) — Le journal d'activite n'enregistrait AUCUNE trace applicative

Signale par l'utilisateur (« je n'ai rien modifie, seulement navigue ») : le journal affichait des
lignes « Modification · Utilisateurs · NOM Prenom » **sans acteur**. C'etaient les entrees/sorties de
support. En creusant, un defaut bien plus large est apparu.

- **`audit_logs.description` N'EXISTAIT PAS.** `logAudit` en fournit une a chaque appel →
  insertion rejetee → erreur **avalee par le `try/catch`** qui rend la trace « non bloquante ».
  Les **32 appels** repartis dans 12 fichiers n'ont **jamais rien ecrit** : relances de paiement,
  attestations, reinitialisations 2FA, purges du journal, envois de lien de mot de passe,
  suppressions de compte, ouverture d'intervention. Seules les lignes des **declencheurs**
  subsistaient. `AuditLogsClient` lisait deja `log.description` en priorite — c'est la base qui
  n'avait jamais suivi ; le `select('*')` de la page masquait l'absence de colonne.
  **Regle** : un `catch {}` silencieux sur une ecriture secondaire peut cacher une panne totale
  pendant des mois. Verifier qu'une trace ARRIVE, pas seulement qu'elle est appelee.
- **Migration `fix-audit-log-description.sql`** (executee, verifiee) — 3 correctifs dans
  `fn_audit_log()` :
  1. **colonne `description`** ajoutee (repare les 32 appels sans toucher au code) ;
  2. **le rattachement de support ne s'audite plus** : un UPDATE de `profiles` sur un compte
     `super_admin` ne changeant que `etablissement_id` produisait une ligne muette et trompeuse
     (ecriture en service-role ⇒ pas d'`auth.uid()`), doublant la ligne lisible ecrite par l'app.
     Condition **stricte** : toute autre modification d'un profil de super-admin reste tracee ;
  3. **`v_etab_id IS NULL` ⇒ on renonce a la TRACE, jamais a l'ECRITURE.** L'insertion echouait en
     **23502** et **faisait echouer l'operation observee**. Consequence reelle : le super-admin
     **hors intervention** ne pouvait ni corriger son nom, ni changer de theme, ni regler son
     compte — `profiles.etablissement_id` etant nul, le journal n'avait ou se ranger. C'est aussi
     le piege documente pour les scripts service-role sur une table sans colonne d'etablissement.
- **Verifie en base** (4 cas) : rattachement 0 ligne, detachement 0 ligne, profil du super-admin
  detache modifiable **sans erreur** (0 ligne, faute d'ecole ou la ranger), profil d'un admin
  d'ecole toujours trace (1 ligne, colonnes listees). Lignes de test effacees.

#### 6 aout 2026 (fin, suite) — ESCALADE INTER-ETABLISSEMENTS : un admin d'ecole pouvait devenir super-admin

Question de l'utilisateur apres la livraison de l'acces support : « en terme de securite c'est safe ? ».
Verification plutot que reassurance — et un trou reel, **exploite pour le prouver**.

- **Demonstration** (psql, identite de l'admin d'une ecole simulee comme PostgREST le fait a partir de
  son jeton : `SET LOCAL ROLE authenticated` + `request.jwt.claims`) :
  `UPDATE profiles SET role = 'super_admin' WHERE id = <admin>` → **UPDATE 1**.
- **Cause** : `fn_guard_profile_sensitive_columns()` autorisait `admin`/`direction` a modifier
  `role`, `is_active` ET `etablissement_id` **sans restriction**. Defendable tant que ces colonnes ne
  servaient qu'a administrer les employes de LEUR ecole.
- **Ce que l'acces support a change** : `super_admin` ouvre la console, et la console permet d'entrer
  dans **n'importe quelle** ecole. L'escalade preexistait ; sa **portee** passe de « voit la liste des
  ecoles » a « lit et ecrit les donnees de tous les clients ». L'interface ne propose pas ce role,
  mais le navigateur detient un jeton valide et peut appeler l'API directement.
- **Migration `harden-profile-role-escalation.sql`** (executee) — deux interdits **absolus** hors
  service-role : (1) `super_admin` ne s'attribue **ni ne se retire** depuis l'application (le retirer
  serait un deni de service contre l'editeur) ; (2) `etablissement_id` ne se modifie pas — deplacer un
  profil, c'est le mettre chez un autre client. **Verifie** : les 2 seules ecritures de cette colonne
  sont l'entree et la sortie de support, deja en service-role.
- **5 cas testes** (sous identite reelle, avec `SAVEPOINT` par cas — la 1re erreur avorte sinon toute
  la transaction et les cas suivants ne prouvent RIEN) : promotion super_admin **refusee**, changement
  de rattachement **refuse**, changement de role d'un employe **accepte**, desactivation **acceptee**,
  enseignant modifiant son propre role **refuse**. Service-role : rattachement/detachement **ok**.
- **2FA** : le super-admin a bien un facteur **verifie** (le perimetre de l'editeur est protege) ;
  les 7 comptes d'ecole n'en ont toujours aucun (deja au plan de mise en production).
- **Durcissement du layout** : le rattachement est desormais lu **en base** (client admin, une ligne)
  et non dans le profil mis en cache. Des que les deux divergent — intervention refermee depuis un
  autre onglet, un autre poste, ou un script — l'application affichait une coquille d'administrateur
  au-dessus d'une base qui n'accordait plus rien, et la 1re requete de la page s'effondrait
  (`dashboard/error.tsx`). C'est exactement ce qui est arrive a l'utilisateur : **mes scripts de test
  ont ferme son intervention en cours**. Regle : ne jamais faire d'essais sur le compte de
  l'utilisateur pendant qu'il utilise le site.

#### 7 aout 2026 — REGRESSION MAJEURE : un declencheur generique cassait TOUTE ecriture

Signale par l'utilisateur (« erreur lors de la maj de la date d'expiration »). Le message etait
visible **grace au correctif du jour meme** — la veille, il aurait ete avale en silence.

- **Cause** : la garde ajoutee la veille dans `fn_audit_log()` (ne pas auditer le rattachement de
  support) etait ecrite `IF TG_TABLE_NAME = 'profiles' AND ... AND OLD.role = 'super_admin' ...`.
  Le raisonnement — « la 1re condition ecarte les autres tables avant qu'on ne touche a `OLD.role` »
  — est **FAUX**. **PL/pgSQL compile l'expression ENTIERE en une seule requete SQL** et lui passe
  `OLD` en parametre : tous les champs cites doivent exister, quelle que soit la table. Le
  court-circuit du `AND` n'intervient qu'a l'execution, bien apres la resolution des noms.
- **Portee** : **37 des 38 tables auditees n'ont pas de colonne `role`** → toute ecriture echouait en
  **42703 « record "old" has no field "role" »**. Eleves, classes, notes, absences, paiements, EDT,
  etablissements. **L'application entiere, pendant une soiree.**
- **Correctif** (`fix-audit-log-old-role-reference.sql`, executee) : lire par
  **`to_jsonb(OLD)->>'role'`**, qui vaut NULL sur une table sans la colonne au lieu de lever. C'est
  deja la forme employee plus bas dans la meme fonction pour `etablissement_id`.
- **REGLE** : dans un declencheur **generique** monte sur des dizaines de tables, **ne jamais citer
  une colonne par son nom** — passer par `to_jsonb`. Et **eprouver la garde sur une table QUI N'A PAS
  la colonne** : je ne l'avais testee que sur `profiles`, la seule ou elle ne pouvait pas echouer.
- **Piege de mesure** : compter les lignes d'audit par fenetre `created_at >= t0` capture la ligne de
  l'operation PRECEDENTE et fait conclure a tort (« garde inoperante »). Compter le **total avant/
  apres** chaque operation.
- **Diagnostic** : les server actions renvoyaient un message generique **sans journaliser la cause**
  — il a fallu rejouer la requete a la main pour voir le 42703. Les 5 actions de la console
  `console.error` desormais l'erreur reelle.

#### 7 aout 2026 — Console super-admin, blocs 1 et 2 de l'audit

- **Bloc 1 (securite)** : **2FA absente de la console** — le controle existait mais restait hors
  d'atteinte pour DEUX raisons cumulees (la branche du sous-domaine rendait la main avant lui, et il
  etait conditionne a `/dashboard`). Il court desormais sur `/superadmin/*`, et les 2 ecrans TOTP
  acceptent une **destination** (`?next=`, gardee contre la redirection ouverte) au lieu du
  `/dashboard` en dur. **Boucle de redirection infinie** fermee (le renvoi depuis `/superadmin/login`
  est reserve a l'editeur ; les autres sont ecartes **sans etre deconnectes** de leur ecole).
  **`requireEditor()`** extrait dans `src/lib/auth/requireEditor.ts` et applique aux 7 actions de la
  console — `requireRoleServer` compare le role EFFECTIF et les bloquait toutes pendant une
  intervention. **`createTenantUser`** pose enfin `app_metadata` (sans quoi le compte passait pour un
  parent, donc **dispense de 2FA**) et valide le role contre une liste excluant `super_admin`/`admin`.
  **`updateTenantUser`** cloisonnee a l'etablissement affiche + « 0 ligne » n'est plus un succes.
  **Tracabilite** : les 7 actions ecrivent au journal de l'ecole, `logAudit` acceptant un
  `etablissementId` explicite (l'editeur n'appartient a aucune ecole hors intervention).
  La mention « acces surveille et journalise » de l'ecran de connexion etait **fausse** et a ete
  remplacee : une connexion a la console ne concerne aucun etablissement, donc aucun journal.
- **Bloc 2 (charte)** : ecran de connexion repris sur celui des ecoles (focus initial, Verr. Maj,
  bouton actif a vide, oeil accessible, `role=alert`) ; **couleurs inventees** (`#0f1923`, `#16232f`,
  `#e85d04`) et degrade fige `#2e4550` remplaces par les **jetons de marque** + orange de la charte ;
  `.list-th`/`.list-td`/`.stat-label`, `card p-0`, icone retiree du bouton ; **lignes cliquables**
  via `ClickableRow` — la page etant un composant SERVEUR, ses cellules ne peuvent pas porter de
  `stopPropagation` : on **inverse** la logique (`data-no-row-nav` + `closest()`) ; **3 confirmations**
  (couper l'acces d'une ecole, retirer l'echeance, retirer la limite) ; **compteurs de saisie** nom/
  adresse, limites partagees avec la fiche etablissement (`src/lib/tenant/limites.ts`) ; role `parent`
  retire des roles creables.
- **Fiche ecole — « certains boutons ne fonctionnent pas »** : ils agissaient **en base**, mais la
  fiche est rendue **cote serveur** (proprietes figees) et aucun ne faisait `router.refresh()` :
  « Desactiver » restait « Desactiver » apres avoir desactive. **Et leur valeur de retour etait
  jetee** — depuis le cloisonnement, un refus ressemblait exactement a un succes. Chemin unique
  `agir()` : erreur lue, succes confirme, ecran rafraichi ; les 2 boutons « Aucune » des modales le
  contournaient encore. Desactiver un COMPTE demande desormais confirmation (comme l'ecole).
  Mise en page : **bandeau d'identite** des fiches (logo en avatar, nom en `h1`), compteurs en
  pastilles, corps en **3 colonnes**, liste des comptes **bornee en hauteur** (sinon la page
  redeborde au 10e compte).

#### 8 aout 2026 — Certificat generique (www) + gabarits d'email Supabase

**PIEGE DU CERTIFICAT GENERIQUE** (signale par l'utilisateur, tombe par hasard sur l'adresse) :
`www.bilal-neuville.bilaleducation.fr` affiche « votre connexion n'est pas privee »
(`ERR_CERT_COMMON_NAME_INVALID`). Cause : **un joker TLS couvre EXACTEMENT UN niveau** —
`*.bilaleducation.fr` vaut pour `ecole.bilaleducation.fr`, jamais pour `www.ecole.…`, qui en fait
deux. Verifie en inspectant le certificat servi (SAN = `*.bilaleducation.fr` seul). Le DNS resout
(les jokers DNS sont plus permissifs), c'est la **poignee de main TLS** qui echoue.
- **L'echec est INRATTRAPABLE cote application** : il survient avant qu'une requete HTTP n'existe,
  donc avant tout middleware. Aucune redirection ne peut le corriger. **Regle** : ne jamais
  declarer, communiquer ni autoriser une forme `www.` sur un sous-domaine d'ecole.
- **Le vrai risque etait la PROPAGATION** : les 3 constructeurs de liens de reinitialisation
  recopiaient l'hote de la requete tel quel (`requestOrigin()` cote serveur ; `window.location.origin`
  dans `auth.ts` et `forgot-password`). Un `www.` entre une fois partait dans le mail, et c'est le
  **DESTINATAIRE** — qui n'a rien tape — qui recevait l'avertissement. Nouveau
  `src/lib/tenant/canonical-host.ts` (`canonicalHost` / `canonicalOrigin`), branche aux 3 endroits.
  Le point du motif `/^www\./i` protege `wwwecole.…` (teste sur 7 cas).
- **Filet** dans `proxy.ts` : redirection **308** vers l'hote sans `www` (la cible a, elle, un
  certificat valide). Ne sert qu'a qui a force le passage. L'apex et `www.` de l'apex ont chacun
  un certificat valide, la normalisation les couvre aussi (canonique, correct pour le referencement).
- **Slug inconnu ≠ abonnement expire** : le middleware envoyait les deux cas sur la meme page, qui
  annonçait « votre abonnement est expire » a qui s'etait trompe d'adresse — faux, et alarmant pour
  un client a jour. Motif `?raison=inconnu` : titre, texte et icone distincts, et **pas de bouton
  « retour a la connexion »** (aucun etablissement n'etant resolu, `/login` renverrait ICI meme —
  `skipTenantCheck` ne couvre pas `/login`). Au passage, le bouton de contact pointait vers
  `support@bilaleducation.fr`, **qui n'existe pas** (boites retenues : `contact@`, `admin@`, `superadmin@`).

**GABARITS D'EMAIL SUPABASE** (`supabase/email-templates/`) — phase 5, volet gabarits.
- **VERIFICATION DECISIVE AVANT D'ECRIRE : 5 des 6 gabarits d'authentification ne se declenchent
  JAMAIS.** Les 7 `createUser` posent `email_confirm: true` (pas de confirmation d'inscription) ;
  `inviteUserByEmail`, `signInWithOtp` et `reauthenticate` sont **absents du code** ;
  `updateUserById({ email })` (API admin) change l'adresse **sans email de confirmation**.
  Seul **Reset Password** est en service (4 points d'appel). Les habiller tous aurait ete cinq
  sixiemes de travail perdu. **Regle** : avant de refondre un gabarit, verifier qu'un appel le declenche.
- **`build.mjs` = SOURCE UNIQUE** qui genere les 3 `.html` a coller. Le tableau de bord Supabase
  n'a pas de notion de fragment partage (chaque gabarit doit etre un document complet) : sans
  generateur, coque, couleurs et boutons seraient recopies 3 fois — le motif exact qui a produit
  le calcul comptable faux dans 2 ecrans sur 3. **Ne jamais editer les `.html` a la main.**
- **DECISION — marque « Bilal Education » seule**, a l'inverse de l'intention de la veille. Raison
  d'architecture : les ecoles vivent sur `*.bilaleducation.fr`, donc l'email et le domaine
  d'atterrissage portent **la meme marque**, sans dissonance. Le nom d'ecole n'etait accessible que
  par **`.Data`** (= `user_metadata`) : a ecrire aux 4 points de creation de compte, a rattraper sur
  les comptes existants, **modifiable par l'utilisateur lui-meme** (donc non fiable), et **ne suivant
  pas un changement de nom**. Reversible pour un `{{ if .Data.etablissement_nom }}` le jour ou une
  ecole prendrait un domaine propre — c'est ce cas qui inverserait l'arbitrage.
- **DECISION — les 2 notifications de securite sont retenues** (« Password changed », « Email address
  changed »). Elles sont **desactivees par defaut au niveau du projet** : un gabarit colle sans
  activation ne part jamais. Le texte de « Email address changed » ne suggere PAS au destinataire
  qu'il pourrait en etre l'auteur — chez nous une adresse ne change que par une action d'administrateur.
- **Variables verifiees dans la doc** (une variable inconnue **s'affiche vide, sans erreur** — ne rien
  inventer) : `.ConfirmationURL` / `.TokenHash` / `.SiteURL` / `.Email` / `.RedirectTo` / `.Data`
  partout ; **`.OldEmail` uniquement dans « Email address changed »** ; `.NewEmail` uniquement dans
  « Change email address » ; `.Token` **absent** de Reset Password.
- **Contraintes du format email** (expliquent le HTML date) : mise en page **en tableaux** (Outlook
  = moteur de Word, ignore flex/grid) ; styles **en ligne** ; **aucune image distante** — Outlook et
  Gmail les bloquent par defaut pour un expediteur inconnu, ce que nous serons au lancement, donc le
  logotype est **dessine en texte et fonds de cellule** (il s'affiche toujours et ne depend d'aucun
  hebergement, ce qui compte : le domaine racine doit devenir une vitrine peut-etre hebergee ailleurs) ;
  **`color-scheme: only light`** sans quoi le theme sombre de Gmail/Apple Mail reecrit les couleurs et
  detruit le bandeau de marque ; bouton **en tableau** (Outlook ignore le remplissage d'un lien seul).
- **Couplage a surveiller** : le gabarit **annonce la duree de validite** au destinataire. La
  constante `VALIDITE` de `build.mjs` **RECOPIE** le reglage Supabase `Email OTP expiration`, elle
  ne le fixe pas — **les deux changent ensemble**. Reglage constate le 8 aout : **10 minutes**
  (et non 1 h comme je l'avais suppose ; la 1re redaction promettait une heure sur un lien de dix
  minutes, exactement le defaut que j'avais signale). La duree apparait a **DEUX** endroits : le
  corps ET la **ligne d'apercu** de la boite de reception — celle-ci ne passait pas par la
  constante et a failli rester perimee.
  - **Reserve a arbitrer** : 10 min convient a qui vient de cliquer « mot de passe oublie » (il est
    devant son ecran), mais c'est tres court pour le cas qui compte commercialement — le **directeur
    d'une ecole nouvelle**, a qui le lien part quand l'editeur cree l'etablissement. L'echec
    tomberait sur la 1re impression d'un client payant. Repli existant (mot de passe oublie + mot de
    passe provisoire affiche une fois), mais au prix d'un aller-retour.
- **Allow-list de redirection** : `https://*.bilaleducation.fr/**`, **sans aucune variante `www.`**
  (voir le piege du certificat ci-dessus).
- **Risque connu, non traite** : les **analyseurs de liens** des messageries d'entreprise ouvrent le
  lien avant l'utilisateur et **consomment le jeton a usage unique** → « lien expire » sur un mail
  qui vient d'arriver. Contournement = route maison `/auth/confirm` portant `.TokenHash`, qui ne
  consomme le jeton qu'au clic. Laissee de cote faute d'occurrence (destinataires sur messageries
  grand public). Symptome reconnaissable, a construire s'il apparait.
- **Epreuve visuelle** produite avant tout collage (rendu reel des 3 emails + bascule
  exemple/variables), **generee depuis les fichiers eux-memes** pour ne pas pouvoir en deriver.

#### 8 aout 2026 (suite) — `authRepository` : 8 methodes sur 10 etaient MORTES

Trouve en verifiant une question de l'utilisateur (« le lien mene-t-il bien a son ecole ? »).
Seules `signIn` et `signOut` sont appelees ; les 4 fichiers qui importent le module n'utilisent
qu'elles. 221 lignes ramenees a 107.
- **La plus genante : `createUser`** — elle appelait **`supabase.auth.signUp` depuis le NAVIGATEUR**
  en passant le **role** dans `options.data`, puis inserait la ligne `profiles` correspondante avec
  ce role. Jamais appelee, mais c'etait un **patron d'escalade pret a etre recable par megarde**.
- **`hasRole` / `isAdmin`** : controles de role **cote navigateur**. Ils ne protegent rien — ils
  decident de ce qui s'AFFICHE, jamais de ce qui est PERMIS. La verite est la RLS.
- **DEUX VERIFICATIONS QUI EN DECOULENT** (ajoutees en phase 6, pas faites — je ne sonde pas la base
  de production pendant que l'utilisateur s'en sert) :
  1. **`Allow new users to sign up` doit etre DESACTIVE** dans Supabase. Si actif, `signUp` reste
     appelable depuis l'API avec la cle publique **quoi que fasse notre code**.
  2. **Policy INSERT de `profiles`** : le garde-fou anti-escalade du 8 juillet est un trigger
     **`BEFORE UPDATE`**, il **ne voit pas un INSERT**. Si la policy d'insertion est permissive, un
     compte authentifie pourrait creer une ligne `profiles` en choisissant son role.
- **Durcissement au passage** (`console-url.ts`) : `schoolUrl`/`consoleUrl` **PREFIXENT** le domaine
  racine d'un sous-domaine. Une `NEXT_PUBLIC_SITE_URL` reglee sur `https://www.…` aurait produit
  `ecole.www.bilaleducation.fr` — trois niveaux, **aucun certificat**, sur des liens **envoyes par
  email** donc decouverts trop tard. Domaine racine extrait une seule fois et normalise.
- **Chaine du lien de reinitialisation VERIFIEE** (les 3 mecanismes menent a l'ecole) : « mot de
  passe oublie » → `window.location.origin` ; fiche utilisateur → `requestOrigin()` (en-tete `host`) ;
  **console → `schoolUrl(slug)`**, seul cas emis depuis un autre domaine, et il reconstruit
  l'adresse depuis le slug au lieu d'utiliser l'hote courant. `/auth/callback` redirige ensuite avec
  l'`origin` de la requete entrante, donc reste sur l'ecole.
  - **Dependance a configurer** : sans `https://*.bilaleducation.fr/**` dans l'allow-list Supabase,
    `redirect_to` est **ignore** et l'utilisateur atterrit sur la **Site URL** (l'apex, la vitrine),
    jeton en main, sans que rien ne se passe. Echec silencieux.

#### 8 aout 2026 (fin) — « Contacter le support » : formulaire de l'ecole vers l'editeur

Dernier point en attente du bloc 3, demande le 7 aout. **Decision utilisateur : un FORMULAIRE**,
contre le `mailto:` que je proposais — et **« toute ecole devra configurer sa messagerie dans
l'app »**, ce qui fait de la messagerie un **prerequis d'ouverture** et non une option.

- **La demande est ECRITE avant d'etre notifiee** (`support_requests`). C'est la raison d'etre de
  la table : « ma messagerie ne fonctionne plus » est un motif de demande **ordinaire** — envoyer
  d'abord ferait de cette demande-la **la seule incapable d'arriver**, et l'ecole croirait avoir ecrit.
- **Taxonomie en 6 natures** (`src/lib/support/categories.ts`, source unique partagee par le select,
  la validation serveur et le CHECK en base) : assistance / incident / information / suggestion /
  facturation / autre. Choisies pour etre **DISTINCTES** — deux categories qui se recouvrent ne se
  partagent pas les demandes, elles finissent toutes deux dans « Autre ».
  - **Champ IMPACT conditionnel** (bloquant / genant / mineur), **uniquement sur un incident** :
    contrainte `support_impact_incident_seulement` en base. Libelles decrivant une **consequence**
    et non une urgence ressentie — « bloquant » se verifie, « urgent » ne se verifie pas et tout
    finit urgent.
- **Le contexte s'attache seul** (ecole, auteur, **page d'origine**, version, navigateur) : c'est
  ce qui distingue un formulaire d'un email, et sur un incident cela economise le 1er aller-retour.
  Il est **MONTRE** a l'utilisateur (replie) — une application qui transmet des informations sur
  son utilisateur les lui affiche.
- **`Reply-To` = l'AUTEUR**, pas l'ecole : la reponse va a qui a le probleme sous les yeux.
- **Statut d'envoi ecrit en SERVICE-ROLE** : la table n'a **ni policy UPDATE ni DELETE** (l'ecole
  depose et relit, elle ne retouche pas une demande partie) ; `email_status` est un champ systeme.
- **Message d'echec HONNETE** : si l'email ne part pas, la modale se ferme quand meme avec
  « votre demande est enregistree, mais la notification n'a pas pu partir ». Annoncer un echec
  ferait tout recommencer a l'utilisateur, **pour rien**.
- **Objet de l'email** : `[Support] BLOQUANT · {ecole} · {objet}`. **Ordre = urgence, qui, quoi.**
  La NATURE n'y est PAS : les libelles complets (« Assistance a l'utilisation »…) consommaient une
  cinquantaine de caracteres **avant** les mots de l'utilisateur, or une liste de messages tronque
  vers 70 — on lisait le prefixe et rien d'autre. Elle reste en tete du corps. **`BLOQUANT`
  n'apparait que la ou il est vrai** (ni « genant », ni « mineur ») : un marqueur d'urgence present
  partout ne signale plus rien. `[Support]` en tete reste stable, pour une regle de filtrage.
- **Bucket `support-attachments`** prive, **1 Mo** (meme plafond que les PJ de communication),
  images + PDF, cloisonne par
  `{etablissement_id}/…` (motif des justificatifs et des PJ de communication). Prive et non public :
  une capture d'ecran de bug montre des donnees reelles d'eleves.
- **Tout est ECHAPPE dans l'email** (`escapeHtml` / `escapeHtmlMultiline`) : objet, message et
  contexte viennent d'une saisie, et cette boite est **la mienne** — une injection y serait une
  injection chez moi. **`escapeHtml` extrait** en `src/lib/security/escape-html.ts` : c'etait sa
  **3e occurrence** (financements + signature de communications, qui omettaient l'apostrophe).
  **Ne pas confondre avec `sanitize()`** : le choix se fait sur la nature de la SOURCE — HTML
  d'editeur riche → `sanitize`, texte brut de champ → `escapeHtml`.
- **Le lien de la sidebar mene a une PAGE d'historique** (`/dashboard/support`), pas directement a
  la modale — decision utilisateur. « Ai-je deja signale ce probleme ? » se pose AVANT « comment le
  signaler » : c'est ce qui evite les demandes en double. Bouton **« Contacter le support »** en
  haut a gauche, qui ouvre la modale de saisie.
  - **Le manque qui l'a motivee** : l'email part par **relais SMTP**, ce qui **ne depose AUCUNE
    copie dans le dossier « Envoyes »** de la boite de l'ecole. Sans cette page, une direction qui
    se demande « ma demande est-elle partie ? » n'avait **rien** a regarder — et la policy SELECT
    de `support_requests` restait un droit que **rien n'exercait**. Signe qu'il manquait un ecran.
  - **`SupportRequestsClient` est CALQUE sur `SentMessagesClient`** (regle « comme X » = lire X et
    le recopier) : `space-y-2`, carte de filtres `card px-3 py-2 flex flex-wrap gap-3`, `SearchField`,
    chips `aria-pressed`, sous-filtre en `FloatSelect compact wrapperClassName="w-fit ml-auto"`,
    tableau `card p-0` + `.list-th/.list-td/.list-name` en `text-xs`, lignes cliquables, filtres
    memorises en `sessionStorage` avec le flag d'hydratation en **state** (pas un ref).
  - **Detail en MODALE de lecture** (et non page `[id]`) : motif du cahier de texte, ou les pages
    de detail ont ete supprimees au profit de modales. Pièce jointe via **URL signee** 60 s, onglet
    ouvert **AVANT** l'attente (sinon bloque comme une fenetre surgissante — lecon de l'attestation).
  - **« Non transmise » en AMBRE, jamais en rouge** : la demande EST enregistree, c'est l'email qui
    manque. Le rouge dirait « perdue » et ferait reecrire pour rien.
  - **Titre de page** ajoute a `DashboardNav` (`/dashboard/support` → « Support technique ») ;
    **garde de role sur la page**, un ecran est atteignable par son adresse meme si le lien est masque.
- **Modale VERROUILLEE** (`FormModal`) : ni clic sur le fond, ni Echap. Une demande de support se
  redige parfois longuement, et dans l'agacement d'un probleme.
- **Visible pour `direction` + `admin` seulement** : un enseignant s'adresse a sa direction. Un
  canal ouvert a tous transformerait la boite du support en 2e niveau d'assistance interne.

#### 9 aout 2026 — PREMIER EMAIL REEL : deux defauts de fond dans le lien de reinitialisation

Le premier test de bout en bout (mot de passe oublie sur une ecole) a echoue trois fois de
suite, et chaque echec a revele un defaut different. Tous sont corriges ; le parcours passe.

**0. Le message d'erreur mentait, et empechait tout diagnostic.** `/auth/callback` renvoyait
`?error=invalid` dans TOUS les cas — refus de Supabase, jeton absent, echange refuse — et
l'ecran affichait « lien invalide ou expire ». Les parametres `error` / `error_code` /
`error_description` que Supabase renvoie **en clair** etaient jetes. Trois causes tres
differentes, un seul message, aucune action possible. **Corrige en premier, avant toute
hypothese** : trois motifs distingues (`consomme` / `echange` / `sans-jeton`), journalises,
et un message par cause qui dit QUOI FAIRE. C'est ce correctif qui a permis les deux suivants.
**Regle** : un ecran d'erreur qui ne distingue pas ses causes rend le defaut indebuggable.

**1. Le flux PKCE ne marche pas pour les liens fabriques cote SERVEUR.** PKCE exige un
verificateur pose en cookie **au moment de la demande** ; il n'existe que si le lien est
demande depuis un navigateur. Or nos liens naissent de **trois** endroits et **deux sont cote
serveur** : la console qui cree une ecole, et la fiche utilisateur. La, Supabase retombe sur le
flux **implicite** et renvoie la session dans le **FRAGMENT** (`#...`) — que le serveur ne
recoit jamais. Symptome : « ni code ni erreur ».
  - Le chemin serveur est precisement celui qui accueille le **directeur d'une ecole nouvelle**.
  - **Correctif** : le gabarit n'envoie plus `{{ .ConfirmationURL }}` mais un lien portant
    **`{{ .TokenHash }}`**, verifie par `verifyOtp`. **`token_hash` ne depend d'aucun cookie
    prealable** : il vaut pour les trois chemins.
  - **`{{ .RedirectTo }}` et non `{{ .SiteURL }}`** (que la doc Supabase emploie) : `.SiteURL`
    designe le domaine racine, c'est-a-dire la vitrine. `.RedirectTo` porte le sous-domaine de
    l'ecole. Consequence heureuse : changer l'adresse demandee par l'app suffit a rediriger
    l'email, **sans recoller le gabarit**.

**2. MICROSOFT SAFE LINKS BRULE LES JETONS A USAGE UNIQUE.** Revele par le lien lui-meme :
`emea01.safelinks.protection.outlook.com/?url=...`. Defender **reecrit chaque URL entrante et
la VISITE avant le destinataire** pour l'inspecter. Le jeton etait consomme au clic, sur un
message recu quelques secondes plus tot. C'est le risque consigne au README des gabarits le
8 aout ; il s'est manifeste au **premier** test reel — donc il n'est pas theorique.
  - **Parade** : un inspecteur **SUIT les liens, il ne soumet pas de formulaire**. La
    verification passe de GET a POST — `/auth/confirm` affiche un bouton et ne verifie qu'au
    vrai clic. Cout : un clic, explique a l'utilisateur. Sans elle, tout destinataire sur
    Microsoft 365 est incapable de definir son mot de passe.
  - **Regle** : ne jamais consommer un jeton a usage unique sur une requete GET.
  - `/auth/callback` conserve pour le flux navigateur (`code`).

**Verifie** : sondage de la route en production (aucun parametre → `sans-jeton` ; `token_hash`
bidon → `consomme` ; `type` invalide → `sans-jeton`) AVANT de faire refaire le test — le code
etait bien deploye, le probleme etait en amont. Puis parcours complet : email → confirmation →
nouveau mot de passe → notification « Mot de passe modifie » recue.

**Divers** : `next` n'est accepte que s'il est un chemin absolu simple (`//ailleurs.example`
en aurait fait un tremplin) ; `useFormStatus` doit vivre dans un composant **enfant** du
`<form>`, sinon il renvoie toujours « inactif ».

**Dette reperee** : tout le parcours d'authentification **sauf `/login`** est fige avant la
refonte du 3 aout — pastille « B », degrade, bouton **ambre** (variante abandonnee fin juillet),
et `forgot-password` porte encore l'illustration et les **points de pagination** que
l'utilisateur avait explicitement refuses. Trois ecrans a aligner : `forgot-password`,
`confirm`, `reset-password`.

#### 9 aout 2026 (suite) — Charte des ecrans auth, alerte de securite, coque d'email unique

**LES 7 ECRANS D'AUTHENTIFICATION** (`AuthShell` + `AuthBrandHeader`). La coque etait recopiee
**sept fois** et avait derive : quatre ecrans gardaient le degrade EN DUR `#507583 → #18aa99`
d'avant la refonte du 3 aout (donc insensible au theme), un n'avait pas de pied de page, et
**six affichaient une pastille « B » generique au lieu du logo de l'ECOLE**. Une seule etait
juste (`totp-challenge`) : elle est devenue le composant.
- **Le logo est celui de l'ECOLE.** Ces pages vivent sur son sous-domaine ; le commentaire du
  pied l'enonçait deja (« le haut appartient a l'etablissement, l'application se signe en bas »)
  — l'intention etait ecrite, l'en-tete ne la respectait pas.
- **Deux pieces et non une**, pour limiter le risque sur les ecrans 2FA en production :
  `AuthBrandHeader` (l'en-tete, ce qui manquait partout) et `AuthShell` (la coque complete, pour
  les 3 ecrans reellement casses). Les 4 ecrans 2FA n'ont reçu que l'en-tete.
- `forgot-password` perd l'illustration et les **points de pagination** que l'utilisateur avait
  explicitement refuses le 3 aout, et qui avaient survecu la. **302 lignes supprimees, 36 ajoutees.**

**CHANGEMENT D'EMAIL — deux defauts** (`updateOwnEmail`, `updateEmail`).
1. **`email_confirm: true` manquait.** Sans lui l'API admin ne change PAS l'adresse : elle ouvre
   un cycle de confirmation et tente d'envoyer le gabarit « Change email address », que nous
   n'avons pas ecrit → « Error updating user » opaque. **Mon affirmation du 8 aout (« l'API admin
   change sans confirmation ») etait fausse** : c'est vrai uniquement AVEC ce drapeau.
2. **L'ancienne adresse n'etait pas prevenue.** C'est LE controle en cas d'usurpation : qui prend
   la main sur une session change l'adresse pour verrouiller le compte, et le titulaire legitime
   ne reçoit plus rien a une adresse qu'il ne connait pas. **L'ancienne boite est le seul canal
   que l'attaquant ne controle pas.** La notification Supabase, pourtant activee, N'EST PAS PARTIE
   (le changement direct court-circuite le cycle) → l'application l'envoie elle-meme
   (`lib/auth/email-change-alert.ts`).
   - **NOTIFIER, NE PAS BLOQUER** : l'alerte part APRES un changement deja effectif et son echec
     ne le defait pas. Exiger une confirmation depuis l'ancienne adresse enfermerait precisement
     celui qui en a perdu l'acces — c'est souvent la raison meme du changement.
   - Echec d'envoi remonte en **ambre** et non en rouge : l'adresse EST modifiee.

**COQUE D'EMAIL UNIQUE** (`src/lib/email/shell.mjs`). Les 8 emails de l'app ecrivaient leur HTML
sur place, dont deux se signaient encore « Bilal Education · Notification automatique ».
- **Ecrit en `.mjs` et non `.ts`** : `build.mjs` est un script Node ordinaire, il ne peut pas
  importer du TypeScript ; le projet ayant `allowJs`, l'application l'importe sans difficulte.
  **Un fichier, deux consommateurs** (gabarits Supabase + code applicatif).
- **DEUX MARQUES, A NE PAS CONFONDRE** — c'est ce qui a decide de la conception :
  **editeur** (auth, alerte securite, support, test messagerie) vs **ECOLE** (relance, annonce,
  message staff, devoir, absence, paiement). Une famille traite avec son ecole ; le message part
  par le SMTP de l'ecole et son corps porte deja sa signature. Appliquer la meme coque partout
  aurait ete plus rapide et **faux**.
- **Regression introduite puis rattrapee** : la plaque blanche derriere le logo ne vaut que pour
  un logo d'ECOLE (souvent transparent). Le logo de l'editeur porte deja la sienne, a coins
  arrondis transparents — un fond blanc les remplissait, et Outlook (qui ignore `border-radius`)
  aurait affiche un carre. Trouvee en verifiant une phrase ecrite trop vite dans un commit.
  **Verifie par empreinte** : les 3 gabarits Supabase sont byte pour byte ceux qui y sont colles.
- **Piege repaye** : des accents graves dans un commentaire A L'INTERIEUR d'un gabarit de chaine
  le referment (deja rencontre sur le CSS de la page de connexion).

#### 9 aout 2026 (fin) — CHANTIER OUVERT : le cycle « Preparer l'annee suivante » est a revoir

Signale par l'utilisateur apres un essai reel. **Rien n'est corrige** : le diagnostic est
pose, la refonte reste entiere. C'est le cycle le plus lourd de l'application (audits,
archivage, purge) — il merite une etude, pas une rustine.

**LES QUATRE DEFAUTS CONSTATES**
1. **Aucune annulation.** `cloture/actions.ts` expose `startClosure`, `runAudit`, `closeStep`,
   `purgeYear`, `setPurgeIntent`, `reopenStep`, `archiveYear` — **rien pour abandonner**.
   `reopenStep` defait UNE etape, jamais le processus. Lance par megarde en cours d'annee,
   on ne peut plus revenir en arriere.
2. **Aucune confirmation au lancement.** `startClosure` cree la ligne `year_closure` et ses
   etapes **des le clic**. Un geste, et le processus existe.
3. **Reprise silencieuse d'une cloture ancienne.** `if (existing) return { closureId: existing.id }` :
   l'essai d'il y a plusieurs semaines vit toujours, et rouvrir le processus replace
   l'utilisateur ou il s'etait arrete — d'ou l'impression qu'il « cree tout de suite l'annee
   suivante ». Remettre les audits a zero ne remet PAS la cloture a zero.
4. **Mauvais emplacement.** Le point d'entree est enfoui dans la fiche Annee scolaire.
   **Decision utilisateur : ce doit etre une page a part, avec son entree de sidebar.**

**CORRECTION DU 9 AOUT — ma premiere piste etait FAUSSE.** J'avais propose de
n'autoriser la cloture que sur « une annee qui n'est plus l'annee en cours ».
C'est CIRCULAIRE, l'utilisateur l'a releve : une annee ne cesse d'etre en cours
QUE parce qu'on l'a cloturee et qu'on a active la suivante. On cloture donc bien
l'annee EN COURS.
  · La bonne distinction n'est pas *en cours / pas en cours* mais **terminee /
    encore en route**. Le garde-fou doit etre une DATE (`end_date` atteinte, ou
    proche) ou une declaration explicite de la direction — jamais un statut.
  · Corollaire : l'ANNULATION devient d'autant plus indispensable. Puisqu'on
    cloture l'annee en cours, on peut la lancer trop tot et devoir revenir en
    arriere — c'est exactement ce qui est arrive.
  · Reste valable : separer « ouvrir N+1 » (au printemps, sans audit) de
    « cloturer N » (l'ete, avec les audits). Ce sont deux moments differents,
    meme si les deux concernent l'annee en cours.

**CONCEPTION ARRETEE LE 9 AOUT — a construire telle quelle.**

**LE CHANGEMENT DE FOND : il n'y a PLUS DE « LANCEMENT ».** Les audits peuvent tourner a tout
moment, meme en septembre, pour connaitre l'etat des donnees saisies (decision utilisateur).
« Preparer l'annee suivante » cesse donc d'etre un processus qu'on demarre — c'etait la le
defaut : un clic creait un objet irreversible. A la place, une **page permanente** ou les six
audits sont relancables a volonte, comme un tableau de sante. Rien a demarrer, donc rien a
annuler. La cloture devient une **action terminale unique**, en bas de cette page.

1. **AUDITS LIBRES.** Ils lisent et affichent, rien d'autre. Relancer un audit remplace son
   resultat precedent : c'est ca, « annuler un audit ». Aucun enregistrement irreversible.
2. **CLOTURE REELLE** — bouton actif seulement si LES DEUX conditions sont reunies :
   (a) la **date de fin** de l'annee est atteinte ; (b) les **six audits** ont ete passes.
   Sinon refus explicite, en disant laquelle manque.
3. **UN SEUL POINT DE NON-RETOUR : LA PURGE.** Les audits ne touchent rien ; l'archivage
   s'annule (`reopenStep` supprime deja les instantanes). Tant que la purge n'a pas eu lieu,
   tout se defait.
4. **TRACE : `closed_at` (+ par qui) sur `school_years`**, et non seulement dans une table
   annexe — l'etat vit sur l'annee elle-meme. **A afficher dans la FICHE annee scolaire et en
   DERNIERE COLONNE de la liste.**
5. **ANNEE CLOSE = LECTURE SEULE**, mais **seulement si elle n'est plus l'annee en cours** :
   une annee peut etre close tout en restant courante jusqu'a l'activation de N+1. Chantier
   large (beaucoup d'ecrans) — a mesurer avant de s'y engager.
6. **EMPLACEMENT** : barre laterale, nouvelle section **« Cloture »** placee **juste au-dessus
   de Parametres**, menu **« Passage d'annee »**. Reserve a **admin et direction**, garde sur
   la PAGE et pas seulement sur le lien.
7. **N+1 SE CREE A LA MAIN** (« Ajouter »). Pas d'automatisation pour l'instant.
8. **`year_closure` a reduire** a ce qu'elle devient : le RESULTAT des audits + la date de
   cloture. Elle n'a plus a porter un « processus en cours ». Migration a prevoir.

#### 9 aout 2026 (fin, suite) — PASSAGE D'ANNEE reconstruit selon la conception ci-dessus

Les 8 points sont construits. Migration `rework-year-closure-state.sql` **executee et verifiee**
(5 controles : colonnes d'etat, `year_audits`, les 2 anciennes tables bien supprimees, RPC de
purge, CHECK `purge_intent`).

**LE MODELE : l'etat quitte le processus et rejoint l'ANNEE.**
- **`school_years`** porte `closed_at` / `closed_by`, plus `archived_at`, `purged_at`,
  `purge_intent` qui vivaient dans l'en-tete. « Cette annee est close » est une propriete de
  l'annee : c'est ce qui permet de l'afficher dans sa fiche et dans la liste sans jointure.
- **`year_audits`** (nouvelle) remplace `year_closure_steps` : le DERNIER resultat de chaque
  audit, rattache a l'ANNEE et non a une cloture. **Ni `status`, ni verrouillage sequentiel,
  ni `order_index`** — l'ordre et le caractere bloquant vivent dans `src/lib/closure/steps.ts`,
  ce sont des regles, pas des donnees. Relancer un audit remplace sa ligne (upsert sur
  `(school_year_id, step_key)`) : c'est ca, « annuler un audit ».
- **`year_closure` et `year_closure_steps` SUPPRIMEES.** Videes de leur substance, elles
  n'auraient plus porte qu'une redondance. Drop **sans CASCADE** et **garde de non-vacuite** :
  la migration s'interrompt si une table contient encore des lignes (verifiees vides ici, mais
  un autre environnement pourrait porter une cloture reelle).
- **`purge_school_year` reecrite** : elle lisait `year_closure.archived_at` et y ecrivait
  `purged_at`. Trois passages changent, le corps destructif est repris a l'identique.

**LES RESULTATS D'AUDIT NE SONT PAS LA GARDE.** Ils servent l'ecran (afficher sans tout
recalculer) et prouvent que les six ont ete passes. `closeYear` **RE-AUDITE les six** a
l'instant du clic : un audit bloquant passe il y a un mois ne vaut rien, les donnees ont pu
changer. C'est cette passe fraiche qui decide, et elle reecrit les lignes au passage.

**Les actions** (`src/app/dashboard/passage-annee/actions.ts`, l'ancien dossier `cloture/`
est supprime) : `runAudit` · `closeYear` · **`reopenYear`** · `archiveYear` · `setPurgeIntent`
· `purgeYear`. **`startClosure` et `closeStep` n'existent plus** — il n'y a plus rien a
demarrer ni d'etape a fermer.
- **`closeYear`** — deux conditions, et elles se DISENT toutes les trois a l'ecran, y compris
  remplies (un bouton grise sans motif ne s'explique pas) : (1) `end_date` **depassee**
  (critere = une DATE, pas un statut : on cloture bien l'annee EN COURS, ce qui interdit de se
  fonder sur « n'est plus l'annee en cours », elle ne cesse de l'etre qu'apres) ; (2) les six
  audits passes ; (3) aucune anomalie bloquante.
- **`reopenYear`** — la cloture se defait tant que la PURGE n'a pas eu lieu. Elle **supprime
  les instantanes** (`student_year_history`, `family_year_finance`) : garder un historique fige
  au-dessus de donnees redevenues vivantes le rendrait faux. Refusee apres purge.

**L'ecran** (`/dashboard/passage-annee`, section **« Cloture »** de la sidebar placee
**au-dessus de Parametres**, admin/direction, **garde sur la PAGE** et pas seulement sur le
lien) : bandeau d'etat de l'annee, les six audits en liste (badge Bloquant/Avertissement,
resume, horodatage, detail deroulant avec lien « Corriger »), bouton **« Tout auditer »**,
puis la carte de cloture avec ses trois conditions. Une fois close : archivage, choix
d'epuration, et « Annuler la cloture ».
- **Rappel « Annees closes non archivees »** en bas : sans lui, une annee cloturee **puis**
  remplacee par N+1 n'aurait plus aucun ecran d'ou lancer son archivage — et sans archivage,
  pas de purge. Cloture et bascule sont deux actes independants, le trou etait reel.

**La trace** : colonne **« Cloture »** en avant-derniere position de la liste des annees
(Purgee > Archivee > Close, infobulle datee) et bandeau turquoise en tete de la fiche annee,
avec l'auteur et un lien vers l'ecran de passage.

**ENCHAINEMENT DES BOUTONS : Auditer → Reinitialiser → Auditer** (choix utilisateur). Plus de
« Relancer » qui remplace un resultat sans qu'on l'ait vu partir, et **plus de « Tout auditer »** :
les audits se lancent un par un, pour qu'on lise chacun avant de passer au suivant. Nouvelle
action `resetAudit` (supprime la ligne `year_audits` ; `.select()` apres le DELETE, une
suppression bloquee par la RLS ne leve pas d'erreur, elle supprime 0 ligne). Pas de confirmation :
on n'efface qu'un resultat calcule, reproductible en un clic. **Consequence coherente** :
reinitialiser retire un prerequis de cloture, c'est ainsi qu'on dit « celui-ci est a reverifier ».

**DEPENDANCE ENTRE AUDITS : affichee, JAMAIS imposee** (arbitrage utilisateur, apres hesitation).
La dependance est reelle et part des **affectations** : un eleve sans classe n'a ni evaluation, ni
absence, ni bulletin, ni cotisation facturee. Auditer « Notes » avant d'avoir corrige les
affectations peut donc afficher **zero anomalie** et donner un **FAUX FEU VERT**, jusqu'a ce que
les eleves affectes fassent apparaitre d'un coup leurs notes manquantes.
- Verrouiller la sequence a ete **ecarte** : c'etait le defaut de l'ancien modele, et cela
  retirerait a l'ecran sa raison d'etre (consulter n'importe quel domaine a tout moment).
- Retenu : tant qu'un audit **bloquant** amont remonte des anomalies, les audits qui en dependent
  affichent « Depend de X, qui remonte encore des anomalies » et leur resultat passe en grise avec
  la mention **« a reverifier »** (jamais en vert). L'audit reste lançable.

**ANNEE CLOSE : les AUDITS se figent, la page reste vivante.** La question posee etait « le
contenu ne doit-il etre visible que si l'annee n'est pas close ? » — non : tout masquer
supprimerait le SEUL acces a l'archivage (qui vient APRES la cloture), au choix d'epuration et
a l'annulation. Ce qui se fige, ce sont les audits, pour une raison de PREUVE : `closeYear`
**repasse les six audits et reecrit leurs lignes**, donc les resultats stockes sont
litteralement le constat au moment de la cloture. Les relancer les ecraserait, les
reinitialiser les effacerait. Entete « **Constat a la cloture** », boutons retires, details
toujours consultables ; annuler la cloture les rend actionnables. **Garde SERVEUR**
(`refuserSiClose` dans `runAudit` et `resetAudit`) : masquer un bouton ne protege rien.

**POINT 5 (lecture seule) : RIEN A CONSTRUIRE, la garantie tient deja.** Mesure faite avant
d'ecrire quoi que ce soit : **les 30 ecrans operationnels epinglent tous `is_current = true`**
— une annee non courante n'est atteignable depuis aucun module, et la fiche annee est deja en
lecture seule dans ce cas (19 juillet). Une annee close **encore courante** reste modifiable,
conformement a la decision. **Fragilite a connaitre** : la garantie est structurelle, pas
declaree — le jour ou un ecran offrira un selecteur d'annee, elle tombera **en silence**. Une
garde en base serait la seule protection durable ; surface trop large pour aujourd'hui.

#### 9 aout 2026 (fin, suite) — UN ADULTE DOIT ETRE TRAITE COMME UN ELEVE, DE BOUT EN BOUT

Question de l'utilisateur (« les audits portent-ils aussi sur les adultes ? »), puis revue
complete de l'application. **Trois manques reels et deux details**, tous verifies dans le code
ET dans le dump de schema du 6 aout — jamais supposes.

**Deja conformes** : notes, bulletins, cahier de texte (devoirs + suivi), communications,
financements, effectifs du tableau de bord, affectations adultes, archivage de cloture.

**FAIT (ce commit)**
- **PERTE DE DONNEES — suppression d'une classe adulte.** Le garde-fou ne comptait que
  `enrollments`, donc **ZERO** pour une classe adulte, et annonçait « 0 inscription elève »
  avant de laisser passer. Or `parent_class_enrollments.class_id`, `evaluations.class_id` et
  `adult_bulletin_archives.class_id` sont tous en **`ON DELETE CASCADE`** (et `adult_grades`
  suit les evaluations) : une classe adulte pleine se supprimait **sans un mot**, emportant
  inscriptions, evaluations, notes et bulletins. Corrige cote app (les 2 tables, mot « eleve »
  ou « participant » selon `cotisation.is_adult`) **ET en base** — cette suppression part
  **directement du navigateur**, le garde applicatif se contourne par l'API REST. Migration
  `guard-class-delete-with-participants.sql` (trigger BEFORE DELETE, **sortie de secours** si
  l'etablissement n'existe plus, sinon la garde bloquerait une CASCADE legitime).
- **Migration `add-adult-absences.sql`** : **CINQUIEME** table miroir (apres `adult_grades`,
  `adult_bulletin_appreciations`, `adult_bulletin_archives`, `adult_homework_status`).
  `absences.student_id` est NOT NULL vers `students` : un adulte ne peut pas y figurer. Cle
  `parent_id + tutor_number`, RLS **recopiee** de `absences` (encadrement + enseignant sur ses
  classes via `teaches_class`), trigger d'audit, chemin de justificatif (bucket prive, URL
  signee — jamais `getPublicUrl`).
- **Audit « Affectations » etendu aux adultes** : un tuteur coche `tutorN_adult_courses` sans
  inscription active de l'annee. **Ce trou etait le pire** — sans classe, l'adulte n'a ni
  evaluation, ni bulletin attendu, ni cotisation facturee, donc **les cinq autres audits se
  taisaient aussi**. L'audit cense l'attraper etait justement celui qui l'ignorait.
- **« Inscriptions ce mois »** (tableau de bord secretaire) : les 2 tables.

**FEUILLE D'APPEL ADULTES — FAIT.** Sidebar « Feuille d'appel » a deux enfants **Apprenants**
(`/dashboard/absences`) et **Adultes** (`/dashboard/absences/adultes`), comme les Affectations ;
la feuille eleves **filtre desormais les classes adultes**, qu'elle proposait avec un
trombinoscope vide.
- **`AbsencesClient` GENERALISE, pas duplique** (1 700 lignes). Contrairement aux deux ecrans
  d'affectation, qui font des choses differentes, c'est ici rigoureusement le meme ecran :
  seules la source des participants et la table cible changent. Prop **`mode`**, helpers
  exportes `tableAppel` / `colonnesParticipant` / `normaliserAbsence`, et **cle de participant
  unifiee** (`student_id` = uuid **ou** `parentId-tutorNumber`) comme la saisie de notes, les
  bulletins et le suivi des devoirs. La PAGE traduit, le client ignore le modele adulte.
- **Notification d'absence JAMAIS envoyee en mode adulte** : la route resout le foyer A PARTIR
  de l'eleve (`getParentByStudentId`), et prevenir quelqu'un de sa propre absence n'a pas de sens.
- Vocabulaire suivant le mode (« participant » / « eleve ») jusque dans le PDF.
- `genderFromRelationship` **extraite** en `src/lib/parents/tutor-gender.ts` a son 2e usage.
- **AUDIT « Absences » etendu** aux adultes dans la foulee (sinon on rebouchait un trou en en
  laissant un autre) : second volet sur `adult_absences`, libelle « (adulte) ».

**SCOLARITE ADULTE DE LA FICHE PARENT — FAIT.**
- **CORRECTION d'un constat errone de ma part** : j'avais annonce que la fiche parent « ne
  montre qu'une case grisee ». **Faux** — elle a deja des onglets ARIA (Identite / Scolarite
  adulte) et un `ParentAdultHistory`. Mon releve les avait manques (le grep portait sur
  `is_adult` / `parent_class_enrollments`, or ce code lit `student_year_history`).
- Le vrai defaut etait plus etroit : cet onglet ne lisait que les **ARCHIVES de cloture**, donc
  un adulte inscrit **cette annee** y lisait « aucun cours archive » alors que sa classe, ses
  notes et son assiduite existent. Ajout de l'**annee VIVANTE** (`buildAdultCurrent` dans
  `parents/[id]/page.tsx`), **une carte par tuteur inscrit** — un foyer peut en compter deux —
  avec enseignant, horaire, moyenne, assiduite, notes par periode et bulletins (URL signee).
  Meme carte que les archives, badge « En cours ».
- **MISE EN PAGE COMMUNE aux deux fiches** (choix utilisateur, en deux temps : l'apprenant a
  d'abord ete calque sur l'adulte, puis l'adulte sur le resultat) : **une carte par annee**,
  en-tete `Classe : NOM · Niveau · Enseignant · Cotisation · Horaire · Inscrit le …` **sur une
  seule ligne**, bilan d'assiduite de l'annee a droite, puis les **periodes EN COLONNES** (2
  semestres ou 3 trimestres), chacune portant sur **une ligne** moyenne · Bulletin · abs/ret.
- **Moyenne PONDEREE des deux cotes.** Ma « moyenne simple » de l'adulte etait une facilite
  injustifiee : les evaluations des classes adultes vivent dans **la meme table** `evaluations`,
  avec les memes `coefficient`, `max_score` et `eval_kind`. Le calcul est donc identique, et la
  distinction bancale « moyenne des notes » / « moyenne generale » disparait.
- **La carte est rattachee a une INSCRIPTION, pas a l'annee seule** : un apprenant n'est jamais
  dans deux classes a la fois mais peut en changer en cours d'annee, et deux classes successives
  ne se moyennent pas dans une meme colonne → deux cartes, chacune avec son statut.
- **Corrige au passage** : le jour de classe s'affichait « monday » (valeur stockee) dans une
  interface entierement francaise ; icones retirees des boutons « Bulletin » (regle du projet).
- **Pas de discipline** (decision) : `student_warnings` n'a pas d'equivalent adulte.

**LES CHIFFRES DU BULLETIN VIVENT AVEC LE BULLETIN** (proposition utilisateur, retenue).
Migration `add-bulletin-archive-figures.sql` (**jouee**) : `moyenne_generale`,
`absences_count`, `absences_unjustified`, `retards_count` sur `bulletin_archives` ET
`adult_bulletin_archives`, renseignes par le bouton **Archiver**.
- **Pourquoi** : un bulletin archive est un document PUBLIE, ses chiffres sont des faits. La
  fiche Scolarite les RECALCULAIT depuis `evaluations` + `grades` + `absences` — quatre tables
  pour redire ce qu'un document affirmait deja, et surtout un chiffre qui pouvait **DIVERGER**
  de celui reçu par la famille (une note corrigee apres l'archivage changeait l'ecran, jamais
  le PDF).
- **Decision utilisateur** : l'onglet Scolarite **n'affiche QUE de l'archive**, c'est un
  historique annee apres annee. **Consequence assumee** : une periode non archivee affiche
  « Non archive » et aucun chiffre. J'avais plaide pour un repli sur le calcul vivant ; l'arbitrage
  a tranche l'inverse, et il est coherent avec la nature d'un historique.
- **Exception** : les **avertissements** ne figurent sur aucun bulletin, ils restent lus en direct.
- **3 requetes supprimees** de la fiche eleve (`evaluations`, `grades`, `absences`) et 3 de la
  fiche parent : elles ne servaient qu'a ce recalcul.
- **Le bilan de l'annee est la SOMME des archives**, jamais un comptage parallele qui pourrait
  les contredire.

**DEUX DEFAUTS D'ASSIDUITE ADULTE corriges au passage**
- **Module Bulletins** : `bulletins/page.tsx` ne chargeait **aucune** absence adulte (commentaire
  « flux eleve uniquement ») → tout bulletin de cours adultes **imprimait zero absence**, et la
  colonne « Absences » du tableau affichait zero. Les 2 tables sont desormais lues, cle unifiee.
- **Cloture** : `generateArchive` ecrivait `absences_justified: 0` / `absences_unjustified: 0`
  **EN DUR** pour les adultes, herite de l'epoque sans table. Tout historique adulte cloture
  aurait annonce zero absence. Corrige via `adult_absences`.

**LA CLOTURE N'A PLUS RIEN A RECALCULER** (decision utilisateur du 10 aout).
`generateArchive` refaisait la moyenne (`weightedAvg` sur `evaluations` + `grades` +
`adult_grades`) et recomptait les absences. Elle **AGREGE** desormais les **bulletins
archives**, qui portent les chiffres imprimes.
- **Ce que ça garantit** : l'historique ne peut plus **CONTREDIRE** les bulletins detenus par
  les familles. Tant qu'on recalculait, c'etait possible.
- **5 requetes supprimees** (`evaluations`, `grades`, `adult_grades`, `absences`,
  `adult_absences`) ; `weightedAvg`, `gradeMap` et les index d'absences disparaissent avec.
- **Moyenne de l'annee = moyenne des moyennes de PERIODE.** Ce n'est pas une moyenne ponderee
  sur toutes les evaluations, et c'est desormais la bonne : les seuls chiffres PUBLIES sont
  ceux des bulletins, l'historique doit dire ce qu'ils disent.
- **La completude est garantie EN AMONT** : l'audit « Bulletins » est **BLOQUANT**, la cloture
  n'aboutit que si chaque participant a ses bulletins sur toutes les periodes. On ne derive
  donc jamais d'un archivage partiel. C'est le raisonnement de l'utilisateur : « le controle se
  fait apres un audit des bulletins ».
- **Audit « Bulletins » verifie** (rien a construire) : il couvrait DEJA eleves ET adultes,
  participant x periode, et il est bloquant. Seul son resume a ete precise (« Bulletins
  manquants : N eleve(s) · N adulte(s) »), puisqu'il est devenu la garantie de l'archivage.

**DOUBLE LOADER AU CHARGEMENT A FROID** (signale par l'utilisateur, capture a l'appui).
Un rond « Chargement… » plein ecran, puis un squelette : l'interface semblait REDEMARRER.
- **Diagnostic** : ce sont deux attentes REELLES et successives — `dashboard/loading.tsx` couvre
  le LAYOUT (session, profil, puis etablissement en sequentiel, annee, 2 comptages), d'ou l'ecran
  sans barre laterale ; le loader de page couvre ensuite les donnees. Le defaut n'etait pas leur
  nombre mais leurs **deux langages visuels** : un rond ne dit rien, un squelette prefigure.
  **Phenomene de chargement A FROID uniquement** — en navigation interne le layout est deja rendu.
- **Pire que prevu** : **la moitie des pages n'avait AUCUN squelette** et re-exportait le meme
  rond → on voyait « rond → rond », deux fois la meme image sans information.
- **`src/components/ui/RouteSkeleton.tsx`** : carte UNIQUE route → forme (`liste` / `fiche` /
  `formulaire` / `tableau-de-bord` / `grille`), lue par le loader racine ET par les **42 loaders
  de page**, tous ramenes a une ligne. Ajouter une page = ajouter une ligne a `FORMES`.
- **Loader racine** = silhouette du CADRE (barre laterale `w-64` sur la surface de marque,
  en-tete `h-[61px]`, memes marges que `<main>`) + le squelette de la page demandee. Les deux
  attentes se lisent alors comme une seule montee en charge.
- **FICHES A ONGLETS** (rappel de l'utilisateur) : elles ne se reduisent pas a un formulaire —
  bandeau d'identite, barre d'onglets, puis contenu. Forme dediee pour `students|parents|teachers`
  `/[id]`, avec **negation de `new`** (la creation n'a ni bandeau ni onglets). Le `?tab=` ne
  change rien : basculer d'onglet est un etat client, sans nouvelle attente.
- **Verifie** : les **47 routes reelles** tombent sur une forme, en evaluant le VRAI tableau du
  composant (et non une copie) contre l'arborescence des `page.tsx`.
- **A NE PAS FAIRE** : supprimer `dashboard/loading.tsx`. Sans lui, le chargement a froid affiche
  une page blanche jusqu'a la reponse du layout — un trou au lieu d'un begaiement.
- `LoadingSpinner.tsx` supprime (plus aucun appelant).

**VERIFIE A L'ECRAN (10 aout, retour utilisateur : « affichage ok »)** : la chaine complete
appel adulte → bulletin → archivage → onglet Scolarite, ainsi que le nouveau chargement (apres
correction du fallback qui redessinait le cadre par-dessus le vrai). Le chantier adulte est donc
clos, eprouve avec de vraies donnees et non seulement compile.

**Reste, sans urgence** : un compte de CHAQUE ROLE depuis la passe RLS du 5 aout — une policy
trop stricte ne leve pas d'erreur, elle vide l'ecran en silence.

#### 10 aout 2026 — Changement de logo + master versionne

Nouveau logo (anneau hexagonal plein a degrade, en remplacement du moulinet a traits fins).

- **LE DEPOT N'AVAIT AUCUN ORIGINAL.** `apple-icon.png` avait ete fabrique le 3 aout depuis
  `icon.png`, **lui-meme deja reduit a 512 px** : on derivait d'une copie. Et les geometries
  (plaque, marges) ne vivaient que dans un README — il a fallu les **remesurer sur les fichiers
  existants** pour ne pas les perdre. Corrige : **`assets/logo-source.png`** (3198x3582,
  transparent, 300 dpi) devient le master versionne, et **`scripts/generer-logos.mjs`** produit
  les 4 declinaisons. Changer de logo = remplacer le master, relancer le script.
  - Pas dans `public/` : tout ce qui s'y trouve est telechargeable par n'importe qui et deploye
    a chaque mise en ligne. Un master n'a rien a y faire.
- **Geometrie des plaques mesuree, pas devinee** : les 2 tailles existantes suivaient exactement
  le meme rapport — **rayon = 26,3 % du cote, marge interieure = 13,2 %** (20/10 px pour 76,
  32/16 px pour 120). Ce sont donc des regles, et elles sont desormais dans le script.
- **Le dessin est PORTRAIT, les 4 sorties sont carrees** : il est **centre** dans un carre
  transparent, jamais recadre — un recadrage automatique rognerait sans que personne ne l'ait
  decide. Verifie que le masque arrondi d'iOS ne mord pas (les coins du carre sont vides).
- **La plaque blanche reste indispensable** (`apple-icon`, les 2 fichiers d'email) : l'interieur
  de l'hexagone et son pourtour sont transparents, ils se rempliraient du fond du client de
  messagerie — noir en theme sombre. Regle du 3 aout, inchangee.
- **Rien a recoller dans Supabase** : les 3 gabarits pointent vers
  `https://bilaleducation.fr/email/logo.png`, URL inchangee. En revanche les 2 fichiers
  `public/email/` ne prennent effet **qu'une fois deployes** sur le domaine racine.
- **`/icon.png` est reference sans empreinte** dans le code (10 composants) → **Ctrl+F5** requis
  pour cesser de voir l'ancien.
- **Relief du logo** (`.logo-relief` + jeton **`--logo-shadow`**) : `drop-shadow` et non `box-shadow`
  (il suit la couche ALPHA, donc l'ombre epouse l'hexagone au lieu du rectangle de l'image, dont les
  coins sont transparents). Pose sur les **3** blocs de marque a fond sombre — connexion, vitrine,
  connexion de la console — qui se declarent identiques dans leurs commentaires : n'en ombrer qu'un
  les aurait fait diverger. **Faute relevee par l'utilisateur et corrigee** : j'avais ecrit
  `rgba(0,0,0,.45)` EN DUR dans la regle, alors que **toutes les ombres du projet sont des jetons
  declares par theme** (`--card-shadow`), et que le theme clair y refuse le noir pur (ardoise
  `#2f4550`). Valeurs : `.70` en clair, `.80` en sombre (le panneau y est deja plus sombre, l'ombre a
  moins de matiere contre quoi se detacher). `--card-shadow` n'etait pas reutilisable : c'est un
  `box-shadow` de 2 px, aucun rapport d'echelle. **Regle** : une ombre nouvelle = un jeton, jamais une
  valeur dans la regle (faute deja payee 3 fois : `SIDEBAR_COLOR` sur l'EDT, `#f0f5f7` et le degrade
  recopie sur la connexion).
- **Crainte levee par la mesure** : je m'attendais a devoir attenuer le nouveau logo, plus massif,
  dans le pied de barre laterale. Comparatif avant/apres aux tailles reelles (28/32/22/104 px, sur
  teal et sur clair) : c'est l'**inverse** — l'ancien devenait un gribouillis illisible sous 32 px,
  le nouveau tient. Aucune retouche d'opacite ou de taille.

#### 10 aout 2026 — Le theme ne se change plus pendant une intervention de support

**Sequence reproduite par l'utilisateur** : entrer dans une ecole depuis la console,
**changer de mode (clair → sombre) sur le site de l'ecole**, revenir sur la console →
les ennuis de deconnexion apparaissent. Hors de cette sequence, un nouveau test de la
deconnexion seule s'est revele **correct**.
- **Ce qui est certain, et suffit a justifier le correctif** : le theme est une preference
  **PERSONNELLE**, rangee dans `profiles.theme` — donc dans le profil de **l'EDITEUR**, meme
  quand il agit sous l'identite d'une ecole. Le changer la modifie son reglage a lui et le
  suit jusque dans sa console : un etat qui **traverse la frontiere** que l'intervention est
  censee tenir. (`localStorage`, lui, est par origine : rien ne fuit entre `ecole.` et
  `superadmin.`.)
- **Correctif** : bascule **masquee** dans `DashboardNav` quand `supportEcole` est pose
  (masquee et non grisee — pendant une intervention il n'existe aucun cas ou ce reglage
  serait legitime), **et refus serveur dans `setOwnTheme`** via `isSupportSession` :
  masquer un bouton ne protege rien, une server action reste appelable.
- **VERIFIE** : plusieurs tests de l'utilisateur apres deploiement, la panne **ne se
  reproduit plus**. C'est une preuve par la DISPARITION DU SYMPTOME, pas par la
  comprehension : **le mecanisme n'a jamais ete explique.** La lecture du code n'avait
  rien donne — `setOwnTheme` n'ecrit que `theme`, le trigger anti-escalade ne mord que sur
  `role`/`etablissement_id`, et le seul effet de bord est `updateTag('profile')`. Si la
  panne revient, c'est que le theme n'etait qu'un temoin : reprendre les pistes du cookie
  `app-session` (section suivante), qui restent valables et non testees.
- **Consequence assumee a surveiller** : l'editeur ne peut plus changer de theme **du tout**
  — la console n'a pas de bascule, et l'intervention la lui refuse desormais. S'il se
  retrouve coince dans un theme qui le gene, le repli serait une bascule **visuelle
  seulement** (sans persistance) pendant les interventions.

#### 10 aout 2026 (suite) — Console : marque de l'editeur sur la 2FA, pied de barre laterale

- **Ecran 2FA de la console** : `AuthBrandHeader` ne savait pas distinguer « une ecole sans
  logo » de « **aucune** ecole ». Les deux retombaient sur le repli en initiales → la console
  affichait « BE » sur une plaque blanche de 160 px, les initiales d'un etablissement
  inexistant. Elle montre desormais la marque de l'**editeur** (`/icon.png` + `.logo-relief`,
  sans plaque), traitee comme sur `/superadmin/login`. **Verifie a l'ecran** : pas de
  clignotement perceptible, bien que la bascule se decide apres hydratation.
  - Second defaut trouve au passage : sur ce domaine, l'appel a `/api/public/etablissement`
    est **redirige vers l'ecran 2FA** par le middleware → `r.json()` echoue sur du HTML et le
    `.catch()` laissait les valeurs par defaut. **Panne silencieuse.** On ne le lance plus la
    ou il ne peut pas aboutir.
  - Le nom du sous-domaine `superadmin` etait ecrit en toutes lettres dans `proxy.ts` → il vit
    dans **`src/lib/tenant/console-host.ts`**, que les deux utilisent. En local il n'y a pas de
    sous-domaine, d'ou le repli sur **`next`**, que le middleware pose systematiquement en
    envoyant vers la 2FA depuis la console.
- **Pied de la barre laterale de la console** — 6 ecarts avec la charte, releves sur les
  composants de reference et non de memoire : l'**adresse** cedait la place a **NOM Prenom**
  (c'etait un identifiant de connexion, pas une identite, et elle etait tronquee en plein
  milieu du domaine sans moyen de lire la valeur) ; **`Power`** remplace la fleche `LogOut`
  (icone de deconnexion de l'application, posee dans le header ecole) ; **`Tooltip`** ajoute
  (tout bouton icone-seule en porte un) ; `text-white/40` et `/50` → jetons `--brand-icon` /
  `--brand-muted` (les deux tombaient sous le seuil du 18 juillet) ; **pastille de version**
  ajoutee, comme le pied ecole ; **rouge au survol retire** (le header ecole n'en met pas).
  Le layout selectionnait deja le profil pour la garde de role : 2 colonnes de plus, 0 requete.
- **PIEGE `Tooltip`** : `position="bottom"` sur un bouton **au ras du bas de l'ecran** affiche
  la bulle **hors du cadre visible**. Cette position ne vaut que pour la barre d'en-tete, d'ou
  elle vient. Verifie : le seul autre `bottom` hors en-tete (fiche apprenant) est en haut d'une
  carte, donc legitime.

#### 10 aout 2026 (suite) — Referentiel des cours : garde-fous de suppression, compteur, refonte en 3 colonnes

**SUPPRESSIONS — l'ecran promettait l'inverse de ce que faisait la base.** Aucune cle n'etait en
RESTRICT : supprimer une UE emportait modules ET cours en CASCADE d'un clic ; supprimer un module
DETACHAIT ses cours (`SET NULL`), qui survivaient invisibles dans l'arbre mais toujours references.
Le message « Impossible de supprimer : des cours sont rattaches » etait **INATTEIGNABLE** (rien ne
pouvait lever 23503) et l'avertissement « tous les elements rattaches seront supprimes » etait **FAUX**
pour un module.
- **Migration `guard-referentiel-delete.sql`** (jouee) : les 3 cles passent en **RESTRICT** — un module
  ne part que vide, une UE que sans module NI cours (un cours pouvant pendre directement a l'UE,
  `module_id` etant nullable). La regle vit dans les CLES, donc elle vaut pour tout chemin d'ecriture,
  la suppression partant du navigateur. \+ declencheur refusant un cours qui sert un **gabarit de
  l'annee EN COURS** (chaine referentiel → gabarit → notes) ; les gabarits d'annees archivees ne
  bloquent pas, l'ecran **ANNONCE** que leur rattachement tombera.
  - **CONSEQUENCE de RESTRICT** : contrairement a un declencheur, il n'a pas de sortie de secours et
    refusera aussi une CASCADE venue d'en haut. Verifie : les 3 seules suppressions d'`etablissements`
    du code sont des ROLLBACKS de `createTenant`.
  - **Purge d'annee** : filet par **classe** ajoute — elle effacait les evaluations par periode, or
    `evaluations.period_id` est NULLABLE, une evaluation sans periode lui echappait definitivement.
- **`.select()` apres DELETE** : sans lui, une suppression refusee par la RLS n'ecrit rien et ne leve
  RIEN — l'ecran annoncait un succes sur un element toujours la.
- **Faux avertissement retire** : `schedule_slots.cours_id` n'a plus aucun chemin d'ecriture (seule la
  palette de matieres du Secondaire l'ecrivait, neutralisee ; `SlotFormModal` ecrit `null` en dur ;
  0 creneau sur 4 en base). Un avertissement a ce sujet ne pouvait jamais s'afficher.

**COMPTEUR DE GABARITS** (idee utilisateur) : pastille sur chaque cours, somme remontee sur les modules
et les UE — **une seule requete** pour la page, les sommes se calculant en memoire. Rien a zero. Ce
n'est pas qu'une statistique : **c'est l'indicateur de suppressibilite**, visible AVANT le clic.

**REFONTE EN TROIS COLONNES** (Unites · Modules · Cours), prototypee sur `/dashboard/cours/test` puis
basculee ; `CoursTree.tsx` supprime.
- L'arbre ne disait la hierarchie qu'a un retrait de quelques pixels, cachait les cours derriere deux
  depliages, et laissait 1 200 px de vide entre le nom et son chiffre.
- Colonne du milieu = modules **+ groupe « Cours sans module »** (la 3e reste homogene) ; **2 boutons**
  Module/Cours — avec un seul, une unite sans cours direct n'offrait AUCUN moyen d'en creer le premier.
- Colonne 3 = **une carte par module**. Sans module choisi elle montre TOUTE l'unite, sinon une seule
  carte : la presentation ne change pas, seule la quantite varie.
- **Glisser-deposer = REORDONNER SEULEMENT** (decision utilisateur), garanti **structurellement** — un
  contexte de tri par liste, donc rien ne peut passer d'une liste a l'autre. Poignee dediee (le corps
  sert a selectionner), capteur a 4 px. `order_index` renumerote sur tout le sous-ensemble.
- Recherche : filtre les **3** colonnes et surligne ; un module est garde s'il correspond ou si l'un de
  ses cours correspond ; la selection suit le premier resultat.
- **COULEUR ABANDONNEE apres MESURE** (skill `dataviz`) : le texte sur bande teintee tient a plus de
  9:1 dans les deux themes et l'opacite peut monter a **34 %** avec n'importe quelle couleur — la
  lisibilite n'etait donc pas le probleme. Le probleme etait la **DISTINCTION** : la palette de 15
  couleurs du projet **echoue** au validateur (violet↔bleu ΔE 1,3 en deuteranopie, orange↔ambre 9,6 en
  vision normale), et l'etendre au-dela de 5 teintes separables s'est revele impossible. Une regle
  « une couleur prise n'est plus reprise » aurait empeche le meme violet deux fois, pas deux violets
  voisins. **Une bordure et un en-tete ne connaissent pas ce plafond, et se lisent en noir et blanc.**
  - La couleur d'UE n'est **plus editable** : elle ne servait qu'a la palette de matieres du Secondaire
    (`isDndActive = false`). Colonne conservee en base.
- **`FloatButton` gagne `size="mini"`** : l'habillage `text-xs px-2.5 py-1` etait recopie a la main
  dans Reglements et la Feuille d'appel (6 occurrences, converties). **`size` et non `variant`** —
  c'est une TAILLE, sinon il faudrait `mini-submit`, `mini-secondary`, `mini-danger`…
- **`FormModal` gagne `footerSeparator`** : quand le pied porte un CHAMP (ici la Ref, a gauche des
  boutons), le filet coupait le formulaire en deux et les remplissages cumules ouvraient un trou de
  28 px.

#### 11 aout 2026 — PANNE : boucle sur /login, deux ecrivains pour un meme cookie

Signale par l'utilisateur, verrouille hors de sa production. **Resolu.**

- **Diagnostic par la base, pas par l'intuition** : `auth.sessions` montrait TROIS sessions creees
  pour `admin@bilaleducation.fr` en 31 secondes, **toutes en `aal1`** — le mot de passe passait, la
  2FA n'etait jamais atteinte. Navigation privee : tout fonctionne. Le coupable etait donc un cookie
  du navigateur, pas le code ni le compte.
  - **Piste ecartee en chemin** : `auth.audit_log_entries` est **entierement vide** dans cette
    configuration — mon « aucune tentative depuis 3 heures » ne valait rien. Verifier qu'une table
    de journal est ALIMENTEE avant d'en tirer une conclusion.
  - Verifie aussi : jetons `app_metadata.etablissement_id` **concordants** avec l'ecole, compte actif,
    facteur TOTP verifie. Rien du cote des donnees.
- **LA CAUSE** : `login/page.tsx` posait `app-session` **depuis le navigateur** — sans domaine, sans
  `HttpOnly`, 24 h — pendant que le middleware pose le meme nom **avec** `Domain=.bilaleducation.fr`,
  `HttpOnly`, 30 jours. Le navigateur en gardait **DEUX**, et `request.cookies.get()` rend celui que
  l'en-tete presente en premier — souvent le plus ancien, donc celui dont `lastActivity` a expire.
  Le middleware concluait a l'inactivite et renvoyait vers `/login`. A chaque tentative.
- **Deux correctifs** : (1) l'ecriture cote navigateur **disparait** — elle etait REDONDANTE, le
  middleware initialisant `loginTime`/`lastActivity` des le premier passage sur `/dashboard` quand le
  cookie est absent ; (2) les purges effacent les **DEUX variantes**, avec domaine et sans, sinon un
  navigateur deja dans cet etat reste bloque sans que personne ne devine qu'il faut vider ses cookies.
  - **`headers.append` et non `cookies.set`** : le magasin de `NextResponse` est indexe PAR NOM, poser
    deux fois le meme nom remplacerait le premier au lieu d'emettre deux en-tetes. Le navigateur, lui,
    distingue bien deux cookies de meme nom si leur domaine differe — c'est toute l'origine du probleme.
- **Le fichier portait deja l'avertissement** (« un cookie efface sans le domaine qui a servi a le
  poser n'est pas reconnu par le navigateur, qui le garde ») : la parade existait, elle ne couvrait
  simplement pas le cookie pose par la page elle-meme. **Regle : un cookie n'a qu'UN ecrivain.**

#### 11 aout 2026 — Calendrier des vacances (volet 1) et jours feries (volet 2)

- **Volet 1, les trois defauts** : la liste des periodes **sort de la zone de defilement** (elle etait
  sous la ligne de flottaison, il fallait descendre pour decouvrir qu'une periode se nomme) ;
  calendrier a **5 colonnes**, une annee de 10 mois tenant alors en 2 rangees ; et chaque periode dit
  **ce qu'elle recouvre** — « S48 a S49 · 2 semaines · 23 nov.-06 dec. ». Le regroupement des semaines
  contigues etait correct, mais on comptait 5 en haut et on lisait 2 en bas.
- **Volet 2, les feries** : colonne `jours_feries` (jsonb) jumelle de `vacations`, section de saisie
  sous les vacances, modale renommee **« Vacances et jours feries »**. Saisie **manuelle** : les feries
  civils se calculent, les fetes lunaires non — un calcul partiel serait pire que pas de calcul, il
  laisserait croire la liste complete. Une meme date **remplace** au lieu d'empiler deux libelles ;
  un ferie hors des bornes de l'annee est **signale sans etre refuse** (c'est presque toujours une
  faute de frappe, mais c'est a l'utilisateur de trancher).
  - **`hasChanges` etendu aux feries**, comparaison sur la liste TRIEE : sans cela, modifier
    uniquement les feries laissait « Valider » grise et la fonctionnalite paraissait cassee.
- **Volet 3 (branchement EDT / feuille d'appel / temps de presence) : FAIT le 13 aout** (voir plus bas).

#### 11 aout 2026 (soir) — REFONTE de la strategie de session

Apres **SIX correctifs en un mois** sur le meme mecanisme (12/07 double connexion,
13/07 duree du cookie 24 h → 30 j, 14/07 ajout d'`app-open`, 09/08 condition retiree en
urgence apres verrouillage, 11/08 matin deux ecrivains, 11/08 midi garde « auth fraiche »),
l'utilisateur a demande de **repenser la strategie** plutot que d'empiler.

**LE DEFAUT DE CONCEPTION** : on repondait a « cette session est-elle valable ? » avec une
horloge que NOUS maintenions, dans un cookie — un endroit qu'on ne controle pas (partage
entre sous-domaines, survivant aux changements de config, restaure par le navigateur,
duplique quand la portee change). Et la regle etait **FAIL-CLOSED** : cookie present et
perime ⇒ deconnexion. Or **un cookie perime et un cookie ETRANGER sont indistinguables**.
D'ou des verrouillages sans recours — chaque tentative repartait du meme etat.

**TROIS PRINCIPES**
1. **Une seule autorite pour l'identite** : la duree maximale (24 h) s'ancre sur
   `user.last_sign_in_at`, qui vient de Supabase et ne peut pas diverger de la session
   qu'il decrit. Le `loginTime` qu'on recopiait a disparu.
2. **Le traceur est CONSULTATIF** : il ne porte plus que `lastActivity` — la seule donnee
   que Supabase n'a pas — et sa duree de vie tombe de **30 jours a 1 h 20** (fenetre + marge).
   Il ne peut donc plus **mentir**, seulement **manquer** ; son absence se tranche avec l'age
   de la session.
3. **FAIL-OPEN** : dans le doute, on laisse entrer. Verrouiller un client dehors est plus
   grave que de le garder connecte une nuit.

**`app-open` RETIRE.** Troisieme etat a tenir coherent avec les deux autres, il ne servait
qu'a choisir le libelle d'un message et avait verrouille la production le 9 aout. Le motif se
deduit desormais de ce qu'on mesure. Son nom reste dans `proxy.ts` **pour purger** les
navigateurs qui en portent encore un — a supprimer quand le parc aura tourne.

**CONTREPARTIE ARBITREE PAR L'UTILISATEUR : inactivite 1 h → 20 MIN.** `app-open` protegeait
le poste PARTAGE (le secretariat ferme le navigateur, quelqu'un d'autre s'assoit). Sans lui,
seule l'inactivite couvre ce cas ; a 20 min la fenetre d'heritage devient marginale.
**Ce qui NE change pas** : connecte il y a 3 jours ⇒ reconnexion (24 h depuis
`last_sign_in_at`). Ce qui change : retour dans les 20 min apres fermeture du navigateur ⇒
on reste connecte, la ou `app-open` deconnectait.

**Les deux incidents du jour, causes distinctes, meme symptome**
- **Matin** : `login/page.tsx` posait `app-session` **depuis le navigateur** (sans domaine,
  sans HttpOnly, 24 h) pendant que le middleware posait le meme nom **avec** domaine, 30 j.
  Le navigateur en gardait DEUX ; `request.cookies.get()` rend celui que l'en-tete presente
  en premier — souvent le perime. Ecriture client supprimee (redondante), et les purges
  effacent desormais les **deux variantes** (`headers.append`, car le magasin de
  `NextResponse` est indexe par nom).
- **Apres-midi** : `/auth/totp-challenge` tournait sur « Chargement… » a l'infini —
  `listFactors()` sans `try/catch` : un rejet laissait `isReady` a false, sans message ni
  issue. Garde-fou en deux temps (catch + **delai de 10 s**, un catch seul ne voyant pas
  l'appel qui ne repond jamais) et bouton « Reessayer » en **rechargement dur**.

**CE QUI MANQUE ENCORE** : ce parcours n'a **aucun test automatise**. Les six defauts ont tous
ete trouves par l'utilisateur, en production. « connexion → 2FA → tableau de bord →
inactivite simulee → deconnexion » doit s'executer avant chaque deploiement — c'est le
prochain chantier de cette zone.

#### A CONSIGNER — DECONNEXION DE LA CONSOLE SUPER-ADMIN (10 aout)

Signale par l'utilisateur en fin de session. **Symptome non decrit, rien de verifie.**
Pistes relevees en lisant le code, a confirmer APRES avoir demande le symptome exact
(reste connecte ? boucle ? deux connexions necessaires ? deconnecte aussi l'ecole ?) :
- `SuperAdminSidebar.handleLogout` fait `router.push('/superadmin/login')`, navigation
  **souple**. Cote ecole, le correctif du 12/07 reposait sur une navigation **dure** ET
  sur la purge du cookie httpOnly `app-session` par le middleware **sur `/login`** — purge
  qui **ne couvre pas** `/superadmin/login`. C'est le montage exact qui produisait le bug
  de « double connexion ».
- Le cookie de session porte le **domaine entier** (note du 7 aout) : se deconnecter de la
  console pourrait deconnecter les ecoles, et reciproquement.
- `useInactivityLogout` s'applique aussi a la console, sans motif passe a l'ecran de
  connexion (donc sans message d'explication).

#### 10 aout 2026 (fin) — LENTEUR RESSENTIE : les fonctions etaient sur un autre CONTINENT

Chantier ouvert sur une intuition (« des fois le site est moins performant »), **resolu par la
mesure** — et la mesure a invalide les trois suspects que j'avais consignes.

**CE QUE L'AUDIT A ELIMINE, avant toute correction**
- **La base n'est pas lente, elle est AU REPOS.** `pg_stat_statements` (actif sur le projet) :
  les 15 requetes les plus lentes sont **toutes** de l'infrastructure Supabase — introspection
  du catalogue (258 ms x 315 appels : Studio + rechargement du cache PostgREST), sauvegardes,
  maintenance. **Aucune requete applicative n'y figure** ; les notres tournent a **0,09-0,18 ms**
  sur ~51 000 appels.
- **Les index ne servaient a rien** : la base entiere compte **329 lignes**. J'allais proposer
  `school_years(is_current)` et `parent_class_enrollments(class_id)` — reellement manquants, mais
  Postgres balaie 45 lignes plus vite qu'il ne consulte un index. **A noter pour le jour ou les
  volumes monteront, pas maintenant.**

**LA CAUSE, mesuree depuis Vercel** (route de diagnostic temporaire, deployee puis supprimee) :
`region_vercel = iad1` (**Virginie**) alors que le projet Supabase est en **AWS Europe**
(IPv6 `2a05:d018:…`, 34 ms de connexion TCP depuis la France). **Chaque `await` traversait
l'Atlantique** : aller-retour nu **139 ms**, sequence du layout **1021 ms** d'attente pure.
- **Piege du diagnostic** : les fichiers statiques arrivaient vite (`X-Vercel-Id: cdg1::`, la
  BORDURE est mondiale) pendant que chaque requete de page partait en Virginie — c'est la
  FONCTION qui compte, et son defaut Vercel est `iad1`. Le depot n'avait aucun `vercel.json`.
- **Correctif** : region des fonctions epinglee a **`cdg1`** (Vercel → Settings → Functions), puis
  **versionnee dans `vercel.json`** — un reglage de tableau de bord est invisible du depot, absent
  de l'historique, et perdu si le projet est recree.

**RESULTAT MESURE** : aller-retour **139 → 60 ms**, sequence du layout **1021 → 290 ms**,
`/login` a chaud **362 → 140 ms**. **Aucune ligne de code applicatif** dans ce gain.

**CE QUE LES NOUVEAUX CHIFFRES ONT REVELE** (invisible tant que tout coutait 139 ms)
- **`getCachedEtablissement` coutait PLUS CHER que la requete qu'il evitait** : 100 ms de cache
  contre 60 ms en direct. Le cache de donnees Vercel est lui-meme un appel reseau. Converti en
  fonction ordinaire **memoisee par requete** (`cache()` de React — elle est appelee par le layout
  racine, celui du tableau de bord ET le manifeste). Meme raisonnement que `getCurrentYear` le
  4 aout. Le `revalidateEtablissement`/`updateTag` devenu vestige est **supprime** : un tag qui
  n'invalide plus rien laisse croire a un cache inexistant.
- **`getCachedProfile` est a l'equilibre** (57 ms caches contre 60 ms en direct) : gain nul, mais
  il porte une **peremption sans invalidation fiable**. Laisse en place, a arbitrer.
- **`auth.getUser()` est desormais le poste le plus lourd** (155 ms, > 2,5 aller-retours) : il
  interroge le serveur d'authentification et non la base, et **le middleware en fait un de son
  cote sur la meme requete**. Prochain levier si le besoin revient.

**AUTRES CORRECTIONS DU LAYOUT** (~130 ms)
- Les **3 dernieres lectures passent en parallele** : elles ne dependent que du profil, deja connu,
  et n'avaient aucune raison de s'attendre.
- Le **lookup `parents` est reserve au role `parent`** : la question « es-tu un parent ? » etait
  posee a tout le monde, chaque directeur ou enseignant payant un aller-retour complet pour
  s'entendre repondre non. **La garde porte sur le ROLE, pas sur la suspension des comptes parents
  en V1** — rien a defaire le jour de leur reactivation.
  - Dette relevee sans etre traitee : la requete ne teste que `user_id`, alors que la table porte
    aussi `tutor1_user_id` / `tutor2_user_id` (tous deux indexes).

**RAPPEL DE METHODE, valide par les faits** : le layout **n'est PAS re-execute** a chaque page —
Next ne re-rend que le segment qui change. Ses requetes ne pesent donc qu'au **chargement a froid**
et apres un F5, ce qui correspond exactement au symptome decrit (« des fois »).

#### 13 aout 2026 — Vacances et feries : volet 3, le branchement (consigne le 16 septembre)

Fait le 13 aout (commits `ecce5a5`, `ef21132`) et **jamais consigne** : la seance s'est terminee sur
le build Vercel casse par les polices. Retrouve le 16 septembre en verifiant le point 3 du plan.

- **`src/lib/school-year/jours-fermes.ts`** — source UNIQUE de « ce jour est-il ferme, et pourquoi ».
  Seul l'EDT savait lire les vacances, avec sa propre boucle ; la recopier deux fois de plus, c'est
  le motif du calcul comptable divergent dans trois sous-menus de Financements. Dates en `AAAA-MM-JJ`
  (comparaison lexicographique exacte, aucun `Date` donc aucun fuseau).
- **Les FERIES priment sur les vacances** dans le motif affiche : un 1er novembre pendant la
  Toussaint dit « Jour férié · Toussaint », pas « Vacances ». `label` rend `null` quand rien n'est
  saisi — le repli d'affichage appartient a l'ecran, sinon « Vacances · Vacances » (`ef21132`).
- **EDT** : `getVacationLabel` passe par la source unique et gagne les feries — jour grise, **depot
  bloque**, libelle affiche. **Feuille d'appel** (eleves ET adultes) : la modale de saisie signale
  le motif a cote de la date. **Temps de presence** : banniere en tete de la modale.
- **AVERTIR SANS INTERDIRE, choix delibere** sur l'appel et le temps de presence : une revision
  pendant les vacances, un rattrapage ou une permanence un jour ferie existent. Bloquer priverait
  l'ecole d'un cas reel sans contournement ; un avertissement ignore ne coute rien. Seul l'EDT
  bloque : un creneau recurrent pose sur un jour ferme se reproduirait chaque semaine. Le passage au
  blocage tient en une condition par ecran si l'usage montre l'inverse.

#### 14 aout 2026 — Onglet Assiduite (fiche enseignant) + les polices quittent le reseau

- **Onglet Assiduite** (`TeacherAttendance.tsx`, 3e onglet de la fiche, **lecture seule**) : synthese
  de l'annee (heures assurees · absences + duree manquee · remplacements assures), tableau des
  **absences** avec le remplacant de chaque creneau (« Non remplace » en rouge : un creneau manque
  sans personne pour le tenir, c'est une classe sans adulte), tableau des **remplacements assures**
  pour un collegue. Il ne saisit rien — le temps de presence a son module, avec ses gardes ; un
  second chemin d'ecriture sur la meme table serait deux ecrans a tenir coherents.
  - **Resolution cote SERVEUR** (`teachers/[id]/page.tsx`) : **une** requete
    `.or(profile_id.eq.X,replaced_profile_id.eq.X)` couvre les deux faces (ses saisies, et ce que
    d'autres ont fait POUR lui). Le navigateur ne recoit pas la table des saisies pour en tirer
    trois chiffres.
  - **Le lien absence ↔ remplacement est le CRENEAU** (meme date, memes horaires,
    `replaced_profile_id`) : **aucune cle etrangere ne les relie**, c'est ainsi que `TimeEntryModal`
    les ecrit. Verifie dans le code d'ecriture, pas deduit.
  - `entry_type` porte le **CODE** de l'etablissement depuis `remove-entry-type-check-constraint` :
    l'absence se reconnait par `is_absence` du type, jamais en dur.
  - **Aucune garde de role** : la RLS de `staff_time_entries` decide seule (encadrement tout,
    enseignant ses propres lignes donc sa propre fiche). Une garde ici ferait doublon avec la base
    et finirait par diverger d'elle.
  - **`fmtDuration` et `findPresenceType` extraits** dans `src/lib/temps-presence/format.ts` a leur
    **2e usage** (motif de `TruncatedText`). Recopier une duree, c'est ce qui a produit le calcul
    comptable divergent dans 3 sous-menus de Financements.
  - **Accord au pluriel** : « 0 remplacement **assure** » — en francais ZERO reste au **singulier**,
    le seuil est `> 1` et jamais `!== 1` ; et « manquee » s'accorde avec les **heures**, pas avec le
    nombre d'absences (une seule absence peut peser trois heures). Faute vue par l'utilisateur.
  - Calcul confronte aux **11 saisies reelles** de l'annee (script service-role jetable, supprime).
  - **Bande « Heures assurees par mois »** au-dessus des absences : une cellule par mois, barre
    proportionnelle au mois le plus charge (echelle relative — un maximum theorique serait arbitraire
    et ecraserait le releve de qui travaille peu). **Pas de Recharts** : la bibliotheque n'est chargee
    que sur les statistiques de reglements, l'importer ici alourdirait la fiche pour treize barres.
    Grille `auto-fill` : la meme bande tient sur une fiche large comme dans une colonne etroite.
    - **Les mois sont ENGENDRES depuis `start_date`/`end_date`**, jamais supposes : l'annee en cours
      court du 01/07/2026 au 04/07/2027, soit **TREIZE** mois. Ecrire « septembre a juin » serait la
      faute du 17 juillet (`${label.split('-')[0]}-08-01`). Arithmetique de nombres, aucun `Date`.
  - **Encadre « Mon temps de presence » sur Mon compte** : c'est le SEUL endroit ou l'interesse voit
    ses heures — l'entree « Enseignants » de la barre laterale est reservee a admin/direction/
    secretaire, un enseignant n'atteint donc **jamais** sa propre fiche.
    - **Meme composant, meme resolveur** (`src/lib/temps-presence/assiduite.ts`, `chargerAssiduite`) :
      les deux ecrans affichent les memes chiffres par CONSTRUCTION, pas par vigilance. Le resolveur
      est SERVEUR ; verifie qu'il ne part pas dans le bundle navigateur (l'import de type est efface).
    - Affiche pour tout **role pointable** (direction/comptable/secretaire/resp. pedago/enseignant) —
      copie de l'exclusion du module Temps de presence : ni parent, ni super_admin, ni **admin**
      (il gere le suivi sans y pointer ses heures). Le serveur n'envoie rien aux autres.
    - Mode **`dense`** : le bloc ne dessine plus ses propres encadres (l'appelant l'enveloppe dans un
      seul) et les 3 cartes stat deviennent une ligne de chiffres — des cartes dans une carte se
      lisent comme un defaut de mise en page.
    - **Page sans barre de defilement** (demande utilisateur) : **2 colonnes** (formulaires etroits a
      gauche, releve a droite) et encadres resserres `p-4 space-y-3` → `p-3 space-y-2.5`, **carte 2FA
      comprise** — elle vit dans son propre fichier et serait restee seule en `p-4`.
    - Tables **bornees en hauteur** (`max-h` + `.list-scroll` + en-tete collant) et non figees : une
      hauteur fixe laisserait un encadre a moitie vide pour deux lignes.
  - **Largeur FIXE (48rem) et non `w-fit`** : la largeur suivait le contenu le plus large, donc le
    TABLEAU DES ABSENCES — un enseignant qui en avait une voyait 8 mois par ligne, un enseignant sans
    absence 6. La meme fiche changeait de forme selon la personne. Cellule de mois portee a 5rem pour
    retomber sur 8 mois par ligne ; la regle reste en `auto-fill` (et non en nombre fixe de colonnes),
    la bande devant se replier dans la colonne etroite de Mon compte.

#### 15 aout 2026 — MOT DE PASSE OUBLIE : casse pour tout compte avec 2FA

Signale par l'utilisateur, capture a l'appui : l'ecran « Nouveau mot de passe » refusait
l'enregistrement avec un message **en anglais** —
`AAL2 session is required to update email or password when MFA is enabled`.

- **CE N'ETAIT PAS UN BOGUE DE SUPABASE, mais un trou dans NOTRE parcours.** Un compte protege par
  2FA a deux niveaux de session : **AAL1** (mot de passe seul) et **AAL2** (mot de passe + code
  TOTP). Supabase **exige AAL2** pour changer un mot de passe ou un email. Or `verifyOtp` sur un lien
  de recuperation ouvre une session **AAL1**, et `confirmerLien` redirigeait **directement** vers
  l'ecran de mot de passe : la session n'atteignait jamais AAL2.
  - **Le refus est JUSTE** : sans lui, qui intercepte un lien de recuperation reprend un compte sans
    jamais voir son second facteur — la 2FA ne servirait plus a rien. Le lien prouve l'acces a la
    boite mail, rien de plus.
- **Correctif** : apres `verifyOtp`, si le compte a un facteur TOTP **verifie**, on redirige vers
  `/auth/totp-challenge?next=…` (l'ecran acceptait deja une destination, avec sa garde contre la
  redirection ouverte). Le code saisi, la session passe en AAL2 et l'enregistrement aboutit.
  - **`listFactors()` et non `getAuthenticatorAssuranceLevel()`** : le raccourci deduit son
    `nextLevel` des facteurs portes par la session LOCALE, qui peuvent manquer sur une session tout
    juste ouverte par `verifyOtp` — il aurait repondu `aal1`, on n'aurait pas redirige, et le defaut
    serait reste **EN SILENCE**. `listFactors()` interroge le serveur. Un aller-retour vaut mieux
    qu'un correctif qui n'agit pas.
  - **Verifie** que le middleware laisse passer `/auth/*` aux DEUX endroits ou il redirige un
    utilisateur connecte : sans quoi le retour sur `/auth/reset-password` aurait file au tableau de
    bord et la chaine aurait boucle.
- **`src/lib/auth/password-error.ts`** : les refus de `auth.updateUser()` sont traduits, au 2e usage
  (ecran de reinitialisation + Mon compte, qui avait sa propre correspondance en ligne). Rapprochement
  sur un **FRAGMENT** du message et non sur son texte entier — Supabase reformule sans prevenir, et une
  egalite stricte se romprait en silence. Repli **generique** : reafficher l'anglais « au cas ou »
  ferait revenir le defaut. Le message d'origine part au journal du navigateur.
  - **Regle** : aucun message d'erreur de fournisseur ne doit atteindre l'utilisateur, a plus forte
    raison sur un parcours de recuperation ou il est deja en difficulte.
- **Etat reel constate** (script service-role jetable) : **3 comptes sur 9** ont un facteur TOTP
  verifie — ALLOUCHE (direction), SUPPORT Administrateur, SUPPORT Technique. Les 6 autres n'en ont
  aucun et n'etaient donc pas touches. **Le defaut devenait total** des la generalisation de la 2FA,
  prevue au plan de mise en production.
  - **PIEGE DE MESURE** : `auth.admin.listUsers()` **ne renseigne PAS `factors`** — mon premier
    releve annoncait « aucun facteur » pour les 9 comptes, ce qui contredisait la memoire du projet.
    C'est `getUserById()` qui les porte. Verifier une contradiction plutot que la publier.
- **Consequence assumee** : qui perd son mot de passe ET son telephone ne se recupere plus seul ; il
  faut un administrateur (Utilisateurs → fiche → reinitialiser la 2FA). C'est le comportement correct
  d'une 2FA, l'alternative serait une porte derobee par email.

- **`next/font/google` ABANDONNE — les polices vivent dans le depot** (`src/app/fonts/`,
  `next/font/local`). **Deux builds Vercel casses en deux jours** sur le meme message :
  `inter_xxx.module.css: Can't resolve '@vercel/turbopack-next/internal/font/google/font'`.
  - **Le message est TROMPEUR** : il se lit comme un import casse, et le 13 aout il m'a fait
    chercher une faute de casse dans mon propre commit pendant que la cause etait ailleurs. Next
    **telecharge la police PENDANT le build** ; quand l'appel echoue, il laisse derriere lui un CSS
    genere qui pointe vers un module interne desormais introuvable.
  - **Le 13 aout la panne a ete jugee « transitoire » et laissee telle quelle.** Elle est revenue le
    14. C'est la vraie lecon : un mode de panne qui depend du reseau ne se constate pas, il se
    supprime.
  - Inter et Noto Sans Arabic sont **VARIABLES** : `font-weight: 400 700` tient dans **un seul
    fichier** par police (48 Ko + 166 Ko), la ou il en aurait fallu quatre en graisses fixes.
    Sous-ensembles **latin** et **arabe** seuls, identiques a ce qui etait declare.
  - **`unicode-range` conserve tel que Google le declarait** : sans lui, le navigateur telechargerait
    la police arabe sur des pages qui n'affichent pas un seul caractere arabe.
  - **A NE PAS CONFONDRE avec `public/fonts/NotoSansArabic-*.ttf`**, qui sert au PDF bilingue : jsPDF
    a besoin d'un TTF recuperable par URL A L'EXECUTION, les woff2 sont empreintes et servis par
    Next. Les deux coexistent a dessein.
  - **Verifie sur le CSS EMIS** et non sur la source (piege du pont sombre) : `@font-face` pointe vers
    le fichier local empreinte, `unicode-range` et `font-weight: 400 700` presents, metriques de repli
    inchangees, et **zero occurrence** de `turbopack-next/internal/font` dans `.next/static`.
  - **Regle** : aucune dependance reseau au moment du build. Le depot porte ce dont il a besoin.


#### 16 aout 2026 — Ver npm : pas touches. Mais l'audit a revele un XSS STOCKE chez nous

Demande de l'utilisateur apres avoir eu vent du ver npm. **Le vrai resultat n'est pas celui qu'on
cherchait** : nous etions indemnes, et c'est le controle de routine fait dans la foulee qui a
decouvert une faille ouverte depuis cinq semaines.

**LE VER (4 aout 2026) — NON IMPACTES, verifie sur l'arbre installe**
- Compte GitHub du mainteneur de **keyv** compromis ; ver voleur d'identifiants (*Shai-Hulud* /
  *ChainDrop*) publie sur **444 paquets, 2 234 versions**. Marqueurs : `setup.mjs`,
  `Math_Symbol.js`, et `"preinstall": "node setup.mjs"`.
- Nous avons bien 3 paquets de la famille, tires par ESLint — mais en versions **anterieures** aux
  versions empoisonnees (keyv 4.5.4 vs 6.0.0, flat-cache 4.0.1 vs 6.1.24, file-entry-cache 8.0.0 vs
  11.1.6), et toutes en **dependances de developpement**.
- **Verifie sur `node_modules`, pas sur une liste d'avis** : aucun `setup.mjs`, aucun
  `Math_Symbol.js`, **aucun hook `preinstall`** (5 scripts d'installation, tous legitimes et anciens).
- L'attaquant deposait aussi des **hooks VS Code et Claude Code** dans les depots, executables a la
  simple ouverture d'un projet **sans `npm install`** : verifie que `.claude/settings.json` (permissions
  seules), `settings.local.json` et `.vscode/settings.json` n'en portent aucun.
- **Ce qui nous a protege est STRUCTUREL** : le lockfile epingle les versions avec leur empreinte, le
  build tourne en `npm ci`, et **npm interdit de republier une version existante** — une version
  ancienne deja epinglee ne peut pas etre empoisonnee retroactivement. Meme logique que les polices
  versionnees la veille : ce qui est fige dans le depot ne depend plus de l'exterieur.

**XSS STOCKE (`sanitize.ts`) — REEL, ouvert depuis le 9 juillet**
- L'`ALLOWED_URI_REGEXP` avait ete **recopiee a la main** depuis DOMPurify, et **deux caracteres
  manquaient** a sa classe negative — le tiret et surtout les **DEUX-POINTS** :
  - nous : `[a-z+.]+(?:[^a-z+.]|$)` → « javascript » puis « : » **passent**
  - defaut : `[a-z+.\-]+(?:[^a-z+.\-:]|$)` → les deux-points sont **exclus**
- Consequence **mesuree** : `javascript:alert(1)` ET `data:text/html,<script>` **survivaient** a la
  sanitisation. Le HTML sanitise est rendu en `dangerouslySetInnerHTML` a **6 endroits** (cahier de
  texte, communications parents/staff, notifications) → un enseignant pouvait placer un lien
  executable dans un devoir, declenche dans la session de qui l'ouvre, **direction comprise**.
- Cette expression n'apportait **RIEN** que le defaut n'ait deja (`cid:` y figure, et il accepte en
  plus `sms:`) : elle ne faisait qu'affaiblir. **Retiree**, pas corrigee.
- **REGLE** : ne jamais recopier une expression de securite d'une bibliotheque. Si un protocole
  manque, l'ajouter explicitement — jamais retranscrire le defaut.
- **Non regression prouvee** : 9 charges bloquees (script, onerror, `javascript:` y compris en casse
  melangee, `data:text/html`, svg onload, iframe, form) ET 5 contenus legitimes intacts (liens https,
  mailto, tel, tableaux, mise en forme). Le fichier n'avait pas bouge depuis le 9 juillet — le defaut
  etait **anterieur a la montee**, pas cause par elle.

**16 CVE CORRIGEES** (`npm audit` : 16 → **0**)
- 15 dans les plages existantes (`package.json` **inchange**), dont **jspdf 4.2.0 → 4.2.1**
  (critique : injection d'objet PDF), **next 16.2.10 → 16.3.1** (contournement de middleware),
  **dompurify 3.3.3 → 3.4.14**, postcss, sharp, undici, ws, nanoid, minimatch, js-yaml.
- **nodemailer 8.0.11 → 9.0.5 (MAJEURE)**. Avis : l'option `raw` contourne
  `disableFileAccess`/`disableUrlAccess`. **Vecteur inatteignable chez nous** (aucun `raw`, PJ en
  `Buffer` et jamais par `path`/`href`), mais montee faite quand meme : l'unique rupture de la 9.0
  est la validation TLS du **contenu distant** (PJ par URL, OAuth2, proxy) — nous n'utilisons aucun
  des trois.
  - **Teste FONCTIONNELLEMENT et pas seulement compile** : serveur SMTP minimal local + envoi reel
    avec nos options exactes (pool, `maxConnections`, cadencement, auth). `verify()`, `sendMail()`,
    en-tetes `From`/`Reply-To`, corps HTML et piece jointe : tout passe. Monter le mailer sans
    eprouver un envoi, juste avant le chantier messagerie, n'aurait rien prouve.

#### 16 aout 2026 (suite) — DOUBLONS apprenants et parents (lot 1 du chantier import)

Les enseignants avaient recu le traitement complet le 3 aout ; apprenants et parents etaient restes
au motif d'origine — un controle **cote navigateur seul**, et **a moitie faux**.

**CE QUI ETAIT CASSE**
- `.ilike('last_name', …)` ignore la casse mais **PAS les accents**, alors que le prenom, lui, etait
  normalise : « BÉRRA Leila » et « BERRA Leila » n'etaient meme pas rapproches.
- **Parents : controle CLOISONNE PAR RANG** — le tuteur 1 n'etait compare qu'aux tuteurs 1, le
  tuteur 2 qu'aux tuteurs 2. La meme personne pouvait etre tuteur 1 du foyer A **et** tuteur 2 du
  foyer B sans un mot, et rien n'empechait de la saisir **aux deux rangs du meme foyer**.
- Les deux ecrans avaient chacun leur **copie locale** de `normalizeNom`, au lieu du helper partage.

**ARBITRAGES (utilisateur, 16 aout)**
1. **Apprenants : cle = etablissement + nom + prenom + DATE DE NAISSANCE.** Les enseignants sont
   contraints sur nom+prenom seuls ; a 200-300 eleves d'une meme communaute, deux cousins
   « ABBASSI Adam » sont un cas ordinaire. La date les distingue. **Verifie : `date_of_birth` est
   `NOT NULL` en base** — donc aucune echappatoire par le vide (PostgreSQL considere deux NULL
   comme distincts, une colonne nullable aurait laisse passer deux eleves sans date).
2. **Parents : une personne n'apparait qu'UNE fois par etablissement**, tous foyers et tous rangs
   confondus. **Consequences assumees** : deux familles homonymes sans lien ne peuvent coexister ;
   un parent remarie present dans deux foyers est refuse.
3. Refus **dur** des deux cotes.
4. Egalite **stricte** apres normalisation pour la contrainte ; l'approximation (translitterations
   « Mohamed / Mohammed ») restera un avertissement d'ecran, jamais une regle de base.

**MIGRATIONS (jouees, eprouvees sur 13 cas)**
- `add-students-unique-identity.sql` : index unique `(etablissement, norm_name(nom), norm_name(prenom),
  date_of_birth)`.
- `guard-parents-unique-tutor.sql` : **declencheur**, car **aucun index ne sait exprimer la regle** —
  un index unique compare une colonne A ELLE-MEME d'une ligne a l'autre, jamais « t1 de A = t2 de B »
  ni « t1 = t2 de la meme ligne ». `SECURITY DEFINER` : sans elevation, les requetes du declencheur
  subissent la RLS de l'appelant et un foyer masque rendrait la garde aveugle.
- Les deux **refusent de s'appliquer** si des doublons existent deja, en les NOMMANT.
- **Eprouvees dans une transaction ANNULEE** contre la vraie base (client `pg` installe HORS du
  depot, pour ne toucher ni `package.json` ni le lockfile) : 45 apprenants et 31 foyers avant,
  autant apres.

**DEUX FAUTES RATTRAPEES AVANT LIVRAISON**
- Le controle prealable groupait sur la cle normalisee **ET** sur les colonnes brutes : « BÉRRA » et
  « BERRA » tombaient dans deux groupes distincts, donc le controle laissait passer exactement les
  doublons qu'il cherche. Corrige par `max()` pour l'affichage.
- Un `string_agg` sur un `GROUP BY` sans sous-requete : il aurait rendu une chaine PAR groupe, et
  `INTO` aurait leve.
- **Et un FAUX SUCCES de mon premier essai** : les 4 insertions d'eleves echouaient sur une contrainte
  `gender` sans rapport (`'M'` au lieu de `'male'`), et deux s'affichaient « ok » parce que j'attendais
  un echec. Le test verifie desormais que le refus vient bien **de notre regle**. Meme piege que le
  7 aout : eprouver la garde sur le cas qui peut REELLEMENT echouer.

**APPLICATIF**
- **`src/lib/doublons.ts`** : `messageDoublon()` **ne reimplemente aucune regle**, il TRADUIT. Le
  rapprochement se fait sur le **nom de la contrainte**, jamais sur le texte anglais de PostgreSQL
  (qui change avec les versions). Le message du **declencheur des tuteurs passe TEL QUEL** : il est
  deja en francais et **nomme le foyer en conflit**, ce qui est justement ce qui permet d'agir.
  Rend `null` quand ce n'est pas un doublon — l'appelant ne doit pas annoncer un doublon sur une
  panne de reseau.
- **Apprenants** : requete filtree sur la **date** (critere exact) puis comparaison des noms par
  `sameName`. **Defaut evite de justesse** : le `catch` attribuait TOUT 23505 au numero d'eleve —
  avec le nouvel index, un doublon d'identite aurait affiche « ce numero est deja utilise ».
- **Parents** : le controle client cloisonne est **supprime** (fausse assurance) ; les server actions
  font remonter le message du declencheur au lieu de l'avaler dans un « Erreur lors de la creation ».
- **Piege paye** : la suppression du bloc client a emporte le calcul de `t1Phone`/`t2Phone` qui le
  suivait — rattrape par le type-check, pas par la relecture.

**Reste du chantier** : lot 2 (lecture du fichier et rapprochement), lot 3 (fonction en base
`import_foyer`, ecriture atomique), lot 4 (ecran d'import). Format arrete : **`.xlsx`**, gabarit
livre dans le depot, dependance **`read-excel-file`** (seule des quatre bibliotheques Excel encore
maintenue, et en LECTURE seule). Ecran reserve **admin/direction** — la secretaire n'importe pas.

#### 16 aout 2026 (fin) — Import en masse : lots 2 et 3, gabarit, situation familiale

**LOT 2 — lecture et rapprochement** (`src/lib/import/`, aucun ecran)
- `colonnes.ts` : catalogue UNIQUE des 23 colonnes + normaliseurs. Il sert au gabarit, a la lecture et
  (bientot) au tableau de l'ecran. Les valeurs sont reformatees COMME A LA SAISIE MANUELLE.
  L'indicatif pays est reconnu d'apres `COUNTRY_CODES`, la liste du selecteur des formulaires —
  ajouter un pays au selecteur le rend importable du meme coup. « 00 » traduit en « + », indicatifs
  essayes du plus LONG au plus court (sans quoi `+20` masquerait `+212` et `+213`).
- `lire-fichier.ts` : `analyserLignes()` est PURE (eprouvable sans fichier), `lireFichierXlsx()` est
  une coquille de 3 lignes. **API de read-excel-file v9 VERIFIEE** : aucun point d'entree racine
  (seulement `/browser`, `/node`, `/universal`, `/web-worker`), et `readXlsxFile` rend un tableau de
  **FEUILLES** — c'est `readSheet` qu'il faut. Le nom n'a pas change entre les versions.
- `rapprocher.ts` : regroupe PAR FOYER avant tout controle (sinon une fratrie de trois voit ses deux
  dernieres lignes refusees comme doublons de tuteur), puis determine une **ACTION** et non un verdict
  de validite — en aout, « existe deja » est le cas NORMAL.
- **DEUX DEFAUTS TROUVES PAR L'EPREUVE** : (1) un fichier contenant exactement la valeur de la base
  ressortait « a mettre a jour », le seed stockant « 06 14 05 06 07 » quand le normaliseur produit
  « +33614050607 » — reimporter un fichier inchange aurait propose de modifier les 200 foyers ; la
  comparaison se fait desormais sur la MEME normalisation des deux cotes. (2) Une cellule illisible
  produisait DEUX messages (« Date inexistante » puis « est obligatoire »).
- `scripts/verifier-import.mts` rejoue 7 cas contre les vraies donnees, en lecture seule.

**GABARIT** (`public/gabarit-import-apprenants.xlsx`, engendre par `scripts/generer-gabarit-import.mts`)
- **Engendre depuis `COLONNES`**, jamais ecrit a la main. **Aucune bibliotheque d'ecriture** : un
  `.xlsx` est un zip de XML, et les deux bibliotheques Excel les plus connues sont a l'abandon
  (xlsx mars 2022, exceljs octobre 2023).
- Ordre **tuteur 1, tuteur 2, foyer, enfant** (demande utilisateur) ; les obligatoires portent
  **« (obligatoire) »** dans l'en-tete. **Le marqueur n'entre PAS dans l'identite de la colonne** :
  `normaliserCle` retire la parenthese finale, sinon un fichier ou quelqu'un l'a efface deviendrait
  illisible.
- **AUCUNE ligne d'exemple** : un exemple oublie serait importe comme une vraie famille.
- **Listes deroulantes** (validation OOXML) sur les 3 colonnes a liste fermee — Lien x2, Situation,
  Genre. `dataValidations` se place APRES `sheetData`, ordre impose par le schema. Chaque libelle
  propose est verifie acceptable par notre normaliseur.

**SITUATION FAMILIALE — QUATRE tables divergentes** (`src/lib/parents/situation-familiale.ts`)
- Le select disait « Marié(e)s », l'affichage « Mariés », la liste « Monoparental », et **Financements
  avait des CLES QUI N'EXISTENT PAS** (`concubinage`, `célibataire`, `veuf`) sans `union_libre` ni
  `veuf_veuve` ni `monoparental` → un foyer en union libre s'affichait **« union_libre »**, tiret bas
  compris. Une valeur inconnue rend desormais une chaine VIDE : montrer un identifiant de base a
  l'utilisateur est pire que ne rien montrer.

**LOT 3 — `import_foyer()`** (migration `add-import-foyer-function.sql`)
- Ecrit le foyer ET ses enfants **d'un seul tenant** : PostgREST n'a pas de transaction
  multi-requetes, et un foyer a moitie ecrit serait irrattrapable au rejeu (la garde d'unicite des
  tuteurs mordrait).
- **SECURITY INVOKER, delibere** : la RLS s'applique et le declencheur d'audit capte `auth.uid()`.
  Une fonction elevee ecrirait 200 apprenants sans qu'aucun journal ne dise QUI.
- Colonnes **enumerees une par une**, jamais de SQL dynamique. `coalesce(nouveau, ancien)` : une cle
  absente n'efface rien. Les champs d'IDENTITE ne sont jamais mis a jour.
- **Limite de licence** (`max_students`) verifiee : la creation manuelle la controle, un import qui
  l'ignorerait permettrait de depasser l'abonnement par un simple fichier.
- Numerotation sous **verrou consultatif par etablissement**, et le maximum est lu comme un NOMBRE —
  l'ecran de creation manuelle trie les numeros comme des CHAINES, ce qui ferait repartir la
  numerotation en arriere au 1000e apprenant d'une meme annee.
- **Eprouvee sur 10 cas sous identite reelle** (direction et enseignant), en transaction annulee, dont
  l'ATOMICITE : une date impossible sur le 2e enfant ne laisse ni foyer ni enfant.
- **Piege reproduit dans mon propre test** : `toISOString()` sur une date rendue par `pg` affichait la
  veille. Le stockage etait juste, l'affichage faux — verifie par `to_char` cote serveur.

#### 16 aout 2026 (fin, suite) — Import : lot 4, et une longue passe d'ergonomie

**LOT 4 — l'ecran** (`Vie scolaire → Importation`, admin/direction, garde sur la PAGE).
Fichier lu DANS LE NAVIGATEUR, rapprochement cote client pour que la correction d'une cellule soit
revalidee **instantanement**. Un foyer a la fois cote serveur : un echec sur la famille n°137 ne doit
pas annuler les 136 precedentes.

**CE QUE LES ESSAIS DE L'UTILISATEUR ONT TROUVE** (aucun n'aurait ete vu en relisant le code) :
- **Un foyer cree SANS son email obligatoire.** Reproduit par le journal d'audit, qui garde une copie
  de ce qui a ete ecrit. La case est grisee quand le foyer est bloque, mais **cocher est un INSTANT** :
  on coche pendant que c'est valide, on vide l'email ensuite, la case reste cochee. Trois niveaux
  existaient, **un seul tenait** — et c'etait le seul contournable : le formulaire (navigateur),
  `CreateParentSchema` qui declarait l'email `.optional()`, et la colonne nullable en base. Corrige
  aux trois, plus la revalidation de la selection a l'enregistrement.
- **`+3333630752443`** : la premiere version prefixait « +33 » a tout numero sans indicatif explicite.
  Or « 33630752443 » est AMBIGU — deviner sur une donnee ambigue fabrique une erreur silencieuse. On
  refuse desormais en disant les deux formes acceptees.
- **Excel refuse un « + » en tete de cellule** (il y voit une formule) et mange les zeros de tete :
  les deux formes internationales que notre lecteur accepte etaient precisement celles qu'Excel
  detruisait. Les 4 colonnes telephone/code postal passent en **format texte** (`numFmtId 49`) ;
  le gabarit gagne une feuille de styles, avec `cellStyles` qu'Excel reclame en pratique.
- **Corriger le prenom d'un enfant existant en creait un second.** Conforme a la regle (l'identite est
  nom+prenom+naissance, l'import cree sans jamais renommer) mais silencieux. Un **avertissement** nomme
  desormais l'apprenant proche — meme foyer, meme nom, meme date. Avertissement et non blocage : des
  jumeaux portent legitimement deux prenoms.
- **Normalisation NON IDEMPOTENTE** : « Masculin » donne « male », et « male » n'etait pas un libelle
  connu. Comme l'ecran rejouait la ligne entiere a chaque correction, la colonne Genre serait devenue
  invalide **a chaque frappe corrigee**. Trouve en testant une PROPRIETE, pas en cliquant. La valeur
  stockee est desormais elle-meme une forme acceptee ; les 23 colonnes sont verifiees idempotentes.

**ERGONOMIE, apres retours** : valeurs refusees **conservees** dans le champ (on corrige au lieu de
resaisir) ; libelles sur chaque champ (un placeholder disparait des qu'on remplit) ; message d'erreur
**sous le champ vise**, qui se cerne en rouge — une anomalie porte donc sa COLONNE ; valeurs affichees
en francais (`14/07/2015`, `Masculin`) avec la boucle affichage↔stockage verifiee sur 13 valeurs ;
statuts en **pastilles colorees** (contraste mesure : la neutre etait a 3,60:1, passee a 5,83:1) ;
enfant deja enregistre et noms de tuteurs d'un foyer existant **verrouilles** — les modifier ne
renommerait rien, cela creerait un doublon ; **case d'en-tete a trois etats** au lieu de deux liens ;
tout dans l'EN-TETE (le pied obligeait a defiler sur 200 familles) ; apprenants sur **2 colonnes**,
leurs 4 champs sur **1 ligne** ; accordeon — un seul foyer deplie a la fois.

**SITUATION FAMILIALE — QUATRE tables divergentes** reduites a une
(`src/lib/parents/situation-familiale.ts`). Financements avait des CLES QUI N'EXISTENT PAS
(`concubinage`, `célibataire`, `veuf`) : un foyer en union libre s'y affichait **« union_libre »**,
tiret bas compris. Une valeur inconnue rend desormais une chaine VIDE — montrer un identifiant de
base a l'utilisateur est pire que ne rien montrer.

**`FloatButton` accepte `href`** et rend un vrai lien avec les MEMES classes. Cette limite etait notee
au journal depuis le 3 aout et avait produit le meme bricolage dans les listes Apprenants et Parents,
qui pourront s'y brancher.

**RECHERCHE : DEUX CARACTERES MINIMUM, sur toute l'application.** Pose dans `SearchField` et non dans
les filtres : les 20 ecrans en heritent sans changer une ligne. Le champ devient **semi-controle** —
il garde en interne ce qui est tape, sinon la 1re lettre disparaitrait sous les doigts, et ne remonte
que le terme EFFECTIF. Une reference distingue « le parent a change la valeur » (restauration depuis
`sessionStorage`) de « c'est notre propre emission qui revient ».

**SIGNALE, NON TRAITE** : supprimer un apprenant emporte **HUIT tables en cascade** (absences, notes,
bulletins archives, appreciations, inscriptions, suivi des devoirs, documents, avertissements) et un
foyer **ONZE**, dont les cotisations de la famille — derriere une confirmation EN LIGNE a deux clics.
Apprenants et Parents sont les deux seules listes restees sur ce motif ; Enseignants et Utilisateurs
comptent leurs dependances dans une `ConfirmModal`. Le message « des donnees sont rattachees » y est
de surcroit **INATTEIGNABLE** cote apprenants : aucune contrainte vers `students` n'est en RESTRICT.

**EN ATTENTE DE DECISION** : `parents.tutor1_email` reste **nullable** en base — seul niveau
incontournable. Le passer en NOT NULL interdirait d'enregistrer une famille sans adresse email.
→ **TRANCHE le 13/09** : passe en NOT NULL + CHECK non vide (voir plus bas).

#### 13 septembre 2026 — Lot 1 eprouve, email du tuteur 1 obligatoire, et la suppression tenait une promesse qu'elle ne pouvait pas tenir

**LOT 1 (doublons) EPROUVE DES DEUX COTES.** Les 3 cas apprenants manquaient (parents faits le
16/08) : homonyme ne un autre jour **accepte**, meme nom+prenom+date **refuse**, accent seul de
difference **refuse** — les deux refus portant `23505` **sur `idx_students_unique_identite`**, et
non sur une contrainte voisine. C'est ce controle du NOM DE LA CONTRAINTE qui manquait le 16/08,
ou un `CHECK` sur `gender` avait fait passer un echec pour un succes.

**METHODE A REEMPLOYER — le script qui ne peut rien ecrire.** Un bloc `DO` colle dans l'editeur SQL
de Supabase, se terminant par une **exception volontaire** qui annule tout et affiche le rapport a
la place du message d'erreur (bandeau rouge attendu). Pas de `BEGIN`/`ROLLBACK` qu'on risque
d'oublier : l'abandon est le chemin de sortie **unique** du bloc. Ni `pg` ni `psql` a installer,
aucune connexion ouverte sur la production depuis le poste, et l'utilisateur voit ce qui s'execute
avant que ca s'execute.

**`parents.tutor1_email` en NOT NULL + CHECK non vide** (migration `require-parent-tutor1-email.sql`,
jouee). C'etait le **seul niveau incontournable** : la fiche parent ecrit directement depuis le
navigateur. Les trois gardes applicatives n'avaient pas empeche la creation d'un foyer sans email le
24/08 — cocher un foyer a l'import est un INSTANT, on coche pendant que c'est valide puis on vide la
cellule. Le `CHECK` double le `NOT NULL` parce que **le vide n'est pas que `NULL`** : la chaine vide
s'ecrit tres bien par l'API et c'est la meme valeur pour l'utilisateur. Aucun controle de forme
(il refuserait des adresses legitimes et vit deja dans le schema Zod). Consequence assumee : une
famille sans adresse ne peut plus etre enregistree. Tuteur 2 inchange.

**LA SUPPRESSION D'UN APPRENANT NE PROTEGEAIT RIEN** (mesure dans `pg_constraint`, pas deduite du
depot — qui avait deja menti sur la RLS le 5 aout). Les **dix** cles pointant vers `students` sont
en CASCADE (8) ou SET NULL (2). **Aucune en RESTRICT.** Or l'ecran guettait le code `23503` pour
afficher « des donnees sont rattachees a cet eleve » : une cle en cascade ne leve JAMAIS ce code,
elle SUPPRIME. Le message etait donc **inatteignable**, et un clic detruisait en silence
inscriptions, notes, absences, **bulletins archives**, appreciations, suivi des devoirs, documents
et avertissements.
- Cote `parents`, une seule barriere existait — `students.parent_id` en RESTRICT, donc un foyer AVEC
  enfants ne se supprime pas. Mais un foyer **sans enfant** emportait ses `family_fees` (les
  COTISATIONS), ses inscriptions aux cours adultes, leurs notes et bulletins, et son historique de
  relances et d'attestations. Onze tables.

**DOCTRINE STRICTE retenue** (arbitrage utilisateur) : **on ne supprime qu'une fiche VIERGE**. La
moindre ligne rattachee refuse et renvoie vers « Rendre inactif ». Les deux doctrines ne divergeaient
que sur UN cas — la fiche creee puis affectee a une classe, reconnue ensuite comme doublon — pour un
ecart d'**un clic** ; et ce cas est rare, **l'import ne creant jamais d'affectation**. L'asymetrie
tranche : trop strict coute un clic, trop permissif detruit des bulletins, sans retour. Les 2 cles en
SET NULL ne comptent pas — ces lignes survivent, detachees.

**Migration `guard-student-parent-delete.sql`** (jouee) : 2 declencheurs `BEFORE DELETE`, **et non
des cles en RESTRICT** — une cle n'a pas de sortie de secours et refuserait aussi une CASCADE
legitime. Verifie avant ecriture : la purge d'annee ne supprime ni apprenant ni foyer, et
`clean-all-data.sql` passe en `session_replication_role = 'replica'` (hors declencheurs) ; le seul
cas a laisser passer est la disparition de l'etablissement. Le declencheur de `parents` compte AUSSI
les enfants, pourtant deja bloques par la cle : sans cela l'utilisateur verrait tantot notre texte,
tantot une erreur de cle brute, **selon ce qui echoue en premier**.
**Eprouve sur 5 cas** (memes exception volontaire) : vierge supprime / affecte refuse / foyer vierge
supprime / foyer avec enfant refuse **par notre message** (`23001`, pas `23503`) / foyer sans enfant
inscrit en cours adultes refuse — cette derniere etant la garantie entierement neuve.

**Les 2 ecrans** passent du doublet « Supprimer ? / Confirmer » a une `ConfirmModal` qui NOMME ce qui
bloque (motif Enseignants), et la suppression passe en **server action** — c'est ce qui permet de
compter, de refuser, et de tracer AVANT d'effacer.
- **`setStudentActive` ecrite plutot que reutiliser `saveStudentsActive`** : cette derniere ECARTE
  SILENCIEUSEMENT la desactivation d'un apprenant affecte a une classe de l'annee (regle du 9/07).
  Sur une action unitaire, ce silence passerait pour un succes. Le bouton « Rendre inactif » se grise
  donc dans les 2 cas ou il echouerait (affecte cette annee, ou deja inactif), en disant pourquoi.
- **Foyer : pas de repli** — `parents` n'a pas de `is_active` (decision : ne pas l'ajouter, ca
  deborderait sur listes, filtres, import, affectations adultes). Le refus dit quoi retirer. La
  corbeille redevient **cliquable en toutes circonstances** : le grise ne connaissait QUE les enfants
  et laissait croire qu'un foyer sans enfant etait libre de cotisations.
- **Piege PostgREST re-paye** : sur un comptage `head`, une requete impossible rend `count: null` ET
  `error: null`. Un `?? 0` ferait d'une panne un **feu vert** pour supprimer → le comptage refuse de
  conclure si une seule ligne est `null`. Et chaque suppression fait `.select()` : ecartee par la
  RLS, elle n'ecrit rien **et ne leve rien**.

**FAUSSE ALERTE INSTRUCTIVE** : mon script de test a echoue en `23502` sur
`parent_class_enrollments.etablissement_id`, colonne que le code de l'app **n'ecrit pas non plus** —
j'ai cru a une affectation adultes cassee. Elle est remplie par un **declencheur `BEFORE INSERT`**
(`set_etablissement_id`, pose a la creation de la table), que mon diagnostic ne pouvait pas voir :
il interrogeait `information_schema.columns.column_default`, or **un declencheur n'est pas un
defaut**. Depuis l'editeur SQL il n'y a pas de session, donc pas d'etablissement. **Regle** : avant
de conclure qu'une colonne NOT NULL sans defaut est un bug, chercher un declencheur sur la table.
#### 16 septembre 2026 — Verification Supabase : `profiles` etait modifiable par tout le monde

Point 1 du plan de mise en production : deux verifications ajoutees le 8 aout, jamais faites.

**INSERT de `profiles` : SAIN.** `pg_policies` ne porte ni INSERT, ni ALL, ni DELETE sur la table :
la RLS refuse par defaut, un compte connecte ne peut pas creer sa propre ligne. Le declencheur
anti-escalade (`BEFORE UPDATE`) n'avait donc aucun trou a couvrir de ce cote.

**MAIS `profiles_update` ETAIT TROP LARGE** — trouve en lisant la meme requete :
`USING (etablissement_id = current_etablissement_id())`, sans role ni `id = auth.uid()`. **Tout
compte authentifie de l'ecole pouvait modifier n'importe quel profil de l'ecole.** Motif du 5 aout
(le cloisonnement a REMPLACE le controle), sur une table qui n'etait pas dans les huit reprises ce
jour-la. Le declencheur protegeait `role`/`is_active`/`etablissement_id` ; tout le reste etait
ouvert — nom, telephone, remarques internes, et **`profiles.email`**, l'adresse que lisent les
communications au staff : rediriger celles du directeur vers soi tenait en une requete REST.
- **Verifie avant d'ecrire** : les seules ecritures de `profiles` sous identite utilisateur portent
  sur le profil de l'appelant (Mon compte). Fiche Utilisateurs → policy admin/direction ; support →
  cle service ; synchro `teachers → profiles` → declencheur DEFINER. Restreindre ne casse rien.
- **Migration `harden-profiles-update-own-only.sql`** (jouee) : `profiles_update` → `id = auth.uid()`.
  Le declencheur RESTE indispensable (sans lui, « son propre profil » inclurait `role`).
- **Benefice second** : le super-admin DETACHE (`etablissement_id` NULL) ne passait pas l'ancienne
  condition (`NULL = NULL` est NULL) — il ne pouvait pas modifier son propre profil depuis l'app.
- **Eprouve sous identite reelle** (`SET LOCAL ROLE authenticated` + `request.jwt.claims`, dans un
  bloc a exception volontaire) : propre profil 1 ligne, profil du directeur **0 ligne**,
  auto-promotion refusee par le declencheur.
- **PIEGE DE TEST, paye deux fois** : une mise a jour ecartee par la RLS ne leve RIEN, elle touche
  0 ligne → il faut COMPTER (`GET DIAGNOSTICS ROW_COUNT`). Et un premier rapport « tout OK sauf le
  cas 2 » etait AMBIGU : migration non jouee, ou test tournant en `postgres` qui ignore la RLS ? Le
  script dit desormais **sous quelle identite il tourne et quelle policy est en place** avant de
  conclure. Un test qui ne prouve pas ses propres conditions ne prouve rien.

**DETTE n°1 — UN APPRENANT N'A QU'UNE CLASSE A LA FOIS, garanti en base.** La regle du 4 aout
n'etait imposee nulle part (`enrollments` n'a qu'une unicite `(student_id, class_id)`), et
plusieurs calculs la SUPPOSENT (effectifs, palmares d'absences, moyenne par inscription) : un
double fausserait tout en silence.
- **L'index partiel envisage aurait CASSE LA RENTREE.** Retirer une affectation est un DELETE
  (jamais un changement de statut, `status` vaut toujours `active`) et **la purge conserve les
  inscriptions** : un eleve garde son affectation active de l'an passe, celle de la nouvelle classe
  serait la SECONDE. La vraie regle est « une classe a la fois **par annee** » ; l'annee vit sur
  `classes.academic_year`, un index ne joint pas → **declencheur**
  (`guard-enrollments-one-active-per-year.sql`, jouee), SECURITY DEFINER.
- L'ecran est coherent : un eleve affecte ailleurs est GRISE dans le vivier, il faut d'abord le
  retirer. Le declencheur ne bloque donc qu'un contournement.
- **Eprouve sur 3 cas**, dont la rentree : 2e classe meme annee **refusee** (notre message, pas
  l'unicite voisine), retirer-puis-affecter **accepte**, et classe de l'annee SUIVANTE **acceptee** —
  ce dernier a demande de CREER une classe 2027-2028 dans le bloc annule (aucune n'existe en base),
  avec `etablissement_id` explicite : le formulaire ne le pose pas, un declencheur `BEFORE INSERT`
  s'en charge, et l'editeur SQL n'a pas de session (piege du matin, `parent_class_enrollments`).
- **Piege de test** : le premier essai a tire un eleve AVEC des notes ; `fn_block_student_unenroll`
  (10 aout) a refuse le DELETE du cas 3 et l'erreur a emporte tout le rapport. Chaque cas vit
  desormais dans son propre bloc d'exception, et l'eleve est choisi RETIRABLE (les 4 criteres exacts
  de ce garde-fou).

**DETTE n°7 — LES DEMANDES DE SUPPORT DANS LA CONSOLE** (`/superadmin/support`, entree « Demandes
de support » dans la barre laterale de l'editeur). Une demande est ECRITE en base avant d'etre
envoyee par email (8 aout) — c'est ce qui permet de signaler « ma messagerie ne marche plus ». Mais
ce garde-fou n'avait de sens que si quelqu'un lisait la table : une demande dont l'email n'etait pas
parti existait sans que personne ne la voie.
- **Client SERVICE-ROLE** sur la page : l'editeur n'appartient a aucune ecole, la RLS de
  `support_requests` ne lui montre rien. Garde = celle du layout `(protected)` (colonne brute).
- **`SupportRequestsConsoleClient` CALQUE sur celui de l'ecole** (memes classes, memes filtres
  memorises), plus une colonne et un filtre Etablissement (propose seulement s'il y a plus d'une
  ecole), sans bouton d'envoi. Sous-titre : « N demandes · N non reçues par email ».
- **`SupportRequestDetailModal` gagne une vue `editeur`** : son texte s'adressait a l'ecole
  (« vérifiez la messagerie de l'établissement »). Meme modale, deux lecteurs — le texte doit parler
  a celui qui l'a ouverte. Et une prop `signer` : l'action de l'ecole signe la PJ via la session,
  l'editeur fournit `getSupportAttachmentUrlEditeur` (`requireEditor` + cle service).
- « Reçue / Non reçue » plutot que « Transmise / Non transmise » : cote editeur la question est
  « l'ai-je eue dans ma boite ? ».

**DETTE n°4 — `npm run lint` FONCTIONNE DE NOUVEAU** (`eslint.config.mjs`, config plate d'ESLint 9 ;
`next lint` avait disparu en Next 16 le 15 juillet, deux mois sans lint). Premier passage :
**695 signalements**, dont 563 sur deux regles sans rapport avec un bug — `no-explicit-any` (503)
et `no-unescaped-entities` (60, chaque apostrophe francaise en JSX). Arbitrages POSES DANS LA
CONFIG, avec leur raison : `any` en avertissement (chantier a part), apostrophes eteintes,
`set-state-in-effect` en avertissement (c'est le motif d'hydratation DELIBERE du 16 juillet),
`preserve-manual-memoization` en avertissement (avis du React Compiler, qui n'est pas active).
- **Les erreurs REELLES corrigees** : `Btn` de `RichTextEditor` etait defini DANS le composant — un
  nouveau type a chaque rendu, les 12 boutons demontes/remontes a chaque frappe (focus perdu,
  infobulle refermee) → sorti au module. `ClassInfo` des 2 ecrans d'affectation (composant sans
  etat) → fonction de rendu. 3 refs ECRITES PENDANT LE RENDU (`bloqueRef`, `onLogoutRef`,
  `initialForm`) → effet, ou `useState` initialise une fois pour l'instantane du formulaire.
- **Desactivations en ligne MOTIVEES** (jamais nues) : `Date.now()` en page SERVEUR (rendue une fois
  par requete) et dans un badge d'expiration (figer « maintenant » le rendrait faux sur un onglet
  ouvert) ; `<img>` sur URL signee de 60 s (`next/image` exigerait l'hote et optimiserait une image
  qui n'existe plus a la requete suivante). **La directive doit etre sur la ligne PRECEDANT
  l'expression fautive**, pas la declaration : `Date.now()` sorti sur sa propre ligne.
- **Resultat : 0 erreur, 610 avertissements** (503 `any` + 107 reels : 69 variables inutilisees,
  13 `exhaustive-deps`, 13 `set-state-in-effect`, 9 expressions inutilisees, 3 memoisations).
  Les 107 sont une SECONDE PASSE, a lire un par un — une variable « inutilisee » peut etre une
  variable qui aurait DU l'etre (16 aout : `t1Phone` retiree par un sed).

**DETTES n°2, 3 et 5.** `drop-bulletin-archives-file-url.sql` (colonne morte depuis le 25 juillet,
0 lecture dans le code, les deux tables d'archives). Messages du declencheur de suppression
**neutres en genre** (« Suppression impossible pour « X Y » ») — le SQL du projet est sans accents,
le neutre evite l'accord ; `guard-student-parent-delete.sql` a rejouer. **`.list-th-compact`**
(= `.list-th` en `px-2`) remplace les 16 en-tetes recopies a la main dans Reglements, et
**`.section-title`** les 11 titres d'encadre (`text-xs font-bold uppercase tracking-widest`)
recopies dans Reglements, Annee scolaire et Ressources. Verifie dans le CSS SERVI.

**LINT, SECONDE PASSE — les 78 avertissements mecaniques** (variables et imports inutilises,
expressions sans effet). Lus UN PAR UN, et deux etaient des defauts reels :
- **`isValidEmail` ecrit et jamais branche** (`EcoleInfoForm`, console) : le champ « Email contact »
  d'une ecole acceptait n'importe quoi, seul le nom etait valide. Or cette adresse est le `Reply-To`
  de TOUS les envois de l'ecole. Branche (validation + message + bordure). C'est exactement le cas
  `t1Phone` : une variable inutilisee qui aurait du l'etre.
- **La page 2FA faisait encore SON appel** a `/api/public/etablissement` pour un nom et un logo
  qu'elle n'affiche plus depuis le 9 aout (`AuthBrandHeader`) — et sur le domaine de la console cet
  appel est redirige vers l'ecran 2FA lui-meme et echoue en journal, le defaut corrige le 10 aout
  dans l'en-tete seulement. Bloc retire.
- **`placeholder` de `RichTextEditor`** : accepte, passe par 2 appelants, JAMAIS applique
  (l'extension TipTap n'est pas installee). Prop et appels retires plutot qu'une dependance pour un
  placeholder que le projet evite depuis le 16 aout.
- **Machinerie du Secondaire** (`subjects`, `setSubject`, `GENERAL` du cahier de texte) : CONSERVEE,
  desactivation en ligne motivee — matiere forcee « General » en V1 (11/07), elle doit revenir.
- Les 9 « expressions sans effet » : le meme idiome (`cond ? a() : b()` en instruction), reecrit en
  `if`. Le reste : imports morts, helpers d'avant une refonte (`ligne` du support, `bilingual` du
  PDF, `getVacationLabel` de l'annee), props destructurees sans usage.
**Reste : 501 `any` + 29 hooks** (13 `exhaustive-deps`, 13 `set-state-in-effect`, 3 memoisations) —
a lire avec un avis par cas, ils peuvent CHANGER un comportement.

**LINT, TROISIEME PASSE — les 29 hooks, lus un par un.**
- **Les 13 `set-state-in-effect` sont TOUS deliberes** (6 hydratations `sessionStorage`, 3 lectures de
  `window` apres montage, 1 garde de portail, 2 reinitialisations de selection, le champ de recherche
  semi-controle) → regle ETEINTE dans la config, avec ce releve. Le React Compiler qu'elle vise n'est
  pas active.
- **Un defaut reel** : `enseignantAbsent` manquait aux dependances de DEUX `useMemo` de l'EDT — quand
  une absence etait saisie, les creneaux « enseignant absent » **ne se recalculaient pas** tant qu'une
  autre dependance ne bougeait pas. Ajoute.
- **`toast` : l'objet change a chaque notification, ses METHODES sont stables** (`useCallback` dans le
  fournisseur). Ajouter l'objet aux deps aurait recree 4 callbacks a chaque toast : on destructure
  `toastSuccess`/`toastError` et on depend d'elles.
- `etablissementId` (prop) ajoute a 2 `useCallback` de Ressources ; `wsd` a un `useMemo` de l'annee
  scolaire ; `activeDays` et `dayEntries` passes en `useMemo` ; `periodFullLabel` hisse au module (ne
  depend que d'une constante).
- **PIEGE** : `exhaustive-deps` signale la ligne du TABLEAU de dependances, pas celle du hook. Une
  recherche « vers l'avant » depuis la ligne signalee tombe sur le hook SUIVANT — trois deps ajoutees au
  mauvais endroit avant de s'en apercevoir, rattrapees par le lint lui-meme.
**Reste : 501 `any`** (chantier a part) et 1 avis du compilateur sans regle de dependance associee.

#### 20 septembre 2026 — PREMIER ENVOI REEL : Vercel interdit le require() d'un module ESM

Messagerie de l'ecole configuree (Gmail, mot de passe d'application) et test de connexion recu en
boite de reception. Premier envoi au staff : **erreur React #441** (erreur serveur, message masque
en production), rien d'ecrit en base. Le journal Vercel a donne la cause :
`ERR_REQUIRE_ESM : require() of ES Module @exodus/bytes/encoding-lite.js from html-encoding-sniffer`.

- **Ce n'etait pas Node** (piste suivie d'abord, a tort) : les fonctions tournent bien en 24.x,
  verifie dans le resume du deploiement. **Vercel lance ses fonctions avec
  `--no-experimental-require-module`**, qui desactive le `require()` d'un ESM quelle que soit la
  version de Node. jsdom >= 27.4 a dans sa chaine un module ESM pur charge par `require()` : il ne
  peut pas se charger sur Vercel. Documente par plusieurs projets touches depuis l'ete.
- **Reproduit en local** avec le drapeau : `node --no-experimental-require-module -e "require('jsdom')"`
  echoue sur Node 24.13. C'est ce qui manquait aux tests de sanitisation serveur des 10 juillet et
  16 aout, faits en Node nu. **Regle** : eprouver un module externe serveur SOUS le drapeau de Vercel.
- **Correctif : jsdom epingle en `26.1.0`** (descente depuis 29.0.2, derniere chaine 100 % CommonJS).
  Un seul fichier l'importe (`sanitize.ts`), aucune autre dependance de l'arbre n'en depend
  (`npm ls jsdom`) : aucun effet de bord. DOMPurify (3.4.14) porte les regles de sanitisation, jsdom
  ne fournit que le `window`. Preuve : la meme commande passe apres epinglage, et `sanitize()` neutralise
  toujours `onclick` / `javascript:` / `<script>`. Type-check et build verts.
  - Ecartes : `NODE_OPTIONS=--experimental-require-module` (l'argument de ligne de commande de Vercel
    prime) ; laisser Turbopack embarquer jsdom (requires conditionnels, pari sur le bundler) ; un autre
    DOM ou un autre sanitiseur cote serveur (deux configurations de securite a tenir alignees).
- **Portee reelle** : les trois seules actions qui sanitisent cote serveur — message parents, message
  staff, relance de paiement — n'avaient JAMAIS fonctionne en production. Le navigateur sanitise avec
  son `window` natif, non touche.
- **`npm audit` apres l'epinglage : 9 avis, aucun sur la chaine jsdom**, tous nouveaux depuis le
  16 aout — dont un **critique sur Next 16.3.1** (RCE via l'API d'optimisation d'images en AVIF) et
  4 sur nodemailer. **A traiter en chantier a part**, juste apres les envois reels.

#### 20 septembre 2026 (suite) — LE CIRCUIT ECOLE EST BOUCLE : cinq envois reels, cinq recus

Apres le correctif jsdom : test de connexion, message au staff, message aux parents (par classe),
devoir, relance de paiement — tous partis par le SMTP de l'ecole (Gmail, mot de passe
d'application) et tous recus. Gabarits a la marque de l'ecole vus pour la premiere fois : logo sur
plaque blanche dans le bandeau teal, signature en pied, `Reply-To` = contact de l'ecole verifie en
cliquant « Repondre ». Ce qui a ete corrige en chemin, chaque fois sur un constat a l'ecran ou dans
la source d'un mail :
- **Delivrabilite** (source d'un mail classe indesirable par Outlook.com avec SPF/DKIM/DMARC tous
  `pass`) : le message partait en `text/html` SEUL et emportait les 6 commentaires de developpement
  de `shell.mjs`. Nouveau `src/lib/email/corps-mail.ts` (`preparerCorps` : commentaires retires +
  version texte derivee), branche au seul point d'envoi. `shell.mjs` intact — il engendre aussi les
  gabarits Supabase, verifies octet par octet. **Le score Outlook n'a pas bouge (SCL 5)** : reste la
  reputation d'une adresse Gmail jamais vue, relayee depuis AWS, avec un `Reply-To` sur un autre
  domaine (voulu pour le staff). Rien de plus a corriger dans l'app ; expediteur approuve sur les
  boites du staff. Gmail, lui, classe en boite de reception.
- **Badge de la cloche fige** apres lecture d'une notification : le compteur vit dans le LAYOUT,
  que l'ouverture d'une page ne re-rend pas (revers de la note du 10 aout). `router.refresh()`
  apres le marquage, garde par « une ligne vient d'etre marquee » (`.select('id')`) pour ne pas
  boucler. `stripHtml` de la liste soudait les paragraphes (« staffCordialement ») : une balise
  devient un espace.
- **Le corps ne se remettait pas a zero** apres un envoi (Parents et Staff) : TipTap ne lit
  `content` qu'a la creation. `RichTextEditor` se synchronise quand la prop change (garde d'egalite,
  pas de boucle), et les deux ecrans repartent de la SIGNATURE, pas d'un corps vide.
- **L'email de devoir ne nommait pas l'enfant** (releve par l'utilisateur : un parent ne connait
  pas forcement le code de la classe). Le mail etait construit une fois pour la classe ; il l'est
  desormais PAR FOYER — objet « Nouveau devoir · NOM Prenom » (fratrie : plusieurs noms), ligne
  « Eleve » en tete du tableau, « Participant » pour une classe adulte. Accents retablis dans ce
  gabarit (Matiere, A rendre le, Expose, General → avec accents : le SQL est sans accent, pas les
  emails).
- **A reprendre en passe de fin** : les toasts d'envoi accordent en « (s) » (« 3 email(s)
  envoye(s) ») la ou le projet accorde en toutes lettres.

**Regle de test tiree de la soiree** : un module externe serveur s'eprouve SOUS le drapeau de
Vercel (`node --no-experimental-require-module`), et un envoi d'email s'eprouve en lisant la SOURCE
du message recu (structure MIME, commentaires, `Authentication-Results`, `SCL`), pas seulement en
constatant qu'il arrive.

#### 21 septembre 2026 — 9 avis de securite corriges, dont un CRITIQUE sur Next

Releves la veille par `npm audit` apres l'epinglage de jsdom, tous apparus depuis la passe du
16 aout. **Les 9 tenaient dans les plages deja declarees** : `npm audit fix` n'a pas touche
`package.json` (verifie par `diff` avant/apres), seul le lockfile bouge. 9 → **0**.
- **`next` 16.3.1 → 16.3.5, CRITIQUE** : RCE non authentifiee (serveurs Windows, et API
  d'optimisation d'images sur fichiers AVIF).
- **`nodemailer` 9.0.5 → 9.1.1** : contournement de la liste d'autorisation de domaines
  (IDN/punycode, et commentaires RFC 5322 mal analysees) → livraison a un domaine controle par un
  tiers ; DoS quadratique de l'analyseur d'adresses.
- **`@tiptap/core` → 3.31.3** : `mergeAttributes()` transformait une cle `__proto__` en attribut
  DOM **executable** (pollution de prototype rendue en HTML) ; ReDoS quadratique sur l'analyse des
  attributs Markdown.
- `sharp` 0.35.4 (libheif), `js-yaml` 4.3.2, `browserslist` 4.29.0, `postcss-selector-parser`
  6.1.4, `@humanfs/node`, `baseline-browser-mapping` (outillage de build et de developpement).
- **jsdom reste en 26.1.0** (epinglage du 20/09) : revrifie apres la passe qu'il se charge toujours
  sous `--no-experimental-require-module` et que `sanitize()` neutralise `onclick` / `javascript:` /
  `<script>`. DOMPurify inchange en 3.4.14.
- Type-check, build et lint verts (502 avertissements, 0 erreur : les `any` du chantier a part).
- **Deux chemins a reprouver a l'ecran**, parce que leurs paquets ont bouge la veille de leur
  premiere mise en service reelle : un **envoi d'email** (nodemailer) et l'**editeur riche**
  (TipTap : gras, lien, envoi).

#### 21 septembre 2026 (suite) — Palette de l'editeur riche : en tas a l'ecran, et un tiers illisible

Trouve en reprouvant l'editeur riche apres la montee de TipTap (capture utilisateur).

- **MISE EN PAGE** : le panneau etait en `grid-cols-5`, soit cinq colonnes en `1fr`, sur un element
  en `position:absolute` **sans largeur**. Sa largeur se calcule alors sur son contenu, et des
  colonnes en `1fr` n'y contribuent pour RIEN : le conteneur se repliait et les pastilles de 20 px
  debordaient de leurs colonnes en se chevauchant. Colonnes de largeur **explicite**
  (`grid-cols-[repeat(6,1.25rem)]`) + `w-max`. **Regle** : dans une boite a largeur intrinseque
  (absolu, `w-fit`, `inline-*`), une grille doit porter des pistes de taille explicite.
- **COULEURS — quatre sur quinze etaient sous le seuil de lisibilite.** Les 15 valeurs Tailwind
  d'origine avaient ete choisies a la main, hors tokens. Mesure sur blanc (le fond de la carte du
  mail, verrouille en clair par `color-scheme: only light`) : `#f59e0b` **2,15**, `#10b981` 2,54,
  `#16a34a` 3,30, `#ea580c` 3,56 — sous le seuil AA du petit texte (4,5:1). Un parent ne lisait pas
  un devoir ecrit en ambre. Et les 15 n'etaient que 3 declinaisons de 5 teintes, plusieurs
  indiscernables.
- **Six couleurs retenues, toutes >= 5:1 sur blanc**, prises dans les tokens et la palette dataviz
  deja validee : Encre `#1f2e35` (14,0) · Marque `#0c5b51` (7,98) · Bleu `#1d5aa8` (6,82) · Violet
  `#4a3aa7` (8,56) · Rouge `#b3261e` (6,54) · Orange `#a35c00` (5,14).
  - **L'orange et le bleu de la charte sont ASSOMBRIS** : a leur valeur d'aplat (`#cc8200` = 3,11 ;
    `#2a78d6` = 4,42) ils echouent comme texte. **Ce sont des couleurs d'ENCRE, pas d'aplat** — la
    distinction manquait.
  - **Plus de vert**, consequence assumee : aucun n'est a la fois lisible, distinct du teal de
    marque et dans la charte. Le teal tient ce role.
- Chaque pastille gagne un `Tooltip` nomme et un `aria-label` (elles n'avaient qu'un `title=` portant
  le code hexadecimal, que personne ne lit).
- **Piege ecarte** : le wrapper de `Tooltip` est en `inline-flex`, mais en element de grille il est
  blockifie — le defaut de ligne de base paye sur les capsules de l'EDT (2 aout) ne s'applique pas ici.
- **PANNEAU AU CLIC ET NON AU SURVOL** (dans la foulee, signale a l'ecran) : le panneau s'ouvrait
  4 px sous le bouton alors que le groupe ne fait que la hauteur du bouton — un enfant absolu ne
  l'agrandit pas. Ces 4 px etaient une **zone morte** : il fallait un geste rapide pour la traverser
  avant que le panneau ne se referme. Coller le panneau aurait rafistole le symptome ; le survol
  reste **inatteignable au clavier** et **inexistant au toucher**. Le clic regle les trois : clic sur
  l'icone (qui reste visuellement active) pour ouvrir, clic sur une couleur pour appliquer ET fermer,
  `.focus()` de la chaine rendant la main au texte ; Echap et clic au dehors ferment ;
  `aria-haspopup` / `aria-expanded`.
  - **PAS de calque de fermeture plein ecran**, contrairement au menu « ... » de l'EDT : la, absorber
    le clic est le BUT (sinon il atteindrait le creneau dessous). Ici, cliquer dans le texte doit
    fermer le panneau **et** poser le curseur — un ecouteur de document laisse passer le clic. Le
    calque aurait de surcroit ete pris au piege du bloc conteneur d'`animate-fade-in` (`fixed` ne
    couvrant alors que l'encadre anime), que l'EDT evite par un portail.
  - Ce n'est pas une modale : la regle « jamais de fermeture au clic hors fenetre » vise les modales
    de SAISIE, ou l'on perdrait du texte. Ici il n'y a rien a perdre.

#### 24 septembre 2026 — UN COMPTE DE CHAQUE ROLE : le comptable ne voyait AUCUNE annee scolaire

Point 1 du plan, ouvert sur le profil COMPTABLE. Tableau de bord : tous les montants a zero,
« 0 dossiers » — **mais les derniers paiements affiches**, avec de vrais noms et montants. Le
contraste disait tout : la liste des paiements n'est bornee par aucune annee, tout le reste l'est.

**LA CAUSE — `school_years` n'avait qu'UNE policy, `FOR ALL`, reservee a admin/direction.**
Quatre roles sur six ne voyaient donc AUCUNE annee. `getCurrentYear()` rendait `null`, et la
branche comptable partait sur `financials = null`. **40 fichiers lisent cette table** :
affectations, feuille d'appel, bulletins, saisie de notes, EDT, cahier de texte, communications,
les trois ecrans de Financements. Pour ces quatre roles, **la moitie de l'application etait vide,
sans le moindre message** — le scenario annonce le 5 aout, mot pour mot.

**METHODE — le balayage sous identite reelle.** Un bloc `DO` qui prend tour a tour l'identite de
chaque role (`SET LOCAL ROLE authenticated` + claims JWT), compte les lignes de CHAQUE table a RLS,
et ne remonte que celles ou un role voit ZERO alors que des lignes existent. En une execution :

    Table                reel  adm  dir  cpt  sec  rpe  ens
    school_years            3    3    3    0    0    0    0
    periods                 2    2    2    0    0    0    0
    eval_type_configs       1    1    1    0    0    0    0
    adult_grades            6    6    6    0    0    6    6

Il a aussi CONFIRME ce qui est juste, ce qui compte autant : `etablissement_smtp`,
`etablissement_notes` et `support_interventions` en `ERR` pour **tous**, admin compris (regime
serveur uniquement) ; `audit_logs` et `year_audits` a admin/direction ; les 3 tables de finance au
comptable ; `absences`/`grades`/`evaluations` a zero pour lui. Et le CODE a tranche les cas
douteux plutot que la supposition : `class_journal`/`homework` a zero pour la secretaire est
legitime (le cahier de texte ne lui est pas ouvert dans la sidebar), `presence_type_rates` a zero
pour elle et le resp. pedago aussi (`canSeeCosts` = admin/direction/comptable/enseignant).

**Migration `add-role-checks-to-reference-tables.sql`** (jouee) — motif du 5 aout, deux policies par
table (`_select` / `_write`) portant tenant ET role :
- `school_years`, `periods`, `eval_type_configs` : lecture pour les 6 roles du personnel, ecriture
  admin/direction. `periods` et `eval_type_configs` n'ont pas de colonne d'etablissement : leur
  cloisonnement CASCADE par `school_years` (motif du referentiel).
- **QUATRE TROUS MULTI-TENANT fermes au passage** : les policies portaient le role SANS
  l'etablissement. Un admin de l'ecole A lisait et ECRIVAIT les annees de l'ecole B.
  - Consequence deja presente dans le code : a l'activation d'une annee, `SchoolYearForm` faisait
    `.update({ is_current: false })` **sans filtre d'etablissement** — activer une annee dans
    l'ecole A desactivait l'annee en cours de TOUTES les ecoles. Invisible a un seul client,
    destructeur au second. Corrige AUSSI cote app : on ne s'appuie pas sur la RLS pour rattraper
    une requete fausse (regle du 4 aout).
- **`adult_grades` n'avait jamais ete reprise** (elle date du 10 juillet) :
  `adult_grades_teacher_select` accordait la lecture a TOUT enseignant **sans restriction de
  classe**, alors que ses propres policies d'ecriture verifiaient `teaches_class`. Elle est
  desormais le calque exact de `grades`. Effet de bord repare : la SECRETAIRE lisait `grades` mais
  pas son miroir adulte — sa grille de saisie etait vide sur une classe adulte, alors que l'ecran
  Saisie notes lui est ouvert.

**LA BANNIERE « SANS TAUX » PORTAIT TROIS DEFAUTS** (Situation financiere, vue a l'ecran) :
« AB. (3 h) sans taux : ces heures ne sont pas valorisees ».
1. **`AB.` est le type reserve d'ABSENCE**, dont le taux est force a 0 et le champ desactive depuis
   le 1er juillet. La banniere traitait « taux <= 0 » comme « taux manquant » : elle signalait donc
   TOUJOURS les absences, et invitait a regler ce que l'interface interdit de regler. Une heure
   d'absence vaut zero par nature. La requete ne chargeait pas `is_absence` — elle le charge.
2. Son lien menait a **`Types de presence`**, ou l'on definit les TYPES ; les TAUX se reglent dans
   `Parametres -> Financiers`. Corrige.
3. Il envoyait le comptable sur un ecran **qu'il ne pouvait pas atteindre**.

**LE COMPTABLE GERE LES PARAMETRES FINANCIERS** (arbitrage utilisateur) : `Parametres -> Financiers`
ouvert dans la sidebar, et ecriture des taux ouverte. Fixer un tarif est une decision de direction,
mais c'est le comptable qui tient les cotisations a jour, et c'est lui que l'application alerte
quand un taux manque : l'alerter sans lui donner la main n'a pas de sens.

**Migration `add-role-checks-to-finance-settings.sql`** (jouee) :
- **`cotisation_types` n'avait AUCUN CONTROLE DE ROLE** — une seule policy, `USING (etablissement_id
  = current_etablissement_id())`, sans clause `FOR` donc sur les QUATRE commandes. **Tout compte
  authentifie de l'ecole pouvait creer, modifier et SUPPRIMER les types de cotisation**, donc
  changer ou effacer les tarifs de toutes les familles. L'ecran ecrit directement depuis le
  navigateur : la garde applicative se contourne par l'API REST. Lecture pour tout le personnel
  (9 fichiers la lisent), ecriture admin/direction/comptable.
- `presence_type_rates` : ecriture ouverte au comptable (sa forme etait deja correcte).

**LEÇON DE METHODE — un balayage ne voit qu'un sens.** Celui qui a trouve `school_years` signale
les tables ou un role voit ZERO : il detecte le TROP STRICT et il est **aveugle au TROP PERMISSIF
par construction**. `cotisation_types` affichait 9 lignes pour tout le monde, aucune alerte. Les
deux defauts sont symetriques et demandent DEUX mesures differentes.

**BALAYAGE MIROIR — CHANTIER OUVERT, rien de corrige.** Requete sur `pg_policies` cherchant les
policies sans `get_user_role()` ou sans `current_etablissement_id()`. Resultat : c'est la seconde
moitie de la passe du 5 aout, restee en plan.
- **DEUX DURCISSEMENTS DE JUILLET SONT INOPERANTS**, et c'est le plus surprenant : l'intention est
  au journal, la base dit le contraire. `announcements` porte `announcements_insert_scoped`
  (15 juillet, controle du type par role) **et** `announcements_tenant`, une `FOR ALL` sans role —
  **les policies permissives s'ADDITIONNENT, la seconde annule la premiere**. Idem pour
  `announcement_staff_recipients` : le journal du 16 juillet dit « remplace la policy FOR ALL » —
  **le remplacement n'a jamais eu lieu**, l'ancienne est toujours la.
- **Une vingtaine de tables ecrivent sans controle de role**, dont `family_fees`, `fee_adjustments`,
  `fee_installments` (reecrire ce qu'une famille doit, s'accorder une reduction, effacer un
  paiement), `schedule_slots`/`schedule_exceptions` (reecrire l'EDT), `class_teachers` (s'affecter a
  une classe), `parent_class_enrollments`, `bulletin_archives`/`adult_bulletin_archives` (supprimer
  un bulletin archive), `student_documents`, `teacher_documents`, `student_warnings`.
- **QUATRE TABLES MORTES** : `modules`, `subjects`, `teaching_units`, `staff_hourly_rates` —
  **zero usage** dans `src`. Ancetres du referentiel et des taux, a supprimer comme les deux tables
  du 5 aout (apres verification de non-vacuite).
- **DEUX FAUX POSITIFS DE MON PROPRE OUTIL**, a connaitre avant de corriger du sain : « aucun
  role » est FAUX quand la policy ecrit `profiles.role IN (...)` en toutes lettres au lieu
  d'appeler `get_user_role()` (`journal_staff_crud`, `homework_staff_crud`, `materials_*`,
  `rooms_*`) ; « aucun tenant » est FAUX quand le cloisonnement passe par
  `profiles.etablissement_id WHERE profiles.id = auth.uid()` — clause correcte, ecrite au long,
  mais qui se prive de la fonction `STABLE` inlinable du 5 aout.
- Legitimes : `profiles_update` (`id = auth.uid()`), `push_subscriptions`, `homework_status` cote
  parent — l'identite suffit, aucun role n'y a de sens.

**PIEGE DE VERIFICATION** : jouer la migration ne suffit pas, le CODE doit etre deploye. L'ecran du
comptable est reste sans `Parametres -> Financiers` apres deconnexion/reconnexion parce que la
sidebar n'avait pas ete poussee. La base et l'application se deploient separement.

#### 24 septembre 2026 (suite) — Parcours ENSEIGNANT : sept defauts, dont un faux succes

Le compte comptable valide, le compte enseignant ouvert a son tour. Les quatre tables de reference
corrigees le matin lui profitaient deja (il ne voyait ni annee, ni periode, ni type d'evaluation).

**LA FICHE APPRENANT ETAIT MODIFIABLE PAR L'ENSEIGNANT — et le refus passait pour un succes.**
Ni la page ni le formulaire ne recevaient le role : la fiche etait editable pour quiconque
l'atteignait. L'ecriture de `students` est pourtant reservee a admin/direction/resp. pedago/
secretaire depuis le 5 aout. Or `.update(...).eq('id', ...)` etait ecrit **sans `.select()`** : une
ecriture ecartee par la RLS touche zero ligne SANS lever d'erreur. L'enseignant modifiait un nom,
l'application annoncait un succes et le renvoyait a la liste, **rien n'etait enregistre**.
- Correctif en DEUX couches. (1) `.select('id')` sur l'update ET l'insert : zero ligne devient
  « Votre role ne permet pas de modifier cette fiche ». C'est le correctif qui compte — il vaut
  pour tous les roles et pour les cas qu'on n'a pas encore rencontres. (2) La fiche passe en
  lecture seule, par un **`<fieldset disabled>` ENGLOBANT** et non champ par champ : il desactive
  nativement tout ce qu'il contient, **y compris ce qu'on ajoutera plus tard**. Verrouiller les
  quatorze champs un par un aurait laisse passer le prochain, en silence.
- **Pas de bandeau « lecture seule »** (retire a la demande) : des champs inertes et l'absence de
  bouton le disent deja, et la ligne ajoutee faisait apparaitre une barre de defilement sur un
  ecran concu sans. La raison vit dans le code, pour que personne ne le remette « pour aider ».

**COMMUNICATIONS : l'ecran disparait pour l'enseignant** (arbitrage utilisateur). Il n'ecrit ni aux
parents (il ne communique que les devoirs) ni au staff (decision du 16 juillet, maintenue apres
re-examen) : l'historique, filtre sur `published_by = lui`, ne lui montrait qu'une liste VIDE. Lien
retire de la barre laterale ET garde sur la page — un ecran reste atteignable par son adresse. Il
continue de RECEVOIR les messages internes, par la cloche.
- A savoir pour plus tard : ce filtre etait **applicatif seulement**. `announcements_tenant` laisse
  tout compte de l'ecole lire toutes les annonces (voir le balayage miroir). Quand on reprendra
  cette table, la policy de lecture devra refleter cette decision.

**LE LIEN DE REINITIALISATION N'AFFIRME PLUS UNE CAUSE SUR DEUX.** L'ecran titrait « Ce lien a deja
servi » alors que la cause reelle etait le plus souvent l'expiration. **Supabase ne distingue pas
les deux, et c'est delibere** : la liste `ErrorCode` de `@supabase/auth-js` comporte `otp_expired`
et **RIEN** pour « deja utilise » — le jeton a usage unique est supprime des qu'il sert, un lien
consomme revient donc avec le meme code qu'un lien perime. Verifie dans la declaration, pas suppose.
Remplacer une affirmation fausse par l'affirmation inverse n'aurait rien valu de mieux : le titre
CONSTATE (« Ce lien n'est plus valable ») et le texte, **raccourci par l'utilisateur**, tient en une
phrase. `error.code` est journalise : un code distinct vaudrait un motif a part.
- **La validite reste a 10 minutes** (choix utilisateur, la montee a 60 min est ecartee).

**TEMPS DE PRESENCE — le total du jour comptait les absences.** `Total jour` faisait un `reduce` sur
TOUTES les saisies. L'exemple de l'utilisateur tranche : absent 3 h le matin, present 3 h
l'apres-midi → **6 h travaillees affichees**. Le recapitulatif ecartait deja les absences ; cette
ligne etait la seule restee en dehors de la regle.

**GABARITS D'EVALUATION — le bouton inquietait sans raison.** Signale comme une perte de saisie ;
c'etait l'inverse. **« Valider » ecrit l'evaluation en base sur-le-champ** (`insert().select()`), et
**« Enregistrer le gabarit » n'enregistre que l'ORDRE**. Un bouton toujours present, grise, a cote
d'un gabarit deja enregistre ne pouvait que faire croire a une perte. Poser la garde anti-perte
demandee aurait protege d'un danger inexistant et laisse le vrai defaut intact.
- L'ordre est desormais ecrit **des l'ajout** (`sort_order: currentEvals.length`), la suppression ne
  salit plus l'ordre (les rangs restants demeurent croissants), le bouton **n'APPARAIT** que si l'on
  a deplace quelque chose, et une `ConfirmModal` retient au depart si un reordonnancement n'est pas
  enregistre (motif de la Saisie des notes). Libelle conserve, a la demande.

**CAHIER DE TEXTE — la suppression n'existait nulle part.** Aucun bouton, ni pour les devoirs ni pour
les seances ; la base l'autorisait pourtant depuis la phase B du 13 juillet. Construit en **server
action** (`cahier-texte/actions.ts`) et non en `delete()` depuis le navigateur, pour trois raisons
dans cet ordre : la FENETRE se verifie cote serveur (masquer un bouton ne protege rien) ; l'ORDRE
compte — on supprime d'abord, on previent ensuite, avec des destinataires **captures AVANT** que la
ligne disparaisse ; et la trace s'ecrit pendant qu'on sait encore ce qu'on efface.
- **Fenetre** (arbitrages utilisateur) : devoir tant que la date de rendu n'est pas passee ; seance
  sous **7 jours**, meme fenetre que la preparation d'un remplaçant. Le delai est une regle
  d'ENSEIGNANT — l'encadrement supprime sans fenetre, c'est lui qui corrige les erreurs anciennes.
  Confirmation pour TOUS. Bouton **grise et non masque** hors fenetre, avec l'infobulle qui dit
  pourquoi (regle du 4 aout).
- **Email « Devoir annule »** aux familles, construit par foyer comme celui de creation : un devoir
  annonce puis efface sans un mot ferait travailler un enfant sur un devoir annule. L'echec de
  l'envoi ne defait pas la suppression — elle a eu lieu, on le dit en avertissement ambre.
  **Une seance n'envoie rien** : elle n'a jamais rien envoye (decision du 11 juillet).

**GABARITS — la colonne de droite se lit enfin comme le referentiel** (quatre passes, l'utilisateur
a du reprendre trois fois, ce qui dit l'essentiel : j'ai corrige les CLASSES avant de comprendre
qu'il fallait la STRUCTURE).
1. Retraits : evaluations sans module sans aucun retrait, en-tete de module sans filet vertical,
   evaluations sous module en `pl-4` au lieu de `pl-6`.
2. Presentation : pas de pastille ronde, code sur `warm-200` au lieu de `warm-100`, survol beige au
   lieu de turquoise, unite sans `font-bold`.
3. Interlignes : `space-y-1` au lieu de `space-y-px` (quatre fois plus d'air), `mt-1.5` au lieu de
   `mt-0.5`, et surtout des **fleches de reordonnancement en 14-15 px** qui dictaient la hauteur de
   ligne la ou le referentiel tient en 13.
4. **LA VRAIE CAUSE, trouvee en dernier** : le nom vivait dans un `<span>` EN LIGNE au sein d'un
   `<div>` **sans classe de texte**. Ce div imposait sa hauteur de ligne HERITEE, tres superieure aux
   16 px de `text-xs` — le fond du survol en heritait. Meme piege que sur les capsules de l'EDT
   (2 aout). La structure de `CoursRefRow` est desormais recopiee telle quelle, ce qui ramene au
   passage la **troncature** (le nom arabe debordait) et l'**infobulle** des deux noms complets.
   **Regle** : « comme X » ne veut pas dire les memes classes, mais le meme MONTAGE.

**LISERE DES CARTES RENFORCE** (demande utilisateur), par un **jeton dedie `--card-border`** et non
en touchant `--line`. Mesure : la bordure tenait a **1,18:1** sur blanc, a la limite du visible ;
elle passe a `warm-300` (**1,68:1**), deja la valeur des bordures de champ — cartes et champs portent
donc le meme trait. En sombre, `#384a54` (1,81:1).
- **Pourquoi un jeton dedie** : `--line` habille AUSSI les lignes de la grille de l'EDT et, en theme
  sombre, tous les `border-warm-200` et separateurs de tableau remappes par le pont. Le renforcer
  globalement aurait alourdi tout cela.
- **Verifie dans le CSS EMIS** (`.next/static/chunks/*.css`) et non dans la source : le pont a deja
  ete casse deux fois faute de ce controle. Portee : les **75 fichiers** qui emploient `.card`, dont
  les 31 tableaux en `card p-0`. Les panneaux flottants (listes de l'EDT, selecteur de pays, palette
  de couleurs) ne sont PAS des cartes et gardent leur bordure propre.

**LE STYLE DES ENCADRES EST BIEN CENTRALISE** (question de l'utilisateur, verifiee) : `.card` est
definie une seule fois dans `globals.css`, sans aucune couleur en dur — que des jetons, ce qui a
permis la passe clair/sombre sans toucher aux 75 fichiers. Famille complete au meme endroit :
`.card-flush`, `.card-hover`, `.list-th/-td/-name/-th-compact`, `.section-title`, `.stat-label`,
`.input`, `.list-scroll`.
- **Incoherence relevee, non traitee** : `.card-flush` existe et n'est utilisee **NULLE PART** — les
  31 tableaux ecrivent `card p-0`. Deux facons de dire la meme chose, la moins explicite a gagne.
  `.card-hover` n'a qu'un seul usage. A trancher en fin de V1 : adopter ou supprimer.

#### 24 septembre 2026 (fin) — Le titulaire affiche pouvait etre un ANCIEN titulaire

Verification demandee la veille : la classe `ADUL-DA-BL1` a-t-elle un titulaire ? **Elle en a un**
(BELAID Djamila depuis le 20/07) — ma premiere conclusion (« donnee manquante ») etait FAUSSE. La
fiche classe a montre ce que je n'avais pas envisage : **un ANCIEN titulaire, BERRA Leila**, plus
deux remplacements historiques.

**LA CAUSE.** La requete du titulaire prenait toute ligne `is_main_teacher = true`, **closes
comprises** (aucun filtre sur `effective_from` / `effective_until`), et `new Map(...)` garde la
DERNIERE ligne rencontree pour une classe. Deux facons d'echouer :
1. **mauvais nom** — si la ligne close arrive en dernier, l'ecran annonce l'ancien titulaire ;
2. **aucun nom** — le cas observe. Un enseignant ne lit que **SA propre ligne** dans `teachers`
   (exception assumee du 5 aout, posee pour que son planning ne soit pas vide). La ligne de l'ancien
   titulaire lui revient donc avec `teachers` a **null**, arrive en dernier, et **efface le nom**.

`MAT-SM-BD1` fonctionnait par CHANCE : une seule ligne de titulaire, la sienne, qu'elle peut lire.

**Correctif** : bornes d'effet posees aux **cinq** endroits — les deux feuilles d'appel (eleves et
adultes) et les bulletins, qui portaient le meme defaut en sommeil. La bonne facon existait deja
dans le projet : la colonne « Classe actuelle » de la fiche enseignant bornait, elle. Le **perimetre
des classes d'un enseignant** est borne aussi (lignes 87-91) : un ancien titulaire voyait encore la
classe. Date du jour en composantes **LOCALES**, jamais `toISOString`.
- NB PostgREST : deux `.or(...)` chaines sont **combines par ET**, ce qui donne bien
  « (from nul ou passe) ET (until nul ou a venir) ».

**CE QUE CE DEFAUT ENSEIGNE** : il ne devient visible **qu'avec de l'historique**. Tant qu'une classe
n'a jamais change de titulaire, tout fonctionne. Un jeu de donnees propre ne l'aurait jamais montre ;
c'est la base reelle, qui porte desormais des remplacements et un changement de titulaire, qui l'a
fait sortir. **A retenir pour les prochaines verifications a l'ecran** : privilegier les objets qui
ont vecu (classe avec historique, eleve reinscrit, foyer avec deux tuteurs) — ce sont eux qui
revelent, pas les objets neufs.

**ET UNE LECON DE METHODE, a mes depens** : j'avais conclu « la classe n'a pas de titulaire » a
partir du seul code, sans que rien ne l'etablisse. La fiche classe a suffi a demonter la conclusion
en une capture. **Ne pas conclure sur une donnee qu'on n'a pas regardee**, meme quand le
raisonnement semble fermer.

#### 29 septembre 2026 — Resp. pedagogique + secretaire : le POINT 3 EST CLOS. Puis chantier RLS, lots 1 et 3

Les deux derniers roles du plan eprouves a l'ecran. **Quatorze defauts, AUCUN de
droits** : la RLS tenait. Ce qui ne tenait pas, ce sont les endroits ou
l'application se contredit elle-meme. Le fil rouge de la journee, enonce ici
parce qu'il vaudra pour les prochaines passes : **un correctif applique a une
copie sur quatre, un menu qui ferme ce que sa page autorise, une carte qui tait
sa regle quand sa voisine l'annonce, un droit accorde en base sans ecran pour
l'exercer.** Rien de tout cela ne se voit en lisant un fichier isolement.

**TROIS SOURCES UNIQUES CREEES, 13 COPIES SUPPRIMEES**
- `ui/PasswordChecklist` : la liste des regles de mot de passe vivait dans
  QUATRE fichiers, avec quatre conditions d'affichage et trois couleurs pour la
  meme idee. C'est cette dispersion qui a produit le defaut signale : sur
  l'ecran de reinitialisation, la liste n'apparaissait qu'au `onBlur`, donc
  APRES avoir quitte le champ. Le correctif du 15 juillet, pose sur Mon compte,
  n'avait jamais atteint les autres copies. **La CONDITION d'affichage reste
  chez l'appelant** (elle depend de l'ecran : un mot de passe genere n'a pas les
  memes moments utiles qu'un mot de passe saisi) ; seul le RENDU est mutualise.
- `lib/auth/role-labels` : SEPT fichiers portaient leur table de libelles, avec
  QUATRE graphies du meme role. L'en-tete, lui, rendait la valeur BRUTE de
  `profiles.role` avec un `capitalize` CSS — d'ou « Responsable Pedagogique »
  sans accent, la base ne stockant pas des libelles. Le tableau de bord
  affichait donc DEUX libelles du meme role SUR LE MEME ECRAN. Deux formes
  deliberees (longue pour les fiches, courte pour les colonnes) ; valeur
  inconnue rend une chaine VIDE, jamais la valeur brute (regle du 16 aout).
- `lib/teachers/nom` : la meme fonction etait recopiee CINQ fois dans l'EDT,
  dont une seule omettait le prenom. Les capsules affichent desormais NOM puis
  prenom sur DEUX lignes, sans civilite (sur une seule, le `truncate` coupait et
  emportait le prenom qu'on venait d'ajouter).

**DEUX MENUS FERMAIENT CE QUE LEUR PAGE AUTORISAIT.** Un menu parent dont le
role n'est pas liste masque TOUS ses enfants, meme ceux qui listent ce role.
Le resp. pedagogique ne voyait AUCUNE feuille d'appel alors que l'enfant
« Adultes » le listait, que les deux pages lui donnent le perimetre complet et
que la vue « toutes les classes » du 4 aout l'y incluait nommement. La
secretaire ne voyait ni Gabarits ni Saisie des notes, alors que le 5 aout avait
elargi les selecteurs de perimetre POUR ELLE. Le droit existait, le lien
n'etait jamais rendu.

**BULLETINS OUVERTS A LA SECRETAIRE** (question de l'utilisateur : elle a acces
aux gabarits et a la saisie des notes et pas aux bulletins, « ce n'est pas
logique »). Les faits lui donnaient raison au-dela du menu : le bucket
`bulletins` lui accordait la LECTURE depuis le 25 juillet, ou elle est
NOMMEMENT listee — un droit QU'AUCUN ECRAN N'EXERCAIT. Meme signe que celui du
16 septembre sur les demandes de support : une policy que rien n'utilise signale
un ecran manquant, pas un droit en trop. Les QUATRE actions lui sont ouvertes
(elle peut etre amenee a faire celles d'un enseignant), migration
`open-bulletins-to-secretaire.sql` pour l'ecriture du bucket — sans quoi la
ligne d'archive se serait ecrite en base pendant que le PDF etait refuse.

**AUDIT DES LIBELLES DE MENU** (demande : est-ce coherent avec la charte ?).
Le principe est tenu partout — le menu abrege, le titre developpe — avec six
exceptions, toutes corrigees : « Saisie notes » agrammatical, « Annee scolaire »
au singulier vers une liste au pluriel, deux entrees de Communications qui
menaient a des pages sans lien lexical, « Stats reglements » familier,
« Financiers » seul adjectif de l'application, et **« Staff »**, un anglicisme
qui vivait a HUIT endroits. Devenu **« Equipe »** (proposition de l'utilisateur,
meilleure que mon « Personnel » : elle inclut les enseignants sans avoir a les
nommer) ; « Membre » pour le badge d'un destinataire individuel, une personne
n'etant pas une equipe. Verifie avant d'y toucher : dans la liste Utilisateurs,
« Staff » s'oppose a « Parents », donc il designait bien TOUT le personnel.

**CLE DE LECTURE DU JOURNAL — les entrees ANTERIEURES nomment les anciens
libelles** (ajoutee le 6 octobre, apres m'etre fait prendre moi-meme : j'ai
envoye l'utilisateur dans « Parametres -> Financiers », qui n'existe plus depuis
ce jour-la). Les entrees datees ne sont PAS reecrites — un journal est un
releve, le falsifier serait pire. Mais une instruction de navigation lue
froidement se prend pour le nom actuel, et c'est exactement le defaut de
`policies.sql` (05/08) : une documentation perimee inspire une confiance
qu'elle ne merite pas. D'ou cette table :

| dans les entrees anterieures au 29/09 | libelle REEL aujourd'hui | occurrences |
|---|---|---|
| Parametres -> **Financiers** | Parametres -> **Cotisations** (`/dashboard/cotisations`, page « Cotisations et taux ») | 8 |
| **Staff** (menu Communications) | **Equipe** | 21 |
| **Stats reglements** | **Statistiques** | 7 |
| **Saisie notes** | **Saisie des notes** | 9 |
| **Annee scolaire** (la LISTE) | **Annees scolaires** — la FICHE reste au singulier | 8 |

**DEUX PIEGES DANS CETTE TABLE**, a connaitre avant de « corriger » quoi que ce
soit :
- **`staff` est TOUJOURS JUSTE DANS LE CODE** — seul le LIBELLE AFFICHE a change.
  La route `/dashboard/communications/staff`, le fichier `staff-actions.ts`, la
  fonction `sendStaffMessage` et les tables `staff_time_entries` /
  `announcement_staff_recipients` sont inchanges et doivent le rester.
- **« Financements » existe bel et bien** : c'est le menu PARENT (Reglements /
  Statistiques / Situation financiere). C'est « Financi**ers** » qui a disparu.
  Deux mots voisins, un seul survivant — c'est ce qui m'a induit en erreur.

**Verifie le 06/10** : zero occurrence de « Financiers » dans tout `src`, le
renommage du 29/09 etait complet. Le nom perime ne survit QUE dans ce journal.

#### 1er octobre 2026 — LOT 2 des annonces : le CHANTIER RLS EST TERMINE

Dernier des trois lots, et le seul a porter un arbitrage METIER. Deux
durcissements de juillet y etaient inoperants depuis leur ecriture :
`announcements` portait `announcements_insert_scoped` (15/07) **et**
`announcements_tenant`, une `FOR ALL` sans role — **les policies permissives
s'ADDITIONNENT**, la seconde annulait la premiere. Idem sur
`announcement_staff_recipients`, dont le journal du 16/07 affirme qu'elle
« remplace la policy FOR ALL » : le remplacement n'avait jamais eu lieu.
Tout compte de l'ecole pouvait donc lire, par l'API REST, le CORPS de tous les
messages aux familles et la LISTE NOMINATIVE de leurs destinataires. L'ecran
etait ferme a l'enseignant depuis le 24/09 ; la base ne l'etait pas.

**LA REGLE (arbitrage utilisateur)** — un PERIMETRE et non une liste de roles,
meme esprit que `teaches_class` : j'ecris le message, je le lis ; j'en suis
destinataire, je le lis ; admin/direction tout ; resp. pedagogique tout ce qu'il
peut ENVOYER ; secretaire les messages aux familles ; enseignant le message de
SA classe et ceux adresses a toutes les familles.

**LE POINT DE SECURITE — `selected` EST FERME A L'ENSEIGNANT.** La regle « un
destinataire de ma classe suffit » lui aurait ouvert les messages adresses a
quelques familles choisies une par une. Or la fiche message affiche la liste
NOMINATIVE des destinataires : il aurait vu les autres familles ciblees, qu'il
n'enseigne pas. **La liste des destinataires est plus sensible que le
message** — c'est elle qui transforme « l'ecole a ecrit » en « ces familles-la
ont un probleme » (impaye, convocation, comportement). Un `selected` est
sensible PAR CONSTRUCTION : on ne cible quelques familles que pour une raison
particuliere. Si l'ecole veut que l'enseignant sache, elle le met en
destinataire d'un message a l'equipe — le canal existe et il est trace.
- Corollaire sur les messages a TOUTES les familles : il lit le MESSAGE (il est
  concerne comme toute l'ecole) mais PAS la LISTE. D'ou deux policies
  distinctes : `announcements` ouverte, `announcement_recipients` fermee.
- **Verifie des deux cotes** : `selected` a 0 pour l'enseignant, et
  `announcement_recipients` a 9 sur 10 — les neuf destinataires des trois
  messages de classe, jamais celui du `selected`.

**TROIS DEFAUTS TROUVES EN CHEMIN, chacun par une mesure et non par relecture**

1. **TROIS TABLES SUR QUATRE SE CLOISONNENT PAR JOINTURE.** Seule
   `announcements` porte `etablissement_id` ; les autres passent par
   `announcement_id IN (SELECT id FROM announcements WHERE ...)`. **Deuxieme
   fois en deux lots** apres `class_teachers` le 29/09 : le releve par
   `pg_policies` affiche `T=oui` dans les deux cas, il ne distingue pas une
   colonne propre d'une jointure. **Seule la garde en tete de migration fait la
   difference**, et elle l'a faite avant toute modification.

2. **RECURSION INFINIE ENTRE DEUX POLICIES (42P17)**, et c'est une erreur de
   conception de ma part. `announcements_select` lisait
   `announcement_staff_recipients` (« suis-je destinataire ? ») pendant que
   `ann_staff_recipients_select` lisait `announcements` (cloisonnement). Chacune
   declenchait l'autre. Parade : une fonction **`est_destinataire_annonce()` en
   SECURITY DEFINER**, affranchie de la RLS de la table interrogee — exactement
   ce qui avait ete fait le 5 aout pour `teaches_class`. **Le piege etait ecrit
   au journal ; je l'ai relu le matin meme et je l'ai reproduit.**
   - UNE seule fonction suffit : il n'y a qu'un sens a couper. Les trois autres
     tables continuent de lire `announcements` en SUBISSANT sa policy, ce qui
     reste voulu — leur perimetre ne peut alors jamais diverger de celui du
     message.
   - **Bon signe** : la recursion LEVE au lieu de rendre zero ligne. Le defaut
     etait franc. Une policy trop stricte aurait vide la cloche en silence.

3. **LE CORRECTIF N'AVAIT PAS PRIS, et le diagnostic l'a montre** : la fonction
   n'existait pas en base (`42883`). Cause probable, corrigee ensuite : les
   delimiteurs `$$` du corps de fonction, que certains editeurs SQL prennent
   pour une fin d'instruction et qui font executer le corps comme une requete
   independante. **Regle : dans une migration destinee a l'editeur SQL, nommer
   les delimiteurs (`$fn$`) plutot que `$$` nu.**

**LE PIEGE QUI COMMANDAIT TOUTE LA MATRICE DE LECTURE** : la cloche lit
`announcement_staff_recipients` avec une jointure **`!inner` sur
`announcements`**. Fermer cette table a l'enseignant n'aurait pas retire un
ecran — **sa cloche se serait videe**, et il n'aurait plus pu ouvrir les
messages qu'on lui adresse. La lecture suit donc le DESTINATAIRE, jamais le
role. Et le marquage « lu » est un UPDATE fait par le destinataire depuis le
navigateur : sans policy dediee (`ann_staff_recipients_read_own`), la cloche ne
se viderait jamais.
- PostgreSQL ne sait pas restreindre une policy a une COLONNE : le destinataire
  peut donc techniquement toucher aussi `email_status` de sa propre ligne. Cout
  accepte — donnee de suivi, et l'alternative serait une RPC pour un simple
  « marquer comme lu ».

**CE QU'IL NE FALLAIT PAS OUBLIER** : `staff_recipients_write_scoped` portait un
controle de role mais **AUCUN cloisonnement par ecole** — verifie dans
`pg_policies`, son `qual` ne contenait pas un mot d'etablissement. Supprimer la
`*_tenant` qui la masquait sans la corriger aurait ouvert les destinataires de
TOUTES les ecoles. Un durcissement partiel aurait ete pire que pas de
durcissement.

**L'ECRAN « MESSAGES ENVOYES » EST ROUVERT A L'ENSEIGNANT**, en lecture seule.
Il en avait ete exclu le 24/09 pour une raison devenue caduque : l'historique
etait filtre sur `published_by = lui`, donc VIDE. C'etait un constat
d'inutilite, pas une decision de principe — son perimetre existe desormais
vraiment, et « les parents de ma classe ont-ils ete prevenus ? » est une vraie
question d'enseignant.
- **AUCUNE garde de role sur la page, delibere** : le perimetre est pose en RLS,
  qui s'applique quel que soit le chemin. Une garde ici masquerait un ecran deja
  vide et finirait par diverger de la base (motif de l'onglet Assiduite, 14/08).
- Les FILTRES de l'historique sont desormais **derives des types reellement
  presents** au lieu d'une liste en dur — sinon l'enseignant aurait vu un filtre
  « Parents choisis » ne renvoyant jamais rien. Motif deja employe pour les
  classes et pour les compteurs de statut (16 juillet).
- Les deux ecrans d'ENVOI restent fermes : il ne communique que les devoirs.

**EFFET DE BORD HEUREUX** : plus rien ne dependant du role sur cette page,
`auth.getUser()` et la lecture du profil disparaissent — deux allers-retours de
moins, dont le poste le plus lourd du rendu (155 ms, mesure du 10 aout). Trouve
parce que le LINT a signale `redirect` et `role` devenus morts : une variable
inutilisee qui aurait DU l'etre, comme `t1Phone` le 16 aout.

**LECON D'OUTILLAGE, a mes depens** : mon premier script de controle avalait
l'erreur dans un `EXCEPTION WHEN OTHERS` sans l'afficher — six colonnes d'`ERR`
et aucune cause. Il a fallu un second script minimal avec
`GET STACKED DIAGNOSTICS` pour obtenir `42P17`. C'est exactement le defaut
corrige le 9 aout sur l'ecran d'authentification, reproduit dans mon propre
outillage. **Un controle doit dire POURQUOI il echoue**, sinon il transforme une
panne franche en mystere.

**CE QUE LE CONTROLE N'A PAS PROUVE** : `class` ressort a 3 pour l'enseignant,
soit tout le reel. Trois ANNONCES de classe, pas trois classes — si les trois
visent sa classe, le bornage fonctionne ; sinon il voit trop. Le test ne
distingue pas les deux. Meme limite que `teaches_class` le 29/09, et elle se
leve par un controle qui affiche, annonce par annonce, la classe ciblee et le
verdict de `teaches_class`.

---

**BILAN DU CHANTIER RLS (5 aout → 1er octobre)** : vingt-deux tables reprises en
trois lots, quatre tables mortes supprimees, et un principe partout le meme —
**le cloisonnement ne REMPLACE pas le controle de role, il s'y ajoute**. Les
ecrans concernes ecrivent directement depuis le navigateur : la RLS y est le
seul rempart, et aucune garde applicative ne protege d'un appel a l'API.

#### 1er octobre 2026 (suite) — AUDIT DES ECRITURES : lot 1 sur 5 (l'argent et les bulletins)

Point 3 de la liste du 01/10. Le chantier RLS venait de transformer des ecritures
qui passaient en ecritures REFUSEES selon le role : chaque appel sans `.select()`
devenait un faux succes potentiel. **Le lot 1 est fait, les lots 2 a 5 restent.**

**LA MESURE A CHANGE LE SUJET.** 243 ecritures dans `src`, dont **126 reellement
silencieuses** — et elles se divisent en deux formes, dont une que je n'attendais pas :
- **FORME A (52 appels)** : `await supabase...` **sans destructuration**. Le resultat
  n'est JAMAIS regarde : refus RLS, contrainte violee, panne reseau, tout passe.
- **FORME B (74 appels)** : `error` est lu, le nombre de lignes non.

La forme A **depasse la demande d'origine** : ce n'est pas un audit RLS, c'est un
audit de gestion d'erreur. Et **37 `insert` sont ECARTES a dessein** — un INSERT
refuse par la RLS leve bien `42501`, il est VISIBLE. Seuls UPDATE, DELETE et UPSERT
sont silencieux (la clause `USING` filtre les lignes avant l'ecriture). Ce tri divise
le travail par deux.

**`src/lib/supabase/ecriture.ts`** (`verifierEcriture`) : source unique du controle,
puisque le motif se repete ~67 fois. Son message nomme **LES DEUX causes possibles**
de « zero ligne » — droits insuffisants, ou element disparu entre-temps — au lieu
d'affirmer la plus probable : on ne peut pas les distinguer, et c'est exactement la
lecon de l'ecran de lien de reinitialisation du 24/09.

**L'ORDRE DU LOT EST L'EXISTENCE D'UNE GARDE EN AMONT**, pas le fichier :
1. l'argent et les documents publies (**fait**) ; 2. cascades EDT + ClassForm (22) ;
3. formulaires clients restants, 18 fichiers (~31) — **aucune garde serveur, la RLS
est le seul rempart** ; 4. server actions + `lib/database/*` + passage d'annee (~44),
gardees par `requireRoleServer` donc moins exposees ; 5. service-role (~15), ou aucun
refus RLS n'est possible mais ou la forme A reste un defaut.

**LE PLUS GRAVE DU LOT — le desarchivage d'un bulletin detruisait le PDF en premier.**
Le fichier etait retire du Storage AVANT le DELETE de la ligne. Un refus RLS ne levant
rien, on obtenait **le fichier detruit et la ligne restante** : une archive pointant
vers un document inexistant. Et un bulletin archive est **REMIS AUX FAMILLES** — c'est
aussi lui que l'historique de cloture agrege depuis le 09/08, precisement pour ne jamais
le contredire. **L'ordre est inverse** : la ligne d'abord, le fichier ensuite. Meme
inversion appliquee au justificatif d'une depense.

**QUATRE CAS NE DEMANDAIENT PAS TROIS LIGNES MAIS UN CHANGEMENT D'ORDRE.**
`handlePaymentSaved` affichait « Paiement enregistre. » **AVANT** d'ecrire le statut,
et poussait l'echec dans un `console.error`. Le motif etait le meme sur les quatre
ecritures de `family_fees` : la ligne enfant (paiement, reduction) est ecrite **et
controlee**, puis le RECAPITULATIF l'est **sans aucune garde**, puis l'etat local est
mis a jour comme si tout avait reussi. Resultat concret : la reduction existe, le
montant du ne change pas, **l'ecran affiche le bon chiffre et la base le mauvais**, et
l'ecart n'apparait qu'au rechargement. C'est la famille de bugs du 17/07 (calcul
comptable divergent dans 3 sous-menus) par un autre chemin.
- Quand l'enfant est ecrit mais pas le recapitulatif, le message **le DIT** (« le
  paiement est enregistre, mais le statut n'a pas pu etre mis a jour, rechargez »)
  plutot que d'annoncer un echec global qui ferait tout recommencer pour rien.
- **A SIGNALER SANS L'OUVRIR** : ces deux ecritures devraient etre **UNE TRANSACTION**
  (une RPC), pas deux appels successifs. Le controle rend l'incoherence VISIBLE, il ne
  la supprime pas. Chantier a part.

**FAUX POSITIF DE MA PROPRE MESURE, a connaitre avant de corriger du sain** :
`PaymentModal:182` ressortait « sans `.select()` » alors qu'il est correct — le
`.select()` etait **11 lignes plus bas**, hors de ma fenetre de 9. Le releve
SOUS-ESTIME donc les cas sains sur les appels longs. **Il ne faut pas corriger sur sa
seule foi : chaque appel se lit.**

**PIEGE REPAYE** : l'apostrophe francaise a de nouveau sauté a l'ecriture par script
(« Erreur lors de l'enregistrement » → chaine JS non terminee, 12 erreurs de
type-check). **Reformuler sans apostrophe** est plus robuste que de l'echapper.

**Reste du point 3** : les lots 2 a 5 (~112 appels). Le motif et le helper sont poses,
le travail restant est mecanique — mais chaque appel se LIT, et une migration RLS se
double toujours d'une revue des boutons qu'elle rend inoperants.


#### 2 octobre 2026 — AUDIT DES ECRITURES TERMINE : lots 2 a 5, et un pattern mort

Suite du lot 1 (1er octobre). **Le point 3 du plan est clos.** Depart : 126
ecritures silencieuses, dont **52 au resultat JAMAIS regarde**. Fin : **6**, toutes
volontaires, et **0 en forme A**.

| | Depart | Fin |
|---|---|---|
| ecritures silencieuses | 126 | **6** |
| forme A (resultat jamais regarde) | 52 | **0** |

**LES SIX RESTANTES SONT DELIBEREES**, et il faut savoir pourquoi pour ne pas les
« corriger » plus tard : `api/audit-logs/purge` est le MEILLEUR du lot (il lit son
erreur ET renvoie le compte exact) ; `api/notifications/unsubscribe` ou zero ligne
est legitime (desinscription idempotente — un comptage serait une REGRESSION) ;
« Supprimer toutes les notes », ensemble dont l'erreur est lue ; et les trois de
`lib/database`, supprimees avec le pattern (voir plus bas).

---

**L'API DU HELPER S'EST OUVERTE SUR DEUX AXES** (`src/lib/supabase/ecriture.ts`),
et c'est la vraie lecon de conception du chantier.

1. **CIBLE contre ENSEMBLE.** Beaucoup d'ecritures portent sur un ensemble
   (`eq('class_id', ...)`, nettoyage avant reinsertion, cascade sur tous les
   creneaux) ou **zero ligne est le cas NORMAL** : une classe neuve n'a aucune
   affectation a effacer. `verifierEcriture` y aurait leve **A TORT** — le
   correctif aurait ete pire que le defaut. D'ou `*Lot`, qui ne couvre que
   l'erreur, et qui porte dans le code la raison de ne pas s'en servir ailleurs.
2. **LEVE contre REND LE MESSAGE.** L'emploi du temps signale par `toastError` +
   `return`, il ne leve pas : lever y remonterait **hors de tout `try`** et
   remplacerait un faux succes par un ecran casse. J'ai introduit exactement ce
   defaut avec `verifierEcritureLot` dans `doDelete`, puis corrige. D'ou quatre
   fonctions — deux concepts croises, chacune d'une ligne.
3. **UN CAS QU'AUCUNE DES QUATRE NE COUVRE** : les statuts apprenants en lot
   ecrivent sur **N identifiants LISTES**. Zero ligne y est un refus, et un compte
   INFERIEUR un refus **PARTIEL**, qu'un « au moins une ligne » laisse passer. Le
   controle compare le compte rendu au compte demande : « a porte sur 3 apprenants
   sur 7 ». Ecrit sur place, pas dans le helper — c'est un cas unique.

---

**« LA LIGNE D'ABORD, LE FICHIER ENSUITE » — QUATRE OCCURRENCES DU MEME DEFAUT.**
Bulletins (lot 1), documents de l'apprenant, documents de l'enseignant, discipline
(lot 3), puis `deleteTeacher` (lot 4). Le fichier etait retire du Storage AVANT le
DELETE de la ligne ; un refus RLS ne levant rien, on obtenait **le fichier detruit
et la ligne restante**. Sur un bulletin archive — document REMIS AUX FAMILLES — la
perte est sans retour. **C'est desormais une regle du projet.**
- Et en pire au lot 3, a cause du motif le plus repandu de ces ecrans :
  **`if (!error) { ... }` SANS BRANCHE ELSE.** L'echec ne produisait AUCUN message,
  la modale se fermait, la ligne restait affichee privee de son fichier. Un second
  clic ne rattrapait rien.
- Inverser ne coute rien : dans `deleteTeacher` les chemins sont deja en memoire
  (etape 2), et la cascade n'efface que les lignes, pas le contenu du bucket.

**DEUX CASCADES PARTAIENT SANS LEUR DECLENCHEUR.**
- **EDT, « Modifier toute la serie »** : l'insert du nouveau creneau partait meme
  quand la cloture de l'ancien avait ete refusee — il heurtait alors la contrainte
  d'exclusion GiST du 10 juillet, et l'utilisateur lisait **« duplicate key »**,
  message qui ne dit rien de la vraie cause et qui renvoie au bug corrige ce
  jour-la.
- **Temps de presence** : la suppression d'une absence retire les remplacements
  designes. Les deux ecritures etaient en forme A, donc les remplacements
  pouvaient etre retires alors que l'absence existait toujours — le creneau restait
  attribue a quelqu'un d'autre, soit **exactement l'incoherence que ce bloc est
  cense empecher**.

**`reopenYear` AVAIT L'ORDRE INVERSE.** Il annulait la cloture AVANT de supprimer
les instantanes : un echec laissait une annee redevenue vivante **SOUS un historique
fige**, ce que la conception du 9 aout interdit explicitement (« garder un
historique fige au-dessus de donnees redevenues vivantes le rendrait faux »). Dans
l'autre sens, un echec ne produit qu'un etat **LEGITIME** du modele — close mais non
archivee, cas que l'ecran sait deja montrer. **Regle generale** : quand deux
ecritures doivent aller ensemble, ordonner de sorte qu'un echec intermediaire
laisse un etat que le modele connait.

**LE PASSAGE D'ANNEE, deux autres defauts** : la passe fraiche des six audits de
`closeYear` etait en forme A, alors que ces lignes sont la **PREUVE du constat au
moment de la cloture** — on pouvait donc cloturer sur un constat jamais enregistre ;
et le marqueur `archived_at` laissait, en cas d'echec, des archives SANS marqueur,
donc un ecran qui reclame « archivez avant de choisir l'epuration ».

---

**L'OPTIMISME EST CONSERVE LA OU IL EST VOULU, MAIS IL SE DEFAIT.** La cloche pose
la coche AVANT d'ecrire, a dessein — pour qu'elle reponde tout de suite. En cas
d'echec elle se vidait a l'ecran et se remplissait de nouveau au rechargement, sans
un mot (symptome deja constate le 20/09). On retire desormais la coche et on dit
pourquoi. Meme traitement pour la bascule actif/inactif d'un enfant et le suivi
d'un devoir.

**LES STATUTS D'ENVOI NE BLOQUENT JAMAIS** (communications parents, equipe, support,
notifications) : l'email est **DEJA parti** quand on ecrit son statut. Interrompre
serait pire que le defaut. On journalise — ce qui suffit a ce qu'un statut reste a
`pending` sur un message parti ne passe plus inaperçu, et a ce que la fiche message
cesse de pouvoir mentir sur son compte rendu (defaut du 16 juillet).

**UN CATCH QUI JETAIT SON MESSAGE** (`handleSaveOrder`, gabarits) : il affichait
« Erreur lors de la sauvegarde de l'ordre. » quelle que soit la cause. Mon controle
aurait donc ete **inutile** — « vos droits ne le permettent pas » n'atteignait
jamais l'ecran. Le catch relaie desormais. C'est le defaut corrige le 9 aout sur
l'ecran d'authentification, retrouve ici.

**TROIS ECRANS N'AVAIENT AUCUN CANAL D'ERREUR** (temps de presence, documents
requis, referentiel, cloche) : `useToast` y est pose, canal standard du projet.

**EN SERVICE-ROLE, CE N'EST PAS LE MEME DEFAUT.** Aucun refus RLS n'y est possible :
le faux succes vise par ce chantier n'y existe pas. Restent la forme A et
« 0 ligne = succes » — que le 7 aout avait deja corrige pour `updateTenantUser`
mais **pas pour les cinq autres ecritures de la meme console**. Alignees.
- **Le point dur est LE DETACHEMENT DE SUPPORT** : c'est « ce qui retire REELLEMENT
  l'acces ». Son echec silencieux laissait l'editeur rattache a une ecole alors que
  le journal annonçait l'intervention fermee — l'incoherence du 6 aout, dans
  l'autre sens. Il crie desormais dans les journaux.
- **Les trois ROLLBACKS de `createTenant` etaient muets.** Leur echec laisse un
  etablissement orphelin, et la tentative suivante bute sur « ce slug est deja
  utilise » sans que rien n'explique pourquoi. Extraits dans
  `annulerEtablissement`.

---

**LE « REPOSITORY PATTERN » ETAIT MORT — 776 lignes ramenees a 148.**
Trouve en instruisant le lot 4 : j'allais corriger six appels dans `lib/database`,
puis j'ai mesure qui les appelait. **Quatre modules sur cinq sans AUCUN
importateur** (`classes`, `parents`, `payments`, `teachers`), et sur les dix
methodes de `studentRepository` **une seule appelee** — `getByParent`, une lecture.
- **Ce qui decide, c'est le precedent du 8 aout** : `authRepository` avait 8
  methodes mortes sur 10, dont une qui appelait **`signUp` depuis le NAVIGATEUR**
  en choisissant son propre role. Du code mort n'est pas neutre : **c'est un MODELE
  que quelqu'un recopiera** en croyant suivre l'architecture du projet.
- Et ces modules avaient le meme profil : ecrits AVANT le chantier RLS, leurs
  `update`/`delete` n'avaient ni controle de role, ni `.select()`, ni trace. Un
  `studentRepository.delete()` rebranche aurait perdu le comptage des dependances,
  le `logAudit` ecrit AVANT l'effacement, et rendu une erreur SQL brute.
- **Le pattern est abandonne de fait** : sept mois, zero branchement. L'architecture
  retenue est server actions pour les ecritures, requetes dans les pages pour les
  lectures. `students.ts` garde `getByParent` et porte **en commentaire** la raison
  de ne pas y remettre d'ecriture — sans quoi il redeviendrait le point d'extension
  qu'il n'est plus.
- Verifie avant : aucune reference dans tout `src`, **imports de TYPES compris**, et
  aucune dependance entre eux. Apres : **build complet vert** — c'est lui qui prouve
  qu'aucun import dynamique ne les atteignait.

---

**DEUX PIEGES DE METHODE, a ne pas repayer**
- **Mon releve SOUS-ESTIME les cas sains** : il cherche `.select()` dans une fenetre
  de 9 lignes, or `PaymentModal:182` l'avait **11 lignes plus bas** et ressortait a
  tort comme fautif. **Ne jamais corriger sur la seule foi du releve** — chaque
  appel se LIT.
- **L'apostrophe francaise saute a l'ecriture par script**, troisieme et quatrieme
  fois. **Reformuler sans apostrophe** (« Enregistrement impossible. ») est plus
  robuste que de l'echapper.
- **Le LINT a servi de filet** : il a signale `toastError` manquant dans deux
  `useCallback`, que mes nouveaux messages d'echec venaient d'y faire entrer.

**DETTE LAISSEE OUVERTE** : les deux ecritures de `family_fees` (ligne enfant +
recapitulatif) devraient etre **UNE TRANSACTION** (une RPC), pas deux appels
successifs. Le controle rend l'incoherence VISIBLE, il ne la supprime pas.


#### 2 octobre 2026 (suite) — POINT 4 : les trois bornages d'enseignant sont PROUVES

Les 29/09 et 01/10 avaient laisse trois bornages **indemontres** — le test repondait
« l'enseignant voit TOUT le reel », ce qui ne distingue pas « borne » de « pas
borne ». **La cause n'etait pas la methode : c'etait le CHOIX DE L'ENSEIGNANT.**
On interrogeait a chaque fois quelqu'un qui enseignait toutes les classes
concernees.

**LA RECONNAISSANCE A SUFFI A DEBLOQUER LE TEST** (`supabase/controles/01`).
Trois perimetres **disjoints** existaient deja en base :
    BELAID   -> ADUL-DA-BL1 + MAT-SM-BD1
    BERRA    -> MAT-SM-BL2 seule
    ZERROUKI -> AUCUNE classe active
**ZERROUKI est le temoin decisif** : si un bornage mord, elle ne voit rien ; sinon
elle voit tout. **Aucune donnee a creer pour les bulletins et les annonces** —
j'avais prevu de fabriquer une classe hors perimetre, c'etait inutile. La lecon :
**avant de construire un jeu de test, mesurer ce que la base contient deja.**

**LES TROIS BORNAGES, PROUVES** (`controles/02`, tout annule)
- **Bulletins** : les 4 archives visent MAT-SM-BD1. BELAID les voit, **BERRA
  AUCUNE**. Idem `bulletin_appreciations` (1) et `adult_bulletin_archives` (3).
  `teaches_class` mord.
- **Documents et discipline** : les deux tables etaient VIDES — un bornage sur une
  table vide est inobservable, d'ou une ligne creee sur un eleve de BERRA. Elle la
  voit, **BELAID ne la voit pas**. `teaches_student` mord.
- **Annonces de classe** : les 3 visent les classes de BELAID, **BERRA n'en voit
  aucune**. Et `selected` **n'est vu par PERSONNE** — conforme a la decision du
  01/10. `announcement_recipients` ressort a **9 sur 10** pour BELAID : les neuf
  destinataires de ses trois messages de classe, **jamais celui du `selected`**,
  exactement ce que le journal du 01/10 decrivait.
- Gratuitement au passage : `students` (45 reels, 5 et 6 vus, 0 pour le temoin),
  `enrollments`, `parents` — tous bornes.

**MON VERDICT AUTOMATIQUE ETAIT MAL ECRIT, pas le bornage.** Il a signale « BERRA
voit tout : a regarder » sur les documents et la discipline. Avec UNE SEULE ligne
en base, « BERRA voit tout » signifie « BERRA voit la seule ligne, qui est la
sienne » : le bon temoin etait **BELAID a 0**, et le detail le montrait sans
ambiguite. **Un critere automatique doit etre eprouve sur le cas limite — ici une
table a une ligne.**

**LES DEUX QUESTIONS OUVERTES PAR LE 02, CLOSES PAR LE 03**
1. **ZERROUKI ne voyait aucune annonce `staff`.** Deux lectures opposees : soit
   elle n'en est pas destinataire (normal), soit elle l'est et **sa cloche est
   vide a tort** — le piege signale le 01/10 (« fermer cette table a l'enseignant
   n'aurait pas retire un ecran, sa cloche se serait videe »). **Un compte ne
   pouvait pas trancher** : il fallait regarder qui est destinataire de quoi.
   Resultat : les 3 messages ont 3 destinataires chacun (ALLOUCHE, BELAID, BERRA),
   **chacun voit sa ligne ET son message**, et ZERROUKI est destinataire de
   **ZERO**. Son zero etait donc legitime. Aucun defaut.
2. **Aucune annonce « toutes les familles » n'existait** (les 7 etaient 3 `class`,
   1 `selected`, 3 `staff`) : cette branche n'etait jamais passee sous le test. Une
   `all_active` creee puis annulee est **vue par les trois**, y compris celle qui
   n'a aucune classe. Conforme.

**TROIS PIEGES PAYES EN ECRIVANT LES SCRIPTS, tous deja connus du journal**
- **Un CHECK sans rapport fait echouer le test** : `category` a refuse « Autre »
  (c'est `identite`), `severity` a refuse « avertissement » (c'est `punition`).
  Exactement le piege du 16 aout, ou un CHECK sur `gender` avait fait passer un
  echec pour un succes. **Correctif durable : le script LIT les valeurs acceptees
  dans `pg_get_constraintdef` et les affiche**, au lieu de les supposer.
- **J'ai durci la LECTURE et laisse l'ECRITURE devinee.** Le detail des annonces
  passait par `to_jsonb` (motif du 7 aout, qui rend NULL sur une colonne absente)
  — mais l'INSERT citait `target_type` en dur. La colonne s'appelle
  **`announcement_type`** : 42703, et le bloc entier a avorte avant son rapport.
  **Une precaution appliquee a moitie ne protege pas.**
- **Variables trompeuses** : `vu_bel`/`vu_ber` designaient « voit sa ligne » /
  « voit le message » dans une section, et BELAID/BERRA dans une autre. Renommees
  avant livraison — **un rapport trompeur est pire qu'absent**.

**CE QUI RESTE, ET C'EST MINCE** : le CHECK a revele une seconde variante du meme
ciblage, **`all_registered`** (« tous les contacts », non-inscrits compris).
Supposer qu'elle est couverte parce que `all_active` l'est serait l'erreur que ce
chantier combat. `supabase/controles/04` l'eprouve et affiche au passage les
**conditions reelles** des trois policies d'annonces — le depot n'en garde aucune
trace depuis la suppression de `policies.sql` le 5 aout, et la regle de ce jour-la
est « seule `pg_policies` fait foi ».

**LES QUATRE SCRIPTS SONT VERSES AU DEPOT** (`supabase/controles/`) : ce ne sont
pas des jetables. Ils sont **rejouables a l'identique** apres toute migration de
RLS, et c'est le seul moyen de verifier qu'un durcissement n'a pas vide un ecran
en silence. Tous suivent le motif du 13/09 : bloc `DO` a **exception volontaire**,
l'abandon est la sortie unique, rien n'est conserve.



**CONTROLE 04 — `all_registered` est CONFORME, et l'affichage des conditions a
trouve une anomalie que personne ne cherchait.**

La policy traite bien `all_registered` avec `all_active` pour l'enseignant : les
trois enseignantes voient le message. **Le point 4 est donc entierement clos.**

**MAIS LE RESPONSABLE PEDAGOGIQUE VOIT MOINS QUE SES ENSEIGNANTS.** Dans
`announcements_select` :
    responsable_pedagogique -> class, selected, all_active
    enseignant              -> class (borne) + all_active + all_registered
Un enseignant lit donc un message « tous les contacts » que son responsable
pedagogique ne lit pas.
- **Ce n'est PAS un trou de securite** : personne ne voit ce qu'il ne devrait pas.
  C'est une inversion de hierarchie, qui surprendra le jour ou un `all_registered`
  partira.
- **Chacune des deux regles du 01/10 est respectee prise ISOLEMENT**, et c'est ce
  qui explique l'ecart : « resp. pedagogique : tout ce qu'il peut ENVOYER » — et
  `announcements_insert` lui refuse effectivement `all_registered` (reserve a
  admin/direction/secretaire) ; « enseignant : sa classe et les messages adresses
  A TOUTES LES FAMILLES » — ce que `all_registered` est. Les deux regles se
  croisent sans que personne ne l'ait voulu.
- **ARBITRAGE DONNE (02/10 au soir, rien de code)** : le responsable pedagogique
  voit **les messages qu'il a ENVOYES** et **l'ensemble des messages des CLASSES**.
  - **A VERIFIER AVANT DE TOUCHER A LA POLICY** : cette regle semble **DEJA en
    place** — `published_by = auth.uid()` couvre ses envois, et sa branche comporte
    deja `class` **SANS bornage** (contrairement a l'enseignant, borne par
    `teaches_class`). Si c'est exact, **il n'y a rien a corriger** : la reponse
    tranche simplement que `all_registered` ne le concerne pas, et l'inversion de
    hierarchie relevee ci-dessus est **assumee**.
  - Mesurer d'abord, modifier ensuite : ne pas rouvrir une policy sur une
    supposition (regle du 5 aout, seule `pg_policies` fait foi).

**LE RESTE EST CONFORME, verifie ligne par ligne** (et c'est le second benefice de
l'affichage : ces conditions ne vivent nulle part dans le depot depuis le 5 aout) :
- **`ann_recipients_select`** : l'enseignant ne voit la liste des destinataires que
  pour `class` **ET** `teaches_class` — il lit donc le message « toutes les
  familles » sans en voir la LISTE. C'est le point sensible du 01/10, et il tient.
- **`announcements_insert`** : l'enseignant n'apparait dans **aucune** branche.
- **`ann_staff_recipients_write`** : admin, direction, comptable, secretaire,
  resp. pedagogique — l'encadrement sans l'enseignant (decision du 16/07).
- **`ann_staff_recipients_read_own`** (UPDATE) : `profile_id = auth.uid()`, ce qui
  permet a la cloche de se vider.
- **`est_destinataire_annonce(id)`** est bien en place dans `announcements_select`
  — la fonction `SECURITY DEFINER` qui a rompu la recursion 42P17 du 01/10.


#### 3 octobre 2026 — POINT 5 : les deux verifications d'ecran, et ce qu'elles ont donne

**Resultats OPPOSES, et c'est la lecon** : le libelle de role etait juste du
premier coup — la source unique `lib/auth/role-labels` (29/09) a tenu, le journal
d'activite affiche bien « Resp. pedagogique ». Le creneau d'une heure, lui,
cachait un defaut REEL. **Aucun test automatique ne mesure si un texte sort de son
cadre** : type-check, lint et build etaient verts depuis le debut.

**UN CRENEAU D'UNE HEURE AFFICHAIT SIX LIGNES DANS LA PLACE DE DEUX.** Sur la
capture, le TITRE DU COURS etait entierement invisible et le nom de la classe
coupe en deux.
- **La cause** : `dense` et `minimal` ne regardaient que `groupSize`, soit le
  nombre de creneaux cote a cote — la **LARGEUR**. **Rien ne regardait la
  HAUTEUR** : un creneau de 15 minutes recevait le meme contenu qu'un creneau de
  trois heures. Six lignes (cours, classe, NOM, prenom, salle, horaire) font
  ~70 px pour ~51 px utiles ; le conteneur etant en `flex` + `overflow-hidden`,
  les lignes se compriment et le haut sort du cadre.
- **Ce qui rend le correctif simple** : l'amplitude de la grille est **FIXE**
  (7h-19h, `DEFAULT_START`/`DEFAULT_END`). Une heure vaut donc toujours un
  douzieme de la colonne — **la duree est un critere fiable, sans mesurer**. Elle
  est a la hauteur ce que `groupSize` est a la largeur.
- **La regle retenue (utilisateur)** : au-dela du seuil on ne rogne pas, on
  **CHOISIT** — classe + horaire, rien d'autre, et tout le detail en infobulle.
  J'avais propose de sacrifier deux lignes sur six (salle puis prenom) ; **choisir
  deux lignes utiles est plus lisible que d'en garder quatre a moitie**, et cela
  couvre du meme coup les creneaux de 30 minutes que ma version laissait deborder.
- **Exception en vue CLASSE** : le nom de la classe y est deja masque (redondant).
  Sans exception, un creneau court n'y afficherait que son horaire — le cours y
  reste donc affiche a sa place.
- `timeToMinutes` extraite dans `src/lib/edt/temps.ts` a son 2e usage : elle ne
  pouvait pas venir de `DayColumn`, **qui importe deja `SlotCapsule`** — le cycle
  aurait ete immediat.

**L'INFOBULLE PASSE EN LIGNES EMPILEES** (demande utilisateur) : elle rendait
« cours, MAT-SM-BL2, BERRA Leila, de 09:00 a 10:00, presence validee », une phrase
a lire en entier pour y trouver un detail.
- **Le point qui compte** : ce texte servait **AUSSI d'`aria-label`**. Le
  transformer aurait degrade l'accessibilite **sans que ca se voie** — les
  virgules y marquent les pauses d'un lecteur d'ecran, et « de 09:00 a 10:00 »
  s'entend mieux qu'un intervalle. Les deux lectures sont donc **SEPAREES** :
  meme contenu, deux formes (ecoute / lecture des yeux).
- `content` de `Tooltip` accepte un `ReactNode` : rendu en JSX empile, sans
  artifice de `
` ni `whitespace-pre-line`.

**PIEGE DE SEANCE** : j'avais commite sans pousser (« je pousse quand vous
voulez ») — l'utilisateur a teste l'etat d'avant et m'a envoye une capture du
defaut deja corrige. **Une verification a l'ecran suppose le deploiement : pousser
AVANT de demander de regarder.**

**A SURVEILLER** : l'amplitude **7h-19h est EN DUR**, alors que l'etablissement
parametre deja ses jours travailles. Une ecole qui ouvrirait a 8h perdrait une
heure de hauteur utile pour rien. **Traite le meme jour** (voir ci-dessous) :
la borne descend a 8h et devient adaptative. Le parametrage par etablissement
reste a faire, mais son principal danger est leve.

#### 3 octobre 2026 (fin) — Grille a 8h, et le resp. pedagogique lit « tous les contacts »

**LA GRILLE DEMARRE A 8H** (decision utilisateur, **validee a l'ecran**). Les
capsules etant positionnees en pourcentage, passer de 12 a 11 heures affichees
rend ~5 px par heure (55 -> 60) : c'est exactement ce qui manquait au creneau
d'une heure corrige plus haut.
- **ET LA BORNE S'ELARGIT PLUTOT QUE DE MASQUER**, ce qui n'etait pas demande.
  Changer la borne seule aurait fait **disparaitre EN SILENCE** tout creneau
  anterieur a 8h : toujours en base, toujours actif, toujours compte dans les
  presences, mais invisible — et on ne l'aurait decouvert qu'en le cherchant.
  La grille s'ouvre donc jusqu'au creneau le plus matinal. Le defaut devient
  **impossible** au lieu d'etre surveille.
- Le calcul porte sur **`resolvedSlots`** (tous les creneaux, exceptions
  appliquees) et non sur la liste filtree : sinon la grille changerait de hauteur
  en passant d'une classe a l'autre, ce qui se lirait comme un defaut. Une fin a
  18:30 exige d'afficher l'heure 18, donc de monter la borne a 19.
- **C'est aussi ce qui rendra le reglage PARAMETRABLE sans danger** : il ne
  restera que 2 colonnes sur `etablissements` et 2 champs dans sa fiche, la
  logique de garde etant deja en place. `DayColumn` recoit deja les bornes en props.

**`all_registered` EST OUVERT AU RESPONSABLE PEDAGOGIQUE** (migration
`open-all-registered-to-resp-pedago.sql`, **jouee**). Il lisait `class`,
`selected` et `all_active` mais pas « tous les contacts », que l'enseignant voit :
une **inversion de hierarchie**, nee du croisement de deux regles justes prises
isolement (01/10). L'arbitrage de l'utilisateur tranche en faveur de la
visibilite.
- **LA LECTURE CESSE D'ETRE CALQUEE SUR LE DROIT D'ENVOI** pour ce type.
  L'**ECRITURE est INCHANGEE** : il ne peut toujours pas emettre un
  `all_registered`, reserve a admin/direction/secretaire. Lire ce qui part aux
  familles et pouvoir l'emettre sont deux choses differentes.
- La condition est **reprise telle quelle de `pg_policies`**, a un mot pres : on
  ne reecrit pas une policy de memoire (le depot a deja menti sur la RLS le
  5 aout). Le fichier porte une **garde** en tete (refus si la policy n'a pas la
  forme attendue) et une **verification** en fin — son execution sans erreur
  prouve donc qu'`all_registered` est bien dans la branche du resp. pedagogique.
- `supabase/controles/04-all-registered-et-conditions.sql` reste au depot : il
  rejoue la preuve **comportementale** (un message cree puis annule, lu sous
  trois identites) le jour ou l'on voudra la refaire.

**POINTS 1 A 5 CLOS.** La reprise se fait au **point 6 : l'import reel complet**,
qui est une manipulation de l'utilisateur — un vrai fichier, de vraies familles.
Les 4 lots sont livres depuis le 16/08, le lot 1 (doublons) eprouve des deux cotes.

#### 3 octobre 2026 (suite) — POINT 6 : l import reel est PASSE, et ce que l ecran seul a vu

Deux exports de l ancien logiciel de l ecole Bilal-Neuville (290 foyers, 210
lignes enfant), lies par `ID PARENTS` — 0 enfant orphelin. Resultat en base,
**verifie par requete** : 103 foyers et 176 apprenants ecrits, totaux coherents
(31+103 = 134 foyers, 45+176 = 221 apprenants). Rien de tronque.

**LA METHODE QUI A TOUT PORTE : faire lire le fichier produit par LE LECTEUR DE
L APPLICATION** (`analyserLignes` + `COLONNES` via `npx tsx`), et non par un
lecteur ecrit pour l occasion. Si l app refuse une valeur, elle la refusera a
l ecran. Le fichier est de surcroit un **CLONE du gabarit officiel** dont on ne
remplace que les lignes : cellules `inlineStr`, listes deroulantes et colonnes
en format texte sont celles que l app distribue, pas celles qu on aurait
devinees. **0 anomalie, 0 foyer bloque** avant meme le premier depot.

**L ANCIEN LOGICIEL CREAIT UN SECOND FOYER A CHAQUE REINSCRIPTION** : 13
personnes y figuraient deux fois. Le declencheur `guard-parents-unique-tutor`
les aurait refusees une par une. Fusion par identite de tuteur (union-find),
champs repris du plus fourni, enfants reunis.

**LE DEFAUT QUE MES CONTROLES NE POUVAIENT PAS VOIR.** Sur la capture de
l utilisateur : **sept apprenants pour trois enfants** chez MEHADHBI. Mes
controles annonçaient « 0 collision » et ils **disaient vrai** — ils comparaient
`(nom, prenom, date)` a l identique, et a ce jeu les sept lignes sont sept
personnes. **Les deux gardes en base auraient ete tout aussi aveugles.**
L ancien logiciel avait cumule DEUX fautes sur la meme famille : la date
decalee d un jour ET le prenom transpose (« Zakariya » / « Zakaryia »). Aucune
des deux prise seule n echappe a une comparaison stricte ; les deux ensemble,
si. **Le defaut n etait pas dans la mesure, il etait dans la question posee.**
- Rapprochement rendu FLOU mais **borne au foyer** : meme nom, prenom equivalent
  (identique, anagramme, ou 85 % de ressemblance) et dates a 7 jours pres. Le
  cloisonnement est ce qui rend la regle sure — deux cousins homonymes nes a deux
  jours d ecart existent, deux enfants du MEME foyer presque homonymes, non.
  13 enfants reconstitues a partir de 2 a 7 lignes chacun.
- **L ARBITRE EST LA COLONNE CLASSE**, et c est l ironie du lot : l utilisateur
  avait dit que les classes ne l interessaient pas, et elles ne sont PAS
  importees — mais la ligne qui en porte une est celle que l ecole a reellement
  utilisee pour inscrire l enfant. Elle a tranche la date ET l orthographe des
  trois cas (Djibril 03-06, Kacem 11-05, Zakariya-Ilyes 12-05). On s en sert
  pour choisir, puis on la jette. A defaut de classe : le plus petit ID, les
  exemplaires etant des reinscriptions.
- **CE QUI N A PAS ETE TRANCHE** : HIDAOUI `JASSIM` / `Jessim`, 83 %, **meme
  date exactement**. Chez MEHADHBI les dates DIFFERAIENT, ce qui excluait des
  jumeaux ; ici elles sont identiques, ce qui est precisement a quoi des jumeaux
  ressemblent. Laisses SEPARES et signales : **deux fiches en trop se
  suppriment, un enfant fondu dans un autre est perdu sans qu on le voie.**
  L asymetrie du cout decide, pas la vraisemblance.

**UN CONTROLE QUI NE MESURE RIEN ANNONCE « 0 ».** Mon comparateur de collisions
avec le seed trouvait **0 eleve** dans `seed-parents-students-bulk.sql` (le
genre est insere entre le prenom et la date, mon motif l oubliait) et concluait
« 0 collision » — un zero obtenu en ne comparant rien. Il affiche desormais le
nombre de lignes REELLEMENT lues (52 tuteurs, 45 eleves) et crie si c est trop
peu. Meme famille de piege que le 16 aout et le 02 octobre.

**AUTRES CORRECTIONS, chacune sur un signal VERIFIABLE** (et non sur une
impression) : une inversion NOM/prenom (`ABDELKADER Benabbou` -> `BENABBOU
Abdelkader`, son prenom etant le nom de SES enfants) ; un tuteur `????? ????`
retire (pas une lettre) ; `REDJEM EPOUSE` -> `REDJEM`. **Deux faux positifs
ecartes apres verification** (`BEGGALI Abdelaziz`, `TAIB HAMANI Saber` portent
bien le nom de leur enfant), et **38 meres sous leur nom de jeune fille NON
touchees** : ne pas porter le nom de l enfant est le cas normal.

**DECISIONS DE PERIMETRE** : 172 foyers sans enfant ecartes (l ecran cree un
foyer AVEC ses apprenants, il ne sait pas faire autrement) ; 9 adultes mis de
cote — neuf fois sur dix **le parent lui-meme**, inscrit en cours adultes, et
dans l app un adulte est un tuteur de `parent_class_enrollments`, jamais une
ligne `students` ; 3 permutations tuteur 1/2 pour que l email obligatoire soit
porte par le tuteur 1 ; 2 foyers sans aucune adresse ecartes. **Tout l ecarte
est reporte** dans un classeur de complement (206 lignes avec leur motif) —
rien ne disparait en silence.
- **11 informations medicales sauvees** de la colonne « Commentaire » avant de
  jeter le reste, dont deux allergies (une avec diabete de type 1). Le gabarit
  n a pas de champ pour les accueillir ; elles sont donc a ressaisir, mais elles
  ne sont pas perdues. Les 47 « Non / RAS / Aucun » sont ecartes : ils ne disent
  rien.

**A CONNAITRE** : `import_foyer` ecrit `enrollment_date = CURRENT_DATE` et tire
le prefixe du numero de la meme date — tous les importes sont donc « inscrits
le 03/10/2026 » (`ELV-202610-xxx`). L export ne portait aucune date
d inscription : il n y avait rien de mieux, mais les fiches ne refletent pas
l anciennete reelle des familles. La fonction recopie aussi adresse, ville, code
postal et contact d urgence du tuteur 1 **sur chaque fiche enfant** — d ou
l importance du nettoyage d adresse (le code postal valait « 0 » dans 95 cas sur
118, et la voie contenait souvent code postal ET ville).

**`.gitignore` : `/*.xlsx` a la racine.** Les exports et les fichiers d import
portent les donnees personnelles de 290 familles et n ont rien a faire dans un
historique git, qui ne s efface pas. La regle ne vise QUE la racine : le gabarit
de `public/` reste suivi (verifie).

**LE POINT 6 EST CLOS**, eprouve avec de vraies donnees et verifie a l ecran par
l utilisateur (MEHADHBI a 3 apprenants, `BENABBOU Abdelkader` dans le bon ordre,
adresse/ville/code postal correctement separes).

#### 3 octobre 2026 (fin) — Les NOTES MEDICALES entrent dans l import

Demande de l utilisateur apres la livraison du point 6 : les onze informations
de sante extraites de l export restaient a ressaisir a la main, « cela me gene
beaucoup ». Elles sont desormais importees.

**RIEN A CREER COTE APPRENANT** : `students.medical_notes` existait deja et la
fiche l affichait deja (FloatTextarea « Notes médicales »). Il ne manquait que
le CHEMIN vers ce champ. Verifier avant de proposer une colonne a-t-il evite une
migration de table inutile.

**LE POINT QU IL NE FALLAIT PAS RATER** : `COLS_ENFANT` (ImportClient) n est pas
une liste d affichage — **c est elle qui construit la charge envoyee au
serveur**. Une colonne ajoutee au catalogue mais oubliee la aurait ete lue dans
le fichier, affichee a l ecran, et **jamais enregistree**. Une perte
silencieuse, le pire des resultats. Le commentaire du code le dit maintenant.
- Les notes medicales ont leur **propre ligne pleine largeur**, hors des quatre
  colonnes d identite : c est du texte libre (« Allergique au rachis
  +diabetique de type 1 »), illisible au quart de la largeur. Le choix des
  quatre colonnes serrees etait delibere, on ne le casse pas pour un 5e champ.

**MIGRATION `add-medical-notes-to-import.sql` — elle RAPIECE au lieu de
reecrire.** La forme habituelle serait de recopier les 200 lignes de
`import_foyer` avec deux lignes en plus ; elle ecraserait SANS RIEN DIRE une
derive eventuelle entre la base et le depot. On travaille donc sur la definition
REELLE (`pg_get_functiondef`), on n y remplace que deux passages avec des
ancrages tolerants aux espaces, et on LEVE si les ancrages ont bouge. Rejouable
sans effet (elle sort si `medical_notes` y est deja).
- `import_foyer` enumere ses colonnes une par une a dessein : sans la migration,
  la valeur serait arrivee dans `p_enfants` et aurait ete ignoree en silence.
- **Un apprenant deja enregistre n est jamais modifie** : les notes ne s ecrivent
  qu a la creation et se corrigent ensuite sur la fiche. Un fichier perime ne
  peut pas ecraser une allergie mise a jour entre-temps.

**DEUX NETTOYAGES decides en lisant le resultat, pas en theorie**
- **« COURS ADO » ecarte** : ce n est pas une note medicale mais une indication
  de cours, sur un garcon de 16 ans. Une fiche dont les « Notes médicales »
  disent « COURS ADO » abime le seul champ ou l on doit pouvoir faire confiance
  a une allergie.
- Le commentaire est repris sur **n importe quel exemplaire** d un groupe de
  doublons : sinon reunir les doublons aurait fait disparaitre l allergie que
  l un d eux portait. Majuscule initiale, pour que « orthophoniste » et
  « Orthophoniste » ne coexistent pas sur deux fiches.

**LE CONVERTISSEUR ENTRE AU DEPOT** (`scripts/import-bilalnotes/`, Python sans
dependance, + README). La VRAIE importation aura lieu apres le nettoyage
d avant-livraison, peut-etre dans une autre session : les regles eprouvees ce
jour — fusions de foyers, rapprochement flou borne au foyer, arbitrage par la
colonne classe, corrections d identite sur signal verifiable — ne pouvaient pas
rester dans un brouillon. Ecrit en Python et non en `.mts` comme les autres
scripts : reecrire en TypeScript des regles qui viennent d etre prouvees aurait
echange de la correctness contre de la coherence de forme.

**L INFOBULLE DES CHAMPS VERROUILLES NOMME ENFIN LE CHAMP** (signale a l ecran
par l utilisateur). Elle etait ecrite EN DUR et annoncait « le prénom » sur les
quatre champs d identite : on survolait la date de naissance et on lisait une
phrase sur le prenom. En ajoutant une phrase propre aux notes medicales, je
n avais fait que rendre l incoherence visible. Le groupe nominal et l accord du
verbe ne se derivent pas du libelle (« LA date de naissance SE CORRIGE », « LES
notes medicales SE CORRIGENT ») : table explicite pour les 5 champs de
l apprenant, et cote FOYER on CITE le libelle entre guillemets (« Tuteur 1 NOM »)
plutot que de tenir une seconde table d articles — precis, et aucune faute
d accord possible. Les 3 messages figes du fichier sont traites.

**LA HAUTEUR DU TABLEAU SE PARTAGE AU LIEU DE SE DEVINER** (signale a l ecran).
Apres un enregistrement, une barre de defilement apparaissait sur la page. Cause :
le tableau etait borne a `max-h-[78vh]`, une part FIXE de la fenetre, aveugle a
ce qui le precede — des que le compte rendu du dernier enregistrement s inserait
au-dessus, la somme depassait. Et cela EMPIRAIT a chaque enregistrement, le
compte rendu gagnant une ligne par foyer ecrit. `<main>` etant deja un conteneur
de defilement de hauteur definie, l ecran remplit sa hauteur (`h-full`) et le
tableau prend LE RESTE (`flex-1`) : plus aucune valeur a re-regler si un bloc
s ajoute. Le `min-h-[14rem]` est un PLANCHER — si le haut devient tres long,
c est la page qui defile plutot que le tableau qui se reduit a une bande.

**Verifie** : 24 colonnes au gabarit, 176 lignes lues par le lecteur de l app,
**0 anomalie / 103 foyers / 0 bloque**, et les 10 notes medicales relues une par
une. Type-check vert, 0 erreur de lint.

**Reste a jouer** : la migration. Et au moment de la vraie importation, trancher
la paire HIDAOUI (`JASSIM` / `Jessim`, meme date — doublon ou jumeaux) et dire
si « totale » inclut les 172 foyers sans enfant, qui restent hors de portee de
cet ecran.
#### 4 octobre 2026 — PROCEDURE DE MIGRATION : un registre, et ce que la mesure a corrige

131 migrations, et **rien en base** ne disait lesquelles etaient appliquees : la
seule trace etait une liste de cases a cocher dans ce fichier, tenue a la main,
dont j avais constate le 2 octobre qu elle avait **decroche deux fois**. Un suivi
manuel decroche, et il decroche en silence.

**LE COEUR DE LA PROCEDURE N EST PAS LE REGISTRE, C EST L ORDRE.**
`supabase/migrations/README.md` tranche une question que le projet n avait jamais
ecrite, et dont les deux erreurs ont deja ete faites ici :
- **ADDITIF** (colonne, table, policy permissive) → **migration d abord** ; le
  code en place ignore l ajout. Piege de ce sens : croire que la migration
  suffit — le 24/09, l ecran du comptable n avait pas son menu parce que le code
  n etait pas pousse.
- **RESTRICTIF** (RLS durcie, contrainte, colonne retiree) → **CODE d abord** ;
  sinon l ancien code echoue, et souvent **en silence**. Le 29/09, la migration
  RLS du lot 3 aurait rendu des boutons inoperants sans un message.
- Test en cas de doute : « si je joue le SQL maintenant et que le code reste
  celui d hier, qu est-ce qui casse ? »

**CINQ TROUVAILLES, toutes par la mesure**

1. **REJOUER LES MIGRATIONS DANS L ORDRE NE MARCHE PAS**, et je l ignorais en
   ouvrant le chantier. Le README de `supabase/restore/` le disait deja : elles
   sont **incrementales**, les tables centrales venaient de `schema.sql`
   supprime le 5 aout, et le premier `ALTER TABLE` echoue sur une base vide. La
   reconstruction passe par l **instantane date** puis les migrations
   posterieures — d ou le mode `--depuis` du script.
   - **VALIDATION CROISEE** : le script compte **92 migrations avant le 6 aout
     et 40 apres** ; « 92 » est exactement le chiffre que ce README annoncait de
     son cote, sans que l un connaisse l autre.
   - **L instantane a presque deux mois de retard** : il ignore tout le chantier
     RLS d aout-septembre. Son README dit de le regenerer avant tout usage, et
     la commande `pg_dump` y est.

2. **UNE MIGRATION SUPPRIMEE DU DEPOT — ET MON ALERTE ETAIT FAUSSE.**
   `add-absence-replacement-designation.sql` ajoutait une colonne, un index, une
   fonction et son trigger, puis a ete supprimee. J ai annonce que la base
   portait peut-etre **trois objets sans source**. **VERIFIE EN BASE le 04/10 :
   aucun orphelin.**
   - la **fonction et son trigger** sont recrees par DEUX migrations presentes
     (`guard-presence-absence-exclusivity`, entree le 13/08 a 21h52, et
     `drop-absence-period-for-slot-based-absences`, le 14/08 a 00h34) : le
     contenu utile avait ete **reporte la veille** de la suppression ;
   - la **colonne et son index** n ont plus de source, mais ils **n existent
     pas** en base — l approche fut abandonnee avant d etre jouee ;
   - et **le code n y fait aucune reference** : il utilise
     `replaced_profile_id`, qui pointe en sens inverse.
   **POURQUOI J AI ALERTE A TORT** : mon critere etait a moitie — « fichier
   connu de git, absent du disque » donc « objets peut-etre sans source ».
   L etape suivante, verifier si ces objets sont **recrees ailleurs**, tenait en
   une commande et je ne l avais pas faite. *Un signalement qui ne distingue pas
   « a verifier » de « casse » use la confiance qu on lui accorde.*
   → Le script ANALYSE desormais le fichier disparu (extraction de ses objets,
   recherche dans les fichiers presents) et parle de « a verifier EN BASE », pas
   d orphelin : il ne peut pas savoir si l objet existe. Le resultat du 04/10 est
   consigne dans le fichier, pour que personne ne refasse l enquete.

3. **AUCUNE DES 131 NE DETRUIT DE DONNEES AU REJEU.** Mesure sur les ecritures
   reelles : toutes bornees par un `WHERE` ou protegees par `ON CONFLICT DO
   NOTHING`. Le pire cas est un **echec franc** (« existe deja »), jamais un
   degat silencieux — et l editeur SQL etant transactionnel, une migration qui
   leve n applique rien. Cela a change le plan annonce : plutot que 47
   avertissements en tete de fichier, la rejouabilite devient une **colonne du
   registre**.
   - `fix-student-numbers-add-month.sql`, que je redoutais destructrice, est
     bornee par `WHERE student_number LIKE 'STU%'` : apres la premiere passe
     elle ne touche plus rien. **Ma crainte etait fausse, et c est la LECTURE
     qui l a montre.**

4. **MON PREMIER CRITERE D IDEMPOTENCE ETAIT FAUX DANS LES DEUX SENS.** Un grep
   sur `IF NOT EXISTS|OR REPLACE` annonçait « 127/131 rejouables ». Or
   `harden-purge-school-year.sql` est rejouable par une garde **semantique**
   (`RAISE NOTICE` + `RETURN`) invisible au grep ; et surtout le critere ne
   distinguait pas « la migration ecrit » de « la migration cree une fonction
   qui ecrira plus tard » — `purge-school-year.sql` ressortait « UPDATE de
   donnees » alors qu elle ne fait qu un `CREATE OR REPLACE FUNCTION`.
   **Correctif : retirer les corps delimites par des dollars AVANT de chercher.**

5. **60 ATTESTEES, 72 PRESUMEES.** Les cases cochees de ce fichier attestent
   d une application reelle ; le reste n est que presume. Le registre marque la
   difference au lieu de l effacer — un « presume » faux se decouvre un jour, et
   il faut alors savoir qu on ne l avait jamais verifie.

**L OUTILLAGE** (`scripts/migrations-etat.mjs`, 4 modes). Le SQL ne sait pas lire
un dossier, et ce projet n ouvre **pas** de connexion sur la production depuis le
poste : le script fait donc la seule moitie qu il peut faire — lire le depot,
calculer les empreintes — et **produit un bloc a coller**. Rien n est applique
automatiquement, et le bloc de comparaison s annule lui-meme (motif de
`supabase/controles/`).
- **DEUX PIEGES D EMPREINTE, chacun reparant un faux ecart** : (a) **CRLF → LF**
  avant calcul, sinon la meme migration aurait deux empreintes selon la machine
  (ce depot convertit les fins de ligne a la sortie de git) ; (b) les **appels** a
  `enregistrer_migration` sont exclus du calcul — une migration ne peut pas
  porter sa propre empreinte, l ecrire change le fichier. C est ce qui permet a
  chaque migration de porter son enregistrement **en derniere ligne** : un seul
  collage, et personne ne peut oublier de cocher une case.

**TROIS DEFAUTS DANS MON PROPRE SCRIPT, trouves en l executant** — dont un qui
compte : le filtre d empreinte retirait **toute** ligne contenant
`enregistrer_migration(`, donc aussi celle qui **definit** la fonction ; changer
sa signature n aurait pas change l empreinte du fichier. Plus : une migration non
commitee, sans date git, etait triee **en tete** alors qu elle est la plus
recente ; et le rapport affichait `undefined` pour sa date.

**TROIS DEFAUTS DANS L ANALYSEUR DE FICHIERS DISPARUS**, tous trouves en
l executant — et le deuxieme est le motif que ce projet paie pour la 4e fois :
- **`git show <sha>^:fichier` ECHOUE SOUS WINDOWS.** `execSync` passe par
  `cmd.exe`, ou `^` est le caractere d **echappement** : git recevait
  `<sha>:fichier` et cherchait le fichier dans le commit qui l avait SUPPRIME,
  ou il n existe plus par definition. **`~1`** fait la meme chose sans caractere
  special.
- **Et le `catch` etait MUET** : l echec devenait « 0 objet extrait », donc un
  verdict rassurant « rien d orphelin ». *Un controle qui ne mesure rien annonce
  0.* L echec est desormais porte jusqu a l affichage (« NON CONCLUANT »), et un
  fichier non vide d ou l on n extrait aucun objet est declare **anomalie du
  script**, pas resultat.
- **LES BACKTICKS NE SURVIVENT PAS A UN PYTHON INLINE** : bash a pris ceux d un
  COMMENTAIRE pour une substitution de commande, a « execute » deux noms de
  colonnes (« command not found ») et les a remplaces par du vide — le
  commentaire disait « la colonne  et son index ». La regle du projet existait
  (les correctifs delicats passent par un FICHIER) et je l ai enfreinte. Le
  journal notait le piege pour les apostrophes et les antislashs ; **les
  backticks s y ajoutent**.

**`supabase/schema-export.sql` SUPPRIME** : 0 ligne, aucune reference, et son nom
laissait croire qu il contenait un export.

**RESERVE POSEE DANS LA PROCEDURE** : elle dit « sauvegarde avant migration »,
mais **la restauration n a jamais ete eprouvee**. Une sauvegarde dont on n a
jamais teste le retour arriere est une intention, pas un filet. C est ecrit comme
tel — le vrai garde-fou reste de ne jouer qu une migration qu on a relue.

**Verifie** : 41/41 tests, type-check vert, 0 erreur de lint, build complet, et
les 4 modes du script executes.

#### 3 octobre 2026 (fin) — POINT C : la deconnexion de la console n effacait rien

Arbitrage de l utilisateur : **corriger le CLIC MANUEL** ; l inactivite
automatique de la console reste en place. **Et cela explique le souci du
10 aout, reste sans diagnostic.**

**TROIS ECARTS QUI SE CUMULAIENT**
1. **SERVEUR** — la purge etait conditionnee a `pathname === '/login'`, une
   egalite **stricte**, et la branche `/superadmin/login` **rend la main AVANT**
   cette ligne. Le traceur est `httpOnly` : **seul le serveur peut l effacer**.
   Il survivait donc a la deconnexion, avec un horodatage perime.
2. **Le cookie porte le DOMAINE ENTIER** (`.bilaleducation.fr`), donc il est
   **PARTAGE** entre la console et les ecoles. L editeur qui quittait la console
   gardait un `lastActivity` perime, et son **entree suivante dans une ecole le
   deconnectait aussitot** — le montage exact du « double login » du 12 juillet,
   sur l autre domaine. Le symptome du 10 aout (« les ennuis apparaissent » apres
   console → ecole → console) s explique par la ; le correctif du theme n avait
   fait que deplacer le temoin, ce que le journal de ce jour-la soupconnait.
3. **CLIENT** — `handleLogout` faisait `router.push`, une navigation **souple**,
   et **DANS le `try`**. Cote ecole, le correctif du 12 juillet reposait sur une
   navigation **DURE placee HORS du try** : un `signOut()` qui echoue laissait
   l editeur sur place, **apparemment connecte**. Motif recopie.

**CE QUI FERME LE DEFAUT** : `CHEMINS_DE_PURGE` + `doitPurger()` — la liste des
chemins qui effacent les traceurs vit a **un** endroit, et elle est testee.
**Egalite stricte et jamais `startsWith`**, qui accepterait `/loginbidon` ou
n importe quelle route future commencant par ces lettres.
- La purge est posee **dans** la branche console, et **pas sur sa premiere
  sortie** : un editeur deja connecte qui arrive sur cet ecran est simplement
  renvoye vers sa console — sa session est valide, la lui retirer serait une
  punition sans rapport.

**UN TEST DE CABLAGE, ET IL A ETE VU ROUGE.** `doitPurger` dit la REGLE ; un
test qui s arreterait la **passerait au vert sur un cablage absent**, puisque la
branche console rend la main avant la purge de fin de fonction. Un second test
lit donc `proxy.ts` et exige `purgerTraceurs` dans les 30 lignes suivant le test
de chemin. **Eprouve en le cassant** : purge retiree a la main, test rouge ;
purge remise, test vert.

**ET LE LINT A RATTRAPE MON PROPRE CONTROLE.** Mon script devait retirer
`router` devenu inutile ; il a conclu « encore utilise » **parce que mon
commentaire tout neuf mentionne `router.push`**. Le lint l a signale : variable
assignee jamais utilisee. Motif du 16 aout — *une variable inutilisee peut etre
une variable qui aurait DU l etre*.

**Verifie** : 41/41 tests, type-check vert, 0 erreur de lint (517 avertissements,
niveau inchange), build complet. **Reste a verifier a l ecran** : se deconnecter
de la console, se reconnecter, entrer dans une ecole.

#### 3 octobre 2026 (fin) — TESTS DE SESSION, LOT 2 : la purge et l ecrivain unique

Les deux defauts de **CABLAGE** du 11 aout, fermes par deux tests de nature
differente. `proxy.ts` perd **43 lignes** et n en gagne que 12.

**A. LES EN-TETES DE PURGE, en fonction pure** (`src/lib/auth/session-cookies.ts`).
`purgerTraceurs` etait une closure manipulant un `NextResponse` : la tester
exigeait de tirer tout Next dans le lanceur. Ce qui porte la REGLE — construire
les chaines `Set-Cookie` — est extrait ; le middleware ne garde que l emission.
Les chaines attendues sont **recopiees du code qui tournait avant l extraction**,
donc le test est lui-meme la preuve que rien n a bouge.
- **La variante SANS domaine ne doit JAMAIS disparaitre.** Avant
  `NEXT_PUBLIC_SITE_URL`, les cookies etaient attaches a l hote seul ; un
  navigateur ayant traverse ce changement en detient un sans domaine, et ne
  purger qu avec domaine le laisse vivre — sa seule presence rouvrait la boucle
  sur `/login`.
- **`Path=/` et `Max-Age=0` sur CHAQUE en-tete** : un navigateur n apparie un
  `Set-Cookie` a un cookie existant que sur **(nom, domaine, chemin)**. Un `Path`
  different ne supprimerait rien — il poserait un second cookie vide en laissant
  l ancien en place.
- **Une chaine vide n est pas un domaine** : `Domain=` serait un en-tete
  invalide, **silencieusement ignore**, donc une purge qui parait faite et ne
  l est pas. `sessionCookieDomain()` rend `undefined` en local, mais un appelant
  pourrait passer `''`.

**B. UN SEUL ECRIVAIN — controle STRUCTUREL des sources.** Aucun test de
comportement n attrape le defaut du 11 aout : **deux ecrivains pour un meme
cookie se comportent parfaitement, chacun de son cote**. Il faut regarder la
FORME DU CODE. Le test lit les 280+ sources de `src`, **retire les commentaires**
(motif du 18 juillet : un classifieur non-commentaire — sinon il sonnerait sur
les commentaires qui RACONTENT le defaut, nombreux a dessein) et exige :
- le nom du cookie **declare a un seul endroit** du projet ;
- **aucun `document.cookie`** dans tout `src` : le controle porte sur
  l ECRITURE elle-meme et non sur le nom, la faute restant possible sous un
  autre nom ;
- et un garde-fou **« le balayage a bien lu quelque chose »** (plus de 200
  sources, `proxy.ts` present, du code connu trouve). *Un controle qui ne mesure
  rien annonce « 0 »* : trois fois paye (16 aout, 2 et 3 octobre), la quatrieme
  est prevenue.

**VU ROUGE AVANT D ETRE VU VERT.** Le controle structurel a d abord echoue **en
nommant `proxy.ts`**, qui declarait encore le cookie. **Un test qu on n a jamais
vu rouge ne prouve rien** — et celui-la aurait pu passer vert pour une faute de
chemin. Le nom ne vit desormais qu a un seul endroit.

**UN FAUX POSITIF ECARTE PAR LA LECTURE.** La ligne 344 redirige vers `/login`
**sans purger** : j allais le signaler comme un oubli. C est le renvoi de
`/superadmin` sur le domaine d une ecole — une route qui n existe pas la. **Ce
n est pas une deconnexion** : il n y a rien a purger, et l utilisateur peut etre
parfaitement valide. *Ne pas conclure sur une donnee qu on n a pas regardee.*

**UN COMMENTAIRE FAUX, supprime au passage.** Les lignes 9-12 decrivaient
`app-open` **AU PRESENT** (« Permet de distinguer... ») alors que le bloc **juste
en dessous** annonce son RETRAIT le 11 aout — deux commentaires **contradictoires
colles l un a l autre** — et affirmaient un traceur « persistant (30 j) » quand
il vit **1 h 20** depuis ce jour-la. Meme defaut que `policies.sql` le 5 aout :
une documentation perimee inspire une confiance qu elle ne merite pas.

**CE QUE CES TESTS NE PROUVENT PAS** : le comportement reel d un navigateur
detenant **deux cookies de meme nom**. Seul un navigateur le dirait.

**TROUVAILLE EN ATTENTE D ARBITRAGE — `/superadmin/login` N EST PAS PURGE.** La
purge est conditionnee a `pathname === '/login'`, une **egalite STRICTE**. Le
cookie etant pose sur `.bilaleducation.fr`, il est **partage entre la console et
les ecoles** : un editeur qui se deconnecte de la console garde un
`lastActivity` perime, et s il entre ensuite dans une ecole dans l heure qui
suit, le controle d inactivite le deconnecte aussitot. **C est le montage exact
du « double login » du 12 juillet**, et la piste notee le 10 aout sans avoir ete
verifiee. **Rien n a ete touche** : c est un changement de comportement sur le
mecanisme le plus fragile du projet, et il faut d abord le **SYMPTOME REEL** que
l utilisateur avait constate (reste connecte ? boucle ? deux connexions ?).

**Verifie** : `npm test` 36/36, `type-check` vert, `lint` 0 erreur, `build`
complet avec le middleware compile.

#### 3 octobre 2026 (fin) — PREMIER TEST AUTOMATISE : la decision de session

Le chantier note le 11 aout comme « ce qui manque encore » : ce mecanisme avait
recu **SIX correctifs en un mois**, tous trouves par l utilisateur **en
production**, et deux l avaient verrouille dehors. Choix de l utilisateur, avec
une precision qui a change le plan : **les equipes pedagogiques ne se connectent
pas pendant deux mois** (vacances d ete).

**CETTE PRECISION A AJOUTE UN CAS ET DONNE L ARGUMENT.** Mes cas s arretaient a
« session de 3 h » ; un retour de vacances, c est **60 jours** — le traceur a
disparu depuis longtemps et les deux fenetres (20 min, 24 h) sont franchies
ensemble. Et surtout : un defaut introduit maintenant **dormirait deux mois**
avant de tomber sur dix personnes le meme matin. C est l argument du test
automatise plutot que de la vigilance.

**J AI PRIS UNE INDICATION POUR UNE AUTORISATION.** « Pour lot 1 » n est pas un
go ; l utilisateur l a releve fermement. Aucune ligne n avait ete touchee (des
lectures seulement), mais **seuls « go » ou « ok » autorisent** — une phrase qui
nomme un lot exprime une preference, pas un accord.

**LE RECLASSEMENT DES SIX DEFAUTS a decide du perimetre.** Quatre vivaient dans
la DECISION (09/08 condition retiree, 11/08 garde « auth fraiche »), un dans les
CONSTANTES (13/07, duree du traceur), deux dans le CABLAGE (12/07 purge absente,
11/08 deux ecrivains). Un test de la decision en couvre quatre ; l invariant des
seuils le cinquieme ; les deux derniers sont le lot 2.

**`src/lib/auth/session-decision.ts`** — la decision, PURE : trois entrees
(`last_sign_in_at`, cookie traceur, instant), un verdict. Elle etait melee au
client Supabase, a `NextResponse` et a `signOut`, donc inverifiable : on ne
pouvait repondre a « que se passe-t-il apres deux mois ? » qu en attendant deux
mois.
- **LES SEUILS SONT DES PARAMETRES**, et ce n est pas de la decoration : c est ce
  qui permet d eprouver « et si quelqu un remettait le traceur a 30 jours ? »
  **sans toucher a la production**. Le test reproduit ainsi le defaut du 13/07.

**L EXTRACTION EST LITTERALE, ET C EST MESURE.** Un comparateur jetable a
confronte l ancienne logique — recopiee mot pour mot — a la nouvelle sur
**200 418 cas** : bornes exactes (0, 1199, 1200, 1201, 4799, 4800, 86399, 86400,
60 jours, ages negatifs, dates illisibles, 13 formes de traceur) puis 200 000
tirages aleatoires. Memes verdicts, memes drapeaux, **memes valeurs
intermediaires**. Aucune divergence, puis suppression du comparateur.
**Regle : « a l identique » doit etre une mesure, pas une intention** — sans quoi
un test fige un comportement qu on vient de modifier et ne prouve rien.

**TROIS CAS QUE PERSONNE N AURAIT VERIFIES A LA MAIN**
- **Un traceur ABIME vaut ABSENT, jamais ZERO.** Si `lireTraceur` rendait `0`,
  `now - 0` depasserait n importe quelle fenetre et **tout cookie casse
  deconnecterait**. La distinction `null`/`0` est la garantie ; elle est testee
  sur cinq formes abimees, et le cas « `lastActivity` vaut reellement 0 » fige la
  contrepartie assumee (c est un nombre, donc on le croit, donc on deconnecte).
- **L INVARIANT des seuils** : le traceur doit vivre **plus** que la fenetre
  surveillee et **moins** que la duree maximale. A 30 jours — valeur du 13/07 —
  son absence n est plus jamais concluante : la protection d inactivite
  **s auto-desactive en silence**. Le symetrique est teste aussi (traceur trop
  court : deconnexion d une session valide a 15 min).
- **HORLOGE DECALEE** : une derniere activite dans le **futur** laisse entrer. Un
  poste en avance de dix minutes ne doit pas enfermer dehors (FAIL-OPEN).

**CE QUE LE TEST FIGE, ET QUI EST UN CHOIX** : quand inactivite **et** duree
maximale sont depassees, le motif annonce est `inactivity`. Apres deux mois,
l ecran dit donc « expiree pour inactivite » alors que la cause structurelle est
la duree maximale. Sans consequence (on se reconnecte), mais **c est un choix** :
le changer est une decision, et le test se mettra au rouge pour le signaler.

**UNE SEULE AMELIORATION, documentee** : le code lisait **deux instants**
(`now`, puis un second `Date.now()` quelques millisecondes plus bas). Une
decision ne doit pas dependre de deux instants differents. L ecart ne pouvait
changer un verdict que sur la milliseconde exacte d un seuil — mesure nulle.

**OUTILLAGE : `node --test` NATIF, zero dependance ajoutee.** Node 24 lit le
TypeScript sans transpilation — **verifie par un essai avant de le proposer**,
pas suppose. Meme regle que le retrait de `next/font/google` le 15 aout : ce qui
est fige dans le depot ne depend plus de l exterieur, et le projet a deja subi le
ver npm.
- **`allowImportingTsExtensions` dans `tsconfig.json`** : `node --test` resout
  les imports **comme Node**, donc l extension `.ts` est obligatoire la ou le
  reste du projet l omet (Turbopack la resout). TypeScript refusait (TS5097).
  L option le **permet sans l imposer**, exige `noEmit` (deja pose), et seuls les
  fichiers de test l emploient — aucun code de production ne les importe, ils ne
  sont donc jamais embarques dans un bundle.
- **`"type": "module"` n est PAS pose** (ce que Node suggere pourtant dans son
  avertissement) : il basculerait **tous les `.js` du projet**, `next.config.js`
  compris. L avertissement est tu de facon ciblee
  (`--disable-warning=MODULE_TYPELESS_PACKAGE_JSON`), jamais `--no-warnings`, qui
  masquerait aussi les vrais.
- **Piege de mon propre essai** : mon premier chemin de test traversait deux
  lecteurs (`C:` scratchpad vers `D:` depot) et echouait en `ERR_MODULE_NOT_FOUND`
  — faute de test, pas limite de Node. Un fichier d essai pose **dans le depot**
  puis supprime a tranche en dix secondes.

**CE QUE CES TESTS NE COUVRENT PAS, et il faut le savoir** : le comportement reel
d un navigateur detenant **deux cookies de meme nom**, le flux 2FA, et Supabase.
Un test unitaire ne verra jamais cela. **Reste le lot 2** : purge des deux
variantes de cookie (avec et sans domaine), et controle **structurel** « un seul
fichier ecrit `app-session` » — qui fermerait le defaut du 11 aout pour de bon,
un grep l attrapant pour toujours.

**Verifie** : `npm test` 26/26, `type-check` vert, `lint` 0 erreur (517
avertissements, les `any` du chantier a part, **aucun sur les nouveaux
fichiers**), `build` complet avec le middleware compile. **Reste a verifier a
l ecran** : une connexion reelle — le middleware a change, et seul un navigateur
le prouve.

#### 3 octobre 2026 (fin) — PASSAGE D ANNEE : controle de securite anticipe

Le cycle sera eprouve en vraie fin d annee avec la direction (decision
utilisateur), mais rien n empeche d en verifier la SECURITE des aujourd hui —
et c est meme le bon moment, la base portant enfin de vraies donnees.

**CE QUI TIENT** (revue statique des 6 actions + de la RPC) : garde de role
admin/direction partout ; la SEQUENCE est tenue COTE SERVEUR et pas seulement
par l ecran — archiver exige la cloture, purger exige l archivage, rouvrir est
refuse apres purge ; le libelle a ressaisir est verifie cote serveur ; la RPC
`purge_school_year` est SECURITY DEFINER avec garde de role en `coalesce`,
cloisonnement tenant, archivage obligatoire et `REVOKE ALL FROM public` ; les
deux tables d archive portent tenant ET role, `family_year_finance` etant
limitee aux roles finance.

**LE TROU : la RPC ne regarde pas `is_current`.** Ce controle ne vivait que dans
la server action `purgeYear` — or une RPC s appelle **directement depuis le
navigateur**, par-dessus l action. Le scenario tient en trois gestes : une annee
EN COURS peut legitimement etre cloturee (conception du 09/08 : « une annee peut
etre close tout en restant courante »), puis archivee ; a partir de la un appel
RPC direct purge l annee VIVANTE — notes, absences, paiements — alors que
l ecran le refuse explicitement.
- Ce n est pas une elevation de privilege (il faut etre admin ou direction),
  c est **« l ecran interdit, l API autorise »** : le defaut exact que les trois
  lots RLS d aout-septembre ont passe un mois a fermer. Ici le prix de l erreur
  est la base de l annee en cours.
- Mineur au passage : `v_purged` etait lu puis seulement RAPPORTE
  (`already_purged`), jamais utilise comme garde — une seconde purge rejouait
  tout le travail de suppression.

**`harden-purge-school-year.sql`** pose les deux gardes JUSTE APRES celle de
l archivage : a cet endroit le role et le tenant sont deja verifies et rien n a
encore ete supprime. Elle **rapiece** la definition reelle plutot que de
recopier 120 lignes (meme raison que la migration des notes medicales : une
recopie ecraserait sans rien dire une derive entre la base et le depot), leve si
l ancrage a bouge, et **re-verifie que les gardes PREEXISTANTES sont toujours
la** — rapiecer ne doit rien perdre. Le remplacement a ete **simule hors ligne**
et le code genere relu avant livraison.

**RESULTAT APRES DURCISSEMENT (controle rejoue le 03/10) : CONFORME SUR LES 4
POINTS.** « refuse l annee EN COURS » et « refuse une annee DEJA PURGEE » sont
passes de false a true, anon a disparu des droits d execution, et RIEN D AUTRE
n a bouge — les 4 gardes preexistantes sont intactes, les policies inchangees,
les 6 refus identiques, et le point 4 rend la meme matrice (finances lues par
admin/direction/comptable seuls, parcours par tout le personnel sauf
l enseignant). Rapiecer n a rien perdu, et c est precisement ce que la
verification de la migration et ce avant/apres etaient charges de prouver.

**CE QUE LE CONTROLE A TROUVE EN PLUS, le 03/10**
- **`anon` pouvait EXECUTER la purge.** La migration d origine ecrit
  `REVOKE ALL ... FROM public` ; la base affichait `anon EXECUTE`. Les deux sont
  vrais : Supabase pose un `ALTER DEFAULT PRIVILEGES` qui accorde EXECUTE
  **NOMMEMENT** a `anon`, et un REVOKE sur le pseudo-role `public` ne retire pas
  une concession nominative. Rien n etait exploitable (sans role,
  `coalesce(get_user_role(), '')` refuse), mais une fonction qui efface une annee
  entiere n a pas a etre seulement APPELABLE sans etre connecte.
  **REGLE : apres un `REVOKE ... FROM public` sur une fonction sensible, relire
  `information_schema.routine_privileges` — Supabase y aura ajoute `anon`.**
- **ET MON PROPRE CONTROLE NE MESURAIT RIEN.** Le point 4 comptait les lignes
  visibles des deux tables d archive, VIDES, et concluait « lecture autorisee »
  pour les six roles, enseignant compris — alors que la policy en reserve la
  lecture a trois. **La RLS ne LEVE pas, elle FILTRE** : sur une table vide tout
  le monde lit zero ligne sans erreur, et le test ne pouvait donner qu une seule
  reponse, rassurante. Corrige en semant une ligne temoin (annulee avec le bloc)
  et en comptant ce que chaque role en voit. C est la lecon du matin meme,
  repayee le soir : **un controle doit etre eprouve sur son cas limite.**

**`supabase/controles/05-passage-annee-securite.sql`** (lecture seule, rejouable)
affiche l etat des annees, les gardes reellement presentes dans le catalogue,
les policies telles qu elles sont EN BASE — le depot a deja menti le 5 aout — et
tente la purge **sous l identite de chaque role** pour constater les refus.
- **VERROU DE SURETE** : le script s arrete AVANT tout appel si une annee est
  archivee, cas ou l appel de test pourrait reussir. Un test ne doit jamais
  pouvoir reussir la ou il verifie qu on echoue.

#### 4 octobre 2026 — RESPONSIVE, phase 1 sur 3 : le CADRE

Chantier ouvert le 29 septembre, demarre ce jour. **Phase 1 livree et VERIFIEE
A L ECRAN** (captures utilisateur). Choix de l utilisateur : le cadre seul,
pour mesurer avant d elargir.

**LA MESURE A DICTE L ORDRE, et elle a renverse le diagnostic.** Le `viewport`
de `layout.tsx` ne declare que `themeColor` : j ai cru y tenir la cause, **c
etait faux** — Next applique ses defauts, et le HTML emis porte bien
`width=device-width, initial-scale=1`. La page se rend donc a la largeur reelle
du telephone, et les ecrans casses le sont POUR DE VRAI.
- A 360 px : barre laterale **256** + `px-8` du contenu **64** = 320 consommes.
  **Il restait QUARANTE pixels.** Et `layout.tsx` porte `overflow-hidden`, donc
  aucun defilement horizontal : ce qui depasse n est pas atteignable, il est
  **coupe**.
- Consequence : l application n etait pas « cassee par endroits » sur
  telephone, elle etait inutilisable **PARTOUT**, Mon compte compris. Les
  31 fichiers deja responsive (13 %) ne pouvaient rien y faire — leurs `sm:` et
  `lg:` s appliquaient dans une colonne de 40 px. **Rendre un ecran responsive
  avant le cadre n aurait produit aucun effet visible.**
- Apres : le contenu passe a **348 px**.

**CE QUI CHANGE** (4 fichiers, 112 insertions, aucun ecran touche)
- `SidebarContext` : `ouvertMobile` ajoute, **DISTINCT de `collapsed`**. Les
  confondre donnerait un tiroir de 92 px, illisible : sur un telephone on veut
  la barre COMPLETE, libelles compris. Le mode reduit n a de sens que la ou la
  barre partage la largeur avec le contenu.
- `DashboardSidebar` : sous 1024 px la barre **sort du flux** (`fixed` +
  glissement) avec voile ; au-dessus, comportement d origine intact.
  « Reduire » masque sous le seuil, remplace par une croix.
- `DashboardNav` : bouton d ouverture a gauche du titre. **La place existait
  deja** : le titre est `hidden md:flex` depuis toujours.
- `layout.tsx` : `px-8` -> `px-3 sm:px-5 lg:px-8`.

**DEUX POINTS DE CONCEPTION**
- **`invisible` et pas seulement `-translate-x-full`** : un element pousse hors
  ecran reste **FOCUSABLE au clavier**, on tabulerait dans un menu invisible.
  `visibility` etant transitionnee, elle ne bascule qu a la FIN des 200 ms —
  le glissement de sortie reste donc visible.
- **Fermeture au voile et par Echap**, ce qui ne contredit pas la regle du
  projet : elle vise les modales de **SAISIE** (on y perdrait du texte), et la
  doctrine du 3 aout autorise Echap sur ce qui ne retient rien. Fermeture aussi
  **A LA NAVIGATION**, sur `pathname` et non au clic sur un lien — cela couvre
  le bouton Precedent ET les liens internes des ecrans.

**PAS TOUCHE, A DESSEIN** : les deux `overflow-hidden` de structure (layout 181
et 196). Ils tiennent la grille EDT, les modales `fixed` et les bulles
portalisees, et le gain d un defilement horizontal depend de ce que la mesure
montrera ecran par ecran.

**DEUX INQUIETUDES LEVEES PAR LA LECTURE** (et non par la supposition) : le
viewport ci-dessus, et **aucun loader ne dessine la silhouette du cadre** —
elle avait ete retiree le 10 aout, le commentaire de `dashboard/loading.tsx` le
raconte. J allais « corriger » les deux.

**VU A L ECRAN, DEUX DEFAUTS RESTANTS**
1. **Carte RECOUVREMENT** (tableau de bord admin) : donut de 128 px **fixes** +
   `grid-cols-3` figee = ~57 px par colonne, les trois montants se
   chevauchaient et le dernier etait coupe. **CORRIGE** : empilement sous
   640 px (`flex-col sm:flex-row`), les 3 chiffres prennent toute la largeur.
   - **J AI ECRIT « motif unique, aucune autre occurrence (verifie) ». C ETAIT
     FAUX**, et la question de l utilisateur — « tout a-t-il ete verifie pour
     les AUTRES roles ? » — l a montre. Mon grep cherchait
     `flex items-center gap-6` ; **le jumeau du COMPTABLE s ecrit `gap-3`**
     (donut de 132 px). Meme defaut, autre valeur, invisible a ce motif.
     Corrige a l identique — deux cartes jumelles ne doivent pas diverger,
     c est ce qui a produit le calcul comptable faux dans 3 sous-menus sur 3
     le 17 juillet. *Un releve construit sur un motif DEVINE ne prouve rien :
     il faut mesurer ce qui deborde REELLEMENT.*
   - **LA MESURE REFAITE, sur les 6 tableaux de bord** : grilles toutes deja en
     mobile-first sauf deux cas examines (effectifs par classe, serre mais
     lisible ; `grid-cols-2` du parent, qui tient) ; **AUCUN `<table>`** dans
     les 6 fichiers ; **largeurs FIXES : 2 seulement**, et ce sont les
     2 donuts. Les 3 autres `style={{ width }}` sont des barres de progression
     en pourcentage, qui s adaptent.
   - **A SAVOIR** : seul le tableau de bord ADMIN a ete vu A L ECRAN sur
     telephone. Les 5 autres sont verifies PAR LA MESURE du code — il faudrait
     un compte de chaque role, ce qui reste au plan de mise en production.
2. **Les sections du menu paraissent VIDES** (Vie scolaire, Pedagogie…) : c est
   l accordeon, une seule section ouverte a la fois, et PRINCIPAL l est parce
   qu on est sur le tableau de bord. Correct sur grand ecran, **se lit comme un
   menu casse sur telephone**. A revoir en phase 2, ou l on touchera ce menu.

**POUR LA PHASE 2 — le filtre de menu** (arbitrage utilisateur : n afficher que
les menus utilisables sur mobile, croise avec les roles). L idee est bonne et
**conforme a une regle existante** (15 juillet : les ciblages interdits
disparaissent au lieu d etre grises, « on ne montre pas ce qu on refuse »), et
la structure s y prete — chaque entree porte deja `roles: UserRole[]`, un
drapeau `mobile` est une condition de meme nature. **Mais deux trous mesures :**
- **LE MENU N EST PAS LE SEUL CHEMIN.** Le tableau de bord — ecran mobile
  prioritaire — renvoie LUI-MEME vers les ecrans a exclure : « Voir l EDT »
  (`DashboardEnseignant`), « Saisir les notes » et « Voir tout »
  (`DashboardPedago`), « Statistiques completes » (`DashboardComptable`),
  la banniere de `SchoolYearForm` vers le passage d annee. Il faut donc **les
  deux** : menu filtre ET ecran qui sait se presenter. Regle deja payee deux
  fois (support le 8 aout, communications le 24 septembre).
- **LE ZOOM REDUIT LA LARGEUR CSS** : 1280 px a 150 % = **853 px**, sous le
  seuil. Un directeur qui zoome pour lire perdrait des menus **sur son
  ordinateur**, en silence — et ce projet a fait une passe entiere sur la
  lisibilite en juillet, ces utilisateurs zooment. **Pour le CADRE c est
  benin** (le menu reste accessible d un bouton, et a 853 px la barre gene
  reellement) ; **pour le FILTRE ce serait un enfermement**. Repli propose, non
  tranche : masquer par defaut + une ligne « N menus masques sur petit ecran »
  qui les revele — principe FAIL-OPEN deja retenu pour la session le 11 aout.

**PIEGE CONNU EVITE** : aucun nom d entree de menu n est modifie. `SECTION_OF`
est indexe par le NOM de l item, et le 29 septembre un renommage sans mise a
jour de cette table avait fait **disparaitre une entree, sans erreur**.

**DEUX PIEGES PAYES**
- **Un commentaire `{/* */}` dans une branche de ternaire JSX** fait DEUX
  expressions la ou une seule est attendue (TS1128). Le commentaire va **a
  l interieur** de l element, jamais avant lui dans un `) : (`.
- **Mon grep a annonce « 0 occurrence » sur les 8 classes `lg:`**, toutes
  presentes : l echappement regex etait fautif. Le genre de faux negatif qui
  conduit a « corriger » du sain — `grep -F` (litteral) tranche. *Un controle
  qui ne mesure rien annonce 0*, cinquieme fois.

**Verifie** : type-check vert, 41/41 tests, 0 erreur de lint (517
avertissements, niveau inchange), build complet. Et **dans le CSS SERVI**
(regle du projet apres deux ponts casses) : `transition-property` porte bien
`width,transform,visibility`, et les 8 classes `lg:` sont emises **DANS** la
media query `min-width:1024px` (`lg` = 1024, aucun override dans
`tailwind.config`).

#### 5 octobre 2026 — RESPONSIVE, phase 2 : le FILTRE DE MENU

**PERIMETRE ARRETE PAR L UTILISATEUR — 7 entrees sur ~25** : Tableau de bord,
Notifications, Temps de presence, les DEUX feuilles d appel, Emploi du temps,
Cahier de texte. **Masquage SEC**, sans echappatoire. Plus : « si des liens
existent sur les tableaux de bord vers d autres menus, il faut supprimer ces
liens en mode telephone ».

**DEUX SEUILS, ET C EST CE QUI REGLE LE ZOOM** (`src/lib/mobile.ts`) :
    cadre (tiroir)   ->  1024 px   (inchange depuis la phase 1)
    filtre de menu   ->   768 px
Le zoom du navigateur reduit la largeur CSS : **1280 px a 150 % = 853 px**. A un
seuil unique de 1024, un directeur qui zoome pour lire perdrait la moitie de ses
menus **sur son ordinateur**, en silence — et la passe de lisibilite de juillet
dit que ces utilisateurs zooment. A 768, ce meme ecran garde TOUT en profitant
du tiroir. Le masquage reste donc sec : c est le CHOIX DU SEUIL qui regle le
cas, pas une echappatoire.

**EN JS ET NON EN CSS**, apres avoir essaye le CSS d abord. Deux raisons, chacune
dirimante :
- la barre laterale pilote **`inert` et `aria-expanded`**, qui sont des
  ATTRIBUTS : du CSS aurait laisse un menu **visible mais INERTE**, ou annonce
  ouvert alors qu il est ferme ;
- les tableaux de bord doivent parfois rendre un `div` **LA OU il y avait un
  lien**. Le CSS ne sait que montrer ou cacher, pas remplacer.
Hook unique `usePetitEcran()`. Rendu serveur a `false` → on affiche TOUT avant
de restreindre (**FAIL-OPEN**, comme la session du 11 aout), et le reflow
d hydratation **ne se voit pas** : sous 1024 px le tiroir est ferme au
chargement.

**LA MECANIQUE DE DISPARITION EXISTAIT DEJA** : le rendu fait
`sectionItems.length === 0 -> return null` et `visibleChildren.length === 0 ->
return null`. Filtrer suffit donc a faire disparaitre **Gestion, Cloture et
Parametres** — rien a ecrire pour cela. Corollaire a ne pas rater : **le drapeau
sur un PARENT ne suffit pas**, ses enfants doivent le porter aussi, sinon
l entree s efface d elle-meme alors qu elle est autorisee.

**L ACCORDEON EST DEPLIE SOUS LE SEUIL** : a 7 entrees sur 3 sections il n a
plus de raison d etre, et c est LUI qui faisait paraitre les sections vides sur
la capture du 4 octobre. Le defaut d affichage se corrige donc par le filtre
lui-meme, sans traitement separe.

**LES LIENS DES TABLEAUX DE BORD — le releve a ete plus large que mon souvenir.**
Je n en avais note que 11 ; il y en avait davantage, dont **les liens vers les
FICHES APPRENANTS** depuis « Dernieres absences », « Derniers eleves inscrits »
et les cartes enfants du parent.
- **On ne masque pas la ligne, on retire la navigation** : un nom d apprenant
  absent, un compteur de familles sans paiement, un rappel de bascule de periode
  ont leur valeur SEULS. D ou `ui/Cliquable.tsx` — `href = null` rend un `div`,
  le contenu reste lisible et cesse d etre cliquable. `classNameLien` porte ce
  qui n a de sens que sur un lien (survol, transition) : **un `div` qui change
  de couleur au survol promet un clic qui n arrivera jamais**.
- Le motif revenait **quatre fois** : composant plutot que copies (regle du
  projet, extraction au 2e usage). Le lien vers la fiche apprenant du tableau de
  bord admin avait **deja** une branche `span` de repli — il a suffi d etendre
  sa condition.
- **Raccourcis** : Admin 1/4, Enseignant 2/3, Secretaire 1/3, **Pedago 0/4** —
  ses quatre destinations sont fermees, la grille entiere disparait. D ou la
  garde `raccourcis.length > 0` : sans elle, une grille vide laisserait son
  interligne.

**TYPE EXPLICITE SUR LES LISTES DE RACCOURCIS** (`Raccourci` dans `lib/mobile`) :
la liste du pedagogique, ou AUCUNE entree ne porte le drapeau, faisait echouer
le filtre au type-check. Les quatre sont typees — l inference serait retombee le
jour ou l on retire le dernier `mobile` d une autre.

**TROIS PIEGES, dont deux deja connus du journal**
- **Un commentaire qui annonce ce qu on n a pas fait** : `mobile.ts` decrivait
  un usage `max-md:` en CSS que la mise en oeuvre a abandonne pour le JS.
  Corrige avant livraison — c est le defaut de `policies.sql` (5 aout) a
  l echelle d un fichier.
- **Mon grep a annonce « 0 » sur le parent « Feuille d appel »** : l apostrophe
  de `Feuille d\'appel` etait mal echappee. Le drapeau etait bien la. **Deuxieme
  fois en deux jours** apres les classes `lg:` — *un controle qui ne mesure rien
  annonce 0*. Verification refaite en LISANT la zone.
- `TodoRow` laisse a moitie transforme par un script (ouverture coupee, pas la
  fermeture) : rattrape par le type-check, pas par la relecture.

**VERIFIE PAR MESURE, pas par supposition** : 8 drapeaux dans le menu = les
6 entrees + les 2 enfants de la feuille d appel, exactement la liste arretee ;
4 raccourcis conserves, conformes au decompte ci-dessus. Type-check vert,
41/41 tests, 0 erreur de lint (517 avertissements, niveau inchange), build
complet.

**RESTE** : la phase 3 (les ecrans eux-memes). Aucun n est touche — l EDT et le
cahier de texte sont autorises mais pas adaptes : a 348 px, cinq colonnes de
jours font 70 px. **Et le support technique est conserve** (admin/direction) :
c est le canal pour signaler un probleme, et un probleme peut arriver en
deplacement.


## Prochaine etape

> **TACHE AJOUTEE le 14/10 — modele de champ** : adopter dans l'application le champ de l'encadre
> « Informations » de la fiche etablissement de la console (variante `bordure` de `FloatInput` /
> `FloatSelect` / `FloatTextarea` : libelle pose sur le trait du cadre). **Essai d'abord sur UNE fiche
> pilote** (a choisir) ; si concluant, generalisation a tous les champs des fiches ET des modales de l'app. Point a
> regler en chemin : sur un champ verrouille, le fond blanc du libelle deborde sur le gris.

> **A LA REPRISE (arret du 7 octobre au soir) — dans cet ordre, un point a la fois :**
> console editeur **1** releve mensuel de la base facturable · **2** facturation sur la fiche
> (payeur + tarif) · **4** historique des actions editeur sur la fiche · **5** etat 2FA dans
> Utilisateurs · **6** filtres de la liste · **7** depart d'une ecole (RGPD). Puis : **verifier
> que le journal attribue les actions de support au super_admin** (entree/modif/sortie, aucune
> colonne Utilisateur vide). Puis le **JOUR J** : effacer les donnees de test, creer l'etablissement
> reel avec admin + direction — **`clean-all-data.sql` NE DOIT PAS servir tel quel** (il vide le
> registre des migrations et les tables editeur, laisse les comptes `auth.users` et les fichiers
> Storage, garde l'etablissement de test). Point 3 (mise en service) : FAIT et vu a l'ecran.

> **MISE EN PRODUCTION EN COURS** — le plan de suivi vit dans `MISE_EN_PRODUCTION.md`
> (racine). Document de travail a cocher, a supprimer une fois la production stable.
> Modele retenu : editeur logiciel, abonnement par etablissement, un sous-domaine par
> ecole, deploiement et base uniques.
>
> **MESSAGERIE (phase 5) — LE CIRCUIT D'AUTHENTIFICATION FONCTIONNE** (9 aout).
> Boite `contact@` + alias `superadmin@` chez Infomaniak, MX/SPF/DKIM/DMARC publies dans
> Vercel et **verifies a la source**, SMTP du projet Supabase branche, 3 gabarits colles,
> 2 notifications de securite activees. **Premier email reel envoye et reçu**, parcours
> complet : mot de passe oublie → email → page de confirmation → nouveau mot de passe →
> notification « Mot de passe modifie ».
>
> **MESSAGERIE DE L'ECOLE : EPROUVEE LE 20 SEPTEMBRE** (cinq envois reels recus, voir plus haut).
> Le paragraphe qui suit est conserve pour memoire.
>
> **AU PROCHAIN DEMARRAGE (decide le 9 aout au soir) : LA MESSAGERIE DE L'ECOLE.**
> C'est le circuit 2, **jamais eprouve** — distinct de l'authentification, qui elle fonctionne.
> L'ecran EXISTE deja (`Parametres → Etablissement → Messagerie`, construit le 15 juillet :
> table `etablissement_smtp` en regime serveur uniquement, secret jamais renvoye au navigateur,
> bouton « Tester la connexion » qui va jusqu'a l'envoi reel). Il n'a simplement jamais servi.
> Renseigner le SMTP de la premiere ecole, tester la connexion, puis **un envoi reel de chaque** :
> devoir, relance, message aux parents, message au staff. C'est aussi le premier test des
> gabarits a la marque de l'ECOLE, **jamais vus a l'ecran** — surtout le rendu d'un logo
> transparent sur le bandeau teal.
>
> **Verifications courtes a glisser dans la foulee :**
> 1. **Utilisateur** — dans l'en-tete d'un email reçu, les 3 lignes `SPF` / `DKIM` / `DMARC`.
>    Toujours pas verifiees. Elles diront si le classement en indesirables tient a la seule
>    reputation d'un domaine neuf (attendu) ou a autre chose. Marquer « non indesirable »
>    dans Outlook au passage.
> 2. **A l'ecran** — les 7 ecrans d'authentification refondus le 9 aout, notamment le repli
>    en INITIALES quand une ecole n'a pas de logo.
>
> **PUIS le circuit 2, jamais eprouve : les COMMUNICATIONS D'ECOLE.**
> 3. **Ensemble** — configurer le SMTP de la PREMIERE ECOLE dans sa fiche (circuit DISTINCT
>    de l'authentification), puis **un envoi reel de chaque** : devoir, relance, message aux
>    parents, message au staff. C'est aussi le premier test des gabarits a la marque de
>    l'ECOLE, **jamais vus a l'ecran** — surtout le rendu d'un logo transparent sur le
>    bandeau teal.
> 4. **Utilisateur** — DMARC de `p=none` vers `quarantine` puis `reject`, **seulement** quand
>    les rapports arrivent sur `contact@` et montrent 100 % du legitime aligne. Infomaniak
>    affichera un avertissement ambre entre-temps : **ne pas le suivre**.
>
> **Restent ensuite** : montee en charge progressive (un domaine neuf qui emet 300 messages
> d'un coup s'installe dans les indesirables), procedure de configuration SMTP a remettre aux
> ecoles, enrolement TOTP des comptes restants, et un compte de CHAQUE ROLE a eprouver depuis
> la passe RLS du 5 aout (une policy trop stricte ne leve pas d'erreur : elle vide l'ecran).
>
> **Demandes de support dans la console : FAIT le 16 septembre** (`/superadmin/support`).
>
> **Phase 4 bis (console super-admin) : TERMINEE le 7 aout** — securite, charte et ajouts.

> **Rappel de l'ancien programme, desormais fait : phase 4 bis, console super-admin.** Audit fait le 6 aout,
> **rien de corrige**. Bloc 1 (securite) en premier — la console **n'exige aucune 2FA**
> (double cause : la branche du sous-domaine sort du middleware avant le controle, et ce
> controle est limite a `/dashboard`) ; boucle de redirection infinie pour tout compte non
> super-admin ; `createTenantUser` n'ecrit pas `app_metadata` (donc 2FA contournee pour les
> comptes crees depuis la console) ; `updateTenantUser` non cloisonnee ; aucune action
> tracee. **Et une regression a moi** : les 8 actions de `superadmin/actions.ts` utilisent
> `requireRoleServer(['super_admin'])`, qui compare le role EFFECTIF — donc `admin` pendant
> une intervention : **plus aucune action de la console ne passe une fois entre dans une
> ecole**. Elles doivent utiliser `requireEditor()` (colonne brute), comme `support-actions.ts`.
> Puis bloc 2 (charte : la console n'a suivi AUCUNE passe de refonte) et bloc 3 (ajouts).

- **Passe theme sombre / ergonomie : TERMINEE** — les 5 sections de la sidebar sont traitees, plus une passe
  globale (toasts, modales sans `role="dialog"`, couverture du pont). Reste la verification A L'ECRAN.
- **Multi-etablissement : TERMINE le 5 aout** (RLS + middleware + comptes auth + routes de
  notification + les 2 `.single()`). Reste a valider a l'ecran, notamment l'enrolement TOTP qui
  redevient obligatoire pour 7 comptes.
- **Tester un compte de CHAQUE ROLE** apres la passe RLS du 5 aout : une policy trop stricte ne
  leve pas d'erreur, elle renvoie zero ligne et l'ecran se vide en silence.
- **Inscription unique par eleve : FAIT le 16 septembre** (declencheur par annee, 3 cas eprouves).
- **CALENDRIER DES VACANCES ET JOURS FERIES : FAIT** — volets 1 et 2 le 11 aout, volet 3
  (branchement EDT / appel / temps de presence) le 13 aout. Avertir sans interdire, sauf l'EDT.
- **IMPORTATION EN MASSE PARENTS + APPRENANTS : FAIT** — 4 lots livres le 16 aout, lot 1 eprouve
  des deux cotes le 13 septembre. Reste l'essai reel d'un import complet par l'utilisateur.
- **Chantier « passage d'annee »** (a concevoir) : archivage complet des donnees importantes a conserver,
  puis **reset table par table** pour repartir sur une nouvelle annee — objectif : garder la **BDD la plus
  legere possible**. Voir memoire `year-rollover-archiving`.
- **Financements** : 3 sous-menus audites ; `.list-th-compact` pose le 16 septembre.
- **Verifier visuellement** la passe de lisibilite module par module (surtout les etats inactifs
  et les modales).
- **Communications** : configurer la messagerie + **tester un envoi reel** (parents ET staff, les 3 canaux).
- **RESPONSIVE / MOBILE — chantier a ouvrir** (decide le 29 septembre) : la visibilite
  des fonctionnalites sur un telephone. **Le principe n'est PAS de tout rendre
  responsive** : certaines fonctionnalites ne seront pas accessibles depuis un mobile,
  et c'est assume. Ce qui compte alors, c'est qu'un ecran non prevu pour le mobile **le
  DISE** — message clair a la place du contenu — au lieu de s'afficher casse ou, pire,
  de laisser saisir dans une grille inutilisable. Le socle existe deja : manifeste et
  installation sur telephone (3 aout), notifications push, service worker.
  Candidats evidents a l'EXCLUSION (grilles denses, tableaux larges, production de
  documents) : emploi du temps au quart d'heure, saisie des notes, gabarits, bulletins,
  passage d'annee, importation, referentiel en 3 colonnes, statistiques de reglements.
  Candidats PRIORITAIRES au contraire (usage debout, ponctuel, une main) : feuille
  d'appel, cahier de texte, notifications, mon compte, temps de presence.
  A trancher ecran par ecran avec l'utilisateur, comme les parcours par role.

- Poursuite des **fonctionnalites utilisateurs**.
- Passes de **fin de V1** : plan de test (l'utilisateur le demandera), tracabilite globale, valeurs en dur,
  quadratins `—`, et les **prerequis de mise en production** ci-dessus.

## Stack technique

- **Framework** : Next.js 16.2.10 (App Router + Turbopack, Server + Client Components)
- **UI** : React 19.2
- **Base de donnees** : Supabase (PostgreSQL + Row Level Security)
- **Styles** : Tailwind CSS (palette turquoise #18aa99 / orange #f97316)
- **Editeur riche** : TipTap
- **PDF** : jsPDF
- **Drag & Drop** : dnd-kit
- **Notifications push** : web-push + nodemailer (emails)
- **Dates** : date-fns
- **Sanitisation HTML** : DOMPurify (isomorphe via `src/lib/security/sanitize.ts`, jsdom au SSR)

## Commandes

```bash
npm test             # Tests (node --test natif, 0 dependance ; src/**/*.test.ts)
npm run dev          # Serveur de developpement (http://localhost:3000)
npm run build        # Build production
npm run lint         # Linting ESLint
npm run type-check   # Verification TypeScript (tsc --noEmit)
```

## Structure du projet

```
src/
  app/dashboard/       # Pages par module (App Router)
  components/          # Composants par domaine
  lib/                 # Utilitaires, clients Supabase, validation
supabase/
  migrations/          # Scripts de migration
  seed-*.sql           # Donnees de demo
```

## Modules implementes (32 commits)

1. **Eleves** (students) : CRUD, fiche identite, freres/soeurs, onglets discipline/documents, archivage
2. **Parents** (parents) : CRUD, affectation aux eleves, pagination
3. **Enseignants** (teachers) : CRUD, profil identite, recherche, stats
4. **Classes** (classes) : gestion des classes et affectations
5. **Evaluations** : gabarits, saisie de notes, regles de suppression
6. **Bulletins** : edition et archivage PDF
7. **Cahier de texte** : suivi pedagogique
8. **Emploi du temps** : saisie EDT, controles, vacances, 1er jour semaine
9. **Absences** : feuille d'appel, trombinoscope, notifications temps reel
10. **Temps de presence** : feuille de presence
11. **Financements / Cotisations** : detail, vue globale, corrections
12. **Communications** : menus et canaux de communication
13. **Notifications** : notifications temps reel (push + email)
14. **Journal d'activite** (logs) : audit trail
15. **Comptes utilisateurs** : creation automatique des comptes
16. **Etablissement** : configuration, logo

## Conventions

### Numerotation des fiches
- Eleves : `ELV-YYYYMM-NNN` (prefixe = annee+mois inscription, increment annuel)
- Enseignants : `ENS-YYYYMM-NNN` (prefixe = annee+mois embauche, increment annuel)
- Les numeros sont verrouilles apres enregistrement en base

### Validation des doublons
- Pas de doublon nom+prenom sur toutes les fiches (tuteurs, eleves, enseignants)
- Insensible a la casse et aux accents : `ilike` cote DB + `normalizeNom` (NFD) cote client
- Erreur affichee via banniere au submit

### Architecture des entites
Chaque entite suit le pattern : Table + Form + Client wrapper + pages (list, new, [id])

### UI
- En-tetes de pages sur une seule ligne : "Fiche eleve NOM Prenom"
- Theme Material Design
- Pas d'emojis dans l'interface
- Reponses concises dans les echanges avec Claude

## Plan en cours : Gestion Primaire / Secondaire + EDT Drag & Drop

### Phase 1 — Fondations (TERMINEE)
- [x] Migration SQL : `teaching_mode` sur classes, `working_days` (5/7) sur etablissements, `color` sur matieres
- [x] Page Etablissement : selecteur 5/7 jours travailles
- [x] ClassForm : selecteur mode Primaire (`single`) / Secondaire (`multi`)
  - Single : 1 prof principal, creneaux recurrents dans le form, pas de matiere
  - Multi : N profs avec 1+ matieres (prof optionnel), section creneaux masquee (renvoi vers EDT)
- [x] Couleur par matiere dans le referentiel cours (palette 15 couleurs, suggestion auto)
- [x] EDT : vue semaine par defaut, grille 15min, filtrage colonnes selon working_days

### Phase 2 — Palette matieres + Drag & Drop creation
- [x] Nouveau composant `SubjectPalette.tsx` : panneau lateral gauche (vue semaine + filtre classe + mode multi)
- [x] Chaque tranche 15min de la grille = zone droppable (dnd-kit)
- [x] Drop matiere sur grille → creation auto du slot (prof + matiere + horaire)
- [x] DndContext + DragOverlay (meme pattern que AffectationClient)

### Phase 3 — Deplacement de creneaux existants (TERMINEE)
- [x] Capsules EDT draggables (vue semaine + filtre classe uniquement)
- [x] Drop sur autre creneau → deplacement (conservation duree, MAJ day_of_week + start_time)
- [x] Detection collisions avant validation, blocage drop jours non travailles / vacances

### Phase 4 — Cascade et coherence (TERMINEE)
- [x] Mode single : changement prof principal → MAJ auto tous les slots de la classe
- [x] Mode multi : retrait prof → slots passes en "sans prof" avec alerte
- [x] Matiere sans prof autorisee : bordure pointillee + badge "Prof non affecte" sur EDT
- [x] Suppression classe : double confirmation (liste dependances + saisie nom classe)
- [x] Suppression classe : bloquer si des eleves sont affectes a la classe (verification avant suppression)

### Phase 5 — Historique affectations en cours d'annee (TERMINEE)
- [x] Migration SQL : `effective_from` / `effective_until` sur `class_teachers`
- [x] Modification affectation en cours d'annee : cloture ancienne + creation nouvelle avec date d'effet
- [x] Suppression affectation en cours d'annee : cloture avec date d'effet (pas de suppression physique)
- [x] Modale de confirmation avec date picker (defaut = aujourd'hui, anticipation possible)
- [x] Hors periode scolaire : modification/suppression directe (pas de cloture)
- [x] Cloture automatique des slots EDT lies aux affectations cloturees
- [x] Historique des affectations cloturees visible sur la fiche classe (lignes grisees avec dates)

### Fichiers impactes
| Fichier | Phases |
|---|---|
| `supabase/migrations/add-teaching-mode-working-days-color.sql` | 1 |
| `src/components/etablissement/EtablissementForm.tsx` | 1 |
| `src/components/classes/ClassForm.tsx` | 1, 4, 5 |
| `src/components/classes/ClassesClient.tsx` | 4 |
| `src/app/dashboard/classes/new/page.tsx` | 1 |
| `src/app/dashboard/classes/[id]/page.tsx` | 1, 5 |
| `supabase/migrations/add-class-teachers-effective-dates.sql` | 5 |
| `src/components/emploi-du-temps/EmploiDuTempsClient.tsx` | 1, 2, 3 |
| `src/components/emploi-du-temps/DayColumn.tsx` | 1, 2 |
| `src/components/emploi-du-temps/SlotCapsule.tsx` | 3, 4 |
| `src/components/emploi-du-temps/SubjectPalette.tsx` | 2 (nouveau) |
| `src/components/emploi-du-temps/SlotFormModal.tsx` | 2 |
| `src/app/dashboard/emploi-du-temps/page.tsx` | 1, 2 |
| Formulaire cours/UE | 1 |

---

## Prerequis MISE EN PRODUCTION (bloquants)

- [x] **ENVOI D'EMAIL — RESOLU, eprouve le 20 septembre.** Constate le 15/07 (« aucun email
  applicatif n'est jamais parti »), traite par le **lot Messagerie** : la configuration SMTP vit
  **en base, par etablissement** (`etablissement_smtp`) et non en variable d'environnement — l'app
  est multi-etablissement, une variable est globale par nature. **Cinq envois reels recus** le
  20/09 : test de connexion, message au staff, message aux parents, devoir, relance.
  - **RESTE a surveiller, pas bloquant** : **volume reel 200-300 foyers** → Gmail gratuit
    insuffisant (~500 dest./jour), Workspace (~2 000/j) tient, mais a ce volume un service
    transactionnel (Brevo/Resend/Mailgun) est le bon outil — rebonds, delivrabilite, reputation.
    Tous parlent SMTP : 4 champs de config, 0 ligne de code.
- [x] **`NEXT_PUBLIC_SITE_URL` — VERIFIEE EN PRODUCTION le 06/10, valeur CORRECTE.**
  - **COMMENT, sans rien demander a l utilisateur ni ouvrir Vercel** : le prefixe `NEXT_PUBLIC_`
    signifie que la valeur est **inlinee dans le bundle navigateur a la compilation**. Elle est
    donc lisible depuis une page PUBLIQUE. Un `curl` sur `/login`, les chunks `.js` listes, et
    l un d eux contient `function r(){try{let e=new URL("https://bilaleducation.fr` — c est
    `domaineRacine()` de `console-url.ts`, valeur inlinee comprise.
    **REGLE : toute variable `NEXT_PUBLIC_` se verifie en production depuis le bundle servi.**
  - Valeur juste sur les trois points qui comptent : domaine RACINE, `https://`, **sans `www.`**
    (un `www.` aurait produit `ecole.www.bilaleducation.fr` — trois niveaux, aucun certificat, sur
    des liens envoyes PAR EMAIL donc decouverts trop tard).
  - Consequences, toutes correctes : cookie de session sur `.bilaleducation.fr`, origine CSRF
    attendue, `schoolUrl()` qui rend une URL absolue (sans la variable il rendrait un **chemin
    relatif**, et le lien de reinitialisation envoye depuis la console ne menerait nulle part),
    domaine racine du middleware.
  - **L INDICE NE VALAIT RIEN, et c est la lecon** : j avancais « la session fonctionne sur
    `.bilaleducation.fr`, donc la variable est posee ». Faux — sans elle le cookie serait pose
    sur l hote exact et la session marcherait tout autant AU SEIN d un hote. Seule la mesure
    tranchait. `MISE_EN_PRODUCTION.md` la disait d ailleurs posee depuis le debut ; c est ce
    journal qui en doutait.
  - **COTE SUPABASE, VERIFIE AUSSI le 06/10** (capture utilisateur, Auth → URL Configuration) :
    *Site URL* = `https://bilaleducation.fr`, **identique** a `NEXT_PUBLIC_SITE_URL` — deux
    reglages dans deux consoles differentes, leur accord n allait pas de soi. *Redirect URLs* =
    `https://*.bilaleducation.fr/**`, l unique entree, conforme au 8 aout.
    - **LE `*` ET LE `**` NE SONT PAS INTERCHANGEABLES, et leur placement fait ici un travail de
      SECURITE.** Le `*` du domaine ne couvre QU UN SEUL NIVEAU : `ecole.bilaleducation.fr`
      passe, `www.ecole.bilaleducation.fr` **non**. C est exactement la contrainte du certificat
      generique (8 aout) — un joker TLS ne couvre qu un niveau, et l echec survient AVANT toute
      requete HTTP, donc aucun middleware ne peut le rattraper. L allow-list refuse ainsi ce que
      le certificat ne couvrirait pas. Le `**` final autorise n importe quel CHEMIN, ce qu il
      faut : les liens atterrissent sur `/auth/confirm`, `/auth/callback` ou
      `/auth/reset-password`.
    - L apex n a pas a y figurer : Supabase autorise toujours la *Site URL*.
- [x] **Duree de validite des liens auth** verifiee le 8 aout (Supabase → Auth → *Email OTP
  expiration*) : **10 minutes**, et non 1 h. Les liens de reinitialisation sont a **usage unique**.
  Le gabarit annonce desormais la bonne duree (constante `VALIDITE`). **Reserve** : 10 min est
  tres court pour le directeur d'une ecole nouvelle, qui ouvre sa boite quand il peut — arbitrage
  securite / friction a trancher, voir `supabase/email-templates/README.md`.

## Actions SQL en attente
- [x] Executer `supabase/migrations/update-ecole-demo-cosmopolite.sql` (donnees cosmopolites de la
  demonstration), puis « Reinitialiser » sur la fiche de l'ecole de demonstration.
- [x] Executer `supabase/migrations/fix-ecole-demo-jour-fr.sql` (jour de classe en francais), apres la
  precedente, puis « Reinitialiser ».
- [x] Executer `supabase/migrations/add-etablissement-facturation.sql` (payeur + tarif). Avant le deploiement.
- [x] Executer `supabase/migrations/add-releves-facturation.sql` (releve mensuel + pg_cron). Avant le deploiement.
- [x] Executer `supabase/migrations/add-smtp-verifie-le.sql` (colonne `verifie_le`, messagerie eprouvee).
  **Avant le deploiement** : sans elle, la fiche ecole afficherait la messagerie « non configuree ».
- [x] Executer `supabase/migrations/guard-limite-inscrits.sql` (limite d inscrits controlee en base, sur
  eleves actifs + adultes inscrits), PUIS `supabase/controles/07-limite-inscrits.sql`. **Migration avant
  le deploiement** : la page Sante lit la nouvelle colonne `base_facturable`.
- [x] **DEUX COLLAGES — FAITS le 04/10.** Registre en place : **132 lignes,
  60 attestees, 72 presumees**, conforme a l attendu. Et la question des objets
  fantomes est TRANCHEE : **aucun orphelin** (voir le journal du 04/10).
  1. `supabase/migrations/create-migrations-registre.sql` — cree la table
     `migrations_appliquees` et `enregistrer_migration()`. Elle finit par une
     verification qui leve si les 2 policies ne sont pas en place ou si `anon`
     peut encore executer la fonction.
  2. Puis le remplissage initial, **genere** par
     `node scripts/migrations-etat.mjs --remplir` (132 lignes ; il verifie son
     propre compte et leve si le collage a ete tronque — un copier-coller de
     132 lignes se coupe sans prevenir).
  - Ensuite `node scripts/migrations-etat.mjs` donne a tout moment l ecart entre
    le depot et la base. **A VERIFIER AU PASSAGE** : la base porte-t-elle une
    colonne `staff_time_entries.replacement_profile_id` ? Elle venait de
    `add-absence-replacement-designation.sql`, **supprimee du depot** — si elle
    existe, trois objets vivent en base sans aucune source.
- [x] Executer `supabase/migrations/harden-purge-school-year.sql` : la purge refuse
  desormais l annee EN COURS et une annee DEJA PURGEE. Le controle d annee courante
  ne vivait que dans la server action, or une RPC s appelle directement depuis le
  navigateur — « l ecran interdit, l API autorise ». Jouer d abord
  `supabase/controles/05-passage-annee-securite.sql` (lecture seule) pour voir l avant,
  puis le rejouer apres : les deux lignes passent de `false` a `true`. Jouee le 03/10 ; sa verification finale n a pas leve, donc les 2 gardes sont posees, les 4 preexistantes intactes et anon revoque.
- [x] Executer `supabase/migrations/add-medical-notes-to-import.sql` : l import ecrit
  desormais `students.medical_notes` (la colonne et la fiche existaient deja, il manquait
  le chemin). La migration **rapiece** `import_foyer` a partir de sa definition REELLE
  plutot que de la reecrire — recopier 200 lignes ecraserait sans rien dire une derive
  entre la base et le depot. Elle leve si les ancrages ont bouge, et se rejoue sans effet.
  **Jouee le 03/10** : l import de test a ecrit la note medicale de SABER Wassim
  (`ELV-202610-177`) — sans la migration, la valeur aurait ete ignoree EN SILENCE.
- [x] Executer `supabase/migrations/add-financement-rpc-atomiques.sql` — **JOUEE le 06/10**,
  puis `supabase/controles/06-financements-rpc-atomiques.sql` passe (les 4 RPC exercees sur un
  dossier reel, tout annule), puis **verifie a l ecran** : paiement enregistre / modifie /
  supprime, reduction ajoutee / retiree. Texte d origine :
  les quatre ecritures d argent de « Reglements » deviennent ATOMIQUES (4 RPC en
  SECURITY INVOKER). **Cas ADDITIF : la migration d abord, le deploiement ensuite** —
  le code pousse avant appellerait des fonctions inexistantes et casserait le module.
  La migration seule ne gene pas le code en place, qui n appelle pas encore les RPC.
- [x] Executer `supabase/migrations/open-all-registered-to-resp-pedago.sql` : le
  responsable pedagogique lit desormais les messages « tous les contacts »
  (`all_registered`), qu'il ne voyait pas alors que l'enseignant, lui, les voit —
  **inversion de hierarchie** nee du croisement de deux regles justes du 01/10.
  Condition **reprise telle quelle de `pg_policies`**, garde en tete + verification
  en fin. **L'ecriture est inchangee** : il ne peut toujours pas en emettre un.
  Jouee le 03/10.
- [x] Executer `supabase/migrations/add-role-checks-lot2-annonces.sql` : CHANTIER RLS
  LOT 2, le dernier. Deux durcissements de juillet etaient INOPERANTS — une `FOR ALL`
  sans role annulait la policy scopee posee a cote (les permissives s'ADDITIONNENT).
  Perimetre par DESTINATAIRE et non par role ; `selected` ferme a l'enseignant (la
  liste nominative des destinataires est plus sensible que le message).
  `staff_recipients_write_scoped` n'avait AUCUN cloisonnement par ecole. Jouee le 01/10.
- [x] Executer `supabase/migrations/fix-lot2-recursion-policy-annonces.sql` :
  RECURSION INFINIE (42P17) entre `announcements_select` et
  `ann_staff_recipients_select`, chacune lisant la table de l'autre. Rompue par
  `est_destinataire_annonce()` en SECURITY DEFINER — motif de `teaches_class`
  (5 aout). Jouee le 01/10, puis **verifiee sous identite reelle sur les 6 roles**.
- [x] Executer `supabase/migrations/open-bulletins-to-secretaire.sql` : la secretaire
  ECRIT desormais dans le bucket `bulletins` (archivage / desarchivage). Elle en avait
  la LECTURE depuis le 25 juillet — un droit qu'aucun ecran n'exercait. Jouee le 29/09.
- [x] Executer `supabase/migrations/add-role-checks-lot1-finance-bulletins.sql` :
  CHANTIER RLS LOT 1. Sept tables n'avaient qu'une policy `FOR ALL` sans role — tout
  compte de l'ecole pouvait reecrire ce qu'une famille doit ou SUPPRIMER UN BULLETIN
  ARCHIVE. Archiver (admin/direction/secretaire) distingue d'APPRECIER (enseignant sur
  ses classes). Jouee et **verifiee sous identite reelle** le 29/09.
- [x] Executer `supabase/migrations/drop-dead-referentiel-tables.sql` : `modules`,
  `teaching_units`, `subjects`, `staff_hourly_rates` + la colonne morte
  `evaluations.module_id` qui bloquait le DROP. Ne pas confondre avec
  `display_module_id`, VIVANTE. Jouee le 29/09.
- [x] Executer `supabase/migrations/add-role-checks-lot3-edt-affectations-documents.sql` :
  CHANTIER RLS LOT 3 (EDT, affectations, documents, discipline). `class_teachers`
  permettait de S'AFFECTER SOI-MEME a une classe, donc d'obtenir tout ce que
  `teaches_class` accorde. Sa garde a d'ailleurs servi : cette table se cloisonne par
  `classes`, pas par colonne propre. Jouee et verifiee le 29/09.
- [x] Executer `supabase/migrations/add-role-checks-to-reference-tables.sql` : `school_years`,
  `periods`, `eval_type_configs` etaient reservees a admin/direction — **4 roles sur 6 ne voyaient
  aucune annee scolaire**, et 40 fichiers la lisent. `adult_grades` alignee sur `grades` (un
  enseignant lisait TOUTES les notes adultes). 4 trous multi-tenant fermes. Jouee le 24 septembre.
- [x] Executer `supabase/migrations/add-role-checks-to-finance-settings.sql` : `cotisation_types`
  n'avait **aucun controle de role** (tout compte de l'ecole pouvait effacer les tarifs) ;
  ecriture des taux ouverte au comptable. Jouee le 24 septembre.
- [x] Executer `supabase/migrations/drop-bulletin-archives-file-url.sql` (colonne morte depuis le
  25 juillet, les deux tables d'archives) et **rejouer** `guard-student-parent-delete.sql` (messages
  neutres en genre). Jouees le 16 septembre.
- [x] Executer `supabase/migrations/guard-enrollments-one-active-per-year.sql` : un apprenant n'a
  qu'une classe active **par annee scolaire** (declencheur ; l'index partiel aurait refuse chaque
  eleve qui revient a la rentree, la purge conservant les inscriptions). **Eprouve sur 3 cas.**
- [x] Executer `supabase/migrations/harden-profiles-update-own-only.sql` : `profiles_update`
  passait de « tout compte de l'ecole modifie tout profil de l'ecole » a **`id = auth.uid()`**.
  Trouve en verifiant la policy INSERT (saine) ; l'email du directeur etait redirigeable par un
  enseignant en une requete REST. **Eprouve sous identite `authenticated`, 3 cas.**
- [x] Executer `supabase/migrations/guard-student-parent-delete.sql` : on ne supprime qu'une fiche
  **VIERGE** (apprenant / foyer). Les 10 cles vers `students` etaient toutes en CASCADE ou SET NULL,
  donc le message « des donnees sont rattachees » de l'ecran etait **inatteignable** et un clic
  detruisait notes, absences et bulletins en silence. Declencheurs et non cles RESTRICT (sortie de
  secours pour la CASCADE d'etablissement). **Eprouve sur 5 cas.**
- [x] Executer `supabase/migrations/require-parent-tutor1-email.sql` : `parents.tutor1_email` en
  **NOT NULL + CHECK non vide**. C'etait le SEUL niveau incontournable — la fiche parent ecrit
  directement depuis le navigateur, et les trois gardes applicatives n'avaient pas empeche la
  creation d'un foyer sans email le 24 aout (cocher est un INSTANT : on coche, puis on vide).
  Consequence assumee : une famille sans adresse ne peut plus etre enregistree. Tuteur 2 inchange.
- [x] Executer `supabase/migrations/add-school-year-holidays.sql` : colonne `jours_feries`
  (jsonb) sur `school_years`, jumelle de `vacations`. Une JOURNEE isolee la ou une vacance est une
  SEMAINE. Pas de table : un ferie n'a ni identite propre, ni relation, ni historique — il herite
  du cloisonnement de son annee.
- [x] Executer `supabase/migrations/guard-archived-period-writes.sql` : un bulletin archive
  n'est plus modifiable NULLE PART. L'ecran des gabarits laissait ajouter des cours a une classe et
  une periode dont les bulletins etaient archives, alors que la saisie des notes s'y refusait. Et le
  bandeau de la saisie ne protegeait rien : **les deux ecrans ecrivent directement depuis le
  navigateur**. Declencheur sur `evaluations`, `grades`, `adult_grades` et les 2 tables
  d'appreciations ; la purge d'annee le neutralise le temps de son travail.
  **VERIFIE** : les 5 declencheurs poses et actifs, et les 5 noms cites par la purge correspondent
  bien a des declencheurs existants — un `ALTER TABLE ... DISABLE TRIGGER` ne se verifie qu'a
  l'execution, une faute de nom ne se serait revelee qu'a la cloture d'annee. Test utilisateur OK
  sur les gabarits.
- [x] Executer `supabase/migrations/guard-referentiel-delete.sql` : les 3 cles du referentiel
  passent en **RESTRICT** (on ne supprime que ce qui est VIDE, en partant du bas) ; declencheur
  refusant un cours qui sert un **gabarit de l'annee en cours** ; purge d'annee dotee d'un filet
  **par classe** (`evaluations.period_id` est nullable, `class_id` ne l'est pas).
  **VERIFIE par l'utilisateur** sur les 3 cas : module non vide refuse, UE vide supprimable, cours
  servant des gabarits refuse avec le tableau classe/periode.
- [x] Executer `supabase/migrations/guard-class-delete-with-participants.sql` (rejouee le 15 aout) : le
  message du trigger disait « inscrit(s) actif(s) » la ou il s'agit d'**affectations**
  (vocabulaire fixe le 10 aout : « inscrit » = ACTIF, le rattachement a une classe = « affecte »).
  `CREATE OR REPLACE`, rejeu sans risque. Le comportement de la garde est inchange.
- [x] Executer `supabase/migrations/add-adult-absences.sql` (cinquieme table miroir :
  assiduite des cours adultes ; RLS calquee sur `absences`, audit pose).
- [x] Executer `supabase/migrations/rework-year-closure-state.sql` (passage d'annee : etat sur
  `school_years`, table `year_audits`, `purge_school_year` reecrite, anciennes tables
  supprimees). **Verifie en base sur 5 controles.**
- [x] Executer `supabase/migrations/add-bulletin-archive-figures.sql` (moyenne et assiduite
  imprimees rangees AVEC le bulletin archive ; la fiche Scolarite ne recalcule plus rien).
- [x] Executer `supabase/migrations/create-support-requests.sql` (table `support_requests` +
  RLS « depot et relecture par la direction, ni modification ni suppression » + bucket prive
  `support-attachments` 1 Mo cloisonne). **Sans elle, l'ecran « Contacter le support » echoue.**
- [x] Executer `supabase/migrations/add-etablissements-sante-rpc.sql` (sante des ecoles en UN
  appel au lieu de 3 requetes par ecole ; derniere connexion et messagerie configuree ;
  execution retiree aux roles de l API).
- [x] Executer `supabase/migrations/create-support-interventions.sql` (journal des interventions
  cote EDITEUR + expiration 4 h ; regime serveur uniquement). **Verifie sur 5 cas.**
- [x] Executer `supabase/migrations/move-etablissement-notes-to-editor-table.sql` (les notes
  internes de l'editeur quittent `etablissements`, dont la ligne est lisible par TOUS les comptes
  de l'ecole ; table `etablissement_notes` en regime serveur uniquement). **Verifie** : lecture
  refusee 42501, colonne absente 42703.
- [x] Executer `supabase/migrations/fix-audit-log-old-role-reference.sql` (**URGENT** : la garde
  ajoutee la veille citait `OLD.role`, or PL/pgSQL compile l'expression ENTIERE — 37 des 38 tables
  auditees n'ont pas cette colonne, **toute ecriture echouait en 42703**). **Verifie sur 6 cas.**
- [x] Executer `supabase/migrations/add-superadmin-support-access.sql` (`get_user_role()` repond
  `admin` quand le super-admin est rattache ; repli OLD dans `fn_audit_log` sans quoi le detachement
  est impossible). **Verifie** : cycle rattachement/detachement complet.
- [x] Executer `supabase/migrations/harden-profile-role-escalation.sql` (**escalade demontree** : un
  admin d'ecole pouvait se promouvoir `super_admin` et atteindre tous les clients ; `super_admin` et
  `etablissement_id` deviennent service-role uniquement). **Verifie sur 5 cas.**
- [x] Executer `supabase/migrations/fix-audit-log-description.sql` (colonne `description` manquante
  → les 32 `logAudit` de l'app n'ecrivaient RIEN ; rattachement de support non audite ; trace
  abandonnee au lieu de faire echouer l'ecriture quand aucun etablissement n'est identifiable).
  **Verifie en base** sur 4 cas.
- [x] Executer `supabase/migrations/add-etablissement-length-limits.sql` (nom 30 / adresse 80,
  longueurs mesurees sur l'en-tete des PDF ; double la validation du formulaire, qui ecrit directement
  depuis le navigateur).
- [x] Executer `supabase/migrations/harden-security-definer-functions.sql` (`get_user_role()` STABLE
  + `search_path` fixe ; definitions des 2 fonctions de RLS versees dans le depot).
- [x] Executer `supabase/migrations/add-role-checks-to-core-rls.sql` (controle de ROLE ajoute aux
  8 tables centrales + fonctions de perimetre enseignant). **Verifie** : 16 policies, 2 par table.
- [x] Executer `supabase/migrations/drop-dead-tables-payments-schedules.sql` (tables vides et sans
  chemin d'ecriture).
- [x] Executer `supabase/migrations/fix-teacher-delete-and-referentiel-rls.sql` (DELETE enseignant
  reserve admin/direction ; referentiel cloisonne par etablissement et ouvert en lecture au staff).
  **Verifie** : teachers = 4 policies (1 par commande), referentiel = 2 par table.

- [x] Executer `supabase/migrations/fix-student-numbers-add-month.sql` dans Supabase SQL Editor
- [x] Executer `supabase/seed-teachers-demo.sql` dans Supabase SQL Editor
- [x] Executer `supabase/migrations/add-teaching-mode-working-days-color.sql` (apres phase 1)
- [x] Executer `supabase/migrations/add-class-teachers-effective-dates.sql` (phase 5)
- [x] Executer `supabase/migrations/add-teacher-notes.sql` (colonne `teachers.notes`)
- [x] Executer `supabase/migrations/add-teacher-documents.sql` (table + bucket + RLS ; colonne `label` ajoutee)
- [x] Executer `supabase/migrations/add-school-year-to-presence-types.sql` (colonne `school_year_id`
  + backfill + unicite `(etablissement, annee, code)` + NOT NULL).
- [x] Executer `supabase/migrations/fix-audit-user-tracking.sql` (RPC creation en SECURITY DEFINER +
  `create_parent_login_profile` ; tracabilite utilisateur du journal).
- [x] Executer `supabase/migrations/add-audit-triggers-documents.sql` (triggers audit sur
  `teacher_documents` + `student_documents`).
- [x] Executer `supabase/migrations/add-teacher-account-cascade.sql` (`profiles.id`→auth CASCADE,
  `audit_logs.user_id`→profiles SET NULL ; suppression complete d'un compte enseignant).
- [x] Executer `supabase/migrations/add-set-teacher-profile-active-rpc.sql` (RPC `set_teacher_profile_active`
  SECURITY DEFINER, garde `coalesce`).
- [x] Executer `supabase/migrations/fix-rpc-guard-null-role.sql` (durcissement garde NULL sur
  `create_profile_and_teacher` + `create_parent_login_profile`).
- [x] Executer `supabase/migrations/add-profile-sensitive-columns-guard.sql` (trigger anti auto-escalade
  sur `profiles` : role/is_active/etablissement_id).
- [x] Executer `supabase/migrations/add-get-verified-totp-user-ids-rpc.sql` (RPC statut 2FA visible admin).
- [x] Executer `supabase/migrations/add-adult-grading.sql` (tables `adult_grades`, `adult_bulletin_appreciations`,
  `adult_bulletin_archives` + RLS + audit ; notation des adultes).
- [x] Executer `supabase/migrations/fix-schedule-overlap-effective-dates.sql` (contrainte anti-doublon EDT
  rendue date-aware : `EXCLUDE gist` sur classe/jour/horaires + chevauchement des dates d'effet, `btree_gist`).
- [x] Executer `supabase/migrations/harden-time-tracking-rls.sql` (RLS `staff_time_entries` +
  `schedule_validations` : ecriture reservee aux gestionnaires ou a sa propre presence pour un enseignant).
- [x] Executer `supabase/migrations/rework-communications-security.sql` (type d'annonce controle en RLS,
  bucket PJ prive 1 Mo cloisonne par etablissement, `file_url` → `file_path` NOT NULL, statut `skipped`).
- [x] Executer `supabase/migrations/add-etablissement-smtp.sql` (table `etablissement_smtp` : config SMTP par
  etablissement, RLS sans policy + privileges revoques = serveur uniquement).
- [x] Executer `supabase/migrations/create-financement-communications.sql` (historique relance/attestation).
- [x] Executer `supabase/migrations/add-teacher-document-category-cv.sql` (categorie « CV » ; le CHECK etait ferme).
- [x] Executer `supabase/migrations/add-teachers-unique-name.sql` (`norm_name()` IMMUTABLE + index unique
  nom+prenom par etablissement ; 0 doublon existant verifie avant).
- [x] Executer `supabase/migrations/guard-presence-type-delete.sql` (trigger refusant la suppression d'un
  type de presence utilise dans les saisies de temps de son annee).
- [x] Executer `supabase/migrations/add-financement-communications-delete.sql` (policy `fin_comm_delete` :
  suppression du journal comptable ouverte aux roles finance ; verifiee en base par `pg_policies`).
- [x] Executer `supabase/migrations/secure-financements-situation.sql` (RLS finance sur `expenses`/
  `other_revenues`, bucket `documents-expenses` prive 2 Mo cloisonne, `document_url` → `document_path`).
  **Verifie en base** : bucket `public: false` / 2 Mo / 4 types, `document_path` presente, `document_url` absente,
  0 orphelin. NB : le menage des objets Storage s'est fait par l'**API** (DELETE SQL interdit, 42501).

#### 5 octobre 2026 — RESPONSIVE, phase 3 : les ECRANS, un par un

Les 7 menus retenus sont ouverts sur telephone, mais **aucun ecran n etait
adapte**. Methode retenue par l utilisateur : un ecran a la fois, capture a
l appui, correction, pousser, verifier.

**EMPLOI DU TEMPS — la vue JOUR** (`EmploiDuTempsClient`). A 348 px, cinq
colonnes de jours font 70 px : illisible. Sous le seuil, l ecran affiche **UN
seul jour**, celui d aujourd hui s il est travaille, sinon le premier de la
semaine, avec `‹ LUNDI 05/10 ›` en en-tete de colonne.
- **La navigation TRAVERSE les semaines** : au dernier jour, la fleche avance
  `weekOffset` et repart au premier. Sans cela on serait coince en fin de
  semaine, ce qui se lirait comme un bouton casse.
- **La vue MOIS est forcee a `week`** sous le seuil : une grille mensuelle sur
  un telephone n a aucun sens, et la bascule Semaine/Mois est masquee — elle
  contredirait l affichage a la journee.
- **Libelle de semaine raccourci** (demande utilisateur) : `S42 · du 12/10 au
  18/10`, `capitalize` retire — les intitules sortaient de l encadre pendant la
  navigation.
- Les panneaux deroulants sont bornes a `max-w-[calc(100vw-2.5rem)]` : ils
  depassaient l ecran a droite.

**FEUILLE D APPEL — le SEUL ecran reellement bloque** (`AbsencesClient`).
- **La modale de saisie** : corps en `flex flex-col md:flex-row`, panneau de
  droite en pleine largeur et borne en hauteur sous le seuil. Avant, le
  trombinoscope et le panneau se partageaient 348 px.
- **Le GROUPE de boutons du pied, et non le pied**, est ce qui devait passer a
  la ligne : mon premier correctif avait mis `flex-wrap` sur le pied, ce qui
  faisait descendre le groupe d un bloc sans le replier — les trois boutons
  continuaient de depasser. **Signale par l utilisateur apres ma livraison :
  `flex-wrap` ne se propage PAS aux enfants.**
- Barres de resume et ligne d infos de classe en `flex-wrap` avec `gap-x/gap-y`.

**MON COMPTE** : les grilles d identite et de compte passaient trois champs sur
un tiers de telephone. `grid-cols-[5rem_1fr] sm:grid-cols-[6rem_1fr_1fr]`, le
Nom occupant les deux colonnes sous le seuil.
- **`FloatInput` n expose PAS `wrapperClassName`** (seul `FloatSelect` l a) :
  le champ est donc enveloppe dans un `div` porteur. Ouvrir le composant
  partage pour un seul ecran n etait pas justifie.

**« Retard ? | Présent » SUPPRIME de l application** (demande utilisateur) : le
statut se change en cliquant sur l eleve dans le trombinoscope, cette paire de
liens dans le recapitulatif ne servait a rien. Le helper `setEntry` devenu mort
part avec elle — **le lint l a signale** (517 -> 518), motif `t1Phone` du 16 aout.

**CE QUI TOUCHE LE PC, et c est dit** : tout le comportement est derriere
`usePetitEcran()`, et les changements de mise en page portent `md:`/`lg:`.
**Trois choses s appliquent partout** : six `flex-wrap`, des `gap-*` ajoutes, et
le bornage des panneaux deroulants — tous sans effet tant que le contenu tient
sur une ligne. Plus la suppression, volontairement globale, de « Retard ? |
Présent ». **Je ne peux pas verifier le PC moi-meme** ; l utilisateur le fait.

**RESTE** : cahier de texte (libelles tronques), temps de presence (debordement
mineur), et la **toolbar de l EDT** — trois modes, deux listes, navigation et
outils sur une ligne concue pour 1200 px.

**SIGNALE, NON TRAITE — LES INFOBULLES AU TOUCHER.** Sur telephone, un appui
declenche le survol et **rien ne retire la bulle** : celle de « Saisir l appel
d une seance » est restee affichee par-dessus la modale. Cela concerne **tous
les `Tooltip` de l application**, c est donc un sujet a part.

---

#### 5 octobre 2026 (suite) — EDT : l enseignant consulte SON planning (hors responsive)

Signale a l ecran, et ce n est **pas** un defaut d affichage : connectee comme
enseignante, BELAID voyait les TROIS classes de l ecole dans la liste
deroulante — dont `MAT-SM-BL2`, qu elle n enseigne pas — et les bascules
Globale / Par classe / Par enseignant lui ouvraient tout l etablissement.

**LA MESURE A RENVERSE LE DIAGNOSTIC : ce n etait pas une fuite RLS.**
`schedule_slots_select` (lot 3 du 29/09) et `classes` (5 aout) accordent
**deliberement** la LECTURE a tout le personnel, **sans bornage
`teaches_class`** — contrairement a `grades` ou `absences`, qui le portent. La
liste montrait donc exactement ce que la base lui donne. L ecriture lui est
fermee, et la validation de presence est bornee a ses propres creneaux depuis le
10 juillet. **C etait un PERIMETRE jamais tranche** : le droit existe en base,
l interface l expose, personne n avait decide.

**VOLET A (arbitrage utilisateur)** — les trois bascules et les deux listes sont
**MASQUEES** pour `enseignant`, et non grisees : il n existe aucun cas ou elles
lui serviraient. Le mode demarrait deja a `teacher` avec son propre id, l ecran
s ouvre donc sur son planning. **Vaut sur PC comme sur telephone.**

**ET UN TROU QUE LE MASQUAGE RENDAIT DANGEREUX**, ferme dans la meme passe. Le
filtre s ecrivait `viewMode === 'teacher' && selectedTeacherId` : un id **VIDE**
sautait la condition et la vue rendait `resolvedSlots`, soit **TOUS les creneaux
de l ecole**. Avec la liste visible cela se voyait ; masquee, l enseignant
aurait lu l emploi du temps de l etablissement **en croyant lire le sien**. Le
filtre s applique desormais toujours pour lui (`|| estEnseignant`, aux deux
vues) : un id vide rend zero creneau au lieu de tout. L encadrement garde son
comportement, sa liste etant la pour choisir.
- Zero creneau etant muet, un bandeau `role=alert` dit pourquoi quand la fiche
  enseignant n est pas rattachee au compte. Cas defensif inatteignable
  aujourd hui (les fiches ont toutes un compte, 15 juillet), mais dont la
  consequence passait d un inconvenient a **un ecran vide inexplique**.
- **C est le motif du 3 octobre sur la grille EDT** : rendre le defaut
  impossible plutot que de le surveiller.

**VOLET B SIGNALE, NON OUVERT** : borner `schedule_slots_select` par
`teaches_class` est le **seul** moyen de rendre ce masquage reel — l API REST
continue de tout servir. Il demande d abord d etablir a quoi
`temps-presence/page.tsx` emploie ces creneaux : **il les charge TOUS, sans
filtre** (ligne 51). Le tableau de bord enseignant, lui, est deja borne cote app
(`.in('class_id', myClassIds)`). Sans cette mesure on reproduit le defaut du
29/09 : une migration qui rend un ecran inoperant **EN SILENCE**.
- **Argument honnete contre le volet B** : savoir si une salle est libre, ou
  quand un collegue termine pour echanger un creneau, est un besoin reel
  d enseignant. Le volet A seul le lui retire deja.

**LE LINT A SERVI DE FILET** : `estEnseignant` manquait aux dependances des deux
`useMemo` modifies (motif de `enseignantAbsent`, 16/09). Ici il derive de `role`,
une prop constante, donc aucun defaut fonctionnel — mais laisser deux
avertissements aurait masque le prochain qui serait reel. Niveau revenu a 517.

**Verifie** : type-check vert, 41/41 tests, 0 erreur de lint (517
avertissements, niveau inchange), build complet.

#### 5 octobre 2026 (suite) — Cahier de texte : affichage mobile, puis une regle metier

**L AFFICHAGE** (deux passes, la seconde sur capture de l utilisateur).
- **Le select de classe debordait** : `wrapperClassName="w-fit"` est le motif du
  projet (16/07, une largeur figee tronquait le libelle), mais l option vaut ici
  `nom · enseignant · cotisation` — ~44 caracteres, soit ~352 px avec le
  remplissage, pour ~324 px utiles. **`max-w-full`** le borne sans rien changer
  sur grand ecran. Mesure au passage : celui de la FEUILLE D APPEL s arrete a
  `nom · enseignant` (~254 px), il passe — de justesse, a savoir si un segment
  s y ajoute.
- **La ligne d infos** (4 segments en `whitespace-nowrap`) et **le groupe de
  droite** : `flex-wrap` etait deja sur la barre, mais **il ne se propage pas aux
  enfants** — le groupe « infos + Ajouter » restait sur une ligne. Meme defaut
  que le pied de la modale d appel la veille.
- **L EN-TETE DES MODALES DE DETAIL ecrasait le titre** : conteneur
  `flex items-start justify-between`, groupe de droite en `flex-shrink-0`, bloc
  de gauche avec `min-w-0` SEUL — sans base de croissance il se reduit au
  minimum pendant que les boutons gardent leur taille. Mesure : ~256 px de
  boutons dans ~308 px utiles, **il restait ~52 px** au titre. D ou « Général »
  rendu « G. », `MAT-SM-BD1` casse sur TROIS lignes et un « · » orphelin.
  En-tete **empile** sous le seuil ; le code de classe recoit
  `whitespace-nowrap` (c est un IDENTIFIANT, ses tirets en font un point de
  cesure naturel).
- **Les deux jumeaux traites ensemble** (`SeanceDetailModal` /
  `DevoirDetailModal`, en-tetes rigoureusement identiques). Et le meme montage
  cherche **ailleurs** : `DashboardHeader` n a qu UN enfant dans son
  `justify-between` (rien ne comprime son titre), `PassageAnneeClient` et
  `StudentForm` sont sur des ecrans EXCLUS du mobile. Ces deux modales etaient
  les seules atteignables.

**PUIS UNE REGLE METIER, reperee par l utilisateur en verifiant l affichage** :
« il n est pas normal de pouvoir modifier un devoir dont la date de rendu est
passee ». L asymetrie etait reelle **et plus profonde que le bouton** :

                      Supprimer (24/09)        Modifier (avant)
  fenetre a l ecran   oui, grise + infobulle   AUCUNE
  chemin d ecriture   server action            update() DEPUIS LE NAVIGATEUR
  garde serveur       role + auteur + fenetre  AUCUNE
  trace               logAudit                 AUCUNE

- **Griser n aurait rien ferme** : l ecriture partant du navigateur, l API REST
  serait restee ouverte. Et modifier revient a supprimer — rien n empechait de
  vider le titre et les consignes d un devoir passe.
- `modifierDevoir` / `modifierSeance` calquees sur leurs jumelles de suppression.
  **La fenetre porte sur la date EN BASE**, jamais sur celle du formulaire :
  sinon poser une date future dans le meme envoi rouvrirait le droit de modifier
  un devoir ancien. Piege inexistant cote suppression, ou aucun payload
  n accompagne l appel.
- **La trace s ecrit APRES l ecriture**, a l inverse de la suppression : la, la
  ligne disparait et il faut ecrire avant ; ici elle demeure, et une trace posee
  avant mentirait si la RLS refusait (un refus ne leve RIEN, il rend zero ligne).
  Verifie que les triggers d audit de `homework`/`class_journal` sont
  **COMMENTES** dans `add-audit-triggers-all-tables.sql` : aucun doublon.
- **GRISE ET NON MASQUE** (question de l utilisateur, arbitree). Le projet avait
  deja tranche ce partage sans l ecrire : on **masque** ce qui n est JAMAIS
  possible pour cette personne (ciblages interdits 15/07, bascules EDT ce matin),
  on **grise** ce qui l est AILLEURS pour elle (4/08, 24/09). Un enseignant
  modifie ses devoirs recents tous les jours : c est la difference entre bouton
  actif et inactif qui lui enseigne la regle. Et « Supprimer » etait deja grise
  dans la meme modale pour la meme cause — masquer « Modifier » a cote aurait
  donne deux traitements pour une seule regle.
- Corrige au passage : l UPDATE du devoir n avait **pas de `.select()`**, donc un
  refus RLS passait pour un succes (forme B du chantier du 2 octobre).

**SIGNALE, NON TRAITE** : la creation d un devoir previent les familles, la
suppression aussi (« Devoir annule »), mais la **MODIFICATION non** — une date de
rendu repoussee ne leur parvient jamais.

**Verifie a l ecran par l utilisateur** : affichage des modales, et la fenetre de
modification.

#### 5 octobre 2026 (fin) — Temps de presence, toolbar EDT : LA PHASE 3 EST TERMINEE

**TEMPS DE PRESENCE — une cause unique, trois endroits** : un conteneur `flex`
SANS `flex-wrap` dont les elements portent tous `shrink-0`. Il ne peut alors ni
se replier ni retrecir : il deborde et pousse la page. (1) la ligne de saisie du
panneau du jour — c est elle qui coupait « COURS 09:00-12:0 » ; (2) l en-tete de
la modale de recap, meme montage que les modales du cahier de texte (~408 px
pour ~284 utiles) ; (3) le groupe de droite de la toolbar (~342 px pour ~324).
**`flex-wrap` sur la barre parente ne se propage pas aux enfants** — troisieme
fois en deux jours.
- **Verifie sain, et c est ce qui a evite trois correctifs inutiles** : le
  tableau de recap est deja dans un `overflow-x-auto` ; `TimeEntryModal` est
  mobile-first et ses deux `grid-cols-2` sont **deliberees** — celle des types
  porte son commentaire du 18 juillet, ou `flex-wrap` avait justement ete
  ABANDONNE parce qu il faisait deborder « ADMINISTRATIF ». Y revenir aurait ete
  une regression.

**PUIS UNE REGLE METIER** (utilisateur) : « un enseignant ne doit pas pouvoir
ajouter une saisie ; seuls secretaire, resp. pedago, comptable, admin et
direction le peuvent ».
- **`canAdd` n avait AUCUN controle de role** — il ne verifiait que l annee
  scolaire et les types configures. Le bouton s affichait actif pour tout le
  monde. Mais rien ne pouvait etre ecrit : `assignableStaff` rend `[]` hors
  perimetre d ecriture, donc la modale s ouvrait sur une liste de membres VIDE.
  Pas un trou de donnees — une promesse que l ecran ne tenait pas.
- **ET LE DEFAUT INVERSE, trouve en mesurant** : `canWriteAll` valait
  `['admin','direction','secretaire']`, **le COMPTABLE en etait absent**. La
  decision du 14 juillet le cite, et `adjust-time-tracking-roles.sql` l a mis EN
  BASE ce jour-la en notant que son absence etait « incoherent avec l UI ». Le
  droit existait depuis trois mois, l ecran ne l exercait pas — meme signe que le
  bucket des bulletins le 29/09.
- **Bouton MASQUE et non grise** : l action n est JAMAIS possible pour
  l enseignant, quel que soit le jour. Le grisage reste pour les gestionnaires
  quand l annee ou les types manquent (etat temporaire). C est le critere qui a
  aussi tranche « Modifier » du cahier de texte, grise lui parce qu actif sur
  les devoirs recents.
- **NON TOUCHE, delibere** : en base, l enseignant garde l INSERT sur SA PROPRE
  ligne. C est la **validation de presence depuis l EDT** qui s en sert — il y
  confirme un creneau planifie, ce qui n est pas saisir une heure. La lui retirer
  casserait le fix du 10 juillet.

**TOOLBAR EDT — le seul ecran SANS defaut.** Rien ne debordait ; la toolbar
VOLAIT DE LA HAUTEUR a la grille, sur l ecran qui en a le plus besoin : plus de
1000 px de contenu replies dans ~316, soit 4-5 lignes et ~150 px — un tiers d un
telephone avant le premier creneau. Les trois bascules en consommaient ~264 px a
elles seules (84 % de la largeur).
- Retirer le « Par » sous le seuil les ramene a ~210 px, et « Ajouter » tient a
  cote. Pas de « Prof » : le projet a deja corrige « Stats reglements » pour
  familiarite (29/09).
- **ET LE SEPARATEUR ELASTIQUE, SANS QUOI LE GAIN ETAIT NUL** : `flex-1` absorbe
  tout l espace restant de SA ligne et poussait la navigation a la suivante,
  quelle que soit la largeur des bascules. Mesure faite AVANT de coder — sinon le
  correctif « evident » n aurait rien produit et j aurais conclu a tort que les
  libelles n y changeaient rien.
- **Pour l enseignant le sujet n existait deja plus** (bascules et listes
  masquees le matin meme) — or c est le role le plus susceptible d ouvrir l EDT
  sur un telephone.
- **Ecarte** : masquer les bascules a tous (il faudrait une vue par defaut, et
  « Globale » sur 316 px est illisible). Le repli des filtres derriere un bouton
  (~100 px) reste possible, a ne construire que si la gene se constate.

**BILAN DE LA PHASE 3** : EDT (vue jour + toolbar), feuille d appel, Mon compte,
cahier de texte, temps de presence. **Le motif dominant, rencontre SIX fois** :
un groupe `flex` sans `flex-wrap`, ou dont les enfants sont en `shrink-0`, ou
dont le parent wrappe sans que l enfant suive. **`flex-wrap` ne se propage
jamais.**

**VERIFIE A L ECRAN par l utilisateur** : les cinq ecrans de la phase 3, dont
les deux derniers (temps de presence — bouton « Ajouter » absent en enseignant,
present en comptable — et la toolbar EDT). **Le chantier responsive est clos.**
Ses trois phases ont ete menees en deux jours : cadre, filtre de menu, ecrans.

**RESTE, hors responsive** : les INFOBULLES AU TOUCHER — un appui declenche le
survol et rien ne retire la bulle. Concerne **tous les `Tooltip`** de
l application, donc un sujet a part.

#### 5 octobre 2026 (nuit) — Les infobulles au toucher, et les recaps en cartes

**LES INFOBULLES NE SE DECLENCHENT PLUS AU DOIGT.** Dernier point ouvert du
chantier mobile, et le seul transverse : 184 `<Tooltip>` dans 54 fichiers.
- **La cause** : au tap, le navigateur EMULE une sequence souris
  (`pointerenter` → `mouseenter` → `click`) mais n emet **aucun `mouseleave`**
  tant qu on ne touche pas ailleurs. Rien ne refermait la bulle, qui restait
  par-dessus l ecran que le tap venait d ouvrir. Second canal aggravant : un tap
  pose aussi le FOCUS, donc `onFocus` la rouvrait.
- **`onPointerEnter` + `pointerType !== 'touch'`**, et NON une media query
  `(hover: hover)` : celle-ci repond « oui » sur un PC tactile, ou le probleme se
  pose a l identique. `pen` reste admis (un stylet survole vraiment).
- **`onFocus` filtre par `:focus-visible`** : c est le NAVIGATEUR qui tranche si
  le focus vient du clavier. Benefice second — un clic souris ne declenche plus
  la bulle par le focus, ce qui etait du bruit. Le declenchement clavier du
  3 juillet est preserve, avec un `try/catch` de repli.
- **LES TROIS SOURCES ALIGNEES** : `Tooltip`, `SidebarTooltip` (jumeau exact,
  rendu des qu un libelle de menu est tronque — donc atteignable au doigt, ou la
  bulle survivait a la navigation) et l infobulle maison d `AffectationClient`
  (ecran exclu du mobile, mais meme defaut sur PC tactile, et 2 lignes
  suffisaient). **Verifie : 0 `onMouseEnter` restant dans `src`.**
- **PERTE ASSUMEE** : sur telephone, les 25 infobulles qui habillent un bouton
  DESACTIVE ne diront plus pourquoi. C est la raison pour laquelle les systemes
  mobiles n ont pas d infobulles. Les cas sensibles doublent deja l information
  (le « Ajouter » du temps de presence a sa banniere ambre) ; si un autre se
  revele, la reponse sera un message a cote du bouton, pas une bulle.
- A SAVOIR : les 55 `title="` natifs restants ne presentent PAS ce defaut (les
  navigateurs mobiles ne les affichent pas) — mais n apportent rien non plus.

**RECAPITULATIFS DE TEMPS DE PRESENCE : LE TABLEAU SE TRANSPOSE.** Signale sur
capture (colonne « COU… » coupee net).
- **Mesure** : 8 colonnes (Personnel + N types + Total + Absences + Cout) avec
  des libelles longs comme « ADMINISTRATIF » = **~920 px** pour ~316 utiles.
  `overflow-x-auto` etait la et le tableau DEFILAIT — mais rien ne le disait, et
  en defilant on perdait de vue le NOM de la personne. **Un tableau large sur
  telephone ne se repare pas, il se TRANSPOSE.**
- Sous le seuil : **une carte par personne** (types en lignes, puis Total /
  Absences / Cout sous un filet, carte « Total » en pied).
- **Tous les types restent listes, zero compris** : masquer une ligne a zero
  ferait perdre l information que le type EXISTE. Coherence avant compacite sur
  un recapitulatif comptable.
- **LE DETAIL DES ABSENCES DEVIENT VISIBLE** : il vivait dans une infobulle,
  rendue inaccessible au doigt par le correctif ci-dessus. La carte a la place
  verticale — le format resout donc un manque qu il aurait sinon cree.
- **Le PC est rendu a l identique** (question explicite de l utilisateur) : les
  8 colonnes tiennent dans la modale `max-w-4xl` (~900 px pour ~1150). Le rendu
  en cartes est derriere `usePetitEcran()`. L export PDF est inchange — il recoit
  les memes donnees, independamment du rendu.
- Le type-check a rattrape une supposition : j avais ecrit `petitEcran` en
  croyant le hook present dans ce composant, alors qu il venait de l EDT.

**VERIFIE A L ECRAN par l utilisateur.**

#### 5 octobre 2026 (fin de nuit) — Deux defauts trouves EN VERIFIANT, pas en relisant

**L AFFICHAGE RESTAIT FIGE APRES UN ELARGISSEMENT DE FENETRE** (regression de mon
correctif du matin, signalee sur PC avec les 4 etapes en capture — l utilisateur
retrecissait pour eprouver le mobile).
- **L ALLER ETAIT CODE, PAS LE RETOUR.** L effet posait `selectedDay` en passant
  SOUS le seuil ; rien ne le remettait a `null` au-dessus. Or `selectedDay` est
  le FILTRE PAR JOUR preexistant : la vue restait filtree sur une colonne, dont
  l en-tete s etalait alors sur toute la largeur. **Mon propre commentaire du
  matin disait « le filtre par jour existait deja »** — je l avais vu sans en
  tirer la consequence.
- **Un MARQUEUR, pas une remise a zero systematique** : `selectedDay` et
  `viewType` sont aussi des reglages que l UTILISATEUR pose lui-meme sur grand
  ecran. Les effacer au retour lui reprendrait son choix. **On ne defait que ce
  qu on a impose soi-meme.** Les deux sens verifies.
- **ET LE MEME DEFAUT SUR LE TIROIR DE LA SIDEBAR**, trouve en cherchant le motif
  plutot qu en attendant le prochain rapport : il se referme a la navigation et
  par Echap, mais pas a l elargissement. Invisible au-dessus du seuil (barre
  fixe, voile masque) — mais il se serait rouvert TOUT SEUL au retrecissement
  suivant, c est-a-dire pendant la verification meme de ce correctif.
  `SEUIL_CADRE_PX` / `REQUETE_CADRE` nommes (le tiroir bascule a 1024, pas 768) ;
  `usePetitEcran` accepte une requete, defaut inchange.

**LE HEADER ETAIT TRONQUE A L ARRIVEE SUR TELEPHONE.**
- **`100vh` NE VAUT PAS LA ZONE VISIBLE SUR MOBILE** : c est la hauteur BARRE
  D URL RETRACTEE, donc la plus grande. A l arrivee la barre est AFFICHEE, le
  document depasse, le navigateur le decale — et le haut du header sort du
  cadre. **Le 2FA n y etait pour rien** : c est une arrivee, barre visible ;
  n importe quel chemin d entree donnait le meme resultat.
- Nouvelle classe **`.h-ecran`** (`globals.css`, aupres de `.card` et
  `.list-scroll`).
- **ET LE REPLI A FAILLI NE PAS EXISTER.** Ecrit sous sa forme habituelle (deux
  `height:` successifs, `vh` puis `dvh`), il a ete **DEDUPLIQUE PAR LE
  MINIFIEUR**, qui ne garde que la derniere et ignore qu il s agit d un repli.
  Le CSS servi n emettait plus que `100dvh` : un navigateur sans `dvh` aurait eu
  une hauteur AUTO, donc un layout effondre. Reecrit en **`@supports`**, que le
  minifieur ne traverse pas.
  **C est la regle « verifier le CSS SERVI » qui l a attrape** — le fichier
  source paraissait juste. Troisieme fois que ce controle paie.
- Pas de saut quand la barre se retracte : elle ne le fait qu au defilement du
  DOCUMENT, or ici c est `<main>` qui defile.
- **Non touche** : les 8 ecrans en `min-h-screen`. `min-h` laisse le contenu
  depasser, ce qui est voulu pour un formulaire centre — le defaut vient de
  `h-screen`, qui IMPOSE la hauteur.

**`.gitignore` : LES ENREGISTREMENTS D ECRAN SORTENT DU DEPOT.** Une video de
signalement de bug deposee a la racine filme l application EN PRODUCTION, donc
de vrais noms de familles. **Le risque venait de MOI** : mes commits font
`git add -A`, le prochain l aurait poussee sur GitHub, et l historique git ne
s efface pas. Meme regle et meme portee que `/*.xlsx` (3 octobre) : la RACINE
seulement, `public/` et `assets/` restent suivis.
- A SAVOIR : je ne peux pas lire une video (pas d outil, et `ffmpeg` absent du
  poste). **Des captures ou une description valent mieux** — les quatre etapes
  en images ont suffi a isoler la regression ci-dessus.

#### 6 octobre 2026 — Les emails de devoir partaient avec du HTML non sanitise

Dette signalee le 5 octobre, premiere des quatre reprises une a une. **Le defaut
etait TOTAL** : la contre-epreuve montre **9 charges sur 9** qui passaient —
`<script>`, `<iframe>`, `<svg onload>`, `javascript:` (y compris en casse
melee), `data:text/html`, `onerror`, `onclick`, et un **`<form>` avec champ mot
de passe**, c est-a-dire un formulaire d hameconnage dans l email signe de
l ecole, envoye a toutes les familles de la classe.

**LE COMMENTAIRE QUI A CAUSE LA FUITE ETAIT ENCORE EN PLACE** :
« *Consignes redigees dans l editeur riche : deja du HTML.* » « Deja du HTML » a
ete lu comme « donc injectable », alors que cela veut dire l inverse — c est du
HTML **de provenance inconnue**, donc precisement ce qui doit etre sanitise.
La colonne est ecrite **directement depuis le navigateur** par `DevoirForm` : un
appel REST y place ce qu il veut.

**LE RELEVE A DONNE EXACTEMENT DEUX FUITES, ET AUCUNE AUTRE** (tous les
consommateurs des deux colonnes d editeur riche, pas un grep sur un motif
devine) : l email de **creation** (`route.ts`) et celui de **modification**
(`actions.ts`, ecrit la veille). Les deux modales de detail sanitisent, la liste
passe par `stripHtml`, les trois envois de Communications sanitisent deja, et la
**seance n a aucun consommateur email** — conforme a la decision du 11 juillet.

**TROIS POINTS DE CONCEPTION**
- **Calcule UNE FOIS, hors de la boucle.** Les deux emails sont construits
  **par FOYER** : sanitiser a l interieur aurait fait **200-300 analyses jsdom de
  la meme chaine** sur une classe pleine (l instance DOMPurify est en cache,
  l analyse non).
- **On teste la valeur SANITISEE, pas la brute.** Une consigne reduite a rien par
  la sanitisation laisserait un **encadre borde vide**, qui se lirait comme un
  defaut d affichage. Motif deja en place dans `DevoirDetailModal`. Eprouve sur
  4 cas (absente, vide, espaces seuls, reduite a rien).
- **Config standard, volontairement PAS durcie pour l email.** `sanitize()`
  conserve `style`, dont la **palette de couleurs** de l editeur a besoin — celle
  corrigee le 21 septembre ecrit `style="color:#..."`. Une config « email » plus
  serree aurait efface les couleurs de l enseignant, en silence.

**CE QUI N A PAS ETE FAIT, ET POURQUOI** : sanitiser a l ECRITURE. La creation
insere depuis le navigateur, il n existe aucun point serveur pour l intercepter ;
ne le faire que dans `modifierDevoir` stockerait du HTML propre pour un devoir
modifie et du brut pour un devoir cree — une demi-mesure qui ferait croire au
prochain lecteur que la colonne est propre. **Doctrine retenue : la colonne porte
du HTML non fiable, chaque consommateur sanitise.**

**DEUX PIEGES DE VERIFICATION**
- **`sanitize.ts` NE SE CHARGE PAS EN NODE ESM NU.** Son `require('jsdom')` est
  fourni par le bundler ; Node detecte la syntaxe ESM du fichier, le charge en
  ESM, et `require` n y existe pas (`ReferenceError`). Le test du 20 septembre
  (`node -e "require('jsdom')"`) passait justement parce qu il etait en CJS.
  Pour eprouver ce module hors Next : poser `globalThis.require =
  createRequire(import.meta.url)` **puis** importer dynamiquement (un import
  statique serait hisse et evalue avant).
- **PREMIER APPEL DE `sanitize()` DEPUIS UN *ROUTE HANDLER*** et non une server
  action. Verifie plutot que suppose : aucune route n est en runtime `edge` (jsdom
  n y fonctionnerait pas), `require('jsdom')` passe sous le drapeau de Vercel
  (`--no-experimental-require-module`), et le build trace **499 fichiers jsdom**
  pour cette route — **exactement le meme compte** que le chemin Communications
  eprouve en production le 20 septembre. Donc paquet reel livre et `require` au
  runtime, pas recopie dans le bundle.

**UN TEST JAMAIS VU ROUGE NE PROUVE RIEN** : la verification rejoue la
composition d email REELLE (coque + tableau + encadre), pas `sanitize()` en
isolation, et porte un **temoin** (une consigne ordinaire doit produire
l encadre et son texte — sans lui, une fonction qui renverrait une chaine vide
ferait passer toutes les charges) plus une **contre-epreuve** sur l ancienne
composition. 19 cas, puis script supprime.

**VERIFIE EN PRODUCTION le 6 octobre** (capture de l email reel) : lien YouTube
**cliquable**, passage en **rouge** conserve, **gras** conserve. C est la moitie
que le test ne pouvait pas prouver — qu on nettoie sans rien abimer.

#### 6 octobre 2026 (suite) — UN CLIENT PERIME IMITE PARFAITEMENT UN PLANTAGE SERVEUR

Juste apres le deploiement ci-dessus, la modification d un devoir a echoue sur
« **An unexpected response was received from the server.** ». Le reflexe evident
— « c est ton correctif de ce matin » — etait **FAUX**, et c est la mesure qui
l a montre, pas l intuition.

**LE FAIT QUI A TOUT ORIENTE : le devoir n etait PAS enregistre.** L UPDATE est
la PREMIERE ecriture de `modifierDevoir` ; si rien n est ecrit, l action n a
jamais demarre. Cela ecarte d un coup le plantage apres ecriture, le depassement
de delai dans la boucle d emails (elle vient apres), et toute erreur de base.
**Demander « qu est-ce qui a ete ecrit ? » vaut mieux que lire le code**, parce
que la reponse partitionne les hypotheses au lieu de les enumerer.

**CINQ HYPOTHESES ELIMINEES PAR LA MESURE**
1. **Mon correctif** — `sanitize()` traite le contenu EXACT de la capture (lien
   YouTube avec esperluettes, span colore, gras) sans lever et sans rien perdre.
2. **L import de jsdom dans un fichier `'use server'`** (la panne du 20/09) —
   `communications/actions.ts` importe la paire IDENTIQUE (`sanitize` +
   `shell.mjs`) et tourne en production depuis ce jour-la.
3. **Un export non-async dans un `'use server'`** (cause connue de 500, payee le
   15/07 et le 03/08) — le fichier n exporte que 4 fonctions async. Au passage :
   `communications/actions.ts` exporte des `type` et des `interface` et
   fonctionne — ils sont effaces a la compilation.
4. **Une garde refusee** — elles rendent `{ error }`, donc un toast **FRANCAIS**.
   Le message etait **anglais** : il vient du framework, pas de nous. *La langue
   du message dit la couche ou il est ne.*
5. **Un deref de null avant l UPDATE** — `effectiveRole` est null-safe,
   `joursEcoules` est de l arithmetique.

**LA CAUSE : LE CLIENT ETAIT PERIME.** L onglet executait le bundle d un
deploiement anterieur, dont l identifiant d action serveur n existe plus cote
serveur. Next renvoie alors une reponse qui n est pas une action, et React
affiche exactement ce message. **Ctrl+F5 a suffi.**

**CE QU AUCUN `try/catch` N AURAIT ATTRAPE** : l action n a jamais demarre,
aucun code a nous ne s est execute. J avais propose d envelopper l action pour
journaliser la cause (regle du 7 aout) — c etait **sans effet sur CE defaut**.
Une parade doit viser la couche ou le defaut nait.

**CONSEQUENCE DE PRODUCTION, A ARBITRER** : a CHAQUE deploiement, tout
utilisateur ayant l application ouverte verra ce message anglais a sa prochaine
action et croira avoir perdu sa saisie. Le **service worker** (notifications
push) peut faire durer l etat au-dela d un rechargement ordinaire. Deux
reponses : la **Skew Protection de Vercel** (epingle les requetes a la version
servie au client — a verifier dans l offre souscrite), ou **cote application**
reconnaitre ce cas et afficher « une nouvelle version est disponible, rechargez
la page ». Non urgent tant que l utilisateur est seul sur le site.

**ET LA REGLE DE SEANCE QUI VA AVEC** : j ai pousse puis demande de regarder, ce
qui est la bonne regle (03/10) — mais un deploiement qui tombe PENDANT qu une
page est ouverte fabrique ce faux positif. Prevenir « rechargez d abord » quand
on demande une verification juste apres un push.

#### 6 octobre 2026 (suite) — « 55 title= natifs » : il y en avait DEUX

Seconde dette reprise une a une. **Le chiffre du journal etait faux**, et c est
la mesure qui l a dit — un comptage lache, du genre que ce projet se fait un
devoir de ne pas croire sur parole.

| | annonce (05/10) | mesure (06/10) |
|---|---|---|
| `title=` natifs | 55 | **2** |

Sur **82** occurrences de `title=` : **79 sont des PROPS DE COMPOSANTS**
(`ConfirmModal` 33, `StatCard` 18, `Btn` 12, `FormModal` 6, `Modal` 4,
`VizCard` 4), une est un **commentaire qui enonce la regle**, et les 12 de la
barre d outils de l editeur passaient **deja** par `<Tooltip>` + `aria-label`.
**REGLE DE MESURE** : un `grep title=` ne compte rien d exploitable — il faut
classer chaque occurrence par la BALISE QUI LA PORTE (majuscule = composant,
minuscule = attribut HTML). Trois lignes de script, et le sujet change de taille.

**LA VRAIE DETTE ETAIT LA VOISINE, et elle est bornee.** Celle notee le meme
jour : « les infobulles sur bouton DESACTIVE ne disent plus pourquoi sur
telephone ». Sur **184 `<Tooltip>`**, 34 habillent un controle desactive — mais
**7 seulement** sont sur un ecran que le filtre de menu laisse atteindre depuis
un telephone. Et le tri en retire encore trois :
- **2 ne sont pas des blocages** : `disabled` pendant une action EN COURS
  (bouton push, export PDF). La bulle dit ce que fait le bouton, pas pourquoi il
  est gris. Rien a faire.
- **1 est deja doublee** : `TempsPresenceClient` affiche `addBlockReason` en
  banniere ambre **en plus** de l infobulle. C etait le modele a suivre.

**QUATRE TROUS REELS, trois poses** (les deux boutons de la feuille d appel
partagent une cause, donc UNE ligne — deux messages identiques l un sous l autre
se liraient comme un begaiement) : feuille d appel « Ajouter » + « Feuille
vierge » (mode toutes classes), feuille d appel « Imprimer la saisie », cahier
de texte « Ajouter une seance / un devoir ».
- **Le plus utile est « Imprimer la saisie »** : sa raison est « enregistrez vos
  modifications avant d imprimer », et **rien a l ecran ne permet de la
  deviner**. Les trois autres sont inferables (le selecteur de classe est a
  cote), mais jamais enonces.

**`src/components/ui/RaisonBloquee.tsx`** — la raison en TEXTE, sous le controle.
- **En CSS (`md:hidden`) et non en JS** : il n y a ici ni attribut a piloter ni
  element a remplacer, seulement de l affichage — `usePetitEcran` serait du poids
  pour rien. Au-dessus du seuil l infobulle fait deja le travail, et afficher les
  deux serait le doublon que la regle « pas de texte explicatif » proscrit. Ce
  texte n est pas une explication oisive : c est un message d ETAT qui appelle
  une action, et il disparait des que le controle redevient actif.
- **`w-full` par defaut** : ces controles vivent dans un groupe `flex flex-wrap`,
  ou la ligne doit occuper sa propre rangee — `flex-wrap` ne replie que ce qui
  deborde (motif paye six fois les 04-05/10).
- **La MEME chaine sert l infobulle et la ligne**, passee en prop : deux libelles
  separes finiraient par diverger.
- **Aucune classe `dark:`** : le pont remappe `.text-amber-700` (verifie dans
  `globals.css` ligne 704, pas suppose).

**LES DEUX NATIFS CONVERTIS**, bien que leurs ecrans soient hors mobile — pour
que la regle n ait plus d exception. Taux horaire d absence (`CotisationsClient`)
et « Intervenir » de la console. Deux precautions : on n enveloppe **que le cas
bloque** (sinon une bulle sur chaque champ de taux), et `w-full` **des deux
cotes** sur le champ — le wrapper de `Tooltip` est `inline-flex`, donc
dimensionne par son contenu, et le champ aurait retreci (piege des capsules EDT,
2 aout). Le `<span>` interieur du bouton recopie le motif de la feuille d appel :
un element `disabled` n emet pas d evenement de pointeur.

**VERIFIE** : 0 `title=` natif restant (les 4 « inconnus » du releve sont des
COMMENTAIRES enoncant la regle, dont deux ecrits ce jour) ; et dans le **CSS
SERVI**, `.md\:hidden{display:none}` est emis **a l interieur de
`@media (min-width:768px)`**, soit le `SEUIL_MOBILE_PX` du projet.

**TROIS FAUX ZEROS DANS MON PROPRE OUTILLAGE, en une seance** : `grep -P`
indisponible ici (« supports only unibyte and UTF-8 locales » suivi d un 0), un
motif ou j avais ecrit des entites HTML (`&lt;`), et deux `grep -oE` dont
l echappement ne mordait pas. **Un controle qui ne mesure rien annonce 0** —
sixieme fois. Et le backslash s est de nouveau effondre dans un heredoc : les
scripts delicats passent par un FICHIER ECRIT, la regle existait, je l ai
enfreinte.

#### 6 octobre 2026 (fin) — LES ECRITURES D ARGENT DEVIENNENT ATOMIQUES

Dette signalee le 1er octobre, troisieme reprise une a une. Quatre operations de
« Reglements » etaient faites de DEUX ecritures successives depuis le navigateur
— la ligne (paiement ou reduction), puis le recapitulatif `family_fees`. Entre
les deux, un refus RLS ou une coupure laissait **une reduction enregistree sans
que ce que doit la famille ait change**, ou un paiement encaisse dont le dossier
restait « en attente ». Le travail du 01/10 avait rendu l incoherence VISIBLE,
pas supprimee.

**POSTGREST N A PAS DE TRANSACTION MULTI-REQUETES** : deux `await`, ce sont deux
requetes HTTP. Seule une RPC peut les lier — meme raisonnement qu `import_foyer`
le 16 aout. Migration `add-financement-rpc-atomiques.sql` : 4 RPC d ecriture +
3 fonctions internes, toutes en **SECURITY INVOKER** pour que la RLS du 29/09
s applique et que les declencheurs d audit des trois tables captent `auth.uid()`
— une fonction DEFINER ecrirait quatre lignes d argent sans dire QUI.

**LA MESURE A TRANCHE L ARBITRAGE A MA PLACE.** J avais presente deux options
(la RPC recoit les valeurs calculees, ou elle calcule tout). Deux faits l ont
decidee :
1. **`family_fees.subtotal` n est ecrit QU A LA CREATION** et n est jamais
   rafraichi — la base ne peut donc pas en deriver `total_due` ;
2. le subtotal vivant repose sur la **remise fratrie** (ordre des enfants,
   `sibling_discount_same_type`, un enfant sans cotisation qui compte quand meme
   dans l ordre). Le porter en SQL dupliquerait la regle la plus subtile du
   module : le defaut du 17 juillet.
→ **`subtotal` est un PARAMETRE**, la base calcule ce qu elle POSSEDE (somme des
ajustements, somme des paiements, total du, statut). **Seule duplication
assumee : `feeStatus`**, cinq lignes, portee en `fin_statut_dossier`.

**CE QUE LA RPC N AJOUTE PAS, et c est dit dans l en-tete** : un appelant
pourrait passer un faux `subtotal`. Mais il ecrit deja `total_due` en direct, et
la RLS accorde l ecriture a ces roles — ce n est pas pire. **L apport est
l ATOMICITE, pas une autorite nouvelle.** Le pretendre aurait ete se mentir.

**UNE INCOHERENCE DISPARAIT AU PASSAGE** : les deux fonctions de PAIEMENT
calculaient le statut depuis le `total_due` **STOCKE**, quand les deux fonctions
d AJUSTEMENT partaient du subtotal **VIVANT**. Le meme champ avait deux bases
selon l operation, et la base stockee pouvait etre perimee.

**TROIS DETAILS DE CONCEPTION QUI ONT COMPTE**
- **Le paiement part en `jsonb`**, pas en dix parametres : `jsonb_populate_record
  (null::fee_installments, ...)` le type d apres LA TABLE. On n a donc pas a
  supposer le type de `payment_method` ni de `status` — **le depot n a plus de
  `schema.sql` depuis le 5 aout**, et supposer aurait ete le defaut que ce retrait
  visait. Meme technique pour coercer `status` dans l UPDATE de `family_fees`.
- **Le dossier se DEDUIT** du paiement ou de la reduction supprimee : un appelant
  ne choisit pas le dossier qu il recalcule.
- **`REVOKE ... FROM public, anon`** et non `FROM public` seul : Supabase accorde
  EXECUTE **nommement** a `anon`, qu un revoke sur le pseudo-role `public` ne
  retire pas (regle du 3 octobre). La verification finale le controle.

**LE TEST QUI GARDE LA DUPLICATION HONNETE** (`src/lib/financements/compute.test.ts`).
Une divergence TS / SQL ne leverait AUCUNE erreur : elle afficherait un statut a
l ecran et en enregistrerait un autre en base. Le fichier compare les deux sur
une grille de 2 601 couples (bornes exactes comprises), et surtout **il LIT la
migration** et verifie que ses cinq branches y sont dans l ordre — sans quoi il
ne prouverait que l accord avec ma propre translitteration.
- **Eprouve EN ROUGE** : une branche intervertie dans le SQL fait echouer le test
  avec un message qui dit quoi corriger ; restauration, et il repasse au vert.
  Empreinte du registre identique apres restauration, donc restitution a l octet.
- Au passage, deux cas que personne n aurait verifies a la main : **du NUL**
  (solde, pas « en attente » — branche `due <= 0` placee AVANT `paid >= due`) et
  **du NEGATIF** (remboursement superieur aux cotisations : « solde » et non
  « trop percu », parce que la 1re branche exige `due > 0`).

**LE LINT A SERVI DE REVELATEUR, pas de correcteur de style** : `verifierEcriture`
ET `feeStatus` sont devenus des imports morts dans `FinancementsClient`. Le second
est un signal — le client ne calcule plus le statut pour ECRIRE, il ne le fait plus
que pour AFFICHER, via `computeFamilyFinancials`. Ecran et base partent donc des
memes lignes filles et du meme subtotal. 517 -> 515.
- **Ma comparaison de depart etait fausse** : j avais lu « 517, niveau inchange »
  alors que mon recablage avait ajoute un import mort et en avait retire un autre.
  Comparer un TOTAL ne dit rien de ce qui a bouge.

**SEQUENCEMENT — MIGRATION D ABORD, DEPLOIEMENT ENSUITE.** Cas ADDITIF du README :
le code deploye AVANT la migration appellerait des fonctions inexistantes et
casserait Reglements. La migration, elle, ne gene pas le code en place (il
n appelle pas encore les RPC).

**VERIFIE LE 06/10, DANS CET ORDRE** : migration jouee, puis le controle 06 sur un dossier
REEL (subtotal 280, deja 180 percus) — et c est son arithmetique qui prouve, pas ses « OK ».
Les quatre operations se sont revelees **mutuellement inverses** : 280/180 au depart,
250 apres la reduction, 230 puis 260 percus, et retour exact a 280/180 a la fin. Le passage
a 80 a franchi le seuil et declenche **`overpaid`** — la branche la plus delicate de
`feeStatus` a donc ete exercee POUR DE VRAI, pas seulement en test unitaire. La preuve du
risque principal tient en une ligne du rapport : `moyen relu=cash  reference relue={"bank":
"LCL", "check_number": "CTRL-06"}` — `jsonb_populate_record` a coerce d apres la table, y
compris le jsonb imbrique, sans qu on ait jamais vu le schema. Enseignant refuse en 42501.
Puis **verifie a l ecran** par l utilisateur sur les cinq gestes.

#### 6 octobre 2026 (fin) — POINT E : l ecart entre le du VIVANT et le du STOCKE

Trou signale pendant le point C, traite dans la foulee. `family_fees.total_due`
n est reecrit qu a l occasion d une ecriture (paiement, ajustement) : si les
inscriptions d un foyer changent et que rien ne suit, il reste sur l ancienne
valeur.

**LA MESURE A DURCI L ENJEU, PAS L INVERSE.** Une ligne de `reglements/page.tsx`
tranche : **`// le vif prime`**. Pour une annee passee, la ligne `family_fees`
l emporte sur l archive — MEME apres archivage. La cloture ne rattrape donc
rien : un montant perime reste ce qui s affiche ET ce qui est reclame.
`reglements` ne charge plus les inscriptions des annees passees, son commentaire
nomme d ailleurs ces lignes « source de verite ».
- **ET LA CRAINTE INVERSE EST TOMBEE** : une famille qui doit sans avoir aucune
  ligne (`ensureFamilyFee` ne la cree qu au 1er paiement) est **rattrapee par
  l archive**, qui construit ses lignes depuis les INSCRIPTIONS et non depuis
  `family_fees`. Le risque ne mord que sur une annee jamais archivee. Elles sont
  donc signalees SANS etre comptees en anomalie — annoncer un danger couvert
  ailleurs userait la confiance accordee a l audit.

**PAS UNE 7e ETAPE : UN SECOND VOLET.** L audit « Financements » existe deja
(etape 6), et le projet a le precedent du 9 aout, ou l audit « Absences » a reçu
un second volet plutot qu une etape de plus. Meme module, meme preoccupation.
**C est le seul endroit de l application d ou cet ecart est visible** : nulle
part ailleurs on ne compare le vivant au stocke.

**L AUDIT REPARE, il ne se contente pas de nommer** (arbitrage utilisateur).
`fin_recalculer_dossier` existe depuis le point C, le meme jour : atomique,
tracee, idempotente. Un bouton « Rafraichir N dossiers » l appelle sur les
foyers divergents. Sans lui, l audit aurait nomme des foyers au montant faux
sans offrir le moindre geste — rafraichir a la main demanderait d ajouter puis
de retirer une reduction, soit **le bouton grise sans motif sous une autre
forme**.
- **Elle n invente AUCUN montant** : elle recalcule le du depuis le subtotal
  vivant et les lignes filles. La relancer sur un dossier deja juste ne change
  rien.
- **Elle NE CREE PAS les dossiers manquants** : ce serait une ecriture
  financiere en masse pour des foyers dont la situation est legitime en cours
  d annee, et l archivage les couvre. L audit les nomme, l utilisateur decide.
- **Refusee sur une annee CLOSE** (meme garde que `runAudit` / `resetAudit`) :
  les resultats stockes sont le CONSTAT au moment de la cloture ; reecrire les
  montants derriere ce constat le rendrait faux.
- **Un echec sur un foyer n arrete pas les autres**, et le compte rendu dit ce
  qui a REELLEMENT abouti — un echec partiel ne s annonce pas comme un succes
  (regle du 1er octobre).
- **L audit est rejoue dans la foulee** et son resultat frais REMPLACE celui de
  l ecran : sans cela il continuerait d annoncer « N a rafraichir » juste apres
  les avoir rafraichis.

**DEUX DETAILS QUI EVITENT UNE FRAGILITE**
- **`storedDue` vaut `null`, pas `0`, quand il n y a aucune ligne** : « absent »
  et « vaut zero » sont deux etats que l audit traite differemment.
- **Le compteur `aRafraichir` est un CHAMP du resultat**, pas une deduction du
  texte des items : deviner en lisant un libelle casserait a la premiere
  reformulation.
- Comparaison au CENTIME (`>= 0.01`) : l egalite stricte entre flottants
  signalerait des ecarts qui n existent pas.

**DEUX DEFAUTS VUS A L ECRAN, corriges dans la foulee** (06/10)
- **« Corriger » deposait sur le MODULE**, devant « Selectionnez une famille ».
  L ecran accepte pourtant `?parent=` depuis toujours (`reglements/page.tsx` le
  lit et le passe en `initialParentId`) : la capacite existait, le lien ne s en
  servait pas. **Mesure sur les cinq autres audits** : seul `temps-presence`
  accepte un parametre, et c est le MOIS, pas une personne — les autres
  demanderaient d ajouter le parametre a leur ecran, chantier a part.
- **Un foyer sans dossier apparaissait DEUX FOIS**, avec le meme montant. Sans
  dossier, il n a aucun versement enregistre, donc son reste vaut tout son du :
  il est TOUJOURS deja dans les debiteurs. Les deux listes se recouvraient
  entierement. La mention rejoint la ligne de debiteur.

**L ORDRE DES ANOMALIES PASSE A L ALPHABETIQUE, DANS LES SIX AUDITS**
(decision utilisateur). Ils triaient chacun a leur facon — absences
decroissantes, montant du decroissant — en repondant a « ou agir en premier ? ».
A l usage c est l inverse qu on fait : **on CHERCHE un foyer ou un eleve**, et un
ordre par magnitude oblige a parcourir toute la liste.
- **UN SEUL ENDROIT** : `ordonnerAnomalies`, par ou passent les six audits. Un
  audit ajoute demain en herite sans que personne y pense.
- **LE TRI PRECEDE LE PLAFOND, et j avais d abord fait l inverse.** Mon premier
  jet triait dans le dispatcher, APRES le `cap()` de chaque audit : au-dela de
  100 anomalies on aurait garde un sous-ensemble ARBITRAIRE avant de l ordonner
  joliment. Le tri est donc entre dans `cap()` lui-meme.
- **LE TRI EST STABLE, et c est ce qui sauve les regroupements** : les tris
  internes deviennent le DEPARTAGE a libelle egal. Cela compte pour
  « Evaluations & notes », dont le libelle est un nom de CLASSE repete une fois
  par periode — les lignes d une classe restent groupees, periodes dans l ordre.
- `localeCompare('fr')` et non `<` : sinon « Elodie » accentue passerait apres
  « Zoe ». L ordre des accents n est pas celui des octets.
- **EXTRAIT DANS UN MODULE FEUILLE** (`src/lib/closure/ordre.ts`) : `audits.ts`
  importe en `@/`, que **Node ne resout pas** (seul Turbopack le fait), donc il
  n est pas eprouvable par `node --test`. La regle de PRESENTATION n a de toute
  facon rien a faire avec la logique de requete.
- **5 tests, et celui qui compte a ete VU ROUGE** : plafond place avant le tri →
  il echoue en nommant la cause ; restaure → vert.
  - **Et ma restauration a d abord echoue** : la sauvegarde etait partie dans
    `/tmp` (que Git Bash resout) pendant que je la relisais dans le scratchpad.
    Le piege `/tmp` du projet, repaye. Fichier remis depuis la vraie sauvegarde.

**« CORRIGER » MENE A LA FICHE, PAS A L ECRAN D AFFECTATION** (audit
« Affectations & effectifs », decision utilisateur du 06/10). A cette periode de
l annee, un participant actif sans classe n est pas en attente d affectation :
c est une ERREUR. Le geste attendu n est donc pas de lui trouver une classe mais
de la corriger A LA SOURCE — rendre l apprenant INACTIF, ou decocher « inscrit
aux cours adultes » sur le foyer. Deux gestes qui se font sur la FICHE, et nulle
part ailleurs. Les anomalies adultes portent desormais l id du foyer, qu elles
ne transportaient pas.
- **Mesure au passage : le champ `href` des ETAPES (`steps.ts`) n est lu NULLE
  PART** — l ecran n affiche que le `href` de chaque ANOMALIE. Il est conserve
  (il documente le module concerne) mais signale sur place, car depuis ce jour
  les deux divergent A DESSEIN : l etape pointe le module, ses anomalies
  pointent la fiche. Sans la note, un lecteur « alignerait » les secondes sur la
  premiere, et deferait le correctif.

**VERIFIE A L ECRAN par l utilisateur** (06/10) : l audit Financements passe,
« Corriger » ouvre bien la fiche du foyer, le doublon a disparu, et le nouvel
ordre alphabetique est constate sur DEUX audits relances — donc la regle vaut
bien au-dela de celui qui l a motivee.

**LINT : 515 -> 516, et le +1 est delibere.** Mes deux premiers essais en
avaient ajoute trois ; deux etaient des `any` evitables, remplaces par un type
local `LigneFeeStockee`. Le dernier est un `catch (e: any)` **identique a ses
deux voisins** dans le meme fichier — le chantier `any` est a part, et une
troisieme fonction qui s ecrirait autrement que les deux autres serait pire que
l avertissement.

**LA BARRE LATERALE EST DESORMAIS INSENSIBLE A LA LONGUEUR DES LIBELLES.** Ses
libelles n'avaient JAMAIS porte de `truncate` : un libelle trop long ne se
coupait pas, il passait a la ligne et deformait le menu. Rien ne l'attrapait —
ni le type-check, ni le lint, ni le build. **Mesure : ~149 px de budget pour un
sous-menu, et « Staff / Enseignants » en occupait ~132 — deux caracteres de
marge.** Chaque renommage devenait un calcul de largeur. Nouveau composant
`LibelleMenu` : tronque, avec l'infobulle SEULEMENT s'il deborde reellement.
`ui/TruncatedText` n'etait pas reutilisable — il s'appuie sur `Tooltip`, dont la
bulle claire jurerait sur le fond sombre.
- **PIEGE PAYE DEUX FOIS** : `SECTION_OF` est indexe par le NOM de l'item.
  Renommer sans mettre la cle a jour fait DISPARAITRE l'entree du menu, sans la
  moindre erreur.
- **DEUXIEME TABLE** : `DashboardNav` en contient une seconde pour le fil
  d'Ariane des pages Parametres. Corriger la premiere seule laissait
  « Financiers » dans le fil — trouve en REJOUANT l'audit de coherence, pas en
  relisant.

**DIVERS** : les raccourcis changeaient de place selon le role (en haut chez
l'admin et le resp. pedago, en bas chez la secretaire et l'enseignant) —
alignes en haut ; carte « Enseignants » devient « Enseignants actifs » (le
chiffre etait JUSTE, mais sa voisine dit « Eleves actifs ») ; carte « Classes »
du tableau de bord pedagogique qui taisait son bornage a l'annee ; **feuille
d'appel VIERGE** non datee, avec un trait a remplir a la main (on l'imprime pour
la remplir plus tard, la dater la rendait inutilisable) et son NOM DE FICHIER
porte l'annee et non le jour — le contenu ne depend pas du jour d'impression.

---

**CHANTIER RLS — LOTS 1 ET 3** (seconde moitie de la passe du 5 aout)

Quatorze tables n'avaient qu'UNE policy, en `FOR ALL`, dont l'unique condition
etait l'etablissement : le cloisonnement avait REMPLACE le controle de role.
Ces ecrans ecrivent DIRECTEMENT depuis le navigateur — la RLS est le seul
rempart, les gardes applicatives ne protegent rien.

**LOT 1 — finance et bulletins** (`add-role-checks-lot1-finance-bulletins.sql`)
Tout compte de l'ecole pouvait reecrire ce qu'une famille doit, effacer un
paiement, **SUPPRIMER UN BULLETIN ARCHIVE** ou reecrire une appreciation. Le
second point est le plus grave : un bulletin archive est un document PUBLIE,
remis aux familles, et le 9 aout l'historique de cloture a ete recrit pour
AGREGER ces archives au lieu de recalculer, precisement pour qu'il ne puisse
jamais les contredire. Cette garantie reposait sur des tables reecrivables par
n'importe qui.
- Finance : lecture ET ecriture reservees aux `FINANCE_ROLES`.
- Bulletins : **la ligne de partage n'est pas « bulletins », c'est ARCHIVER
  contre APPRECIER.** L'archivage est reserve a admin/direction/secretaire
  (l'enseignant n'a pas le bucket, lui ouvrir la table produirait un archivage a
  moitie fait) ; **l'appreciation reste ouverte a l'enseignant sur SES classes**,
  c'est un acte pedagogique. Les traiter d'un bloc la lui aurait retiree.
- **Consequence arbitree** : decider si un foyer est supprimable exige de
  COMPTER ses cotisations. Plutot qu'ouvrir les montants dus a deux roles de
  plus, `deleteParent` passe a admin/direction, bouton masque pour les autres.
  Au passage, `getParentDeleteDeps` n'avait AUCUNE garde de role.

**TABLES MORTES** (`drop-dead-referentiel-tables.sql`) : `modules`,
`teaching_units`, `subjects`, `staff_hourly_rates`, zero usage et zero ligne.
Le releve a montre qu'elles NE SONT PAS ISOLEES :
`evaluations.module_id -> modules -> teaching_units -> subjects`. La premiere
fleche part d'une table VIVANTE. **`evaluations.module_id` est une colonne morte
— A NE PAS CONFONDRE avec `display_module_id`**, qui pointe vers
`cours_modules`, est renseignee sur les 8 evaluations et fait vivre gabarits,
bulletins et notes. Les deux se ressemblent, une seule est morte.

**LOT 3 — EDT, affectations, documents, discipline**
(`add-role-checks-lot3-edt-affectations-documents.sql`). Le trou le plus
interessant : **`class_teachers` permettait de S'AFFECTER SOI-MEME a une
classe**, et donc d'obtenir par ricochet tout ce que `teaches_class` accorde.
Ce n'etait pas un acces de plus, c'etait le MOYEN de s'en donner d'autres.
- **Alignement applicatif, le point critique du lot** : ni `StudentDocuments` ni
  `StudentDiscipline` ne recevaient `lectureSeule`. L'enseignant gardait des
  boutons d'ajout et de suppression ACTIFS sur ces onglets ; ils fonctionnaient
  jusque-la (policies tenant-seul) et auraient echoue EN SILENCE apres la
  migration. **Une migration de RLS se double toujours d'une revue des boutons
  qu'elle va rendre inoperants.**
- **La garde de la migration a servi** : `class_teachers` n'a PAS de colonne
  `etablissement_id`, elle se cloisonne par `classes`. Mon releve affichait
  `T=oui` parce qu'il cherchait la chaine `etablissement_id` sans distinguer une
  colonne propre d'une jointure. Rien n'avait ete applique — la garde est la
  PREMIERE instruction du fichier. **Regle : toute migration de RLS commence par
  verifier le chemin de cloisonnement REEL de chaque table.**

**CE QUE LES CONTROLES N'ONT PAS PROUVE, et il faut le savoir** : le bornage de
l'enseignant par `teaches_class` (bulletins) et `teaches_student` (documents,
discipline) n'est PAS demontre — il voit 4 bulletins sur 4 parce qu'il enseigne
visiblement toutes les classes concernees, et les deux autres tables sont VIDES.
Le test ne distingue pas « borne » de « pas borne ». Meme piege que le titulaire
du 24/09 : il faudra une classe qu'aucun enseignant ne couvre, et un premier
document depose.

**RESTE DU CHANTIER : LE LOT 2 (annonces).** Il porte le seul vrai arbitrage
metier — qui a le droit de LIRE les messages envoyes aux familles — et la
correction de `staff_recipients_write_scoped`, qui n'a AUCUN cloisonnement par
ecole. Les deux durcissements de juillet sont confirmes inoperants :
`announcements_tenant` et `ann_staff_recipients_tenant`, en `FOR ALL` sans role,
annulent les policies scopees posees a cote (les permissives s'ADDITIONNENT).

#### 6 octobre 2026 (fin) — « Une nouvelle version est disponible »

Le defaut vecu le matin meme, traite a sa racine. Next donne a chaque server
action un identifiant PROPRE AU BUILD, embarque dans le bundle du navigateur :
apres un deploiement, un onglet reste ouvert cite un identifiant que la nouvelle
version ne connait plus, React leve « An unexpected response was received from
the server. », nos `catch` l affichent telle quelle, et l utilisateur lit une
phrase anglaise en croyant avoir perdu sa saisie.

**LA MESURE A CONDAMNE LA SOLUTION EVIDENTE.** « Il suffit de traduire le
message » suppose un entonnoir unique. Il n y en a pas : **203 points
d affichage d erreur dans 41 fichiers** (85 `toast.error`, 118 `setError`
locaux), pour **67 server actions dans 19 modules** — pratiquement toute
ecriture de l application. D ou UN composant qui previent AVANT l action, au lieu
de 203 corrections apres coup.

**ET UNE AFFIRMATION DE MA PART, FAUSSE, CORRIGEE PAR LA MESURE** : j avais
avance que le **service worker** pouvait prolonger l etat au-dela d un
rechargement. `public/sw.js` ne gere que `push` et `notificationclick` — **aucun
handler `fetch`, aucun cache**. Un rechargement ordinaire suffit. C etait une
supposition presentee comme un fait.

**LE MECANISME** : `next.config.js` calcule un `BUILD_ID` et l expose par `env`,
donc **inline a la compilation des DEUX cotes** — bundle navigateur et route
`/api/version`. Un client ancien porte l ancienne valeur pendant que la route
rend la nouvelle ; l ecart se voit.

**TROIS DECISIONS QUI EVITENT UN FAUX POSITIF**
- **Hors Vercel, la valeur est la CONSTANTE `dev`.** Un `Date.now()` donnerait
  une valeur differente a CHAQUE evaluation du fichier de config — or rien ne
  garantit que Next ne l evalue qu une fois (compilateur navigateur, compilateur
  serveur). Client et route porteraient deux valeurs distinctes et la banniere
  s afficherait EN PERMANENCE en local. **Mon premier jet faisait exactement
  cela**, et son commentaire affirmait le contraire sans l avoir verifie.
- **FAIL-OPEN** : sans identifiant, ou si l appel echoue, on ne montre RIEN. Une
  banniere affichee a tort userait la confiance qu on lui accorde le jour ou
  elle a raison.
- **Ecart FRANC seulement** : une valeur vide signifie « le serveur ne sait
  pas », pas « il a change ».

**ELLE NE RECHARGE JAMAIS TOUTE SEULE** — c est la regle qui prime : un
rechargement automatique au milieu d une saisie detruirait precisement ce qu on
protege. Elle informe, propose, et se masque (l utilisateur peut etre au milieu
d une longue saisie ; l enfermer derriere un bandeau qu il ne peut pas retirer
serait pire).

**DECLENCHEMENT au RETOUR sur l onglet** (`focus`, `visibilitychange`), garde-fou
d une minute, plus un reveil lent de 20 min pour l onglet qui garde le focus.
C est l instant juste avant que l utilisateur n agisse. Une fois l ecart
constate, on cesse de verifier : il ne se refermera pas.

**`/api/version` EST SANS GARDE, et ajoutee a `skipTenantCheck`** : elle ne rend
qu un hachage de 12 caracteres. Exiger une session serait pire — l appel est fait
justement quand on soupconne un probleme, et une redirection le ferait echouer
en silence (defaut du 10 aout, ou un appel a `/api/public/etablissement` partait
vers l ecran 2FA et retombait sur un `.catch()` muet). Le `skipTenantCheck`
epargne un aller-retour Supabase A CHAQUE appel.

**EPROUVE DE BOUT EN BOUT, pas seulement compile** : build avec un SHA simule →
la valeur est inlinee dans un chunk NAVIGATEUR, et le serveur lance rend
`{"build":"6ca13d52ca70"}` avec `cache-control: no-store`. Rebuild propre → les
deux cotes rendent `dev`, donc aucune banniere en local. Sans ce double controle,
une route rendant une chaine vide aurait donne une banniere qui ne s affiche
JAMAIS — une panne silencieuse de plus.

**CE QUI N EST PAS COUVERT** : la Skew Protection de Vercel reste strictement
meilleure quand elle est disponible (l action REUSSIT au lieu d echouer), mais
elle depend de l offre et a une fenetre de retention. Cette banniere ne depend
d aucune offre et couvre l onglet laisse ouvert des jours.

#### 6 octobre 2026 (fin) — LE REMPLACANT RETROUVE SON PLANNING, ET SES HEURES

Ne vient pas d un rapport de bug mais de TROIS QUESTIONS de l utilisateur, posees
avant d arbitrer le point D : un remplacant voit-il la classe qu il remplace dans
l EDT ? peut-il valider la seance ? voit-il les devoirs et le journal ? La mesure
a repondu **non, non, oui** — et le « oui » isole etait le signe.

**CE QUE J AVAIS CASSE DEUX JOURS PLUS TOT.** Declarer un remplacant cree une
ligne `class_teachers` avec `is_main_teacher = false` ; la cascade vers
`schedule_slots` ne se declenche QUE si le TITULAIRE change (`ClassForm`). Les
creneaux gardent donc son identifiant. Avant le 5 octobre, le remplacant
basculait en « Par classe » pour voir le planning — **le masquage des bascules du
volet A lui a retire ce recours**, sans que je m en apercoive.

**ET LA VALIDATION ETAIT PIRE QUE MUETTE** : `handleValidate` ecrivait
`profile_id = teacherProfileMap[resolved.teacher_id]`, soit **l enseignant du
creneau**. Un remplacant aurait credite l heure a l ABSENT — et la base l aurait
refuse (depuis le 10/07 un enseignant n ecrit que `profile_id = auth.uid()`).
Resultat net : l heure n etait comptee **pour personne**.

**L ASYMETRIE QUE LES QUESTIONS ONT REVELEE** : le projet avait construit pour le
cahier de texte une fenetre de preparation de 7 jours, reflechie et inscrite en
RLS. Rien d equivalent pour l EDT ni pour les heures. Le remplacant pouvait donc
PREPARER sa seance sans savoir QUAND elle avait lieu, ni pouvoir declarer l avoir
faite.

**ARBITRAGE UTILISATEUR, ET IL EST MEILLEUR QUE MA PROPOSITION.** J allais
recopier les 7 jours dans l EDT. Il a tranche : « a partir du moment ou il est
tague comme remplacant il voit les seances ; la notion de 7 jours n est propre
qu au cahier de texte ». **Il a raison, et la raison est de fond** : les 7 jours
sont une fenetre de SECURITE qui borne l acces au CONTENU PEDAGOGIQUE d un
collegue. Un emploi du temps ne porte aucun contenu — recopier le nombre sans sa
raison aurait invente une restriction que la base n a pas, et une seconde
constante arbitraire.
→ **Aucune fenetre, aucune constante** : les DATES DE L AFFECTATION decident, a
la date affichee (`jEnseigneCetteClasse`). Comparaison de chaines `AAAA-MM-JJ`,
sans objet `Date`, donc sans fuseau.

**ET UNE MESURE A EVITE D INVENTER UNE SECONDE REGLE** : j allais poser une garde
de date pour la validation. **Elle existe deja** — `canValidate = date <=
aujourd hui`, appliquee a TOUT LE MONDE, titulaire compris. Le « comme les
seances normales » de l utilisateur ne demandait donc rien a ecrire.

**AUCUNE MIGRATION.** Le droit etait la depuis le 10 juillet ; c est le CODE qui
designait la mauvaise personne. La validation ecrit desormais `profile_id` = le
remplacant et **`replaced_profile_id` = le titulaire** — colonne que le module
Temps de presence emploie depuis le 14 juillet pour exprimer exactement cela. Le
recapitulatif sait deja la lire.

**TROIS DETAILS QUI AURAIENT MENTI**
- Le filtre ne consulte `jEnseigneCetteClasse` **que pour l enseignant
  connecte** : quand l encadrement consulte le planning d un collegue, y ajouter
  « mes classes » melangerait deux personnes dans la meme vue.
- `replaced_profile_id` n est renseigne **qu en remplacement** : sur une seance
  ordinaire il n y a personne a remplacer, et une valeur posee la rendrait le
  recapitulatif faux.
- **Le message de confirmation nommait le TITULAIRE.** Il etait construit hors de
  `doValidate`, donc avant le calcul : un remplacant aurait lu « Valider la
  presence de [l absent] ». `jeRemplace` a ete hisse, et le message dit
  desormais « Valider VOTRE presence en remplacement de X ».

**VERIFIE SANS LE SUPPOSER** : la vue MOIS ne propose pas la validation (rien a
plomber), et `isValidated` comme `handleCancelValidation` se referent au couple
creneau + date, sans hypothese sur la personne — le remplacant peut donc annuler
sa propre validation, la RLS l autorisant sur ses lignes.

**LE POINT D EST CLOS — NE PAS LE ROUVRIR.** Borner `schedule_slots_select` par
`teaches_class` a ete decide NON le 29 septembre, dans l en-tete de la migration
du lot 3 : « l EDT est un document d organisation collective, chacun doit voir ou
sont les autres ». Je l ai rouvert le 5 octobre comme s il etait pendant, **sans
relire cette migration** — l utilisateur a porte deux jours un arbitrage deja
rendu. Et la mesure du 6 octobre le confirme : borner aurait prive le remplacant
du planning qu on vient de lui rendre, pour fermer un document qui ne porte ni
note, ni absence, ni montant. Le commentaire de `EmploiDuTempsClient` qui
presentait ce bornage comme « a faire » est corrige.

#### 6 octobre 2026 (fin) — CE QUE VOIT LE TITULAIRE ABSENT

Question de l utilisateur dans la foulee : et le titulaire, que voit-il de la
seance ou il est absent ? La mesure a montre un socle SAIN et deux manques.

**CE QUI MARCHAIT DEJA** : le creneau reste VISIBLE (il porte son identifiant,
il passe son filtre), un badge rouge barre remplace le ✓, et la detection croise
les PLAGES HORAIRES de l absence avec celles du creneau. C est fin : le module
Temps de presence ecrit **une ligne par creneau manque**, avec ses vrais
horaires — pas une ligne « journee » vague. Une absence du MATIN ne barre donc
que les seances du matin.

**MANQUE 1 — il ne savait pas si la classe etait couverte, ni par qui.** La
capsule affiche son propre nom, barre. `remplacantDeLaClasse` repond desormais
dans l infobulle du badge : « Absent ce jour · remplace par X » — ou, et c est au
moins aussi utile, « Absent ce jour, et AUCUN remplacant declare ».

**MANQUE 2 — le marquage etait trop discret** : seul un badge de 15 px changeait.
Classe `.edt-slot-absent` : **hachures en surcouche**, et NON une baisse
d opacite — reduire l opacite ferait tomber le contraste des libelles, que la
passe du 18 juillet a precisement releve. Le texte reste intact, seule la surface
est barree. `pointer-events: none` pour ne pas intercepter le menu « ... », le
badge ni le glisser-deposer.

**TROIS POINTS QUE LA MESURE A CORRIGES EN COURS DE ROUTE**
- **L infobulle de la CAPSULE n existe que sur un creneau dense ou court** (ailleurs
  `content=''` + `pointer-events-none`). Y ajouter le nom du remplacant n aurait
  rien montre sur un creneau normal. L information est donc allee sur l infobulle
  du BADGE, toujours rendue — et c est la que l utilisateur survole deja pour
  comprendre la marque.
- **Le badge dependait de `canValidate`**, la garde de date qui n autorise le ✓
  qu a partir du jour de la seance. Une absence FUTURE (conge pose a l avance)
  aurait donc affiche les hachures SANS un mot d explication. Le badge n est pas
  un controle de validation mais un MARQUEUR D ETAT : il en est decouple
  (`marqueurAbsence`).
- **Jeton `--edt-absent-hachure` par theme**, jamais une valeur dans la regle
  (faute payee trois fois : `SIDEBAR_COLOR` sur l EDT, `#f0f5f7` et le degrade
  recopie sur la connexion). Teinte d ENCRE et pas de rouge : le creneau a bien
  lieu — c est la presence qui manque, pas la seance. Le rouge reste au badge,
  qui porte l action refusee.

**VERIFIE DANS LE CSS SERVI** (le fichier source ne prouve rien, le pont a ete
casse deux fois) : `.edt-slot-absent:after` emis avec `position:absolute;inset:0`
et `pointer-events:none`, et le jeton present dans les DEUX themes
(`#2f455029` clair, `#ffffff24` sombre — le minifieur a converti les `rgba`).

#### 6 octobre 2026 (fin) — LE RETOUR SUIT L ORIGINE, PLUS LA LISTE

Signale par l utilisateur apres le travail sur les audits. La regle du projet est
« retour a la liste apres enregistrement » (memoire `redirect-to-list-after-save`).
Elle etait juste tant qu on n atteignait une fiche QUE depuis sa liste.

**CE N EST PLUS VRAI DEPUIS AUJOURD HUI** : l audit « Affectations & effectifs »
mene lui aussi a la fiche, et le geste attendu depuis l audit est precisement
d ouvrir la fiche pour rendre l apprenant INACTIF. On revenait alors sur la liste
des apprenants — en perdant l audit, c est-a-dire la seule chose qu on etait en
train de traiter, et la liste des suivants. **C est le lien « Corriger » que j ai
pose ce matin qui a cree ce parcours**, donc le defaut avec.

**LE MECANISME EXISTAIT DEJA, A MOITIE** : la fiche apprenant lisait `?from=`
depuis longtemps, mais ne connaissait qu une origine (`parents`, pose par
`ParentsTable`). La fiche FOYER, elle, n avait rien — quatre `/dashboard/parents`
ecrits en dur dans `ParentForm`.

**`src/lib/navigation/retour.ts`** : une liste blanche d origines, et un seul
point ou l ajouter. Ajouter une origine = une ligne, plus `?from=<nom>` sur le
lien.

**UNE LISTE BLANCHE, PAS UNE URL DANS LE LIEN.** Un `?retour=/n-importe-quoi`
serait une surface de REDIRECTION OUVERTE — le projet garde deja le `next=` de
l authentification pour cette raison (9 aout). Ici la question ne se pose meme
pas : le parametre ne porte qu un NOM, et seules les destinations ecrites dans le
module existent. Un nom inconnu retombe sur la liste, soit le comportement
d avant — **fail-open**, comme la session.

**VERIFIE PLUTOT QUE SUPPOSE** : les deux fiches reecrivent leur URL au
changement d onglet (`?tab=`, `history.replaceState`). Elles partent de
`new URLSearchParams(searchParams.toString())` et n ajoutent que `tab` — `from`
survit donc. Sans cela, le retour aurait casse au premier clic sur un onglet, et
le defaut aurait eu l air intermittent.

**A SAVOIR** : les liens d un audit sont figes dans `recap_json` au moment ou il
tourne. Il faut RELANCER l audit pour que ses liens portent `?from=audit`.

#### 6 octobre 2026 (fin) — L AUDIT DEPLIE SURVIT A L ALLER-RETOUR

Suite directe du point precedent, et signale par l utilisateur : maintenant que
« Corriger » ramene a l audit, encore faut-il y retrouver sa place. On revenait
sur une liste ENTIEREMENT REPLIEE — il fallait rouvrir le detail et retrouver la
ligne suivante APRES CHAQUE correction, sur une liste qui en compte parfois des
dizaines (190 au premier audit des effectifs).

**MOTIF RECOPIE, PAS REINVENTE** : la memorisation en `sessionStorage` existe
depuis le 16 juillet (filtres de l historique des messages, puis des demandes de
support). « Comme X » = aller LIRE X et le recopier, regle apprise ce jour-la.
- `sessionStorage` et non `localStorage` : cela n a de sens que le temps de la
  session de travail.
- **`hydrate` est un STATE et NON un ref** — le piege du 16 juillet : un ref
  passe a true des l effet de restauration, et l effet de persistance, dans le
  MEME commit, reecrit la valeur par defaut par-dessus le stockage avant que la
  valeur restauree ne s applique. En state, il reste false pendant le commit de
  montage.
- Les deux acces sont en `try/catch` : navigation privee, stockage bloque. Le
  repli est la liste repliee, soit le comportement d avant.

**A SAVOIR, et ce n est PAS un defaut** : au retour, l audit affiche toujours son
resultat d AVANT la correction — un resultat d audit est un INSTANTANE, c est
toute la conception du 9 aout (« relancer un audit remplace son resultat »). Il
faut donc le relancer pour voir la ligne disparaitre. Le bouton est a cote.

#### 6 octobre 2026 (fin) — « adulte » devient une PASTILLE, et non un suffixe

Demande de l utilisateur : distinguer visuellement un adulte d un apprenant dans
les listes d anomalies. « (adulte) » etait colle au libelle, perdu au milieu du
texte — trois audits le faisaient (affectations, absences, bulletins).

**CHAMP SEPARE (`badge`) ET NON SUFFIXE DE CHAINE**, et ce n est pas cosmetique :
le libelle ORDONNE la liste depuis ce matin. Une parenthese y entrait dans la
comparaison alphabetique. Le nom redevient un nom.

**VIOLET, ET LE CHOIX SE MESURE.** Deux conventions coexistaient : une pastille
`text-primary-700 bg-primary-50` sur la fiche parent, et un `text-violet-700`
pour l entete « Cours adultes » du recapitulatif de Financements. **Le lien
« Corriger » de la meme ligne est deja en `text-primary-700`** : une pastille
turquoise a cote se serait concurrencee avec lui. Le violet evite la collision
ET a son precedent pour cette categorie meme. Regle respectee : aucune couleur
NOUVELLE — on reprend une valeur existante.
- NB : « adulte » est une CATEGORIE, pas un etat. Le projet distingue les deux
  depuis le 2 aout (« les verts de categorie sont conserves »), et `primary` sert
  massivement aux etats — raison de plus de ne pas le prendre ici.

**VERIFIE DANS LE CSS SERVI** : `.text-violet-700` et `.bg-violet-50` sont emises
ET remappees par le pont sombre (`:root[data-theme=dark] :is(#main-content, ...)`),
et la page vit dans `#main-content`.
- **PIEGE DE MESURE, evite de justesse** : `grep -c` compte des LIGNES, et un CSS
  minifie n en a qu UNE. Mon premier releve annoncait « 1 occurrence » pour
  chaque classe, ce qui aurait pu passer pour « emise mais pas remappee ». Il en
  y a 3 et 16. **Sur un fichier minifie, compter avec `grep -o | wc -l`.**

**VERIFIE A L ECRAN par l utilisateur** (06/10) : la pastille, PUIS l aller-retour
complet — « Corriger » mene a la fiche, le retour ramene a l audit, et le detail
deplie est retrouve. Les trois ajouts du soir sont donc eprouves, pas seulement
compiles.


#### 6 octobre 2026 (fin) — LES FILTRES DES SIX LISTES SURVIVENT A L ALLER-RETOUR

Signale par l utilisateur juste apres le retour par origine : on filtre une
liste (carte cliquable), on ouvre une fiche, on revient — la liste est
**entierement defiltree**. Sur 221 apprenants ou 134 foyers, c est le geste
qu on repete a chaque correction. Le perimetre a ete porte d emblee a **toutes
les listes a filtres**, pas aux deux signalees.

**L INVENTAIRE A DICTE LE PLAN, parce qu il n y a pas UNE mecanique mais DEUX.**

| Liste | Etat perdu | Ou vit l etat |
|---|---|---|
| Apprenants / Parents / Enseignants | carte + recherche + page | **URL** (`?filter=&q=&page=`) |
| Utilisateurs | carte + recherche + onglet | **etat local** |
| Classes | recherche | **etat local** |
| Notifications | 2 filtres + recherche | **etat local** |

- **Les trois a URL** filtrent cote SERVEUR, avec pagination : il n y avait
  **rien a construire**, seulement trois cles a faire voyager jusqu a la fiche
  et a rendre au retour (`lib/navigation/retour`).
- **Les trois a etat local** filtrent cote CLIENT sur un tableau deja charge :
  leur etat n existe **nulle part** dans l URL → `sessionStorage`, le motif du
  projet (16 juillet).
- **L inverse serait pire des deux cotes** : un `sessionStorage` sur une liste a
  URL ferait rendre la page non filtree PUIS se rediriger (un clignotement et
  **deux rendus serveur**) ; et porter dans l URL un filtre purement client
  exigerait de reecrire le filtrage de trois ecrans.

**SAINES, NON TOUCHEES** (verifie, pour ne pas corriger du sain) : Messages
envoyes et Demandes de support **memorisent deja** ; Journal d activite ne
navigue vers **aucune** fiche ; Annees scolaires n a **aucun** filtre. Les
ecrans d affectation, la feuille d appel et Reglements ont des filtres mais
**zero navigation sortante** — leur detail vit dans la meme page.

**MA PREMIERE REGLE ETAIT FAUSSE, ET LA RELECTURE DES LIENS L A MONTREE.**
J avais pose « `from` gagne, l etat est ignore » pour ne pas casser le retour
vers l audit. Or **`from=parents` designe une LISTE** : on y serait revenu
defiltre, soit le defaut qu on corrige, par un autre chemin. La bonne regle est
plus simple — **l etat capture est celui de l ecran qu on QUITTE, et `from`
pointe vers ce meme ecran** : ils sont donc toujours coherents, et l etat
s appose a la destination quelle qu elle soit. L audit, lui, ne transporte
aucun etat (ses liens sont batis cote serveur sans ces cles) : rien ne s y
ajoute.

**TROIS TESTS FIGENT CETTE NON-REGRESSION, ET ILS ONT ETE VUS ROUGES.** C est
ce que l utilisateur avait explicitement demande de ne pas casser : une
relecture ne suffisait pas. Sabotage (`const base = defaut`) → les trois tests
d origine tombent ; restauration **verifiee par empreinte** (meme sha256), donc
restitution a l octet. Le piege `/tmp` du 6 octobre est evite en employant **un
seul et meme chemin** pour la sauvegarde et la relecture.
- 16 tests au total, dont l **invariant d aller-retour** : ce que la liste pose,
  la fiche le rend. Les deux moities du mecanisme vivent dans le meme module et
  doivent se repondre — un test par moitie ne l aurait pas prouve.

**PREFIXE RESERVE `lq` / `lf` / `lp`** et non `q` / `filter` / `page` tels
quels : la fiche porte deja `tab` et `from`, et un `q` sur une fiche se lirait
comme une recherche DANS la fiche. On ne reconstruit que des **cles CONNUES**,
jamais une chaine de requete recue telle quelle — meme raison que la liste
blanche de `from` (un `?retour=<url>` serait une redirection ouverte).

**ENSEIGNANTS N AVAIT AUCUNE TUYAUTERIE** : pas de `searchParams` sur la page,
`backHref` **jamais passe** a `TeacherForm`, lien de retour ecrit en dur. Elle
n etait pas dans la demande (l utilisateur a cite Apprenants et Parents) mais
porte exactement le meme defaut — laisser une liste sur trois se comporter
autrement est ce qui a produit les divergences entre ecrans jumeaux dans ce
projet.

**`useFiltresMemorises`** extrait le motif `sessionStorage` plutot que de le
recopier une 3e, 4e et 5e fois.
- **Le drapeau d hydratation est un `state` et NON un `ref`** — piege du
  16 juillet : en ref il passe a `true` des l effet de restauration, et l effet
  de persistance, dans le MEME commit, reecrit les defauts par-dessus le
  stockage avant que les valeurs restaurees ne s appliquent. La memorisation
  parait alors ne pas marcher.
- **Le hook garantit « une chaine », pas « une valeur valide »** : un filtre a
  valeurs enumerees se valide **chez l appelant**, sinon une valeur bricolee a
  la main dans le stockage laisserait l ecran sans onglet actif.
- Benefice second, reel : la restauration se fait au REMONTAGE, donc elle couvre
  aussi le **bouton Precedent** du navigateur, et elle ne demande **aucune**
  modification cote fiche.

**DEUX POINTS RELEVES EN MESURANT, invisibles a la lecture d un fichier seul**
- **Utilisateurs** : `selectTab` remet **volontairement** recherche et filtre a
  zero (les deux populations n ont rien a voir) — la valeur memorisee **suit**
  desormais au lieu de resister. Et son onglet, deja depose en URL par
  `replaceState`, etait perdu lui aussi au retour (l adresse de retour est nue) :
  il est memorise, le **deep-link `?tab=` primant** sur la memoire — une adresse
  qui porte explicitement un onglet est une intention, la memoire un repli.
- **Notifications** : `readIds` n est **pas** un filtre mais les lignes marquees
  lues dans CETTE visite. Les retenir ferait croire a des lectures qui n ont pas
  eu lieu — non memorise, et le commentaire le dit sur place.

**LE SAUT LATERAL** (frere ou soeur, sur la fiche apprenant) repasse l etat :
sans cela on le perdait au premier saut et on revenait sur une liste defiltree —
le meme defaut un cran plus loin. `StudentForm` etant un composant client, il
lit ses propres parametres : aucune prop a faire descendre sur deux niveaux.

**Verifie** : 70/70 tests (16 nouveaux), type-check vert, **0 erreur de lint
avec un avertissement de MOINS** (515 — un `as any` retire du select de
Notifications, le setter prenant desormais une chaine), build complet. Et les
**trois pages de liste relisent bien `q` / `filter` / `page`** : sans cette
derniere mesure, le voyage aurait pu etre parfait et inutile.

**VERIFIE A L ECRAN par l utilisateur** (06/10) : les deux mecaniques eprouvees
separement — une liste a URL (Apprenants) et une liste a `sessionStorage`
(Utilisateurs / Notifications) — AINSI QUE la non-regression de l origine
(« Corriger » depuis un audit ramene toujours a l audit). Ce dernier point est
celui qui comptait : les trois tests le figent, mais seul un navigateur prouve
que les deux regles se superposent sans se contredire.

#### 7 octobre 2026 — LA PROCEDURE DE MESSAGERIE VIT DANS SON ENCADRE

Point 1 du plan cote editeur. **Idee de l utilisateur** : « est-ce qu on ne
mettrait pas un lien de la procedure dans l encadre Messagerie ? elle sera
disponible tout le temps. » Trois mesures l ont confirmee, et une l a
transformee.

**CE QUI LA CONFIRME** : l encadre ne s affiche que si la lecture de la config a
reussi, donc pour **admin et direction seulement** — exactement le public, et
**aucune garde a ajouter** ; c est l ecran ou l on EST quand on en a besoin ; et
il portait deja deux lignes d aide en miniature (le conseil Gmail, la regle de
l adresse d expedition), que la procedure prolonge au lieu d inventer un endroit.

**CE QUI L A TRANSFORMEE** : « mettre un lien » supposait un document. **Il n en
existait aucun** — les seules mentions de SMTP vivaient dans `CLAUDE.md` et
`MISE_EN_PRODUCTION.md`, deux documents INTERNES, invisibles d une ecole. Il
fallait donc l ecrire, et d abord choisir sa FORME.

**TROIS FORMES ECARTEES, chacune pour une raison mesuree**
- **PDF dans `public/`** (precedent du gabarit d import, qui existe bel et bien) :
  imprimable et transmissible, mais **il se perime EN SILENCE** — et la partie
  la plus perissable est justement le chemin de clic chez le fournisseur. Defaut
  deja paye sur `policies.sql`, `schema.sql` et le commentaire `app-open`.
- **PAGE d aide** : une route, un titre dans `DashboardNav`, une garde de role et
  **une forme de plus dans la carte des 47 routes de `RouteSkeleton`** —
  beaucoup de tuyauterie pour un document, et elle eloignerait du formulaire
  qu on est en train de remplir.
- **Email d accueil** : il se perd. La procedure sert surtout le jour ou la
  messagerie **CESSE** de fonctionner, des mois apres l ouverture.

**MODALE DE LECTURE SUR `FormModal`**, comme `SupportRequestDetailModal` — la
seule autre modale de lecture du projet, lue et recopiee (regle « comme X »).
Sa coque est documentee « pour la SAISIE », donc un peu trop verrouillee pour un
texte qu on ne fait que lire : la doctrine du 3 aout autoriserait Echap ici. Mais
l ajouter imposerait soit de modifier `FormModal` (qui porte toutes les modales
de saisie), soit d ecrire une seconde coque. **La coherence avec le precedent
vaut mieux qu un gain marginal** — et une seconde coque serait le defaut de
divergence que ce projet combat.

**LE CONTENU VIT A UN SEUL ENDROIT.** Pas de `.md` jumeau : la duplication est le
defaut qui revient le plus ici (le calcul comptable divergent dans trois
sous-menus, les quatre tables de situation familiale, les sept tables de libelles
de role). Consequence assumee : il n est pas envoyable en fichier.

**CE QUI EST PERISSABLE EST ENONCE PAR SON OBJECTIF.** Les reglages de securite
des fournisseurs changent de place sans prevenir. On dit donc **ce qu il faut
OBTENIR** (« cherchez *mot de passe d application* dans les reglages de
securite ») et **pourquoi** (le fournisseur refuse le mot de passe habituel des
que la 2FA est active), plutot qu un pas-a-pas de douze etapes qui pourrirait
sans que personne ne s en apercoive. Le chemin Google est donne en indication,
pas en verite.

**SIX SECTIONS, LES PLUS UTILES D ABORD** : les 4 informations a reunir · le
tableau des fournisseurs · le mot de passe d application · l adresse
d expedition · pourquoi le test envoie un VRAI message · les trois causes
d echec par frequence reelle.
- Le **tableau** (Gmail, Microsoft 365, Infomaniak, OVH) est la seule partie
  reellement **transmissible** telle quelle. Gmail et Infomaniak sont les deux
  valeurs **eprouvees en service** (la premiere ecole et l editeur) ; les deux
  autres sont les plus probables pour les suivantes, et la documentation du
  fournisseur est annoncee comme faisant foi.
- La **restriction propre a Microsoft 365** (l envoi SMTP y est souvent desactive
  par defaut, et cela se debloque chez le fournisseur, pas chez nous) est
  signalee **sous** le tableau et non dans une colonne : elle ne concerne qu une
  ligne, et une colonne presque vide se lit comme un oubli.
- Le **test** est explique par ce qu il PROUVE : « un serveur qui repond ne prouve
  rien — le compte peut avoir atteint son quota, refuser l adresse d expedition,
  ou etre restreint par son administrateur. » C est la raison d etre de l envoi
  reel, decidee le 15 juillet et jamais expliquee a l ecran.

**EN-TETE : `justify-between` -> `gap-3` + `ml-auto`.** Le lien est groupe avec le
TITRE (il porte sur son sujet) et la pastille garde le bord droit. A trois
enfants, `justify-between` les aurait espaces a egalite, ce qui aurait detache le
lien de son sujet.

**LIMITE ASSUMEE, signalee plutot qu enterree** : la direction **ne peut pas
transmettre** cette procedure a un prestataire informatique, ce qu un PDF ferait
mieux. Le tableau se lit a voix haute ou se capture ; si le besoin se confirme,
jsPDF est deja dans le projet.

**C EST LE PREMIER ECRAN D AIDE DE L APPLICATION** (verifie : aucun motif
« aide / documentation / guide » n existait dans `src/app`). La forme retenue
devient donc le motif des suivants.

**UN FAUX ZERO DANS MA PROPRE MESURE, le septieme.** Mon controle du CSS servi
annoncait **0 occurrence** de `.section-title` et `.list-th-compact` — j ai failli
conclure qu elles n etaient pas emises. Je regardais `.next/static/css/`, **un
dossier qui n existe pas** : le CSS atterrit dans `.next/static/chunks/`. Le
journal du 24 septembre le disait deja. **Verifier que l outil mesure quelque
chose avant de croire son zero** : `ls` sur le dossier, et un comptage de la
chaine sous une forme quelconque, auraient tranche en deux secondes.

**Verifie** : type-check vert, 70/70 tests, 0 erreur de lint et **aucun
avertissement sur les deux fichiers touches**, build complet. Les **10 classes de
couleur** employees existent deja ailleurs (50 a 154 fichiers chacune) — aucune
couleur nouvelle. Et dans le **CSS SERVI** : les deux utilitaires sont emises sur
`var(--ink-muted)`, donc elles suivent le theme **par construction** ; et
`bg-warm-50`, `text-amber-700`, `text-secondary-800` sont bien remappees **DANS**
la portee `[role="dialog"]` (658 occurrences de ce scope), que le pont sombre
couvre.

#### 7 octobre 2026 (suite) — SAUVEGARDE LOCALE, ET LA RESTAURATION EPROUVEE

Point 2 du plan cote editeur. **Il n existait AUCUNE sauvegarde** : celles de
Supabase sont une ligne du plan « une fois en Pro », et `supabase/restore/` ne
porte qu un instantane de SCHEMA du 6 aout — **sans une seule donnee**, son
README le dit lui-meme.

**LA MESURE A DECIDE DE LA FORME, et elle a sorti trois choses.**

| | Mesure du 7 octobre |
|---|---|
| `pg_dump` local / serveur | **17.10 / 17.6** — le client est plus recent, c est le sens qui fonctionne |
| Connexion | directe, port 5432, hote **IPv6 seulement** ; elle aboutit depuis ce poste |
| Base | **20 Mo**, 99 tables, **1168 lignes**. Dump complet en **9 secondes** |
| Storage | **13 fichiers, 4,7 Mo — PAS dans Postgres** |
| `GET /config/auth` | **238 champs** (verifie sur la specification publique) |

1. **LES FICHIERS DE STORAGE NE SONT PAS DANS LE DUMP.** Treize fichiers, dont
   **SEPT BULLETINS**. Un `pg_dump` seul restaurerait une base annoncant
   « bulletin archive » avec un **LIEN MORT** — or ce sont des documents
   PUBLIES, remis aux familles, et l historique de cloture les agrege depuis le
   9 aout *precisement pour ne jamais les contredire*. **Une sauvegarde qui les
   oublie n est pas une sauvegarde.** Ils passent par l API Storage : le SQL ne
   peut pas les toucher (regle du 17 juillet).
2. **LA CONFIGURATION DU TABLEAU DE BORD NE VIT NI EN BASE NI AU DEPOT.**
   Question de l utilisateur — « est-ce que je peux exporter la configuration
   Supabase ? » — et la reponse mesuree est **oui, plus completement que je ne
   le pensais** : `site_url`, `uri_allow_list`, `mailer_otp_exp`, les **treize**
   `mailer_templates_*_content`, le SMTP du projet, les reglages 2FA et de
   session. Ce que j avais classe « hors de portee » y est en entier.
   - **Benefice que je n avais pas vu** : les gabarits etant dans la reponse,
     l export devient un **controle de DERIVE** entre `supabase/email-templates/`
     et ce qui est reellement colle. Leur conformite n avait ete verifiee qu UNE
     FOIS, a la main, le 9 aout.
   - **Prix** : un jeton personnel Supabase, de niveau COMPTE (il gouverne tous
     les projets). Il n existe pas de chemin moins cher — la CLI emploie le meme.
3. **J AI FAILLI REPRODUIRE LE DEFAUT QUE LE README INTERDIT.** Mon premier
   essai portait `--no-acl` : **780 Ko au lieu de 844, et 157 declarations de
   privileges jetees**. C est `--no-privileges` sous un autre nom.

**SECRETS CONSERVES, par decision de l utilisateur.** J avais propose de les
masquer ; il a prefere les garder — la restauration devient alors reellement en
une etape. **Consequence nommee une fois** : une fuite du dossier n exposerait
plus seulement les donnees de 290 familles (dont des donnees de sante, art. 9)
mais AUSSI le controle du projet Supabase et du compte de messagerie. D ou trois
protections posees sans les faire arbitrer : le **nom** du fichier
(`configuration-supabase-SECRETS.json` + une cle `_avertissement` en tete), le
drapeau **`contient_des_secrets`** du manifeste, et un **LISEZ-MOI** a la racine
du dossier — qui tombera dessus dans deux ans doit savoir ce qu il tient sans
ouvrir un fichier.

**LE MANIFESTE EST LA PIECE QUI COMPTE.** Sans compte de reference, une
sauvegarde TRONQUEE se lit exactement comme une sauvegarde reussie — le defaut
« un controle qui ne mesure rien annonce zero », paye sept fois. Il porte donc le
nombre de lignes **table par table**, compte **exactement** (`query_to_xml`, et
non l estimation de `reltuples`, qui vaut -1 sur une table jamais analysee).

**UN DRAPEAU DE RESUME QUI MENT EST PIRE QUE PAS DE DRAPEAU.** Mon premier jet
ecrivait `complete: true` alors que la configuration n etait pas sauvegardee
(jeton absent). Deux notions distinctes desormais : **`incident`** (quelque
chose a ECHOUE — bloque la purge, une panne ne doit pas emporter les
sauvegardes saines) et **`couverture`** (ce que la sauvegarde porte REELLEMENT).
`complete` n a droit a `true` que si les trois pieces sont la ET que rien n a
echoue ; sinon le script annonce **« Sauvegarde PARTIELLE — non couvert : … »**
et dit quoi faire.

**LA VERIFICATION A DEUX NIVEAUX, ET LE VERDICT NOMME LEQUEL IL A ATTEINT.**
- **Niveau 1, sans aucun identifiant** : archive lisible **de bout en bout**
  (`pg_restore -f NUL` force la lecture du corps, la ou un `-l` ne lit que la
  table des matieres et ne verrait pas une troncature), donnees presentes pour
  les 62 tables non vides, **privileges dans l archive**, fichiers conformes au
  manifeste, et les gabarits du depot **retrouves en place**.
- **Niveau 2, avec un PostgreSQL local** : base jetable, les **7 roles Supabase**
  crees (mesures sur l archive reelle, sinon des centaines de `GRANT` echouent et
  le rapport se noie), `pg_restore --no-owner`, puis **RECOMPTAGE et comparaison
  au manifeste**.
- « Verifiee » sans restauration et « verifiee » avec **ne sont pas la meme
  affirmation**. Les confondre donnerait exactement la fausse assurance que ce
  script combat : le verdict dit `ARCHIVE SAINE — restauration NON eprouvee` tant
  que `VERIF_DB_URL` n est pas renseignee.
- **Le motif de correspondance des gabarits est VOLONTAIREMENT absent** : on
  cherche le contenu de chaque fichier du depot dans *n importe quel* champ
  `mailer_templates_*`. Une table de correspondance se perimerait — ce qu on
  cherche justement a detecter.

**TROIS SABOTAGES, TROIS ECHECS FRANCS** (un test jamais vu rouge ne prouve rien) :
un fichier de Storage efface → l ecart est **NOMME** (« disque 12/4,5 Mo contre
manifeste 13/4,7 Mo ») ; le dump `--no-acl` de mon premier essai → « **AUCUNE
entree ACL** — un `--no-acl` a ete reintroduit » ; archive tronquee a 60 % →
l integrite mord.

**LA RETENTION EST LA SEULE PARTIE QUI SUPPRIME — elle vit donc dans un module
PUR, avec son test.** `scripts/lib/retention.mjs`, et `npm test` couvre desormais
`scripts/**/*.test.mjs` (13 tests, 70 → 83). Motif de `src/lib/closure/ordre.ts`.
**Deux defauts y ont ete trouves PAR L EPREUVE, aucun ne se voyait a la lecture :**
1. garder « les 7 plus recentes » n est **pas** garder « les 7 derniers JOURS » :
   quelques lancements manuels le meme jour **evincaient une semaine
   d historique**, en silence ;
2. les semaines deja couvertes par la passe quotidienne **CONSOMMAIENT le budget
   hebdomadaire** — on en gardait 2 au lieu des 4 annoncees. Constate sur le
   dossier reel (« 2 gardees » la ou la regle n en justifiait qu une), puis fige
   par deux tests nommes.
- **Garde structurelle** : un dossier etranger ne figure dans **AUCUNE** des deux
  listes rendues, donc une purge ne peut pas l emporter. Plus deux gardes de
  disque : le nom doit correspondre au motif, et un `manifeste.json` doit etre
  present (preuve que le dossier vient de ce script).

**AUTOMATIQUE POUR DE VRAI.** Tache planifiee enregistree **puis DECLENCHEE et
verifiee** — resultat 0, journal rempli. Une tache enregistree mais incapable de
se lancer ne vaut rien. Trois reglages que les defauts de Windows prendraient a
l envers :
- **`StartWhenAvailable`** : un poste eteint a l heure dite **raterait** la
  sauvegarde, sans que rien ne le dise. C est le reglage qui compte le plus sur
  un portable ;
- **`AllowStartIfOnBatteries`** : faux par defaut — sur batterie, Windows
  **sauterait** la tache ;
- **`IgnoreNew`** : deux `pg_dump` concurrents ne produiraient rien de bon.
- Et une **enveloppe `.cmd`** plutot que l appel direct : le Planificateur ne
  positionne pas le dossier courant (le script lit `.env.local` a la racine), et
  une tache planifiee n a **aucune sortie visible** — une sauvegarde qui echoue
  chaque nuit sans que personne ne le voie est pire que pas de sauvegarde. Tout
  part dans `journal.txt`, avec son code de sortie.

**CE QU AUCUN TEST LOCAL NE PROUVERA, ecrit dans le script** : la greffe sur un
VRAI projet Supabase. Et un point **mesure sur le dump** : pour
`etablissement_smtp`, `pg_dump` n emet que `GRANT ALL TO service_role` et **aucun
`REVOKE`** — or un projet neuf porte un `ALTER DEFAULT PRIVILEGES` qui rendrait
la table a `anon`/`authenticated` des sa creation. La RLS sans policy, **qui est
dans l archive**, continue de bloquer la lecture : le mot de passe SMTP reste
inaccessible, mais **la defense passe de deux couches a une**.
`add-etablissement-smtp.sql` est a rejouer apres restauration, son REVOKE etant
idempotent.

**DEUX PIEGES REPAYES, tous deux documentes**
- **Le backslash s est effondre dans un python en ligne** (sabotage n°3, qui n a
  donc pas tourne du premier coup) : les scripts delicats passent par un FICHIER
  ECRIT. `head -c` a suffi, sans echappement.
- **Mon harnais de test a execute le vrai script** : un `import()` dynamique
  lance `principal()`. Il a cree une vraie sauvegarde et purge — sans dommage, et
  c est meme ce qui a revele le defaut de repechage. Le harnais extrait desormais
  la fonction **par texte**, puis la logique a ete sortie dans son module.

**Verifie** : type-check vert, **83/83 tests** (13 nouveaux), 0 erreur de lint
(515 avertissements, niveau inchange — `scripts/` n est pas linte, comme
`migrations-etat.mjs`), build complet. Et la chaine entiere eprouvee **sur la
base reelle**, tache planifiee comprise.

**IL RESTE DEUX CHOSES COTE UTILISATEUR**, et chacune complete le dispositif :
`SUPABASE_ACCESS_TOKEN` (sans lui la configuration n est **pas** sauvegardee, et
le script l annonce « PARTIELLE » a chaque passage) et `VERIF_DB_URL` (sans lui
la verification s arrete au niveau 1 : l archive est saine, mais personne n a
encore verifie que les lignes en ressortent).

#### 7 octobre 2026 (fin) — LE JETON POSE, ET L EXPORT TROUVE UN ECART DES SA 1re EXECUTION

Jeton cree **limite au projet, en lecture seule** — l ecran de Supabase offre
desormais la portee (« Access tokens can now be scoped »), ce que je n avais pas
pu etablir la veille : l incertitude s est levee dans le bon sens. **Sept
permissions** accordees, toutes en lecture : `Project Settings` ·
`Database Config` · `Connection Pooling` · `Auth Config` · `API Keys` ·
`API Key Secrets` · `Storage Config`. Tout le reste a `None`, dont les deux
categories entieres **Infrastructure and delivery** et **Account and
organization** — cette derniere annulerait la portee projet.

**TROIS LIBELLES TENDENT UN PIEGE**, et la mesure les a tranches :
- **`Storage`** (« File storage buckets and objects ») n est **pas** necessaire :
  les 13 fichiers passent par l **API Storage avec la cle service-role**, pas par
  l API de gestion ;
- **`Backups`**, **`Database`**, **`Migrations`** non plus : le script ne passe
  **jamais** par l API pour les donnees, il se connecte avec `SUPABASE_DB_URL` et
  `pg_dump`. Et `Backups` donne la **restauration** — un pouvoir destructeur
  qu une sauvegarde n a aucune raison d avoir ;
- **`API Key Secrets`** est en revanche indispensable, et l ecran le dit :
  « Requires API Keys set to read ». Sans elle on sauvegarde les cles **sans leur
  valeur**.

**Resultat : 6/6 points, 243 champs d auth, « Sauvegarde complete ».**

**DEUX CORRECTIONS QUE CES CAPTURES ONT RENDUES NECESSAIRES**
1. **`/secrets` retire** : il ne rend que les secrets des Edge Functions, et le
   projet n en a **aucune** (verifie : ni `supabase/functions/`, ni le moindre
   `functions.invoke`). Le garder aurait exige une permission HIGH RISK de plus
   pour rapporter un tableau vide.
2. **Un point de configuration absent ne bloque plus la purge.** C etait un vrai
   defaut : le jeton etant limite au strict necessaire, un point refuse est le cas
   **NORMAL** — en faire un echec aurait bloque la retention **pour toujours**, et
   les sauvegardes se seraient accumulees sans fin. La partie irremplacable a
   reussi ; seule la COUVERTURE est entamee, et le message de fin la nomme.

**LE CONTROLE DE DERIVE PRODUISAIT DU BRUIT.** Les trois gabarits ressortaient
« derives » — et l ecart ne portait **que sur un commentaire HTML**, le rendu
etant rigoureusement identique. Un controle qui sonne sur une virgule de
commentaire finit ignore, et le jour ou le texte change vraiment personne ne
regarde plus. On compare donc le **RENDU** (commentaires retires, espaces
normalises) : c est deja la doctrine de `preparerCorps` (20 septembre), qui
retire ces memes commentaires AVANT l envoi — ils ne font pas partie du message.
- **Eprouve dans les DEUX sens** : vert sur l ecart de commentaire, et il **MORD
  toujours** sur un changement de texte visible (« 10 minutes » → « 30 minutes »
  dans le corps). Restauration verifiee par empreinte. Ignorer les commentaires
  ne l a pas rendu aveugle.

**ET L EXPORT A TROUVE UN ECART REEL, DES SA PREMIERE EXECUTION** — c est
exactement ce qu il etait cense faire.

| | |
|---|---|
| tableau de bord | `mailer_otp_exp = 3600` s, soit **60 minutes** |
| `reset-password.html` | « Un lien valable **10 minutes** » |
| `build.mjs` | `VALIDITE = '10 minutes'` |

**Les emails annoncent 10 minutes pour un lien qui en dure 60.** Le journal du
8 aout nomme precisement ce couplage — « la constante **RECOPIE** le reglage
Supabase, elle ne le fixe pas : **les deux changent ensemble** » — et **rien ne
les tenait ensemble**. Le 24 septembre consignait encore « la validite reste a
10 minutes » : le reglage a donc bouge depuis, sans que les gabarits suivent.

**D ou un controle de plus** : « duree annoncee dans les emails = duree reelle ».
Il est **ROUGE**, et il doit le rester jusqu a l arbitrage.
- **Le SENS de l ecart importe** : promettre PLUS que la realite ferait echouer
  des liens annonces valables. Promettre MOINS, comme ici, ne fait que decourager
  un clic qui aurait abouti. Dans les deux cas on ment, et c est le destinataire
  d un parcours de **recuperation** qui le paie — quelqu un deja en difficulte.
- **Les deux issues** : soit le reglage revient a **600 s** (un menu deroulant,
  rien a recoller, c est ce que tout le depot ecrit) ; soit on **assume les
  60 minutes** — `VALIDITE = '1 heure'`, `node build.mjs`, et **un seul** gabarit
  a recoller, `reset-password.html`. Mesure : les deux autres n annoncent aucune
  duree, et les **deux** mentions de ce gabarit (le corps ET la ligne d apercu,
  piege du 8 aout) viennent de la meme constante.
- L argument POUR 60 minutes existe et il est au journal du 8 aout : 10 minutes
  est tres court pour **le directeur d une ecole nouvelle**, a qui le lien part
  quand l editeur cree l etablissement, et dont l echec tomberait sur la premiere
  impression d un client payant.

#### 7 octobre 2026 (fin, suite) — Duree des liens : 60 minutes, ecart resorbe

Arbitrage utilisateur : **les liens d authentification durent 1 heure.** Le reglage Supabase
(`Email OTP expiration`) valait deja 3600 s ; c etait le gabarit qui annoncait 10 minutes.
`VALIDITE = '1 heure'` dans `build.mjs`, gabarits regeneres : **seul `reset-password.html`
change** (apercu ET corps), les deux autres n annoncent aucune duree. README des gabarits
mis a jour.
- **RESTE COTE UTILISATEUR** : recoller `reset-password.html` dans Supabase (Authentication →
  Emails → Templates → Reset Password). Puis le controle « duree annoncee = duree reelle » de la
  sauvegarde doit passer au vert.
- **Verifie le soir meme** : gabarit recolle, la sauvegarde complete passe au vert sur « gabarits
  identiques au depot » ET « duree annoncee = duree reelle — 1 heure ».
- **`npm run sauvegarde` pointait encore sur l ANCIEN script** (`scripts/sauvegarde.mjs`, sans la
  configuration, ecrivant dans `D:\# 2. Sauvegardes Supabase - BilalEducation` avec sa propre
  retention). Alias repointe sur `sauvegarder.mjs`, ancien script supprime, 2 README alignes.
  **Une seule facon de sauvegarder.** L ancien dossier n est plus alimente ; a supprimer a la main
  une fois inutile.
- **Dossier des sauvegardes renomme** : `D:\# 2. Sauvegardes Supabase - BilalEducation` (ex-
  `D:\Sauvegardes-BILALEDUCATION`), chemin mis a jour dans les 2 scripts, l enveloppe, le script de
  planification et `.gitignore`. La tache planifiee n a pas a etre reenregistree (elle appelle le
  `.cmd` du depot).
- **`sauvegarder.cmd` etait en LF avec deux tirets longs** : cmd.exe lisait mal ses lignes `rem`
  (une erreur par ligne de commentaire au lancement manuel ; la sauvegarde aboutissait quand meme).
  Repasse en ASCII + CRLF, et `.gitattributes` impose `*.cmd text eol=crlf`, sans quoi git le
  remettrait en LF. **Regle : un `.cmd` est en ASCII et en CRLF.**

#### 7 octobre 2026 (soir) — Fin d'abonnement affichee dans la barre laterale

Point 1 des trois dernieres actions (verifier l'expiration d'abonnement). Demande utilisateur :
la date de fin d'abonnement, visible de l'admin et de la direction, **dans l'encadre de
« Support technique », sous le lien**, centree, sur deux lignes : « Fin abonnement au » / la date.
- Meme condition d'affichage que le support (`ROLES_SUPPORT`) : ce sont eux qui renouvellent.
- **Ambre a 30 jours ou moins** (`ALERTE_ABONNEMENT_JOURS`), `amber-400` = l'accent deja en place
  dans la barre. Rien sans echeance. Barre reduite : icone `CalendarClock` + infobulle.
- Date formatee a l'heure de **Paris** (`timestamptz` : en UTC, une echeance a minuit tomberait la
  veille). `getEtablissement` lit une colonne de plus sur la MEME ligne, aucune requete ajoutee.
- **A verifier pendant le test** : la resolution de l'ecole dans `proxy.ts` porte un
  `revalidate: 3600`. Si la redirection vers `/abonnement-expire` tarde apres un changement
  d'echeance, c'est ce cache — et il retarderait aussi le RETABLISSEMENT d'un client qui a paye.
- **Le jour d'echeance est desormais INCLUS** (arbitrage utilisateur) : coupure le LENDEMAIN a
  0 h, heure de Paris. La console enregistre une date seule, rangee a minuit UTC = 2 h (ete) / 1 h
  (hiver) a Paris LE JOUR MEME : l'ancien `new Date(echeance) < new Date()` coupait l'ecole le 31
  au petit matin, alors que la barre annonce « Fin abonnement au 31/07 ».
  - Source unique `src/lib/tenant/abonnement.ts` (`abonnementExpire`, `joursRestants`), en JOURS
    CALENDAIRES de Paris compares comme des chaines `AAAA-MM-JJ` : aucune arithmetique de fuseau,
    donc aucun piege aux changements d'heure. 5 tests (ete, hiver, minuit Paris, passage a
    l'heure d'hiver).
  - Branchee aux QUATRE endroits qui en jugeaient : middleware, liste des ecoles (« Expire »),
    page Sante (« Abonnement dans N j »), barre laterale (ambre). Sans cela la console aurait
    annonce « Expire » le dernier jour, quand l'ecole y a encore acces.
  - **Expiration ≠ desactivation** : rien n'est ecrit en base a l'echeance, l'interrupteur de la
    console reste « Active ». Repousser la date suffit a retablir l'acces.
  - **Signale, non traite** : la coupure ne vaut que pour les PAGES. Un jeton deja emis reste
    servi par l'API REST, la RLS ignorant l'abonnement.

#### 7 octobre 2026 (soir, suite) — Fiche ecole de la console : compteurs de facturation

Le prix de l'abonnement se calculera sur **eleves actifs + adultes inscrits**. Ordre arrete par
l'utilisateur : Utilisateurs · Eleves · Eleves actifs · Foyers · Adultes inscrits · **Base
facturable** · Classes.
- **Adultes inscrits = option A** : tuteurs coches « cours adultes » (`tutor1/2_adult_courses`),
  tuteur 1 et 2 comptes SEPAREMENT. Pendant d'« eleve actif » : inscrit, pas forcement affecte.
- **Base facturable** = eleves actifs + adultes inscrits, mise en avant (`ring-primary-600`).
- **Classes** : celles de l'ANNEE EN COURS (sinon les classes de l'an passe doubleraient le
  chiffre apres un passage d annee), libelle « Classes (dont N adultes) » via `cotisation.is_adult`
  (les classes sont en general des classes d enfants ; rien a preciser s il n y a aucun adulte).
- Un comptage `head` impossible rend `count: null` SANS erreur : il s'affiche « ? », jamais 0 —
  un zero faux sur un chiffre de facturation est pire qu'un trou visible.
- **Verifie sur la base reelle** (script jetable, supprime) : 221 eleves, 15 actifs, 134 foyers,
  3 adultes inscrits (2 + 1), base facturable 18, 3 classes dont 1 adulte.

#### 7 octobre 2026 (nuit) — LIMITE D'INSCRITS : controlee en base, sur la base facturable

`etablissements.max_students` sert aux DEUX usages (arbitrage utilisateur) : limite d'essai ET
plafond d'abonnement payant. Elle compte donc la meme chose que la facturation :
**eleves actifs + adultes inscrits** (tuteurs coches « cours adultes », 1 et 2 separement).

**Avant** : controlee par l'ecran de creation et par l'import seulement, sur les eleves actifs.
**Reactiver un eleve** (fiche, « Tout actif » en lot, pastille de la liste parents) et **cocher
« cours adultes »** la contournaient — et la creation ecrit depuis le navigateur. La page Sante
comparait la limite a TOUS les eleves, inactifs compris.

- **Migration `guard-limite-inscrits.sql`** : `fn_base_facturable(etab)` (DEFINER, revoquee aux
  roles de l'API) + declencheur **AFTER ROW** sur `students` (`is_active`) et `parents`
  (`tutor1/2_adult_courses`). Ne mord que sur une HAUSSE ; diminuer n'est jamais bloque (une
  ecole au-dessus d'une limite abaissee continue de travailler). **AFTER et non BEFORE** : il voit
  le total FINAL d'une instruction en lot, et un refus annule l'instruction entiere — jamais un
  lot applique a moitie. `get_etablissements_sante` recree (type de retour change) avec
  `base_facturable`.
- **Message** : repere `HINT = 'limite_inscrits'` + chiffres en `DETAIL`, reformules en francais
  accentue par `src/lib/tenant/limite-inscrits.ts` (5 tests, dont un qui LIT la migration pour
  garder repere et format alignes). Branche dans `erreurEcriture`/`erreurEcritureLot` (couvre la
  pastille de la liste parents et le lot « cours adultes ») et aux 4 chemins qui lisaient l'erreur
  eux-memes : statuts en lot, `setStudentActive`, fiche foyer (creation/modif), import, fiche eleve.
- **Statuts en lot : DESACTIVER D'ABORD.** L'ordre etait activer puis desactiver : a la limite,
  un lot « +2 / -3 » aurait ete refuse avant que les places se liberent.
- **Ecrans** : carte « limite inscrits 18/50 » (infobulle eleves + adultes) et « Ajouter » grise
  sur la base facturable ; le mot « essai » disparait (page de creation : « Limite de
  l'abonnement atteinte »). Comptage en echec → on ne grise pas, la base garde la limite.
  Pas d'alerte avant la limite cote ecole (arbitrage) ; la console garde son signal a 90 %.
- **Console** : fiche ecole « Base facturable 18 / 50 », page Sante sur la base facturable
  (colonne « Inscrits »).
- **Controle `supabase/controles/07-limite-inscrits.sql`** : 7 cas (reactivation refusee, adulte
  refuse, lot net +1 refuse SANS application partielle, lot net 0 accepte, place liberee puis
  occupee, desactivation au-dessus d'une limite abaissee, sans limite).
- **Joue et EPROUVE le 07/10** : controle 07 conforme sur les 7 cas (base facturable 18), dont le
  lot net +1 refuse SANS application partielle (base apres = 18).
- **Reste** : le pre-controle d'`import_foyer` ne compte que les eleves ; le declencheur, plus
  strict, prime. Un refus d'import peut donc arriver avec l'un ou l'autre message.

#### 7 octobre 2026 (nuit, suite) — Console : liste des etablissements et notes

- Tests a l'ecran de l'utilisateur : les 3 verifications de la limite d'inscrits ET le test
  d'expiration d'abonnement sont **OK**.
- Fiche ecole : « Notes internes » sur **7 lignes** ; libelle « Limite d'eleves » sans « (mode essai) ».
- **Liste des etablissements** : colonnes **Inscrits** (`base / limite`, ambre a 90 %) et
  **Derniere connexion** (ambre au-dela de 30 j ou jamais, ecole active seulement) ; colonne
  « Eleves » RETIREE (elle comptait les inactifs : 221 pour 15 actifs, ni facturable ni signal).
  Ordre : Etablissement · Statut · Abonnement · Inscrits · Derniere connexion · Utilisateurs ·
  Classes. Aucune requete ajoutee : tout vient de `get_etablissements_sante`. La messagerie reste
  sur la page Sante (pas de doublon).
- `depuis()` extrait de la page Sante vers `src/lib/tenant/activite.ts` a son 2e usage.

#### 7 octobre 2026 (nuit, fin) — Console : liste de MISE EN SERVICE sur la fiche ecole (point 3/7)

Programme arrete par l'utilisateur, un point a la fois : 3 (mise en service) · 1 (releve mensuel de
la base facturable) · 2 (facturation sur la fiche) · 4 (historique des actions editeur) · 5 (2FA
dans la section Utilisateurs) · 6 (filtres de la liste) · 7 (depart d'une ecole / RGPD).

- Encadre `MiseEnService.tsx` en tete de la 3e colonne, au-dessus d'Utilisateurs. **Mise en
  service (8)** : logo · email de contact (adresse de reponse obligatoire des envois) · messagerie
  configuree · **messagerie eprouvee** · annee en cours · comptes admin ET direction actifs · 2FA
  (n/m) · connexion de la direction. **Demarrage (3)** : cotisations de l'annee, classes de
  l'annee, eleves actifs. Compteur n/N par groupe (turquoise si complet, ambre sinon).
- 2FA et connexions lues compte par compte (`auth.admin.getUserById`), jamais `listUsers()` qui ne
  renvoie pas les facteurs.
- **`last_sign_in_at` est la DERNIERE connexion**, pas la premiere : le detail dit « Derniere
  connexion le … ».
- **« Eprouvee » (migration `add-smtp-verifie-le.sql`)** : `etablissement_smtp.verifie_le` = un
  email est REELLEMENT parti avec la configuration ENREGISTREE. Le bouton de test teste la saisie,
  le plus souvent AVANT l'enregistrement : il ne pose la trace que si la saisie est identique a la
  configuration enregistree. Le premier envoi reel reussi la pose aussi (`marquerMessagerieEprouvee`,
  memo par signature : un envoi a 300 familles ne paie pas 300 ecritures). **Remise a vide** des que
  la configuration enregistree change (`saveSmtpSettings` compare les signatures).
- **Fiche ecole reorganisee** (demande utilisateur) : gauche = Informations + Acces et abonnement
  EMPILES ; centre = Mise en service ; droite = Utilisateurs. **Sans barre de defilement** : hauteurs
  estimees sur les styles reels (champ ~66 px, saisie 46, bouton 40) — empiles tels quels, la colonne
  faisait ~860 px, soit > 1000 px de page. « Acces et abonnement » compacte (libelle a gauche,
  saisie et boutons sur la meme ligne, `py-1.5`, texte d'aide de la limite porte par le placeholder)
  et marges `p-3 space-y-2.5` : colonne ~710 px, page ~890 px. Notes inchangees (7 lignes).

#### 8 octobre 2026 — Console : releve mensuel de la base facturable (point 1/7)

- Migration `add-releves-facturation.sql` : table `releves_facturation` (ecole, mois = 1er du mois
  Paris, eleves actifs, adultes inscrits, limite, date) en regime SERVEUR UNIQUEMENT ;
  `fn_releve_facturation()` releve toutes les ecoles, `ON CONFLICT DO NOTHING` (un releve pris
  n'est jamais reecrit). **pg_cron quotidien a 23 h 05 UTC** : cron ne connait que l'UTC, « le 1er
  a 0 h 05 Paris » n'y a pas d'expression fixe ; le passage quotidien est sans effet tant que le
  releve du mois existe. Premier releve pris par la migration.
- Console : menu « Facturation » (`/superadmin/facturation`), select d'ecole (`?ecole=`), tableau
  mois par mois, bouton « Relever maintenant » (`facturation-actions.ts`, `requireEditor`).

#### 8 octobre 2026 (suite) — Console : facturation sur la fiche ecole (point 2/7)

- Migration `add-etablissement-facturation.sql` : table `etablissement_facturation` (payeur :
  structure, SIRET/RNA, adresse, responsable, email ; tarif : prix par inscrit, forfait mensuel),
  SERVEUR UNIQUEMENT. Le releve mensuel FIGE AUSSI LE TARIF (`prix_inscrit`, `forfait`) : un
  changement de tarif ne reecrit pas les mois passes ; seul le releve du mois EN COURS suit le
  nouveau tarif (`enregistrerFacturation`).
- Fiche ecole : champs de facturation EN BAS de l'encadre « Informations », un seul Enregistrer.
  **Tous les champs de la fiche en taille compacte** (charte : `FloatInput compact`,
  `FloatButton size="mini"`) pour tenir sur une page sans defilement, Notes a 7 lignes comprises.
- Ecran Facturation : colonnes Montant (forfait + base x prix) et **Ecart avec le mois precedent**
  (base et montant), **total par annee scolaire** (mois rattaches par `start_date`/`end_date`).
- Piege evite : l'interface `FacturationEcole` vit dans `src/lib/tenant/facturation.ts`, pas dans
  le fichier `'use server'` (un export non-fonction y provoque un 500).

#### 8 octobre 2026 (suite) — EDT : le titulaire REMPLACE ne valide plus la seance

Constat utilisateur (ZERROUKI remplace BERRA sur MAT-SM-BL2, 01 au 04/10) : le remplacant voyait bien
la seance et pouvait la valider, **mais le titulaire la validait aussi**. Cause : `isOwnSlot` etait
vrai des que `slot.teacher_id` = l'enseignant connecte, sans regarder si un remplacant couvre la
date (le creneau garde l'identifiant du titulaire, seule `class_teachers` porte le remplacement).
Correctif : la branche « mon creneau » exige `!remplacantDeLaClasse(classe, date, titulaire)`
(`DayColumn`), plus une garde dans `handleValidate`. Donnees du remplacement : `class_teachers`
(`is_main_teacher = false`, `effective_from/until`) ; heures : `staff_time_entries`
(`profile_id` = remplacant, `replaced_profile_id` = titulaire).
**Non traite** : la base n'interdit pas au titulaire d'ecrire sa propre ligne (RLS `profile_id =
auth.uid()`), l'interdiction est applicative.
- **Correctif du 8 octobre (2e passe, le 1er etait FAUX)** : `remplacantDeLaClasse` rend `null` quand
  le NOM du remplacant est illisible — or un enseignant ne lit que SA ligne `teachers` (RLS), donc
  pour la titulaire le nom de la remplacante revient vide et la garde ne mordait pas. Nouvelle
  `remplacementActif()` : repond par la PRESENCE d'une affectation couvrant la date, sans lire le
  nom. **Regle : une garde de droit ne depend jamais d'une donnee que le role concerne ne peut pas
  lire.** (Meme piege que le titulaire affiche du 24/09.)
- **Correctif du 8 octobre (3e passe)** : la coche restait visible pour le titulaire remplace — la
  2e branche de `isOwnSlot` (« une affectation de moi couvre la date ») valait AUSSI pour lui. Elle
  ne vaut plus que pour un creneau qui n'est pas le sien. **Message rouge dans la capsule**
  « Remplacé par NOM Prénom » (`remplaceParNom`), visible de tous sauf du remplacant. Les noms des
  enseignants rattaches aux classes sont completes cote serveur (`emploi-du-temps/page.tsx`, client
  admin, SEULS ids deja lus dans `class_teachers`) : un enseignant ne lit que SA ligne `teachers`.
- **Remplacant** : sa propre seance affiche « Remplacement de NOM Prénom » (titulaire), en rouge comme
  le message du titulaire remplace. Noms des titulaires de creneaux completes cote serveur
  (`emploi-du-temps/page.tsx`), le remplacant ne lisant pas leur ligne `teachers`.
- **Faux conflit EDT (8 octobre)** : modifier UNE seance (ou une serie) signalait « Conflit classe /
  enseignant » a cause d'un creneau PONCTUEL isole du 08/08/2026 : meme jour de semaine (samedi), alors
  que la serie ne commence que le 07/09. La regle « serie contre ponctuel » ne regardait que le jour de
  semaine : elle exige maintenant que la date du ponctuel soit DANS la periode de la serie, et, pour une
  seule seance, que ce soit la date visee. Une autre serie ne gene une seance que si elle couvre cette
  date. **Infobulles** sur « Remplace par » et « Remplacement de » (le texte est tronque dans la capsule).
- **EDT : vue « Jour » (grand ecran)**, a cote de Semaine et Mois (8 octobre). Pas de 3e `viewType` :
  c'est la semaine filtree sur UNE journee (`selectedDay`) avec les fleches de navigation du telephone
  (`allerAuJour`, qui change de semaine aux bornes) ; etat `vueJour`, bascule `choisirVue`. Les
  fleches de la barre avancent d'un jour, le retour a la periode courante repose aujourd'hui, et
  changer de mode Globale/Classe/Enseignant ne quitte pas la vue Jour.

#### 13 octobre 2026 — Console : depart d'une ecole (RGPD), et l'ordre des Gabarits qui ne s'enregistrait pas

**DEPART D'UNE ECOLE** (point 7 de la console). Modele arrete par l'utilisateur en cours de route :
on efface les DONNEES, on garde la FICHE. Elle reste dans la liste (ligne grisee, badge « Donnees
effacees »), s'ouvre grisee et en lecture seule, et peut etre ROUVERTE des mois plus tard — l'ecole
repart alors VIDE, desactivee, et l'editeur recree son compte direction.
- **Exporter** (`exporter_etablissement` + `depart-actions.ts`) : ZIP d'un CSV par table (`;`, BOM,
  CRLF : il s'ouvre dans Excel FR ; `=`/`@` neutralises), des fichiers deposes, d'un LISEZ-MOI et
  d'un manifeste. Depose dans le bucket prive `exports-ecoles` et servi par URL signee : la reponse
  d'une fonction est plafonnee a quelques Mo. Un fichier irrecuperable est NOMME, jamais omis. Le
  journal d'activite n'en fait pas partie (decision du 13/10). `fflate` epingle en direct (0.8.3,
  deja installe via jsPDF : rien de telecharge).
- **Effacer** (`effacer_etablissement`, une transaction) : conserve la ligne `etablissements`, le
  LOGO, et les 6 tables de l'editeur (notes, facturation, releves, actions, interventions,
  `etablissement_departs`) ; efface tout le reste, les comptes `auth.users` et les fichiers. La
  SIMULATION fait le meme travail puis l'annule : le compte rendu montre est exact. Filet : chaque
  table comptee avant/apres, en entier et pour l'ecole — une ligne d'une AUTRE ecole qui bouge annule
  tout. Etat sur la fiche (`donnees_effacees_le`), historique dans `etablissement_departs`.
- **Ce que la base imposait** : `expenses`/`other_revenues` en NO ACTION, `students.parent_id` et la
  chaine `cours` en RESTRICT (ordre de cascade non garanti), `evaluation_order_config` SANS cle
  etrangere (la cascade l'aurait oubliee), et une dizaine de gardes faites pour refuser. Elles
  laissent passer quand `app.effacement_etablissement` est pose (`set_config` local a la
  transaction, inaccessible a un client). Le reste est efface table par table, une suppression
  refusee par une cle etant retentee a la passe suivante : aucun ordre suppose.
- **Faille trouvee en eprouvant** : supprimer un cours met `evaluations.cours_id` a NULL, c'est un
  UPDATE, que la garde de periode archivee refusait si une archive ADULTE existait encore. La 1re
  version passait par chance (l'archive eleve partait avec l'eleve). Gardes elargies aux UPDATE ;
  contre-epreuve faite : sans elles, le controle echoue sur cette archive.
- **Garde serveur** `refuserSiEffacee` sur les 7 actions de la console qui ecrivent pour une ecole
  (modifier, activer, limite, echeance, compte, facturation, Intervenir) et sur l'export.
- **Controle** `supabase/controles/08-depart-ecole.sql` : ecole jetable portant chaque piege, 10/10.

**L'ORDRE DES UE ET MODULES DES GABARITS NE S'ETAIT JAMAIS ENREGISTRE.** `fn_audit_log` lisait
`NEW.id` par son nom ; `evaluation_order_config` n'a pas de colonne `id` → toute ecriture en 42703,
table vide en base, et « Enregistrer le gabarit » affichait une erreur a CHAQUE clic (l'ordre des
evaluations, ecrit en 1re etape, l'etait pourtant). Regle du 7 aout repayee : dans un declencheur
generique, jamais un champ par son nom (`to_jsonb`). Migration `fix-audit-log-entity-id.sql`.
- **Decision utilisateur** : l'ordre est celui de l'ENSEIGNANT, par classe et periode. Repris par la
  Saisie des notes (deja le cas) et par le CONTENU du bulletin PDF, qui l'ignorait : la page
  chargeait la config et le composant ne la lisait jamais. Le bulletin pouvait aussi couper une UE en
  deux blocs, et reattribuait a une evaluation « affichee sous » une UE sans module le module
  d'origine de son cours. Regle unique `src/lib/evaluations/ordre.ts` (7 tests, dont un qui echoue si
  les Gabarits divergent — eprouve en sabotant). La LISTE de l'ecran Bulletins reste par NOM Prenom.

**Signale, non traite** : la policy de `evaluation_order_config` controle le role mais pas l'ecole ;
`npm audit` remonte des avis eleves sur `brace-expansion` et `braces` (outillage de developpement).

#### 14 octobre 2026 — Ecole de demonstration, et la console suit la charte

**ECOLE DE DEMONSTRATION** (decisions utilisateur : 3 enseignants, ~20 eleves par classe, remise a
zero par un BOUTON de la fiche, comptes CONSERVES a la remise a zero, slug `demonstration` — `demo`
est reserve). Une ecole COMME LES AUTRES, donc cloisonnee comme un client.
- **Migration `add-ecole-demo.sql`** : `etablissements.est_demo`, pose et retire en SERVICE-ROLE
  seulement (declencheur : une ecole qui se marquerait « demo » sortirait de la facturation) ; ecole
  exclue du releve mensuel ; `reinitialiser_ecole_demo(id)` vide puis repeuple en UNE transaction et
  REFUSE toute ecole non marquee.
- **Le vidage reprend la mecanique du depart** (`fn_depart_tables`, passes successives, marqueur
  `app.effacement_etablissement` qui desarme gardes et journal) SANS toucher `profiles` ni
  `auth.users` : la 2FA s'enrole une seule fois. Les fiches `teachers` sont des DONNEES, recreees et
  rattachees aux memes comptes.
- **Contenu DATE depuis le jour de la remise a zero** (annee sept.-juin en cours, periode courante
  calculee, evaluations tous les 11 jours tant qu'elles sont passees, absences sur les samedis
  ecoules, devoir pour le samedi suivant) : la demonstration parait toujours vivante. 4 classes
  (CP/CE1/CM1 + adultes), 60 eleves, 30 foyers, notes chiffrees et diagnostiques (adultes compris),
  EDT, cahier de texte, reglements 1/3 soldes, 1/3 partiels, 1/3 sans versement. Notes
  deterministes (`hashtext`), donc reproductibles d'une remise a zero a l'autre.
- **Les comptes** (7, en `@demonstration.invalid`, domaine garanti sans messagerie, et aucune
  messagerie configuree sur l'ecole) sont crees par la console via l'API d'authentification —
  `create_profile_only` refuse le role enseignant et exige une session d'ecole. Mot de passe commun
  affiche une fois ET range dans les notes internes de l'editeur (table serveur uniquement).
- La remise a zero rend aussi la liste des fichiers deposes pendant une demonstration ; la console
  les efface (sauf le logo). Les fichiers APRES la base, comme au depart.
- **Controle `supabase/controles/09-ecole-demo.sql`** : deux remises a zero de suite sans doublon,
  comptes conserves, ECOLE BILAL intacte table par table, refus sur une ecole non marquee, marqueur
  refuse hors service-role. 5/5 du premier coup.

**LA CONSOLE SUIT LA CHARTE** (decision utilisateur) : plus aucun `btn-primary` (ambre, abandonne
fin juillet) ni `btn-secondary` dans `src/app/superadmin` — creation d'une ecole, ajout d'un compte,
releve, et le bandeau d'intervention (dont le « Quitter » ambre fait main) passent par `FloatButton`.
« Nouvel etablissement » et « Intervenir » en `submit`, le vert de « Nouvelle annee ».

**DEMONSTRATION COSMOPOLITE** (decision utilisateur : l'application ne s'adresse a aucune communaute
en particulier, sa demonstration non plus). Migration `update-ecole-demo-cosmopolite.sql` :
`fn_demo_peupler` reprise en n'y changeant que les DONNEES — familles d'origines variees (une origine
par foyer, prenoms assortis), les deux enfants d'un foyer de sexes opposes (10 garcons / 10 filles par
classe), classes CP / CE1 / CM1 / ADULTES, cotisations ENFANTS / ADULTES, referentiel neutre sans nom
arabe (Francais : Lecture, Ecriture · Mathematiques : Calcul, Problemes), cahier de texte neutre.
Les 7 comptes portent des noms varies, REMIS A JOUR a chaque remise a zero par adresse
(`appliquerComptes`, avant le peuplement : les fiches enseignant sont recreees depuis les profils) ;
mot de passe et 2FA intacts, notes de la fiche reecrites en gardant le mot de passe. Controle 09
rejoue en transaction annulee : 5/5. **Logo de la demo SANS plaque blanche** dans la barre laterale
(`logoSansPlaque`, relief `.logo-relief`) : c'est le logo de l'application, dessine pour le fond de
marque ; les vraies ecoles gardent leur plaque.
- **Jour de classe en anglais** (« saturday 09:00 à 12:00 ») : `classes.day_of_week` porte le jour EN
  FRANCAIS, ecrit par la fiche classe (« Samedi ») et affiche tel quel par la plupart des ecrans. Le
  peuplement ecrivait `'saturday'`. Corrige a la source (`fix-ecole-demo-jour-fr.sql`) plutot que
  d'ajouter une table de traduction de plus. Controle 09 : 5/5, jours = Samedi.
- **Demonstration en tete de TOUTES les listes d'ecoles** de la console (liste, Sante, selecteur de
  Facturation, filtre des Demandes de support), puis les autres par nom. Pas l'historique des
  interventions : il est chronologique.
- **Barre horizontale du panneau « Interventions de support »** : en disposition automatique un tableau
  s'elargit a son contenu et la troncature du nom n'agit pas. `table-fixed`, Date et Statut a largeur
  mesuree, le nom prend le reste (`TruncatedText`).
- **Filtre Etablissement des Demandes de support TOUJOURS visible**, avec TOUTES les ecoles : il ne
  s'affichait qu'a partir de deux ecoles ayant ecrit — donc jamais, la base n'ayant aucune demande.
  « Cette ecole m'a-t-elle deja ecrit ? » est une vraie question ; une ecole sans demande rend
  « Aucune demande ne correspond ». Ordre servi par la base (demonstration d'abord, puis par nom).
- **Barre de filtres des Demandes de support sur UNE ligne** (« pas tres pro » sur deux) : les six
  boutons de nature deviennent un selecteur « Nature » ; Recherche · Nature · Etablissement · Email,
  selecteurs en variante `bordure` ramenee a la hauteur du champ de recherche (`py-2`, qui l'emporte
  sur `py-1.5` : verifie dans le CSS servi), largeurs fixes. « Toutes » porte la sentinelle `__all__`.
  L'ecran de l'ECOLE garde ses boutons.
- **« Reinitialiser » (ecole de demonstration) passe dans l'EN-TETE de la fiche**, a gauche
  d'« Intervenir », meme taille (`size="normal"` explicite) : dans l'encadre « Acces et abonnement »,
  sa ligne faisait apparaitre une barre de defilement sur une fiche concue sans.

#### 15 octobre 2026 — CLAUDE.md epure, refonte de l'interface (lots 1 a 6)

- **CLAUDE.md ramene de 7 965 a ~360 lignes** ; le journal complet vit ici (`docs/JOURNAL.md`) ;
  `scripts/migrations-etat.mjs` y lit desormais les attestations.
- **Page modele** `/dashboard/test-design` (donnees fictives, hors menu, a garder) : choix valides un par
  un par l'utilisateur — en-tete coupe en biais, listes sans cadre avec barre des actifs, en-tete de tableau
  teinte, intitules en degrade estompe, onglets a soulignement anime, recherche a bouton carre, filtres en
  switch. Le vert plein des intitules a ete juge trop vif ; quatre styles d'onglets ont ete compares.
- **Lot 1, champs** : `bordure` devient le style par defaut (215 champs, 47 fichiers, par le composant
  partage) ; champ verrouille corrige (fond de libelle coupe en deux, jeton `--champ-verrou`, plus
  d'opacite) ; telephone aligne. Nouveau `SwitchOuiNon` ; fiches apprenant et parent passees en switches.
  Qualite du tuteur vide par defaut et obligatoire ; « Identique tuteur 1 » sur Oui par defaut.
  - **Defaut ancien trouve** : le `space-y-2` du formulaire apprenant ne touchait que le `<fieldset
    display:contents>` pose le 24/09, les encadres se collaient. `[&>*+*]:mt-2` sur le fieldset.
- **Lots 2 a 6** : `SearchField`, `DashboardNav`, classes `.liste*` + `FiltreSwitch`, `.encadre-titre`,
  composant `Onglets`. Pagination au vert de marque.
- **Decision** : le turquoise (`primary`) est remplace par le vert de marque **page par page**, pas par un
  remappage global de la palette (~900 usages, 111 fichiers).
- **Piege** : une opacite sur une couleur en variable (`ring-[var(--x)]/20`) n'est PAS emise par
  Tailwind 3 — pas de classe, donc pas de halo. Une classe construite par interpolation de chaine n'est pas
  detectee non plus. Verifier dans le CSS compile.


#### 16 octobre 2026 — Tableau de bord : refonte, lot Direction / admin

- **Maquette validee** (canevas « Tableau de bord BILAL EDUCATION ») : 4 tuiles en couleur PLEINE (marque,
  ambre, ardoise, encre), encadres blancs plus arrondis, raccourcis en pilule a droite du bonjour.
- **Direction / admin** : inscrits / limite de l'abonnement, recouvrement, assiduite du mois, seances du
  jour ; journee en cours (statut validee / a valider / en cours / a venir / annulee, remplacements) ;
  A traiter enrichi (seances a valider sur 30 jours, evaluations passees sans note, fiches sans tous les
  documents requis — ligne masquee tant qu'aucun document n'est obligatoire) ; encaissements par mois
  contre echeances prevues ; familles par statut ; remplissage des classes ; absences 30 jours et eleves a
  surveiller (3 et plus sur la periode) ; activite recente (journal) ; agenda 14 jours.
- **Calcul pur et teste** `lib/dashboard/seances.ts` (7 tests) : seances d'une date pour toutes les classes,
  statut, seances a valider (jours fermes, annulations et enseignants absents exclus), assiduite = part
  des presences attendues (classe x jour de cours x effectif). « Aujourd'hui » et l'heure sont ceux de
  PARIS (`jourParis`, `heureParis`) : le serveur tourne en UTC.
- **Securite** (demande utilisateur) : `getCachedAdminStats` (service-role, sans RLS, cloisonnement par
  filtre ecrit a la main) est RETIRE ; tout le tableau de bord Direction lit par le client de session
  (`lib/dashboard/direction.ts`), la RLS verifie l'ecole ET le role. Controle rejoue en base : chaque
  role de l'ecole de demonstration simule, 18 tables, **0 ligne hors ecole** ; le meme controle sans RLS
  voit 175 eleves et 28 lignes de journal d'une autre ecole (vu rouge avant d'etre cru vert).
- **Piege** : les classes construites par interpolation (`ton-${ton}`) etaient PURGEES de
  `@layer components`. Le bloc du tableau de bord vit hors couche ; il passe donc apres les utilitaires,
  d'ou `:where(.ligne-tdb)` (specificite nulle) pour laisser `px-2`, `items-start` l'emporter.
- **Retouche utilisateur** : « Activité récente » et « À venir · 14 jours » retires (requetes du journal et
  des evaluations a venir supprimees avec eux). Deux rangees de trois : Journee en cours · Remplissage des
  classes · A traiter, puis Encaissements par mois · Absences 30 jours · Familles. En tiers de largeur,
  la legende des encaissements passe sous le graphique et l'effectif d'une seance ne s'affiche qu'en 2xl.

#### 16 octobre 2026 — Tableau de bord : lot Enseignant

- **Direction validee par l'utilisateur.** Lot Enseignant selon la maquette : carte « Prochaine seance » en
  tuile de marque (quand, classe et cours, horaire, salle, inscrits, devoir a rendre ce jour-la, absents a la
  seance precedente, boutons Faire l'appel et Cahier de texte) ; compteurs Mes eleves, Seances a valider
  (30 jours), Evaluations sans note ; Ma semaine (jours ou il a cours, plus aujourd'hui) ; Mes classes
  (inscrits, assiduite du mois, moyenne /20 de la periode) ; Devoirs a venir ; Eleves a suivre (3 absences
  et plus sur la periode, arrivees des 21 derniers jours) ; Mes heures du mois contre les heures prevues a
  l'emploi du temps.
- **Securite** : `lib/dashboard/enseignant.ts`, client de session. La RLS ouvre a l'enseignant l'EDT de
  TOUTE l'ecole (decision du 29/09) : les seances sont donc filtrees sur l'enseignant qui les assure
  REELLEMENT (le sien, ou celui qu'il remplace ; un titulaire remplace ne voit plus la seance), et seules
  les siennes partent au navigateur. Validations et heures filtrees sur `profile_id` EN PLUS de la RLS.

#### 16 octobre 2026 — Journal d'activite sans les comptes admin ni l'editeur

- **Decision utilisateur** : le role `admin` et l'editeur (`super_admin`, en intervention comme depuis la
  console) ne laissent plus AUCUNE trace dans le journal d'une ecole ; les traces existantes sont
  supprimees. (Le choix du role d'intervention dans la console, envisage, est abandonne.)
- **Une seule regle, en base** : `fn_audit_logs_sans_editeur`, declencheur `BEFORE INSERT` sur
  `audit_logs` (`RETURN NULL`). Il couvre les deux chemins d'ecriture (`fn_audit_log` sur 38 tables,
  `logAudit`) et tout chemin futur ; l'action observee n'est jamais bloquee, seule la trace l'est.
  L'historique de l'editeur (`support_interventions`) n'est pas touche.
- Migration `add-journal-sans-editeur.sql` : sauvegarde locale prise avant (2026-10-16_15h19), 48 traces
  supprimees (28 ECOLE BILAL, 20 demonstration).
- **Controle 10** (`supabase/controles/10-journal-sans-editeur.sql`) : vu ROUGE avant (admin et
  super_admin : 2 traces chacun, 53 traces restantes), VERT apres, en transaction annulee puis en reel —
  direction toujours tracee, admin et super_admin 0 trace, action effectuee dans les trois cas.
- La tache « verifier que le journal attribue les actions de support au super_admin » est sans objet.
- **Remplissage des classes** (demande utilisateur) : a cote du nom, le titulaire actif (Civilite NOM
  Prenom) et la seance (« Samedi 09:00-12:00 »), tronques avec infobulle. La seance sort de
  `classInfo.ts` (`seanceDeClasse`, reutilisee par `classInfoWithTeacher`) : un seul format.

#### 16 octobre 2026 — Ecole de demonstration : acces prospect

- **Demande utilisateur** : depuis la console, mettre l'adresse d'un prospect sur un compte de la
  demonstration pour lui donner un acces temporaire. Icone « Ouvrir un acces prospect » (adresse + mot de
  passe propre au compte, affiche une fois), repere « Prospect », bouton « Retablir ». Ecole marquee
  `est_demo` seulement ; une vraie ecole gere ses comptes elle-meme.
- **Trois precautions** : la 2FA du compte est RETIREE (enrolee sur le telephone de l'editeur, elle
  bloquerait le prospect, a qui l'application fait enroler la sienne) ; mot de passe PROPRE (le commun
  ouvre les six autres comptes) ; sessions COUPEES au retablissement — l'API d'auth ne ferme que les
  sessions de l'appelant, d'ou `demo_couper_sessions` (migration `add-demo-couper-sessions.sql`,
  service-role ET compte d'une ecole demo seulement ; controle 11 : rouge avant, vert apres).
- **Identite de demonstration** : la remise a zero retrouvait les comptes PAR ADRESSE ; la cle
  (`enseignant1`...) est rangee dans `app_metadata.demo_compte` (l'API FUSIONNE : role et
  etablissement_id conserves, verifie). « Reinitialiser » retablit d'abord tous les acces prospects, et
  s'annule si l'un echoue. Le compte de l'editeur en intervention est ignore.
- **Essai reel** sur enseignant3 (demonstration) : adresse et mot de passe du prospect poses, connexion
  du prospect, mot de passe commun refuse, coupure : jeton de rafraichissement refuse ET jeton d'acces
  refuse par le serveur (`getUser`), retablissement, connexion d'origine retrouvee, adresse du prospect
  refusee. Le compte est revenu a son etat d'origine (plus la cle `demo_compte`).
- **Effet de bord du 16/10 corrige** : la confirmation « Desactiver ce compte » de la console annoncait
  une trace au journal de l'ecole, qui n'existe plus pour l'editeur.

#### 17 octobre 2026 — Tableau de bord : lot Comptable, correction Direction

- **Enseignant verifie a l'ecran** par l'utilisateur. Correctif : « Faire l'appel » et « Cahier de texte »
  de la carte Prochaine seance ouvrent la classe de la seance (`?class=`), la feuille d'appel lit ce
  parametre, un cours adultes mene a `/dashboard/absences/adultes`.
- **Maquettes** Comptable, Responsable pedagogique, Secretaire ajoutees au canevas « Tableau de bord
  BILAL EDUCATION ». Exigence utilisateur pour ces trois ecrans : **tenir sur une page sans barre de
  defilement** (encadres a hauteur fixe, listes qui defilent dans leur encadre).
- **Il n'existe pas d'echeancier previsionnel** : une « echeance » (`fee_installments`) est un paiement
  enregistre, `due_date` = date du paiement, du = paye. Les blocs « echeances a venir / en retard » de la
  maquette sont donc impossibles. **Direction corrigee** : la serie « Echeances prevues » recopiait
  l'encaisse et « Reste du sur les echeances du mois » valait toujours 0 € ; remplaces par l'encaisse seul
  et le reste a percevoir.
- **Comptable** (`lib/dashboard/comptable.ts`, client de session) : tuiles Encaisse annee (taux), Reste a
  percevoir (partiels, sans versement), Encaisse du mois (paiements, ecart au mois precedent), Situation
  financiere de l'annee ; encaissements par mois ; familles par statut (trop percu a rembourser) ;
  familles debitrices (lien vers la fiche Reglements) ; derniers paiements ; moyens de paiement et facture
  par cotisation.
- **Une seule situation financiere** : le cout des heures sort de `financements/page.tsx` vers
  `lib/financements/cout-heures.ts`, partage avec le tableau de bord (meme formule : encaisse + autres
  revenus - depenses - cout des heures). Histogramme et repartition des familles partages entre Direction
  et Comptable (`components/dashboard/finances-tdb.tsx`), couleur liee au moyen de paiement.

#### 17 octobre 2026 — Tableau de bord : lot Responsable pedagogique

- **Comptable et correction Direction verifies a l'ecran** par l'utilisateur. Plus de serveur local : les
  essais se font sur le site deploye.
- **Responsable pedagogique** (`lib/dashboard/pedagogie.ts`, client de session ; la RLS lui ouvre notes,
  absences, bulletins, cahier de texte, EDT et temps de presence, verifie dans `pg_policies`) : tuiles Notes
  de la periode (evaluations notees / total), Bulletins de la periode (archives / effectif, part des
  appreciations redigees), Assiduite du mois, Aujourd'hui ; Journee en cours avec l'etat du cahier de texte
  de chaque seance ; Avancement par classe (titulaire, evaluations notees, moyenne /20) ; A traiter ;
  Eleves a suivre (3 absences et plus, moyenne sous 8) ; Evaluations des 14 jours ; Equipe sur 7 jours.
- **Ecart a la maquette, pour tenir sans barre de defilement** : deux rangees de trois encadres au lieu de
  trois rangees ; « Cahier de texte · dernieres seances » retire (l'etat du cahier est porte par la journee
  et par A traiter).
- **Absences d'enseignant** : `seancesSousAbsence` (`seances.ts`, teste) croise le temps de presence et
  l'EDT : « a remplacer » si l'enseignant qui doit assurer la seance est absent, « remplacement assure » si
  le titulaire absent a un remplacant designe (exception de seance). Jours fermes et seances annulees exclus.
- **Sources uniques** : moyenne /20 extraite dans `lib/dashboard/notes.ts` (testee), partagee avec
  l'Enseignant ; ligne de seance (`LigneSeance`, `STATUT_SEANCE`) deplacee dans `tdb.tsx`, partagee avec la
  Direction.

#### 17 octobre 2026 — Tableau de bord : avancement de la saisie des notes

- **Signale par l'utilisateur** : la tuile « Notes · Trimestre 1 » (12 / 12 evaluations notees) ne se lisait
  pas. Une evaluation y comptait comme notee des QU'UNE note etait saisie : une classe de 20 eleves avec 3
  notes affichait le meme 12 / 12.
- **Nouveau calcul** `avancementSaisie` (`lib/dashboard/notes.ts`, teste) : une note est ATTENDUE par
  apprenant inscrit (eleve ou adulte) et par evaluation PASSEE ; un absent a l'evaluation compte comme
  saisi ; la note d'un apprenant parti ne compte pas. Rend le taux (notes saisies / attendues), les
  evaluations incompletes, passees sans note, a venir. `null` sans note attendue, jamais un 100 % invente.
- **Responsable pedagogique** : tuile « Saisie des notes · periode » (taux, evaluations, incompletes),
  avancement par classe en notes saisies / attendues (barre pleine seulement a 100 %), ligne A traiter
  « Evaluations aux notes incompletes ».
- **Enseignant** (demande utilisateur, une ou plusieurs classes) : le compteur « Evaluations sans note »
  devient « Saisie des notes · periode » (taux sur ses classes, evaluations a completer) ; « Mes classes »
  gagne la colonne « notes saisies ».
- **Correctif (signale par l'utilisateur)** : les evaluations DIAGNOSTIC (appreciation dans `comment`, sans
  note) etaient comptees comme non saisies. `avancementSaisie` applique desormais la regle de l'ecran
  Saisie des notes : est saisi une note, une appreciation non vide ou « absent ». Test ajoute. La moyenne
  /20 n'est pas touchee (une evaluation diagnostic n'a pas de bareme).

#### 17 octobre 2026 — Tableau de bord : lot Secretaire (dernier role)

- **Il n'existe pas d'« appel fait » en base** : la feuille d'appel n'ecrit que des absences ; un appel ou
  tout le monde est present n'ecrit rien, et l'etat « valide » ne vit que dans le navigateur. La tuile et
  l'encadre « Appels du jour » de la maquette sont remplaces (decision utilisateur) par « Absents
  aujourd'hui » et par la journee en cours avec les absents SAISIS par seance.
- **Secretaire** (`lib/dashboard/secretaire.ts`, client de session ; droits verifies dans `pg_policies`) :
  tuiles Apprenants (eleves, adultes, foyers, inscrits du mois), Sans classe (eleves actifs sans
  inscription active dans une classe de l'annee), Absences 30 jours sans justificatif, Absents
  aujourd'hui ; journee en cours ; A traiter (sans classe, absences sans justificatif, fiches
  incompletes, enseignants actifs sans compte de connexion) ; derniers inscrits (eleves et adultes) ;
  remplissage des classes ; absents du jour (justifie, retard, nombre d'absences de la periode).
- **Remplissage des classes** sorti de la Direction vers `tdb.tsx` (`RemplissageClasses`), partage.
- **Faille signalee, non traitee** : `document_type_configs` n'a que des policies d'ECOLE, sans role ;
  tout compte de l'ecole peut modifier ou supprimer les documents requis. Migration a faire (ecriture
  reservee a admin / direction).

#### 18 octobre 2026 — Documents requis : ecriture reservee a admin / direction

- **Tableau de bord Secretaire verifie a l'ecran** par l'utilisateur : la refonte des 5 roles est terminee.
- **Faille prouvee avant correction** : le controle 12 (`supabase/controles/12-documents-requis-roles.sql`),
  joue sur les policies d'origine, sort 5 KO. Secretaire, comptable, resp. pedagogique, enseignant et
  parent creaient, modifiaient et supprimaient les documents requis (les policies ne portaient que l'ecole).
- **Migration** `restrict-document-type-configs.sql` : lecture inchangee (l'ecole, `current_etablissement_id()`
  au lieu de la sous-requete `profiles`) ; creation, modification, suppression = l'ecole ET admin /
  direction (l'editeur en intervention passe par `get_user_role()` = `admin`). Controle 12 vert en
  transaction annulee (0 KO, l'autre ecole ne lit ni n'ecrit rien).
- **Page Parametres > Etablissement** : elle n'avait aucune garde serveur (seule la sidebar la masquait) ;
  redirection vers `/dashboard` hors admin / direction, comme le Journal d'activite.
- Migration jouee par l'utilisateur avant le push du code, sans risque ici : le seul ecran qui ecrit
  (Parametres > Etablissement) est deja reserve a admin / direction, qui gardent leurs droits. Controle 12
  vert en production, depot et registre concordent.

#### 18 octobre 2026 — Ordre des gabarits : cloisonnement par ecole et par classe

- **Plus grave que signale** : l'unique policy de `evaluation_order_config` (FOR ALL) ne portait que le
  role. Le controle 13 (`supabase/controles/13-ordre-gabarits-cloisonnement.sql`), joue sur la policy
  d'origine, sort 7 KO : admin, direction, resp. pedagogique et enseignant d'UNE ecole lisaient et
  reecrivaient l'ordre des gabarits de TOUTES les ecoles ; l'enseignant, de toutes les classes.
- **Secretaire oubliee** : elle a acces aux Gabarits et ecrit `evaluations`, mais etait absente de la
  policy. L'enregistrement d'un gabarit echouait a l'etape de l'ordre (`verifierEcriture`), et l'ordre
  defini etait ignore dans sa Saisie des notes et ses bulletins.
- **Migration** `fix-evaluation-order-config-rls.sql` : la table n'a pas d'`etablissement_id`, l'ecole est
  celle de la classe (`EXISTS` sur `classes`). Regle alignee sur `evaluations` : admin, direction, resp.
  pedagogique, secretaire sur les classes de l'ecole ; enseignant sur ses classes (`teaches_class`).
  Controle 13 vert en transaction annulee (0 KO). Table vide en production : aucune donnee a reprendre.
- Aucun changement de code : les ecrans lisent et ecrivent deja par classe.

#### 18 octobre 2026 — Storage : anciennes policies ouvertes supprimees

- **Trouve en preparant l'abonnement expire** : des policies d'origine restaient a cote des policies
  strictes, et les policies s'additionnent. Bulletins : « Bulletins publics en lecture » = lecture par
  TOUT LE MONDE, anonyme compris, toutes ecoles (`secure-bulletins-bucket.sql` du 25/07 avait pose
  `bulletins_pdf_*` sans retirer les anciennes) ; depot / remplacement / suppression sans role.
  Justificatifs de depenses : `expenses_read` (lecture publique), depot et suppression par tout compte
  connecte. Logos : depot, remplacement, suppression par tout compte connecte de n'importe quelle ecole.
  Photos d'eleves : bucket public, ouvert a tout compte connecte, utilise par aucun code.
- **Aucune fuite** : `bulletins`, `documents-expenses` et `student-photos` etaient vides (verifie en base,
  et lecture anonyme mesuree a 0).
- **Migration** `secure-storage-anciennes-policies.sql` : 14 anciennes policies retirees ; logos ecrits
  par admin / direction dans le dossier de leur ecole (lecture publique gardee) ; `rooms` et `materials`
  reecrites sur `get_user_role()` / `current_etablissement_id()` (memes droits, l'editeur en intervention
  y redevient admin). Aucun changement de code.
- **Controle 14** (`supabase/controles/14-storage-cloisonnement.sql`, lecture de `pg_policies`, aucune
  ecriture dans `storage.objects`) : KO pour toute policy Storage sans l'ecole (hors lecture publique des
  logos), toute policy `bulletins` sans role, tout `profiles.role` dans rooms / materials. 19 KO avant,
  0 KO en transaction annulee.
- **Signale, non traite** : `student-documents`, `teacher-documents`, `absence-justificatifs`,
  `warning-attachments` sont cloisonnes par ecole mais sans role ; les notes medicales y sont lisibles
  par tout compte de l'ecole. A aligner sur la matrice des tables correspondantes.

#### 18 octobre 2026 — Storage : documents et justificatifs aux droits des tables

- **Faille** : `student-documents`, `warning-attachments`, `teacher-documents`, `absence-justificatifs`
  n'etaient cloisonnes que par ecole. Controle 15 rouge (8 KO) : comptable et parent lisaient les
  documents des eleves (notes medicales), les pieces des avertissements, les documents des enseignants et
  tous les justificatifs ; l'enseignant deposait partout ; personne ne pouvait REMPLACER un fichier (pas de
  policy UPDATE : l'`upsert` d'un justificatif ne pouvait pas ecraser l'ancien).
- **Regle (decision utilisateur)** : chaque bucket reprend les droits de la table qui reference ses
  fichiers, qui voit la ligne voit le fichier. Documents d'eleve et pieces d'avertissement : lecture
  admin, direction, resp. pedago, secretaire + enseignant pour ses eleves (`teaches_student` sur l'eleve du
  chemin, converti en uuid seulement s'il en a la forme) ; ecriture sans l'enseignant. Documents
  d'enseignant : admin, direction, secretaire. Justificatifs : les 4 roles de gestion + l'enseignant si
  l'absence du chemin lui est visible (RLS de `absences` / `adult_absences`, bornee a ses classes).
- **Table `student_warning_attachments`** : meme trou (ecole sans role). Lecture = avertissement visible
  sous la RLS de `student_warnings` ; ecriture = les 4 roles de gestion.
- **Migration** `secure-storage-documents-roles.sql` ; **controle 15** (`15-documents-roles.sql`, objets
  Storage poses en lignes seulement, transaction annulee ; pas de DELETE, interdit en SQL par
  `storage.protect_delete`, les policies DELETE portent la condition des UPDATE) : 0 KO apres migration,
  controle 14 toujours a 0 KO.
- **URL signees a 60 s** (convention) au lieu de 1 h : documents d'eleve, documents d'enseignant, pieces
  d'avertissement. Restent a 1 h, signalees : pieces jointes des Communications et des Notifications.

#### 18 octobre 2026 — Pieces jointes des messages : URL signee au clic

- **Avant** : Communications et Notifications (fiche d'un message) signaient les pieces jointes AU RENDU
  de la page serveur, pour 1 h, et posaient l'URL dans le lien. Une URL signee ne demande aucune
  connexion : pendant une heure, le lien copie, transfere ou reste dans l'historique ouvrait le fichier.
- **Apres** : `ouvrirPieceJointe` (`lib/communications/piece-jointe.ts`, source unique des deux ecrans)
  signe AU CLIC pour 60 s ; onglet ouvert avant l'await (popup), puis redirige. La page ne transmet plus
  que le chemin. Echec de signature : la piece passe « indisponible » (grisee dans Notifications).
  Droits inchanges (`comm_pj_select`, verifie a la signature), aucune migration.
- Toutes les URL signees de `src/` sont a 60 s, sauf l'export ZIP du depart d'une ecole (console editeur,
  10 min, gros fichier telecharge par l'editeur seul).

#### 18 octobre 2026 — Abonnement expire : la base coupe aussi

- **Avant** : le middleware redirigeait les pages d'une ecole expiree ou inactive, mais son jeton gardait
  la lecture et l'ecriture de toutes ses donnees par l'API REST.
- **Levier unique** : `current_etablissement_id()` rend NULL quand l'ecole de l'appelant est inactive ou
  expiree, avec la regle de `lib/tenant/abonnement.ts` en SQL (jours de Paris compares, jour d'echeance
  inclus). 146 policies, Storage compris, et les RPC qui la lisent sont coupees d'un coup. Decisions
  utilisateur : coupure TOTALE, lecture comprise (l'export ZIP de la console reste) ; l'editeur en
  intervention garde l'acces. Le profil propre (`id = auth.uid()`) reste lisible ; le middleware lit l'ecole
  en service-role et `/abonnement-expire` ne lit rien : connexion et redirection intactes. Aucun surcout
  mesurable au volume actuel (1 a 11 ms avant comme apres).
- **Hors levier, reecrit a droits egaux** : cahier de texte (`homework`, `class_journal`,
  `homework_status`, `adult_homework_status`) et `notifications`, sur `profiles` ou sans ecole (regles
  enseignant et parent). Effet de bord voulu : l'editeur en intervention ne voyait pas le cahier de texte
  (policies sur `profiles.role = 'admin'`), il le voit. `etablissements_update` sur `get_user_role()`.
- **Deux RPC sans ecole, corrigees** : `set_teacher_profile_active` (une direction desactivait le compte
  d'un enseignant d'une AUTRE ecole) et `get_verified_totp_user_ids` (comptes 2FA de toutes les ecoles).
- **Controle 16** (`16-abonnement-expire.sql`) : ecoles echue hier, echue aujourd'hui, sans echeance,
  inactive. 9 KO avant (dont les deux RPC, prouvees apres correction d'un faux vert du controle : l'id de
  l'enseignant etait lu sous la RLS de l'appelant), 0 KO apres. Controles 01 a 15 rejoues avec la
  migration : resultats identiques.
- **Signale (lot 2)** : `audit_logs_insert` en `WITH CHECK (true)` ; `migrations_appliquees` ecrit par
  l'admin de toute ecole ; cache 1 h de l'abonnement dans le middleware ; `notifications_select_staff`
  ouvert a tout compte de l'ecole, parent compris (garde a droits egaux ici).

#### 18 octobre 2026 — Securite, lot 2 : journal, registre, notifications, cache

- **Journal d'activite** : `audit_logs_insert` etait en `WITH CHECK (true)`. Controle 17 rouge : tout
  compte ecrivait dans le journal d'une AUTRE ecole et au nom d'un AUTRE compte (un admin, dont les
  propres lignes sont ecartees, pouvait meme en ecrire une au nom de la direction). Desormais : ecole de
  l'appelant ET `user_id = auth.uid()`. `logAudit` et les traces de connexion ecrivent deja ces valeurs ;
  `fn_audit_log` (SECURITY DEFINER) n'est pas soumis a la RLS. Nom et email restent declaratifs.
  Piege du controle : une ligne d'admin est ecartee par `fn_audit_logs_sans_editeur` AVANT la policy,
  sans erreur ; on mesure donc les lignes reellement ecrites, pas l'absence d'erreur.
- **Registre des migrations** (`migrations_appliquees`, commun a toutes les ecoles) : lu par admin /
  direction et ecrit par l'admin de n'importe quelle ecole. Aucun ecran ne le lit : table « serveur
  uniquement » (policies retirees, REVOKE anon / authenticated). psql et `enregistrer_migration` intacts.
- **Notifications des familles** : lisibles par tout compte de l'ecole ; reservees a admin / direction
  (seul usage staff : comptage avant suppression d'un foyer). Le parent garde les siennes.
- **Middleware** : cache de l'etat de l'abonnement 1 h -> 60 s (`src/proxy.ts`). La base coupe deja a
  l'instant ; le cache ne retardait plus que la redirection et le deblocage d'une ecole prolongee.
- Controle 17 : 4 KO avant, 0 KO apres ; controles 10 et 16 inchanges avec la migration.

#### 18 octobre 2026 — Journal d'activite : auteur lu en base

- **Limite restante** apres le lot 2 : `user_name` et `user_email` d'une ligne du journal etaient des textes
  envoyes par le navigateur. Un compte de l'ecole pouvait, par l'API, ecrire a son vrai `user_id` une ligne
  affichant le nom d'un autre. Controle 18 rouge (les deux faux noms conserves).
- **Option 1 retenue** (utilisateur) : declencheur `BEFORE INSERT` `fn_audit_logs_auteur` qui reecrit nom
  et email depuis la fiche `profiles` du `user_id`, au format deja produit par `fn_audit_log` et `logAudit`
  (« NOM Prenom », email du profil). Sans `user_id` ou sans profil, la ligne est laissee telle quelle.
  Aucun changement de code. Option 2 ecartee (toutes les traces manuelles par une fonction serveur) :
  `description` reste libre.
- Controle 18 : 0 KO avec la migration ; controles 10 et 17 inchanges.

#### 18 octobre 2026 — Console : textes d'intervention remis a jour

- **Signale par l'utilisateur** : la modale « Intervenir sur … ? » annoncait une action « au nom de la
  direction » et une inscription au journal d'activite de l'ecole. Faux depuis le 16/10 : l'editeur agit en
  `admin` (`get_user_role()`) et n'est jamais trace au journal d'une ecole ; ses interventions vont a
  `support_interventions`. Seule la duree (1 h, `INTERVENTION_MAX_HEURES`) etait juste.
- Corriges : la modale d'intervention, la modale d'activation / desactivation d'un compte de la fiche ecole
  (« au nom de la direction » -> « consignee dans l'historique de la console »), un commentaire de la page de
  connexion de la console, et CLAUDE.md (expiration 4 h -> 1 h).

#### 18 octobre 2026 — Refonte : turquoise -> vert de marque, socle et page Classes

- **Decisions utilisateur** : trois jetons derives du vert de marque (`--brand-tint` 8 %, `--brand-line`
  30 %, `--brand-focus` 50 % ; en sombre, melanges de l'accent a 12 / 35 / 55 %) ; les ETATS (actif, solde,
  present, valide) passent aussi au vert de marque, le turquoise disparait. Ordre : socle partage, puis une
  page a la fois dans l'ordre de la sidebar, verifiee a l'ecran avant la suivante.
- **Pourquoi des jetons** : Tailwind 3 n'emet aucune classe pour une opacite sur une couleur en variable
  (`ring-[var(--x)]/50`). Les melanges avec du transparent se posent sur n'importe quelle surface.
- **Socle** (`ui/`, `layout/`) : champs (focus, libelle flottant), cases et switches, telephone, OTP, mot de
  passe, editeur riche, modale, variante `primary` de `FloatButton`, garde d'onglet unique. Sur la sidebar
  et la zone de marque du header (fond vert), le halo de focus est l'accent clair : le vert y serait
  invisible.
- **Classes** : liste (lien, action de ligne) et fiche (liens, remplacements, ligne active, pastille de
  creneaux, bouton de confirmation) ; intitules des trois encadres de la fiche en degrade (`.encadre-titre`,
  `[--encadre-pad:1rem]` sur les cartes p-4). Le compteur « au total » reste une carte (pas un filtre).
- Classes verifiees dans le CSS compile (`next build`), variantes sombres comprises.

#### 18 octobre 2026 — Filtres de liste : cartes et pilules -> switch

- **Regle utilisateur** (toutes les pages) : une carte qui sert aussi de filtre devient le switch segmente
  `FiltreSwitch`, comme sur Apprenants ; les rangees de boutons-pilules de filtre aussi (un seul motif).
  Une carte purement informative reste une carte.
- **Classes** : la carte « N au total » (simple compteur) devient un vrai filtre « au total · enfants ·
  adultes » (type lu sur la cotisation, `is_adult` ; compteur adultes en violet, couleur de categorie),
  memorise avec la recherche (`useFiltresMemorises`).
- **Financements > Reglements** : les cartes de statut du bandeau ET la rangee de pilules qui les doublait
  au-dessus de la liste des familles deviennent UN switch (toutes · en attente · partiels · soldes ·
  trop percu avec son montant, s'il en existe). Les montants (facture, encaisse, reste) restent en cartes.
  La liste des familles, dimensionnee par les pilules (`w-fit`), passe en largeur fixe `w-80`.
- **Messages envoyes** et **Support** : pilules de ciblage / de nature -> switch, avec le nombre de messages
  ou de demandes par segment.

#### 20 octobre 2026 — Retouches : switch des classes, montants des reglements

- **Classes** : le segment « adultes » du switch perd sa couleur (demande utilisateur).
- **Reglements** : les trois montants (facture, encaisse, reste a encaisser) passent a DROITE des
  onglets, sur une ligne (libelle + montant) pour tenir dans leur hauteur. `ReglementsShell` fournit
  l'emplacement, `FinancementsClient` (qui calcule les montants) y rend ses cartes par portail ; vide sur
  l'onglet des impayes anterieurs. Le switch de statut passe au-dessus de la liste des foyers ; la colonne
  prend sa largeur (`w-fit`), la liste remplit la hauteur.
- **Signale par l'utilisateur** : dans le detail d'un foyer, la rangee des totaux (« Total du »…) collait aux
  encadres du dessus (aucune marge) ; `mt-3`, l'ecart des colonnes.
- **Encadres du detail d'un foyer en `card p-0`** (Recapitulatif famille, Communication comptable,
  historique, Paiements) : la classe `card` seule ajoutait 24 px de marge interieure, un cadre blanc autour
  du bandeau de titre et du tableau (regle : tableau = `card p-0`).
- **Reductions & Avoirs retrouve son propre encadre** (demande utilisateur), sous Paiements : il avait ete
  fusionne dans la carte Paiements le 16/07 (`c315af0`, refonte en plan de travail).

#### 20 octobre 2026 — Fiche apprenant, onglet Discipline refait

- **Demande utilisateur** : onglet « pas tres esthetique et non conforme a la charte », sans rappel
  « Annee scolaire … » (la fiche ne montre que l'annee en cours).
- **Avant** : quatre paves pastel (`bg-*-50`, violet pour un etat), cartes `card` seules (cadre blanc de
  24 px) avec bandeau gris et icone, vert Tailwind / bleu / turquoise hors charte, formulaire d'ajout deplie
  dans la carte, suppression « Supprimer ? Oui Non » en ligne, icone sur « Ajouter un fichier »,
  « 2 enreg. ».
- **Apres** : deux encadres cote a cote (`xl`), bandeau `.encadre-titre`. Absences et retards : les
  compteurs deviennent le switch de filtre (au total · absences · non justifiees · retards), tableau aux
  classes de liste, pastilles d'etat de la charte (`Puce` du tableau de bord : absence rouge, retard ambre,
  justifie oui vert de marque / non rouge). Avertissements : nombre dans le titre, « Ajouter » ouvre une
  modale de saisie (`FormModal`), suppression par `ConfirmModal`, gravites en pastilles (punition ambre,
  prevention ardoise au lieu du bleu, conservatoire orange, sanction rouge), pieces jointes au vert de marque.
- **Bug de date corrige** : `new Date('AAAA-MM-JJ')` (UTC) a l'affichage et `toISOString()` pour la date
  par defaut pouvaient decaler d'un jour ; decoupage de la chaine et `jourParis`.
- **Onglets Scolarite, Documents et Historique** (demande utilisateur, meme passe) :
  - **Scolarite** : bandeau `.encadre-titre` par inscription (annee + pastille de statut : actif vert de
    marque, termine ardoise, retire rouge, au lieu du vert / bleu / rouge Tailwind) ; « avertissements » en
    toutes lettres ; « Affecte le » sans decalage d'un jour. `PeriodeCell` (partage avec la scolarite adulte
    de la fiche parent) : en-tete teinte au vert de marque, moyenne >= 14 et bouton du bulletin au vert de
    marque.
  - **Documents** : quatre encadres a bandeau, « Ajouter » mini ; completude au vert de marque une fois
    complete ; pastilles Requis / expiration (vert de marque, Bientot ambre, Expire rouge) ; ajout en modale
    (type demarrant vide, bouton « Choisir un fichier » au lieu du champ fichier natif turquoise) ;
    suppression par `ConfirmModal` ; actions Apercu / Telecharger / Supprimer TOUJOURS visibles (au survol
    seulement, introuvables au clavier et sur tablette) ; apercu portalise, Echap et croix standard ; emojis
    de categories (inutilises) retires ; dates d'expiration sans decalage.
  - **Historique** : bandeau par annee (classe a droite), situation financiere en pastille de la charte,
    « justifiees / non justifiees » en toutes lettres, liens des bulletins au vert de marque.
- **Modales de synchronisation** (Statuts des apprenants, Cours adultes des parents) : les icones
  ToggleRight / ToggleLeft de « tout actif / tout inactif » (« tout inscrire / tout desinscrire ») deviennent
  deux boutons texte `secondary` mini (choix utilisateur) ; l'exception (affectes, verrouilles) reste en
  infobulle. Modale des apprenants passee au vert de marque (interrupteurs, compteur, pastilles de classe).

#### 20 octobre 2026 — Listes Apprenants et Parents harmonisees

- **Signale par l'utilisateur** : les deux listes differaient hors des colonnes affichees.
- **Barres** : les boutons « Mettre a jour les statuts » / « Cours adultes en lot » et « Ajouter » etaient
  codes a la main, differemment (marges, bordure, ombre, halo) ; ils passent par `FloatButton`
  (`secondary`, `submit` avec `href`), « Limite atteinte » en `submit` desactive.
- **Lignes** : survol `warm-100` des deux cotes (les parents etaient en `warm-50`) ; icones d'attributs,
  halos et pastilles de statut au vert de marque. Pas d'avatar cote parents (choix utilisateur) ; la barre
  des actifs reste propre aux apprenants (un foyer n'a pas de statut).
- **Parents, bouton « Enfants »** (texte + deux icones, contraire a la charte) : option A retenue, la
  sous-ligne est gardee, le bouton devient un lien texte « Voir les enfants (N) » / « Voir l'enfant ». Le
  nombre d'enfants par foyer est calcule par la page (`enfantsParFoyer`, remplace le `Set`).

#### 20 octobre 2026 — Fiche parent, onglet Scolarite adulte

- Meme modele que la Scolarite et l'Historique de l'apprenant : bandeau `.encadre-titre` par annee (statut
  Actif vert de marque / Retire rouge en pastille au lieu du vert / rouge Tailwind), ligne dessous avec le
  tuteur (« NOM Prenom » + pastille neutre « Tuteur N », composant local `Tuteur`) et la classe,
  « Affecte le » sans decalage d'un jour. Annees archivees : situation financiere en pastille, Percu en
  encre, bulletins au vert de marque. Encadre « Aucune affectation a un cours adultes » a bandeau.

#### 20 octobre 2026 — Retrait d'une classe bloque par des notes effacees

- **Signale par l'utilisateur** : CHEN Hao (demonstration) restait impossible a retirer du CE1 (« 3 notes
  sur 3 evaluations ») apres effacement de ses notes.
- **Cause** : la Saisie des notes enregistrait une note effacee en `upsert` ; la ligne restait, VIDE
  (score, commentaire NULL, `is_absent` false). Le diagnostic de l'ecran (`affectation/actions.ts`) et les
  declencheurs `fn_block_student_unenroll` / `fn_block_adult_unenroll` comptaient les LIGNES.
- **Correctif** : (1) la Saisie des notes SUPPRIME une saisie ramenee a vide (eleves et adultes) au lieu de
  l'enregistrer ; (2) diagnostic et declencheurs ne bloquent que sur une NOTE REELLE (note, appreciation non
  vide ou absent), regle de `avancementSaisie` ; (3) migration `fix-retrait-notes-vides.sql` : fonctions
  reecrites a l'identique hors ce critere, et nettoyage des lignes vides (3, toutes de CHEN Hao ; 0 adulte).
- **Controle 19** (`19-retrait-notes-vides.sql`) : eleve note vide / note / appreciation / absent, adulte
  note vide / note ; 2 KO avant (les deux « note vide » refusees), 0 KO apres.

#### 20 octobre 2026 — Affectations (apprenants et adultes) aux couleurs de la charte

- **Avatars** du vivier et de la classe : CARRES, fond neutre, sans liseré de genre bleu / rose (charte du
  15/10, comme la liste Apprenants). Adultes : pastille « M / F » bleue / rose retiree.
- **Panneau de gauche** : bandeau « Eleves disponibles » / « Participants disponibles » ; la case a cocher
  « Non affectes » (turquoise) et le compteur du titre deviennent le switch « actifs · non affectes »
  (« inscrits · non affectes » pour les adultes), regle des cartes-filtres.
- **Panneau de droite** : bandeau au nom de la classe, pastille « Complet » de la charte, rechargement.
- **Vert de marque** : pastille « N / max eleves » (rouge si pleine), survol des cartes, icones « i »,
  page active de la pagination. Fleches de pagination avec nom accessible et halo de focus.
- **Signale par l'utilisateur** : une barre de defilement reapparaissait dans le vivier malgre la
  pagination (le bandeau et le switch ont pris de la hauteur ; 20 lignes etaient calibrees a la main pour
  un ecran). Nouveau hook `src/hooks/useTailleDePage.ts` : mesure la zone de liste (`flex-1 min-h-0`,
  independante du contenu) et une ligne (`data-ligne`), deduit le nombre de lignes qui tiennent, recalcule
  au redimensionnement (ResizeObserver) ; relance a l'apparition des lignes et au choix de la classe.
  Applique aux vivier apprenants et adultes.
- **Corrige le meme jour (utilisateur)** : la taille mesuree donnait 19 lignes a son ecran, alors que 20 etait
  convenu. Retour a 20 lignes FIXES (hook `useTailleDePage` retire et supprime) ; la hauteur perdue est rendue
  dans les deux panneaux : `gap-3` -> `gap-2`, et plus de marge en double sous le bandeau (`mb-0` sur
  `.encadre-titre`, l'espacement du panneau suffit). Limite assumee : sur un ecran plus petit ou zoome, la
  barre de defilement peut revenir, comme avant la refonte.

#### 20 octobre 2026 — Liste des parents : pastille de statut sans action

- **Demande utilisateur** : dans la sous-ligne « Voir les enfants », la pastille ne rend plus un enfant actif
  ou inactif au clic. Elle reste un INDICATEUR (vert de marque si actif ou affecte, gris si inactif ;
  infobulle « Classe : … », « Actif · non affecte » ou « Inactif »). Le statut se change depuis la fiche de
  l'apprenant ou « Mettre a jour les statuts ». Le lien vers la fiche apprenant est inchange.
  `handleToggleActive`, son etat et ses imports (toast, `erreurEcriture`) sont retires.

#### 20 octobre 2026 — Feuille d'appel (apprenants et adultes) et ses modales

- **Page** : encadre principal en `card p-0` (plus de cadre blanc de 24 px) ; les trois tableaux (par eleve,
  toutes les classes, plus absents) prennent l'en-tete teinte des listes (`liste-entete`) ; ligne depliee,
  liens Voir / Modifier / Justifier et focus au vert de marque ; pastilles de la charte (Absence rouge,
  Retard ambre, Justifie vert de marque) ; icone d'alerte ambre partout (rouge dans une vue, ambre dans
  l'autre) ; suppression d'une absence et retrait d'une justification par `ConfirmModal` au lieu de
  « Confirmer ? Annuler » en ligne ; periodes en switch segmente (`FiltreSwitch`, dont le compteur devient
  optionnel).
- **Modale de saisie** : portalisee dans `<body>` (la page porte `animate-fade-in`), fond et croix des autres
  modales ; « Present » au vert de marque (vignettes, badge, compteur) ; « Present » / « Tous presents »
  accentues ; « + » retire de « Ajouter un commentaire » ; pastilles de la charte.
- **Modale de justification** : reconstruite sur `FormModal` (portail, en-tete et croix standard), type en
  pastille, bouton « Importer un justificatif » en taille mini.

#### 20 octobre 2026 — PDF et fichiers : affichage dans un nouvel onglet

- **Regle utilisateur** : tout bouton, icone ou lien qui pointe vers un PDF l'AFFICHE dans un nouvel onglet,
  sans demander de l'enregistrer.
- **PDF generes** (feuille d'appel vierge, feuille d'une seance, bulletin, tous les bulletins, recap du Temps
  de presence) : `doc.save()` remplace par `lib/pdf/ouvrir.ts`. L'onglet est ouvert AU CLIC
  (`ouvrirOngletPdf`, avant tout `await` : la generation est asynchrone et un `window.open` tardif est
  bloque comme popup), rempli par `afficherPdf` (URL `blob:`, titre = nom du document), referme si la
  generation echoue ; repli sur l'enregistrement si l'ouverture est refusee. « Telecharger le bulletin /
  tous les bulletins » -> « Voir … », icone oeil.
- **Fichiers deposes** : documents de l'apprenant, une seule action « Ouvrir » (apercu en fenetre et
  telechargement retires) ; documents de l'enseignant, bouton « Telecharger » retire. Defaut trouve en
  chemin : l'apercu des documents enseignant, les pieces jointes d'avertissement et les justificatifs
  ouvraient l'onglet APRES l'URL signee (popup bloquable) ; `ouvrirDansOnglet` l'ouvre au clic.
- Exceptions voulues : modele d'import `.xlsx` et export ZIP du depart d'une ecole (telechargements).
- **Feuille d'appel, modale de saisie, encadre « Absences / Retards »** (demande utilisateur) : bandeau
  `.encadre-titre` de la charte ; lignes resserrees (`py-1`) SANS vignette photo ni croix d'effacement (on
  efface un commentaire en vidant le champ) ; etat vide sans icone ; commentaire d'un retard en ambre 700
  (contraste).

#### 20 octobre 2026 — Importation de familles aux couleurs de la charte

- Pastilles d'action et d'apprenant passees aux pastilles de la charte (`Puce` : creer / completer vert de
  marque, mettre a jour ambre, deja enregistre neutre, bloque rouge) ; fond des lignes au vert de marque au
  lieu du turquoise ; cases a cocher, lien « Voir et corriger les coordonnees » et focus des champs au vert
  de marque ; encadres « Fichier a importer » et « Dernier enregistrement » a bandeau ; compte rendu en
  pastilles « Enregistre / Echec » au lieu des icones ; en-tete teinte des listes.
- **Accords reels** au lieu des « (s) » (page, modale de confirmation, toasts) : helper local `nb()`.

#### 20 octobre 2026 — Gabarits des evaluations aux couleurs de la charte

- **Bandeau « Bulletins archives »** : bleu hors charte -> ardoise (`ton-info`), dans les Gabarits ET la Saisie
  des notes (meme situation, meme bandeau).
- Pastilles de type de la charte (`Puce` : notee vert de marque, diagnostique ardoise au lieu du bleu,
  etoilee ambre) ; survols, coche « deja evalue » et boutons au vert de marque ; panneaux « Referentiel des
  cours » et « Evaluations · classe · periode » a bandeau (« Enregistrer le gabarit » en mini dans le
  bandeau) ; periodes en switch segmente ; suppression par `ConfirmModal` (cours + date) au lieu de
  « Supprimer ? Oui Non » en ligne ; actions Modifier / Supprimer toujours visibles (au survol seulement,
  introuvables sur tablette).

#### 20 octobre 2026 — Archivage des bulletins refuse : PDF trop lourd

- **Signale par l'utilisateur** : « The object exceeded the maximum allowed size » en archivant (CP, ecole de
  demonstration). Le bucket `bulletins` est limite a 1 Mo par fichier.
- **Cause mesuree** (PDF de test genere en Node avec les memes polices et le meme logo) : jsPDF insere une
  image SANS compression par defaut, en pixels bruts. Le logo de demonstration (512 x 512, 75 Ko en PNG)
  portait le bulletin a **1 119 Ko**. Le logo d'ECOLE BILAL, plus leger, passait sous la limite.
- **Correctif** dans tous les PDF (bulletins, feuilles d'appel, attestation, temps de presence) :
  `addImage(..., 'FAST')` et `new jsPDF({ ..., compress: true })`, compression sans perte. Mesure :
  216 Ko avec l'image compressee, **165 Ko** avec le document compresse. Limite du bucket inchangee.
- **Gabarits, periode archivee** (demande utilisateur) : toutes les actions sont GRISEES des que les bulletins
  sont archives (monter / descendre evaluation, module, UE ; modifier ; supprimer), infobulle « Bulletins
  archives : modification impossible ». `disabled:pointer-events-none` pour que l'infobulle (ecoutee sur le
  `span` parent) s'ouvre encore sur un bouton desactive. La base refusait deja (`fn_guard_periode_archivee`).


#### 21 octobre 2026 — Refonte : Saisie des notes

- **Inspection puis go de l'utilisateur** (14 points). Periodes en `FiltreSwitch` ; encadres « Gabarit » et
  saisie a bandeau `encadre-titre` (cours, moyenne, « Saisie complete » en `Puce`) ; pastilles de type
  alignees sur Gabarits (`info` / `ok` / `attente`, le bleu « diagnostique » etait hors charte) ; arbre,
  survol et compteurs au vert de marque ; en-tete du tableau en `liste-entete`.
- **Champs verrouilles** (absent, bulletins archives) : fond `--champ-verrou` + `text-warm-400` au lieu de
  `opacity-30`, qui rendait la case presque invisible.
- **Contraste** : `amber-500/600` et `red-500` en texte passes en `-700`.
- **Supprimer toutes les notes** : icone `Trash2` (la fleche de retour suggerait une remise a zero, le
  bouton fait un DELETE definitif), survol rouge.
- **Socle (choix utilisateur)** : le focus de `.input` (`globals.css`) passe du turquoise au vert de marque
  (`--brand-surface` + halo `--brand-focus`, accent en sombre). Touche toutes les pages qui l'utilisent
  encore ; l'ombre en dur `rgba(24,170,153,…)` est supprimee.

#### 21 octobre 2026 — Refonte : Bulletins

- **Inspection puis go de l'utilisateur** (13 points). Periodes en `FiltreSwitch` ; actions « Voir tous les
  bulletins » et « Archiver / Desarchiver » regroupees a droite de la barre ; bandeau d'archivage `ton-info`
  avec cadenas, meme forme que Gabarits et Saisie des notes (le bleu etait hors charte).
- **Liste** : `card p-0` + `.liste`, en-tete collant `liste-entete`, `list-th` / `list-td`, sans zebrage ;
  hauteur bornee (seule la liste defile). Completion et actions de ligne au vert de marque, absences et
  erreurs en `red-700`, `·` pour une valeur absente.
- **Etats vides** en `.card` d'une phrase (plus d'icone ni de texte d'aide).
- **Appreciation en ligne** : `FloatButton` mini « Enregistrer » / « Annuler » au lieu des boutons faits main
  (« OK » turquoise) ; « Ajouter » sans icone.

#### 21 octobre 2026 — Survol unique des lignes de liste

- **Demande utilisateur** : le meme survol sur toutes les listes, celui de la liste Apprenants
  (`hover:bg-warm-100`, remappe sur `--surface-sunken` par le pont sombre). Il y en avait 6 variantes
  (`warm-50`, `warm-50/40`, `/50`, `/60`, `warm-100/60`, `--brand-tint`).
- **Aligne** : ~30 lignes dans 22 fichiers (ecole et console editeur). Lignes inactives d'Enseignants et
  d'Utilisateurs en `bg-warm-50` + meme survol, comme les eleves inactifs.
- **Ajoute** aux lignes de donnees qui n'en avaient pas (recapitulatif de l'appel, foyer et echeances des
  Reglements, historique des cotisations, discipline, modales de synchronisation, devoir, interventions et
  facturation de la console…). Pas de survol sur les lignes de total, d'intertitre ou de message vide.
- **Gardes** : fonds d'ETAT avec leur propre survol (PAI rouge, saisie des notes modifiee ou en conflit,
  creneau actif d'une classe).
- Inventaire fait par un script qui lit chaque `<tr>` du code (`scratchpad/tr.py`, a recreer si besoin).

#### 21 octobre 2026 — Le survol fait partie de `.liste`

- **Demande utilisateur** : le survol doit etre associe aux listes DANS la charte, pas recopie ligne par ligne
  (ce que faisait le commit precedent). Regle dans le bloc `.liste` de `globals.css` :
  `.liste tbody tr:not(.sans-survol):hover`, jeton `--survol-ligne` (warm-100 en clair, `--surface-sunken` en
  sombre). Regle sombre au poids du pont (`:is(#main-content, …)`), sinon le fond remappe d'une ligne inactive
  l'emportait.
- `.sans-survol` : ligne de total, d'intertitre, de message vide, ou fond d'ETAT qui garde son propre survol
  (PAI d'Apprenants, ligne depliee des enfants dans Parents).
- Listes en `.liste` nettoyees (Apprenants, Parents, Classes, Enseignants, Utilisateurs, Bulletins) ; page
  modele en `.liste`. **Tableaux hors `.liste`** : `hover:bg-warm-100` provisoire jusqu'a leur refonte
  (choix 3a de l'utilisateur, le passage en `.liste` change aussi le cadre et l'en-tete).

#### 21 octobre 2026 — Refonte : Emploi du temps

- **Inspection puis go** (18 points). Barre d'outils : vues (Globale / Classe / Enseignant) et Jour / Semaine /
  Mois en `FiltreSwitch` ; Classe et Enseignant en `FloatSelect` (les menus faits main et leur fermeture au
  clic exterieur sont supprimes) ; « Ajouter » en `FloatButton` (ombres en dur retirees) ; icones de
  navigation avec focus visible, « Revenir » au vert de marque.
- **Grille, mois, creneaux** : ambre / orange / rouge de texte en `-700` ; pastille du jour du mois en
  `amber-700` (blanc sur `amber-500` = 2:1) ; presence validee au vert de marque ; focus `--brand-focus` ;
  zone de depot en `--brand-tint`. Couleurs de CATEGORIE des creneaux inchangees.
- **Menu « … »** porte dans `<body>` avec `role="menu"` : hors du pont sombre, il restait blanc. Le selecteur
  du pont devient `:is(#main-content, [role="dialog"], [role="menu"])` (651 regles, meme specificite).
- **Modale de creneau** en `FormModal` ; Type et Frequence en switch a la creation, valeurs verrouillees
  (`--champ-verrou`) en modification ; rouges en `red-700`.
- Hors perimetre : apercu du glisser-deposer (couleurs en dur), inactif en V1 (`isDndActive = false`).

#### 21 octobre 2026 — EDT, vue mois : infobulle des seances du jour

- **Demande utilisateur** : au survol d'un jour qui a des seances, une infobulle les liste toutes, une par
  ligne, triees par heure. La case n'en montre que 3 (puis « +N autres »), tronquees.
- `SeancesDuJour` (`MonthGrid.tsx`) : date en titre, puis `debut-fin · cours (ou type) · classe · NOM Prenom ·
  salle`, pastille de type aux couleurs des capsules (`edt-slot-*`) ; classe omise en vue Classe, enseignant
  en vue Enseignant. Tooltip existant (`max-w-none`, pas au doigt, ouvert au clavier).
- Le `Tooltip` n'enveloppe la zone que si le jour a des seances : un contenu vide affichait une bulle vide.
  `min-w-0` sur la zone, sinon le declencheur `inline-flex` empechait la troncature des capsules.

#### 21 octobre 2026 — Refonte : Cahier de texte

- **Inspection puis go** (13 points). `commun.ts` : tons des types de devoir en `Puce` (Exercice `info`, Lecon
  `ok`, Expose `remplacement`, Autre `neutre` ; le bleu etait hors charte) et aides de date locale, source
  unique pour la page et la modale (la liste des types etait recopiee).
- **Page** : cartes avec survol par bordure `--brand-line` (l'ombre `hover:shadow-md` etait en dur) et focus
  visible ; devoir passe sur fond `bg-warm-50` au lieu de `opacity-60` (contraste) ; Matiere en champ
  verrouille ; etats vides d'une phrase ; accents retablis.
- **4 modales en `FormModal`** : formulaires relies au bouton du pied par `form` ; detail avec Supprimer a
  gauche, Modifier et Fermer a droite (infobulles de grisage gardees) ; champs verrouilles en
  `FloatInput locked` ; suivi d'un devoir en `.liste`, « Vu » ardoise, « Effectue » vert de marque.
- **Dates** : `new Date('AAAA-MM-JJ')` (UTC) remplace par `dateLocale` (`T00:00`) pour l'affichage et le
  calcul de « passe » ; date par defaut d'une seance via la date locale et non `toISOString()`.

#### 21 octobre 2026 — Cahier de texte : alignement des cartes

- **Signale par l'utilisateur** (capture) : la date d'une carte etait plus haute que le titre. Le titre partage
  sa ligne avec des pastilles plus hautes que lui (`items-center`) et descendait, la date restait en haut
  (`items-start`). Carte en `items-baseline` : la date suit la ligne de base du titre. Journal et Devoirs.
- Classe en `Puce` neutre (meme hauteur que la pastille de type) ; matiere masquee quand elle vaut
  « General » (forcee en V1), comme dans la modale de detail.

#### 21 octobre 2026 — Refonte : Classes archivees

- **Inspection puis go** (6 points). Liste en `.liste` (en-tete `liste-entete` collant, survol de la charte),
  hauteur bornee (seule la liste defile) ; focus `--brand-focus` ; etats vides d'une phrase ; plages de dates
  « du JJ/MM/AAAA au JJ/MM/AAAA » (plus de tiret entoure d'espaces) ; liste des eleves de la modale en
  petite `.liste` (Nom, N°).

#### 21 octobre 2026 — Refonte : Notifications

- **Inspection puis go** (points 1 a 10). Filtre Statut en `FiltreSwitch` avec compteurs (le compteur
  au-dessus faisait doublon, retire ; bouton push du parent a droite de la barre) ; non lue = liseré et
  fond de marque ; pastilles de type en `Puce` (Absence `danger`, Retard `orange`, Paiement `ok`, Annonce
  `info`, Devoir `remplacement`, ciblages `neutre` ; bleu / vert / violet hors charte retires) ; cartes au
  survol de marque avec focus visible ; etat vide d'une phrase.
- **Detail** : type et canal en `Puce` (le bleu du canal etait hors charte) ; piece jointe au vert de
  marque, indisponible en `warm-400` au lieu de l'opacite.

#### 21 octobre 2026 — Refonte : Temps de presence

- **Inspection puis go** (points 11 a 25). Mois / Semaine en `FiltreSwitch` ; recapitulatifs en
  `FloatButton` secondaires ; focus `--brand-focus` ; jour selectionne au vert de marque, pastille du jour en
  `amber-700` (marqueur de l'emploi du temps), survol des cases en `warm-100`.
- **Panneau du jour** : « Ajouter » en `FloatButton` (ombres en dur retirees) ; avatar en `--brand-tint` ;
  icones Modifier / Supprimer de 10 a 12 px, zone `p-1`, corbeille rouge au survol.
- **Recapitulatifs** en `FormModal` (Exporter PDF et Fermer au pied) ; tableau en `.liste`, total sans
  survol (`<tfoot>`) ; absences en `red-700` (tableau et cartes mobiles).
- **Modale de saisie** en `FormModal` ; libelles en casse normale (« MEMBRE ÉQUIPE » etc. ecrits en
  majuscules) ; asterisques et erreur en `red-700`. Couleurs des types de presence (categories reglees
  par l'ecole) inchangees.

#### 21 octobre 2026 — Refonte : Communications (Parents, Equipe, Messages envoyes)

- **Inspection puis go** (19 points). **Source unique `tonRole()`** (`lib/auth/role-labels`) : la table de
  couleurs des roles etait recopiee dans Communications Equipe et la liste Utilisateurs (bleu, violet,
  turquoise hors charte). Pastilles `Puce` : admin `danger`, direction `info`, comptable `attente`, resp.
  pedagogique `remplacement`, enseignant `ok`, secretaire `orange`, parent `neutre`. Appliquee aux deux
  ecrans (choix utilisateur) ; le reste du turquoise d'Utilisateurs attend sa page.
- **Parents / Equipe** : modale maison (recopiee dans les deux fichiers) remplacee par `FormModal` ; liste des
  destinataires en `.liste` ; encadres a bandeau `.encadre-titre` (`[--encadre-pad:1rem]` sur les cartes
  p-4) ; « Ajouter un document » en `FloatButton` mini ; ciblages, roles et listes a cocher au vert de
  marque ; Canal en `FiltreSwitch` ; « Sans email » en `amber-700`.
- **Messages envoyes** : liste en `.liste` a hauteur bornee (conteneur de page en `h-full`) ; ciblages en
  `Puce neutre` comme Notifications.
- **Detail** : objet en `<h2>` (pas de `<h1>`) ; statuts en `Puce` ; destinataires en `.liste` sous bandeau,
  ombre en dur de l'en-tete retiree.

#### 21 octobre 2026 — Refonte : Financements (Statistiques, Situation financiere)

- **Graphiques : option A** (choix utilisateur). La palette dataviz validee garde son turquoise `#18aa99` pour
  « Encaisse » : une couleur de SERIE n'est pas un etat d'interface. Seuls les textes et encadres autour passent
  au vert de marque. Infobulle des graphiques en jetons (`--surface-card`, `--card-shadow`, `--card-border`).
- **Statistiques** : intitules d'encadres en `.encadre-titre` (« Repartitions » avait un style a part) ; Encaisse
  et Percu au vert de marque, trop-percu en `red-700` ; Top 10 au survol `warm-100` ; tableau des dossiers en
  `.liste` (en-tete collant, survol de la charte).
- **Situation financiere** : bandeaux des 4 encadres en `.encadre-titre` ; Encaisse et solde positif au vert de
  marque (`--brand-tint`) ; « TOTAL » en casse normale, montants rouges en `red-700` ; actions de ligne de 11 a
  12 px, zone `p-1`, corbeille rouge au survol.
- **Modales Depense / Revenu** : la COPIE LOCALE de `FormModal` est retiree au profit du composant partage ;
  « Choisir un fichier » etait en `.btn-secondary` (classe abandonnee) avec une icone : `FloatButton` mini sans
  icone, qui declenche l'input fichier ; rouges en `red-700`.

#### 21 octobre 2026 — Refonte : Reglements (couleurs et modales)

- **Constat** : la passe des 18-20/10 avait traite la DISPOSITION (montants a droite des onglets, switch,
  encadres du detail), pas les couleurs ni les composants. Restaient 25 turquoise, 18 contrastes faibles,
  5 modales faites main (dont celle de paiement, NON portee dans `<body>`), 7 `card p-0` a en-tete maison.
- **Liste des foyers** : statuts en `Puce` (Solde `ok`, Partiel `orange`, En attente `neutre`, Trop percu
  `danger`) ; foyer actif en `--brand-tint` ; « Sans inscription » en `Puce attente` ; compteurs du switch
  en `-700`.
- **Detail** : nom du foyer en `<h2>` (pas de `<h1>`) ; 5 encadres a bandeau `.encadre-titre` ; tableaux en
  `.liste` (intertitre « Cours adultes » et ligne « Plus aucune inscription » en `.sans-survol`) ; types
  de reduction en `Puce` (bleu et violet hors charte) ; badges Relance / Attestation / echeances en `Puce` ;
  totaux en casse normale (`.stat-label`) ; rouges et orange en `-700` ; texte explicatif retire.
- **Modales** Paiement, Attestation, Relance, Reduction en `FormModal` (formulaire de paiement relie au pied
  par `form`) ; mode de paiement et cases de l'attestation au vert de marque.
- **Impayes anterieurs** : tableau en `.liste`, « Solder » en `size="mini"`, etat vide d'une phrase.
- **Dates** : `fmtDate` ancre `AAAA-MM-JJ` a minuit local ; date par defaut d'une reduction en date locale
  (et non `toISOString()`).

#### 21 octobre 2026 — Statistiques : barre de defilement apres la refonte

- **Signale par l'utilisateur**. Les bandeaux `.encadre-titre` (28 px + 12 px de marge) remplacaient des
  intitules d'une ligne (~16 px + 8 px) : environ 16 px de plus par encadre, deux rangees, et la page
  calibree pour tenir sans defilement debordait. Les zones de trace rendent ces 16 px : anneaux 132 -> 116 px,
  « Facture par activite » `max(134, n x 22)`, « Rythme de collecte » 168 -> 152 px.
- A retenir pour la suite de la refonte : remplacer un intitule par un bandeau AJOUTE de la hauteur. Sur un
  ecran sans defilement, la compenser dans le meme lot.
- **Ce premier correctif n'a RIEN change** (capture de l'utilisateur apres deploiement) : la rangee 2 tire
  sa hauteur de la liste « Top 10 » (10 lignes), pas du graphique, qui s'etire pour la suivre ; et le
  tableau « Dossiers » avait une hauteur FIXE (`max-h-56`) qui depassait le bas de l'ecran. Correctif
  structurel : page en `h-full flex flex-col`, bandeau et graphiques en `shrink-0`, tableau « Dossiers »
  SEUL element elastique (`flex-1 min-h-[120px]`, defilement interne). Hauteurs des graphiques retablies.
  Lecon : sur un ecran sans defilement, un element doit absorber la hauteur restante ; ajuster des pixels
  ne tient que pour une taille d'ecran.

#### 21 octobre 2026 — Refonte : Audits & Passage d'annee

- **Inspection puis go** (11 points). Bandeaux `.encadre-titre` (audits, cloture, closes non archivees) ;
  paragraphe d'introduction des audits retire (texte explicatif), ce qui compense la hauteur du bandeau sur
  cet ecran sans defilement (lecon de Statistiques).
- **Demande utilisateur** : libelle « Annee en cours » retire de l'encadre de l'annee (doublon de la pastille
  « En cours ») ; l'encadre garde l'annee, ses dates et l'etat, sans bandeau.
- Pastilles en `Puce` : Bloquant `danger` / Avertissement `orange` ; compteur `ok` a 0, `orange` sinon,
  `neutre` si a reverifier ; etat de l'annee Purgee `danger`, Close `ok`, En cours `neutre`. Resume sans
  anomalie, « Corriger », conditions remplies et « Archivee le » au vert de marque ; croix et icone en
  `orange-700`. Choix d'epuration en `FiltreSwitch` (enregistre au clic, comme avant).

#### 21 octobre 2026 — Refonte : Parametres et Mon compte (lot unique)

- **Consigne utilisateur** : inspecter toutes les pages Parametres + Mon compte, appliquer les regles deja
  validees, puis commit + push si les controles passent. Les points qui demandent un CHOIX sont listes, non
  appliques.
- **Passage mecanique** (`scratchpad/marque.py`, 22 fichiers dont Classes) : `primary-*` -> jetons de marque
  (texte, fond doux, plein avec texte fonce en sombre, bordure, halo de focus, `accent-`) ; textes
  rouge / ambre / orange `-400` a `-600` -> `-700` (variantes `dark:` intactes). Plus aucun turquoise.
- **Hors charte** : encadres d'information bleus -> `ton-info` (fiche enseignant, types de presence,
  cotisations) ; pastilles en `Puce` : etat du materiel (Neuf `ok`, Bon `info`, Use `attente`, Hors service
  `danger`), actions du journal (Creation `ok`, Modification `info`, Suppression `danger`, Connexion `neutre`,
  Deconnexion `attente`), reduction fratrie (=type `attente`, tous `info`) ; 2FA activee au vert de marque.
- **Tableaux en `.liste`** (annees, types de presence, salles, materiels, aide messagerie, documents et
  assiduite d'un enseignant, cotisations + historique, journal, gabarits d'un cours, creneaux d'une classe) :
  en-tete `liste-entete`, survol de la charte, `.sans-survol` sur intertitres, vides et lignes d'ETAT
  (annee en cours, type en edition, creneau actif) ; type de presence inactif en `bg-warm-50` au lieu de
  `opacity-50`.
- `<h1>` -> `<h2>` (fiche enseignant, fiche utilisateur) ; « Ajouter » d'Enseignants et Utilisateurs en
  `FloatButton href` ; recadrage du logo : curseur au vert de marque, boutons `size="mini"`.
- **Fiche classe, encadre Planning EDT** (signale par l'utilisateur) : creneau « actif » calcule avec
  `toISOString()` (UTC : la veille entre minuit et 2 h) -> date locale, ainsi que `todayISO()` et le creneau
  de reference a l'enregistrement ; tableau en `.liste` ; plage `09:00-12:00` (et non `09:00 · 12:00`) ;
  compteur et « Actif » en `Puce`.
- **Controles** : type-check OK, lint 0 erreur (649 avertissements, inchange), 123 tests OK, build OK.
- **Laisse en l'etat, a trancher** : modales Vacances et jours feries, Purge du journal, Recadrage du logo,
  Confirmation d'affectation (fiche classe) — faites main mais portees dans `<body>` et fermees par X /
  Annuler ; leur structure (calendrier 5 colonnes, deux etapes, recadreur sans marge) ne rentre pas telle
  quelle dans `FormModal`.

#### 21 octobre 2026 — Parametres et Mon compte : reprise STRUCTURELLE

- **Signale par l'utilisateur** : « beaucoup ne sont pas correctes ». La passe precedente (commit 0815894) etait
  un remplacement de COULEURS par script ; la structure de la charte du 15/10 n'avait pas ete appliquee.
- **Repris a la main, page par page** :
  - Listes : `.liste` SANS `card p-0` autour (Annees, Types de presence, Salles, Materiels, Journal).
  - Bandeaux `.encadre-titre` : fiche annee, Periode en cours, Cotisations (2), Etablissement (Identite,
    Messagerie, Documents requis), Mon compte (5), assiduite et documents d'un enseignant.
  - Saisies en `FormModal` : Ressources (salle, materiel), Vacances et jours feries (calendrier defilant,
    periodes et feries fixes dans le pied), recadrage du logo, purge du journal, fiche classe (affectation —
    elle n'avait pas de X —, correction des dates, creneau). Plus aucune modale faite main dans le menu.
  - Confirmations en `ConfirmModal` au lieu de « Confirmer / Annuler » en ligne : annees, cotisations, types
    de presence, salles, materiels, types de document.
  - Actions de ligne toujours visibles (Referentiel, types de document, historique d'une classe).
  - Champs bruts -> `Float*` (filtres du journal, confirmations par le nom) ; cases -> `FloatCheckbox`.
  - Pastilles en `Puce` ; grise par `--champ-verrou` / `text-warm-400` au lieu d'une opacite ; etats vides
    d'une phrase ; textes explicatifs retires ; accents retablis.
- **Controles** : type-check OK, lint 0 erreur (649 avertissements, inchange), 123 tests OK, build OK.
- **Lecon** (memoire `refonte-structure-pas-couleurs`) : une refonte se verifie sur la STRUCTURE ; un script
  de comptage repere, il ne conclut pas.

#### 21 octobre 2026 — Fiche annee scolaire : switchs Oui / Non

- **Demande utilisateur** (capture) : des switchs Oui / Non plutot que des cases. Types d'evaluation
  (Diagnostique, Notee /10, Notee /20, Etoilee) et « Annee en cours » en `SwitchOuiNon` (celui de la fiche
  parent) ; intitule a gauche, switch a droite ; option verrouillee = switch grise + pastille.
- Le verrou ne passe plus par un `pointer-events-none` sur toute l'option (le switch se desactive lui-meme),
  MAIS les options du diagnostique (AC / EC / NA) restent figees quand le type est verrouille : changer un
  acronyme changerait le sens de notes deja saisies.
- Repartition (Semestriel / Trimestriel) inchangee : ce n'est pas un choix oui / non.

#### 21 octobre 2026 — Fiche classe : encadre Planning EDT

- **Signale par l'utilisateur**. Le tableau des creneaux etait dans une boite bordee EN PLUS de `.liste`
  (double cadre) ; cellules faites main (`px-3 py-2`, `text-sm` et `text-xs` melanges, horaires en police a
  chasse fixe) ; creneau actif marque deux fois (ligne teintee + pastille « Actif »).
- Correctif : `.liste` seule ; cellules `list-td` en `text-xs`, horaires et dates en `tabular-nums` ;
  creneau actif en `.ligne-active` (barre des actifs, comme un eleve actif), survol commun retrouve ; etat
  vide d'une phrase ; erreur de chevauchement en `role="alert"`.

#### 21 octobre 2026 — Types de presence : rappel de l'annee retire, boutons au-dessus du tableau

- **Demandes utilisateur** : ligne « Annee 2026-2027 » retiree (doublon du contexte) ; « Copier depuis … »
  et « Ajouter » deplaces juste au-dessus du tableau (sous l'encadre d'information), groupes avec lui
  (`space-y-2`).

#### 21 octobre 2026 — Refonte : Support technique

- **Inspection puis go** (12 points). Liste en `.liste` sans cadre (en-tete `liste-entete`, survol de la
  charte) ; « Contacter le support » a DROITE (demande utilisateur, comme « Ajouter ») ; etat vide d'une phrase.
- Natures en `Puce` via `tonCategorie()` (Assistance `info`, Incident `danger`, Facturation `attente`,
  Suggestion `remplacement`, Information / Autre `neutre` ; bleu et violet hors charte), partagee avec la
  console editeur ; « Non transmise » en `Puce attente`.
- Detail : nature en `Puce`, lien de piece jointe au vert de marque, encadre de notification en `ton-ok` /
  `ton-attente`.
- Contacter : « Joindre une capture d'ecran » en `FloatButton` mini ; deux phrases de motivation retirees
  (aides de nature / impact, consigne d'incident et contraintes de la PJ gardees) ; focus `--brand-focus`.

#### 21 octobre 2026 — Barre laterale repliee : annee sous le logo, sections en accordeon

- **Demandes utilisateur**. Mode replie (92 px) : l'annee en cours s'affiche sous le logo (9 px, couleur
  `--brand-muted`, comme sous le nom de l'ecole en mode deplie ; le logo et l'annee forment un seul lien).
- Sections en ACCORDEON comme en mode deplie : titres cliquables (`aria-expanded`, chevron de 10 px),
  une seule section ouverte, celle de la page affichee par defaut ; MEME etat `openSection` que le mode
  deplie (il se conserve d'un mode a l'autre) ; repli anime en `grid-rows`, contenu ferme en `inert`.
- Controles : type-check OK, lint 0 erreur (649 avertissements, inchange), 123 tests OK, build OK.

#### 21 octobre 2026 — Barre laterale repliee : retouches apres capture

- **Signale par l'utilisateur** (capture) : logo et annee decentres, cadre de l'icone active coupe, titres de
  section coupes (« VIE SCOLAI… »).
- Causes et correctifs : le bouton de depliage partageait la ligne du logo -> en absolu sur le bord droit,
  le logo et l'annee se centrent sur les 92 px ; l'`overflow-hidden` de l'accordeon rognait le cadre et
  l'anneau de focus -> marge interieure `p-1` sur la grille d'icones ; le chevron ajoute mangeait la place
  du titre -> retire, la section ouverte se lit a ses icones et a son titre en blanc.

#### 22 octobre 2026 — Listes : cadre `card p-0` retire (Bulletins, Classes archivees, Messages envoyes)

- Ecart laisse le 21/10 : ces trois listes gardaient une `card p-0` autour de leur `.liste` (double cadre).
  Enveloppe retiree ; la `.liste` porte deja `flex-1 min-h-0 overflow-y-auto`, la hauteur elastique est
  conservee.

#### 22 octobre 2026 — Reglements : mode de paiement et attestation en switch

- **Demande utilisateur**. Mode de paiement : grille de 5 boutons faits main -> `FiltreSwitch` (choix de
  valeur unique, aucun segment actif tant que rien n'est choisi). « En ligne » : segment grise
  (`--champ-verrou` / `warm-400`, plus d'`opacity-60`) avec l'infobulle « Bientot disponible » ; pastille
  « bientot » retiree (doublon).
- `FiltreSwitch` accepte `desactive` + `infobulle` par option.
- Attestation : raccourcis Tout / Eleves seulement / Adultes seulement -> switch Tout / Eleves / Adultes ; le
  segment actif se DEDUIT des cases cochees (aucun si la selection est faite a la main). Affiche seulement si
  le foyer cumule eleves et adultes (sinon « Tout » serait seul). Phrase explicative retiree.
- Controles : type-check OK, lint 0 erreur, 123 tests OK, build OK.

#### 22 octobre 2026 — Types de presence et types de cotisations : saisie en modale ; annee en cours

- **Demande utilisateur** : « Ajouter » ouvre une `FormModal`. La MODIFICATION y passe aussi (meme formulaire ;
  une modification restee dans le tableau a cote d'un ajout en modale aurait ete incoherente). Modele : Ressources
  (titre Nouveau / Modifier, bouton `submit` / `edit`, desactive si rien n'a change, « * obligatoire » au pied).
- Types de presence : ligne d'edition inline retiree (libelle, code, palette de couleurs, Actif) ; type reserve
  -> titre « Modifier la couleur », libelle et code verrouilles ; erreur d'enregistrement dans la modale.
- Cotisations : panneau de saisie au-dessus du tableau retire ; `ligneDepuis()` sert a l'edition ET a la
  detection « inchange ». Actions de ligne plus grisees pendant une saisie (la modale couvre la page).
- Annees scolaires : l'annee en cours n'a plus de fond teinte (`brand-tint` + `sans-survol`, double marquage avec
  la pastille « En cours ») mais la barre `.ligne-active`, et retrouve le survol commun.
- Controles : type-check OK, lint 0 erreur, 123 tests OK, build OK.
- **Suite (demande utilisateur)** : dans les deux modales, cases a cocher -> `SwitchOuiNon` (« Actif » ;
  « Cours adultes » et « Meme type », bulles d'aide conservees a cote).
- **Retouche apres capture** (modale type de cotisation) : « Cours adultes » et « Meme type » sans cadre
  (libelle + `SwitchOuiNon seul` + bulle) ; ordre : type, cotisation + dossier, filet, max echeances, filet,
  reduction fratrie + meme type.

#### 22 octobre 2026 — Console editeur : direction visuelle choisie (maquettes, rien de code)

- **Demande utilisateur** : une palette differente de l'application pour distinguer visuellement la console.
- Serie 1 (indigo, ardoise + ambre, bleu nuit, sur la mise en page de l'ecole) **refusee** : « trop classique,
  pas assez moderne ». Serie 2 : D Nuit (tout sombre), E Technique (clair, menu horizontal), F Graphite + citron
  vert (rail d'icones). **Retenu : la disposition de E avec les couleurs de F.**
- Palette : graphite `#16181d` (barre du haut, rubrique active, boutons secondaires pleins, tuile phare),
  citron vert `#c8f169` (action principale avec texte fonce, pastilles et points sur fond sombre, halo de
  focus) ; fond `#f5f6f4`, cartes blanches, bordures `#e3e5e0`, texte secondaire `#5a5f66`. Etats inchanges
  (actif, echeance proche, expiree, demo). Sous-domaines et dates en police a chasse fixe, jauge inscrits / limite.
- Le citron vert ne passe pas en indicateur sur blanc (contraste trop faible) : sur fond clair, l'actif est graphite.
- **Connexion** : double colonne et accroche refusees. Un seul ecran graphite centre : logo, « Bilal Education »,
  pastille « CONSOLE EDITEUR », email, mot de passe, « Se connecter » ; etape du code : 6 cases, « Verifier »,
  « Changer de compte ». **Raison (utilisateur)** : ne rien apprendre a une personne malveillante tombee sur le
  site. Retires pour la meme raison : version, domaine, region, mention de la 2FA, exemple d'adresse, email du
  compte a l'etape du code.
- **A reporter dans le code** : message d'erreur unique (« Identifiants incorrects ») quel que soit le motif ;
  neutraliser le message actuel « Cet espace est reserve a l'editeur… » montre a un compte d'ecole (il confirme
  l'existence de la console).
- Maquettes : https://claude.ai/artifact/EyGde84W1YpvXcxpo31kdJ (pages Serie 1 a 3 ; G, H, I = la cible).

#### 22 octobre 2026 — Console editeur, lots 0 et 1 : socle de la palette et connexion

- **Socle** : `data-espace="console"` pose sur `<html>` par le script de `app/layout.tsx` (sous-domaine
  `superadmin.`, chemin `/superadmin`, ou `?next=/superadmin` sur les ecrans 2FA : meme regle que
  `estContexteConsole`, recopiee car le script tourne avant tout module) ; theme clair impose. `globals.css` :
  bloc `:root[data-espace="console"]` qui redefinit les jetons de marque et de contenu (graphite `#16181d`,
  citron vert `#c8f169`, fond `#f5f6f4`, bordures `#e3e5e0`, texte secondaire `#5a5f66`) + jetons `--console-*`
  (action principale, champs et libelles sur graphite, pastille, halo, erreur, alerte). Les composants partages
  suivent sans modification. Cote ecole : rien ne change (le marqueur n'y est jamais pose).
- `FloatButton submit` porte la classe `bouton-principal` (sans effet a l'ecole) ; dans la console elle passe
  en citron vert, texte graphite (regle hors calque). Classe `.mono` : police a chasse fixe du SYSTEME (aucune
  police a telecharger).
- **Connexion** (`/superadmin/login`) : un seul ecran graphite centre (maquette H). `MarqueConsole` (logo,
  « Bilal Education », pastille « CONSOLE EDITEUR ») partagee avec `AuthBrandHeader` en contexte console.
  Retires : pied (2FA, ©, version), exemple d'adresse, sous-titre, barre orange, et le message du
  `?reason=reserve`. Un seul message d'echec : « Identifiants incorrects. » (« Trop de tentatives » conserve,
  decision utilisateur). Bouton « Se connecter ».
- 2FA en contexte console : `totp-challenge` n'applique plus le theme du profil (la console reste claire). La
  carte blanche des ecrans de code n'est pas encore refaite (maquette I) : a reprendre.
- Controles : type-check OK, lint 0 erreur, 123 tests OK, build OK, regles presentes dans le CSS servi.

#### 22 octobre 2026 — Console editeur, lot 2 : navigation horizontale

- `SuperAdminSidebar` supprimee, remplacee par `ConsoleBarre` (maquette G) : bande graphite de 56 px (logo,
  « Bilal Education », pastille « CONSOLE », NOM Prenom, version en chasse fixe, deconnexion `Power` avec
  infobulle en dessous) puis bande blanche de 54 px avec les 4 rubriques en pilules (active : graphite + point
  citron vert ; sinon texte secondaire, survol `--survol-ligne`). Sur telephone, les pilules defilent.
- Conserves tels quels : deconnexion par inactivite, navigation dure a la deconnexion, controle du role brut et
  expiration des interventions dans le layout. Mise en page en colonne, fond `--surface-page`, marges 24 x 40 px.
- Pas de rubrique « Interventions » : aucune page dediee (elles vivent dans la fiche ecole et le bandeau).
- Controles : type-check OK, lint 0 erreur, 123 tests OK, build OK, classes presentes dans le CSS servi.

#### 22 octobre 2026 — Console editeur : barre, onglets, recherche globale, liste des ecoles

- **Demandes utilisateur** (captures de la maquette G).
- Barre du haut : « BILAL EDUCATION » en majuscules, plus gros (text-lg, gras), contre le logo (36 px) ;
  bande portee a 64 px.
- Menu : les MEMES onglets que l'application (`Onglets` + `classeOnglet`, fiche apprenant) au lieu des pilules.
  `Onglets` gagne un mode `navigation` : liens `data-onglet` + `aria-current`, sans `role="tablist"` (ce sont
  des pages, pas des onglets) ; barre a zero si aucune rubrique n'est active.
- **Recherche globale** (`RechercheEcoles`, barre du haut, toutes les pages) : nom ou sous-domaine, insensible
  aux accents, 2 caracteres minimum, 8 resultats ; Ctrl+K (⌘K sur Mac) ; fleches + Entree ouvrent la fiche ;
  Entree sans selection -> liste filtree `/superadmin?q=`. La liste des ecoles vient du layout (aucun appel a la
  frappe). Pas de recherche de comptes (« Aller a un compte ») : a faire si besoin.
- Liste des etablissements : colonnes de la maquette + Utilisateurs (Ecole, Domaine, Inscrits en jauge + n/limite,
  Echeance, Derniere connexion, Etat, Utilisateurs) ; l'adresse ne se repete plus sous le nom ; colonne Classes
  retiree. Etat = une seule `Puce`, la plus grave d'abord (Donnees effacees, Inactive, Expiree, Echeance proche,
  Active). `.liste` sans cadre ; `ClickableRow` prend `survolIntegre`. Titre de page retire (l'onglet le dit).
- Filtres en `FiltreSwitch` avec compteurs ; le champ de recherche de la liste est remplace par un rappel du terme
  (avec effacement), la saisie etant dans la barre du haut.
- `--jauge-fond` de la console : `#eef0ec` (neutre, comme le reste).
- Controles : type-check OK, lint 0 erreur, 123 tests OK, build OK, classes presentes dans le CSS servi.

#### 22 octobre 2026 — Console editeur : retouches de la liste, pastilles, page Sante

- Accord avec « etablissement » (masculin) : filtres « Tous », « Inactifs » ; pastilles « Actif », « Inactif », « Expire ».
- Pastilles d'etat de la console aux teintes de la maquette G : `--etat-ok|attente|danger` redefinis dans le bloc
  console + fonds `--console-etat-*-fond` (regles `.ton-*` scopees en fin de `globals.css`). L'ecole ne change pas.
- Liste des etablissements : Utilisateurs a droite d'Inscrits ; Inscrits, Utilisateurs et Etat centres (Ecole,
  Domaine, Echeance, Derniere connexion a gauche). Jauge d'inscrits quand une limite est definie (sinon le nombre).
- **Page Sante** : titre et phrase de decompte retires, remplaces par un `FiltreSwitch` Tous / A surveiller
  (`?filtre=surveiller`, composant `FiltreSante`). **L'ecole de demonstration n'est jamais « a surveiller »**
  (donnees fictives), ni sur la page Sante ni dans le filtre de la liste des etablissements.

#### 22 octobre 2026 — Console editeur : colonne Sante, source unique des signaux, retour de la fiche ecole

- **Source unique** `lib/tenant/sante.ts` (+ 6 tests) : `alertesSante()` (les 6 signaux de la page Sante :
  messagerie, jamais connecte, 30 j sans connexion, inscrits >= 90 %, abonnement expire, echeance <= 30 j) et
  `niveauSante()`. **Decision utilisateur** : aucun signal = bon, UN = a surveiller, DEUX OU PLUS = critique ;
  demo, inactif, donnees effacees = sans objet. La page Sante l'utilise (plus de regles recopiees).
- Liste des etablissements : colonne **Sante** avant Etat, un cœur dont la FORME et la couleur changent
  (Heart plein vert, HeartPulse ambre, HeartCrack rouge, HeartOff gris) ; infobulle = niveau + signaux, meme
  texte en `aria-label`.
- Page Sante : colonne Inscrits centree. Demandes de support : « Aucune demande. » retire (la liste vide le dit).
- Fiche etablissement : lien « Retour a la liste » remplace par une grande icone retour (chevron 28 px, case
  44 px, infobulle) a gauche du logo, hors du bandeau grise d'une ecole effacee.
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK.

#### 22 octobre 2026 — Console editeur : fiche etablissement a la palette, titres retires, espacement

- Liste : colonne Sante juste apres la premiere colonne, renommee « Etablissement » (et textes de la recherche
  globale : « Rechercher un etablissement… »).
- Titres « Facturation » et « Demandes de support » retires : l'onglet actif dit deja ou l'on est.
- **Fiche etablissement, controle de la palette** : plus aucun turquoise `primary-*`. Pastilles d'identite en
  `Puce` (Actif / Acces coupe / Donnees effacees) ; compteur facturable en graphite ; « Enregistre » en `ton-ok` ;
  2FA des comptes en `ton-ok` / `ton-attente` ; « Prospect » en `ton-remplacement` (au lieu du violet en dur) ;
  choix de purge en `--brand-tint` / `--brand-line` ; survols et halos sur `--survol-ligne` / `--brand-focus`.
  Meme correction dans `TempPasswordField` et un halo de la page Support.
- Espace entre le menu et le contenu reduit (`main` : 24 px -> 12 px en haut, 20 px en bas) : la fiche
  affichait une barre de defilement.
- Reste : les neutres BEIGES (`warm-*`, environ 110 occurrences dans la console) jurent un peu avec le gris
  neutre de la console. Proposition : un pont `:root[data-espace="console"]` qui les remappe, comme le pont du
  theme sombre.

#### 22 octobre 2026 — Console editeur : bordure des boutons citron vert

- **Regle (utilisateur)** : tout bouton citron vert porte une bordure, comme le bouton secondaire a cote
  (« Reinitialiser » / « Intervenir », « Enregistrer » de l'encadre Informations). Jeton
  `--console-accent-trait` (`#8fb83a`) sur `.bouton-principal` (tous les `FloatButton submit` de la console)
  et sur « Se connecter ». Notes internes ramenees a 5 lignes (fiche sans defilement).

#### 23 octobre 2026 — Securite : Next.js 16.4.2 et dependances

- **Avis Next.js** (critiques et haute, versions 16.0.0 a 16.4.0, correctif 16.4.1 du 14/10) : `next` 16.3.5 ->
  **16.4.2**. Nous concernaient : optimisation d'images (SSRF, RCE SVG ; `next/image` + `remotePatterns`) et
  deni de service des server actions. Hors perimetre : `next/og`, `use cache`, Draft Mode, cache SSG/ISR
  auto-heberge.
- `npm audit fix` (sans `--force`) : DOMPurify 3.4.17 (critique, sanitisation), sharp, source-map-js,
  brace-expansion. jsdom reste en 26.1.0.
- **Laisses a part** : `eslint-config-next` garde 16.2.10 et `eslint-plugin-react-hooks` est epingle en 7.0.1
  (`overrides`) : la 7.1.1 ajoute des regles React Compiler (`refs`, `purity`, `immutability`) qui levaient 31
  erreurs de lint. Outil de developpement seulement, aucun avis. Ces 31 endroits sont a revoir un jour.
  **nodemailer** (haute : cache DNS partage entre transports -> fuite possible d'identifiants SMTP entre
  ecoles) : correctif seulement en 10.x (majeure, Node 20+, passage en TypeScript), decision a prendre.
  **tailwindcss** : correctif = Tailwind 4 (majeure), build seulement, ecarte.
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK.

#### 23 octobre 2026 — Messagerie : supprimer la configuration

- Aucun moyen de retirer une messagerie enregistree (seulement la modifier). Ajout d'un bouton « Supprimer »
  (`danger`, visible seulement si configuree) dans l'encadre Messagerie, avec `ConfirmModal` (« Plus aucun
  email ne partira »). Apres suppression : champs vides, nom affiche = nom de l'ecole, pastille « Non configuree ».
- Action `deleteSmtpSettings` (admin / direction) : suppression par le client admin (table serveur uniquement),
  controle `erreurEcriture` (0 ligne = echec), trace explicite au journal en client session, sans secret.
- `oublierTransporteur()` (`lib/email.ts`) ferme le pool SMTP mis en cache par l'instance.
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK.

#### 23 octobre 2026 — nodemailer 10 et raison des echecs d'envoi

- **nodemailer 9.1.1 -> 10.2.1** (avis haut : cache DNS global qui reutilise le `servername` TLS d'un
  transporteur a l'autre, donc fuite possible d'identifiants SMTP entre ecoles ; corrige a partir de 10.0.10).
  Majeure : Node 20+ exige (Vercel et poste en 24), paquet reecrit en TypeScript avec ses propres types.
  Aucun changement de code. `npm audit` ne garde que postcss-selector-parser (Tailwind 4, ecarte).
- **Raison d'un echec d'envoi** : elle n'etait conservee nulle part (toast « 1 echec », statut `failed`,
  rien dans les logs). Constat du 23/10 : mot de passe d'application de 15 caracteres au lieu de 16, trouve
  par deduction. Desormais `sendNotificationEmail` ecrit la reponse du serveur SMTP dans les logs
  (`[email] envoi refuse`), et les envois parents / equipe rendent `firstError`, affichee dans le toast
  (« Cause : ... »).
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK.

#### 23 octobre 2026 — Texte riche : listes visibles

- Email recu avec une puce a chaque ligne : la liste a puces de l'editeur etait ACTIVE mais invisible.
  `prose` vient de `@tailwindcss/typography`, jamais installe : la classe ne fait rien et le preflight
  retire puces et retrait. Les clients mail, eux, affichent les puces.
- Deux regles plates dans `globals.css` (`.prose ul` disc, `.prose ol` decimal, retrait 1,25 rem) : l'editeur et
  les 6 affichages de texte riche (apercus parents / equipe, detail d'un message, d'une notification, d'une
  seance, d'un devoir) montrent ce qui part. Plugin typography ecarte : il restylerait tout le texte hors charte.
- Verifie dans le CSS servi. Build OK.

#### 23 octobre 2026 — Telephone : defauts d'affichage apres la refonte

Releves par l'utilisateur sur l'ecole de demonstration (Brave, Android, ~360 px).
- **Tableau de bord** : raccourcis masques sous 768 px (`DashboardHeader`, `hidden md:flex`) ; le tiroir donne
  deja ces ecrans. Le filtre `mobile` des `RACCOURCIS` reste (sans effet sous 768 px).
- **`FiltreSwitch`** : sous 768 px, une seule ligne qui defile au doigt (`flex-nowrap`, `overflow-x-auto`,
  segments `shrink-0`). Le retour a la ligne empilait les 7 natures du Support en colonne irreguliere.
- **`FormModal`** : `max-h-[90vh]` -> `90dvh` sous `@supports` (repli conserve, verifie dans le CSS servi) ; `vh`
  compte l'ecran sans les barres du navigateur, le pied passait sous la barre du bas (devoir a 20 eleves).
  Pied en `flex-wrap`, boutons du pied a `px-3` et marges laterales a 16 px sous 640 px (Supprimer / Modifier /
  Fermer debordaient d'environ 20 px).
- **Seance / Devoir** : enseignant et niveau dans un seul bloc (le retour a la ligne commencait par « · ») ;
  « Suivi des familles » ne se coupe plus, le compteur passe dessous.
- **En-tete** : sous 768 px, marges resserrees (`pl-3`, bandeau `pl-10 pr-4`, `gap-2`) ; l'avatar sortait de
  l'ecran (environ 395 px de contenu pour 360).
- Controles : type-check OK, lint 0 erreur, build OK.

#### 23 octobre 2026 — Telephone : feuille d'appel

- La modale de la feuille d'appel a sa propre fenetre (pas `FormModal`) : `max-h-[90vh]` -> `90dvh` sous
  `@supports` (le titre etait rogne en haut, « Valider » cache en bas).
- Pied : sous 640 px, « Imprimer » au lieu de « Imprimer la saisie » et boutons a `px-3` ; les trois boutons
  tiennent sur une ligne (« Valider » passait seul dessous).
- Les autres modales en `vh` (synchronisations parents / eleves, fiche eleve, import) ne sont pas accessibles
  sur telephone : laissees.
- Controles : type-check OK, lint 0 erreur, build OK ; TOUTES les classes des lignes modifiees verifiees dans le
  CSS servi (lecon de 3386711).

#### 23 octobre 2026 — Mon compte : deconnecter ses autres appareils

- Constat utilisateur : un meme compte se connecte en parallele sur deux ordinateurs. Rien ne l'empechait
  (Supabase : une session par appareil). Decision (option 2 sur 3) : **plusieurs sessions restent permises**
  (telephone + ordinateur, cas d'usage du mobile ; 2FA exigee sur chaque appareil), mais l'utilisateur garde
  la main. Ecartees : laisser tel quel ; session unique (casse telephone + ordinateur ; le reglage Supabase
  vaut pour tous les comptes et demande l'offre Pro).
- Encadre Compte : bouton « Deconnecter mes autres appareils » + `ConfirmModal`. Action
  `signOutOtherDevices` : `signOut({ scope: 'others' })` en client session (la session courante est gardee),
  refusee pendant une intervention de support (la session est celle de l'editeur), trace au journal.
- Les autres appareils tombent a leur requete suivante : le middleware appelle `getUser()`, qui interroge le
  serveur d'authentification. A eprouver en reel (deux navigateurs).

#### 23 octobre 2026 — Purge d'une annee : les messages partent avec le reste

- Constat : `purge_school_year` (definition en base) vidait 15 tables, aucune de la messagerie. Annonces,
  destinataires, pieces jointes (base ET stockage), notifications et relances restaient indefiniment.
- **Decision utilisateur** : les messages se purgent comme les autres tables. Rattachement : un message
  appartient a l'annee dont la date de fin le SUIT (ceux de l'ete vont a l'annee superieure). La purge emporte
  donc ]fin de l'annee precedente ; fin de l'annee], dates a l'heure de Paris ; borne basse absente s'il n'y a
  pas d'annee precedente. Une annee precedente conservee garde ses messages. Copie hors application : boite
  « Envoyes » du compte SMTP (Gmail oui, OVH / Ionos non) et CCI direction des messages aux parents.
- Migration `purge-messages-annee.sql` (fonction reprise a l'identique + messagerie) : annonces (cascade
  destinataires parents / equipe et pieces jointes), notifications, relances de l'annee SAUF foyers dont le
  dossier reste (impayes conserves, meme regle que les reglements). Support non touche. Triggers d'audit des
  annonces et pieces jointes neutralises le temps de la purge, comme les autres. La fonction RENVOIE les chemins
  des pieces jointes ; `purgeYear` les retire du bucket apres le succes (avertissement si certains restent).
  Resultat et journal : messages, notifications, relances, fichiers.
- Controle 20 (`supabase/controles/20-purge-messages.sql`, ecole de demonstration, deux annees jetables) : ROUGE
  6 ecarts avant la migration, VERT 11 / 11 apres (migration + controle en transaction annulee).
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK.

#### 23 octobre 2026 — Console editeur : pont des neutres beiges

- Les `warm-*` (beige chaud, ~120 occurrences dans la console + composants partages) juraient avec la palette
  graphite. Pont `:root[data-espace="console"]` en fin de `globals.css` : chaque nuance prend le jeton console du
  meme role, AUCUNE couleur nouvelle (50 -> `--surface-sunken`, 100 -> `--line`, 200 -> `--card-border`,
  300 -> `--line-strong`, 400 -> `--brand-icon`, 500 / 600 -> `--brand-muted` / `--brand-label`,
  700 -> `--ink-muted` 6,4:1 au lieu de 5,0:1, 800 / 900 -> encre neutre / `--ink`). Variantes d'opacite en
  `color-mix`.
- 48 regles GENEREES depuis le CSS servi par `scripts/generer-pont-console.cjs` (PostCSS) : 42 classes `warm-*`
  (fond, texte, bordure, anneau, separateur, placeholder, survol, focus, disabled, peer, `lg:`) + 6 beiges
  apportes par `@apply` (`.btn-secondary`, `.input`, `.table`), reperes a leur valeur `rgb`. Les 48 verifiees
  dans le CSS servi. L'ecole n'a jamais `data-espace="console"` : intacte.

#### 23 octobre 2026 — Console editeur : ecrans de 2FA (maquette I)

- La console passe par `/auth/totp-challenge` et `/auth/enroll-totp`, partages avec l'ecole. En contexte console
  ils gardaient la carte blanche de l'ecole, un pied de page qui AFFICHAIT LA VERSION (contraire a la regle « un
  visiteur n'apprend rien ») et « Retour a la connexion » vers `/login` (celle des ecoles) sans deconnecter.
- `components/superadmin/CoqueConsoleAuth.tsx` : coque graphite sans carte ni pied (celle de la connexion),
  `useEspaceConsole()` (lit `data-espace`, `null` avant montage -> `FondAuth`), `BOUTON_CONSOLE` (citron vert
  borde, desormais aussi celui de la connexion : une seule definition), `ErreurConsole`, `ChangerDeCompte`
  (deconnexion puis `/superadmin/login`).
- Saisie du code : legende « Code de verification », 6 cases sombres (`OtpInput variante="console"` : champ
  console, chiffres a chasse fixe, focus citron vert + halo), bouton « Verifier » (validation auto au 6e
  chiffre conservee). Activation : QR code sur plaque BLANCHE (lisibilite au telephone), cle de secours a chasse
  fixe, memes cases, « Activer », puis « Acceder a la console ». L'ecole garde ses ecrans.
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK, 58 classes verifiees dans le CSS servi.

#### 23 octobre 2026 — Console editeur : Facturation, Support, Interventions, creation d'ecole

- **Facturation** : tableau en `.liste` (en-tete teinte, survol integre, total et message vide `.sans-survol`) ;
  selecteur d'ecole en `FloatSelect bordure` (comme Support) ; base facturable en encre de marque, ecarts et
  message en `--etat-ok` / `--etat-danger` (plus de turquoise ni de rouge Tailwind).
- **Support** : tableau en `.liste`, lignes cliquables sans `hover:` ; « Non recue » en `Puce ton="attente"` ;
  etat vide = une phrase (plus de carte a grande icone).
- **Colonne Interventions** (liste des etablissements) : `.liste`, en-tete collant teinte ; « En cours » en
  `Puce` ; message vide « Aucune intervention. ».
- **Creation d'ecole** : fil d'Ariane, `<h1>` et sous-titre retires au profit de la grande icone de retour de la
  fiche ; titres d'encadre ceux de la fiche (`EcoleInfoForm`, pas de `.encadre-titre` dans la console) ; champs
  en `FloatInput` (bordure, `*` automatique), sous-domaine a chasse fixe suivi de `.bilaleducation.fr` ; textes
  d'explication retires (« facultatif » dans les libelles d'echeance et de limite) ; « * obligatoire » en
  `red-700` ; ecran « Etablissement cree » en `ton-ok` / `ton-attente`, erreur en `ton-danger`.
- Controles : type-check OK, lint 0 erreur, build OK, classes des lignes modifiees verifiees dans le CSS servi.

#### 23 octobre 2026 — Console editeur : Facturation, vue « Tous »

- La page s'ouvrait sur la PREMIERE ecole de la liste, soit l'ecole de demonstration (en tete partout), jamais
  facturee. Decision utilisateur (option 2 sur 2) : une vue d'ensemble par defaut.
- Selecteur : « Tous » en premier (defaut, `/superadmin/facturation` sans `?ecole`), puis les ecoles par nom, la
  demonstration EN DERNIER (consultable, jamais facturee).
- Vue « Tous » : le dernier mois releve (pg_cron, le 1er, meme jour pour toutes), une ligne par ecole ayant un
  releve ce mois-la, demonstration exclue : eleves, adultes, base, ecart, limite, montant, ecart (mois
  precedent, `montantMensuel` et tarif fige du releve, comme le detail) ; total base et montant (« dont des
  ecoles sans tarif ») ; la ligne ouvre le detail de l'ecole. Une requete pour les deux mois. Detail inchange.
- Controles : type-check OK, lint 0 erreur, build OK, classes servies verifiees. Donnee reelle au 23/10 : un
  seul releve (octobre 2026, ECOLE BILAL, base 0, sans tarif).

#### 23 octobre 2026 — Console editeur : recherche des comptes

- La recherche Ctrl+K de la barre (`RechercheEcoles` -> **`RechercheConsole`**) trouve aussi les COMPTES : nom,
  prenom ou email, sans accents ni casse. Deux groupes dans la liste : « Etablissements » (filtre instantane sur
  la liste fournie par le layout, inchange) puis « Comptes » (`NOM Prenom · role court`, dessous `email · Ecole`,
  inactif grise). Clavier : une seule suite (fleches, Entree, Echap) ; Entree sans selection = liste des ecoles.
- Les comptes viennent d'une action serveur (`app/superadmin/recherche-actions.ts`, `requireEditor`,
  service-role), a la frappe (2 caracteres, 250 ms, reponse perimee ignoree), 8 au plus : la liste complete
  aurait mis noms et emails de tous les utilisateurs dans le HTML de chaque page. Ni parents ni editeurs (la
  destination ne montre que le personnel).
- Choisir un compte ouvre la fiche de son ecole avec `?compte=<id>` : la ligne de la section Utilisateurs
  defile a l'ecran et garde un contour 4 s.
- Controles : type-check OK, lint 0 erreur, build OK, classes servies verifiees ; requete eprouvee en lecture
  sur la base (10 comptes du personnel, jointure du nom d'ecole correcte).

#### 23 octobre 2026 — Ecole de demonstration : 2FA et ordre des Gabarits verifies

- Verifie par l'utilisateur : la 2FA des comptes de demonstration est enrolee ; l'ordre des Gabarits fonctionne.
- Reste sur ce point : le test du DEPART d'une ecole sur la demonstration (export ZIP, effacement RGPD, fiche
  conservee et reouverte, puis « Reinitialiser »), mene depuis la console, avec un releve en base avant et
  apres (lecture seule).

#### 23 octobre 2026 — Depart d'une ecole : teste sur la demonstration, garde-fous de l'export

- **Test du depart** sur l'ecole de demonstration (mene par l'utilisateur, releve en base avant / apres en
  lecture seule) : ses 300 lignes « portant l'ecole » (573 avec les tables liees) effacees, 7 comptes (profils +
  auth) supprimes, 19 PDF de bulletins effaces, ecole inactive ; restent comme prevu la fiche, le logo, la note
  interne, les actions et interventions de l'editeur, la trace `etablissement_departs`. Autres ecoles : 307
  lignes identiques table par table. Le 20e fichier efface est le ZIP d'export lui-meme (depose dans le dossier
  de l'ecole). Signale : un export reel d'ECOLE BILAL du 13/10 reste dans `exports-ecoles`.
- **Constat** : « Effacer » ne verifiait pas qu'un export existait, et le ZIP stocke part avec l'effacement ; un
  export non enregistre etait perdu. **Decision utilisateur** : bouton GRISE tant que les conditions ne sont pas
  reunies, et question avant d'effacer.
- « Effacer » grise (infobulle) si l'acces n'est pas coupe OU si aucun export n'existe (`exportExiste`, ZIP dans
  `exports-ecoles/<id>/`) ; la meme verification est refaite dans `effacerEcole` (serveur). La modale demande
  d'abord « Avez-vous enregistre le fichier ZIP de l'export sur votre ordinateur ? » : Non ferme avec un rappel
  (« cliquez a nouveau sur Exporter »), Oui continue la procedure (simulation, saisie du sous-domaine).
- Controles : type-check OK, lint 0 erreur, build OK ; detection eprouvee sur le stockage reel (BILAL : export
  present ; demonstration : aucun).

#### 23 octobre 2026 — Demonstration : la remise a zero recree les comptes disparus

- Apres le test du depart, « Reinitialiser » echouait : « Il faut 3 comptes enseignants dans l'ecole de
  demonstration (trouves : 0) ». La remise a zero CONSERVE les 7 comptes (et leur 2FA) ; le depart les
  supprime (RGPD) ; seule la creation de l'ecole savait les fabriquer, et elle refuse une ecole existante. Plus
  aucun moyen de remettre la demonstration en etat apres un depart.
- `creerCompteDemo` (connexion + profil, compte de connexion retire si le profil echoue) partagee par la
  creation et la remise a zero ; `lireMotDePasse` (notes de la fiche) partagee avec `appliquerComptes`.
- La remise a zero recree les comptes MANQUANTS (apres la fermeture des acces prospects) avec le mot de passe
  commun des notes internes (qui survivent au depart), sinon un nouveau, range dans les notes. Les comptes
  presents restent tels quels, 2FA comprise. Message « N compte(s) recree(s) : leur double authentification est
  a enroler de nouveau », et la trace editeur le mentionne.
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK.

#### 23 octobre 2026 — Demonstration : « Intervenir » grise tant qu'elle n'est pas reinitialisee

- Demande utilisateur : apres le depart (puis la reouverture), « Intervenir » restait actif sur une
  demonstration vide. Regle unique `lib/tenant/demo.ts` : la demonstration est PRETE si elle a une annee scolaire
  en cours ET des comptes (les premieres choses que cree une remise a zero reussie) ; sinon (depart, remise a
  zero interrompue) « Intervenir » est grise avec « Reinitialisez d'abord l'ecole de demonstration. »
  (`EnterButton` recoit la raison), et `enterSchool` refuse cote serveur (`demoPreteEnBase`, comptage
  impossible = pas prete).
- Etat en base au moment du correctif : demonstration rouverte, inactive, sans annee ni compte ni eleve.
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK.

#### 23 octobre 2026 — Test du depart concluant ; essai d'un prospect et passage en service

- **Remise a zero apres depart** (releve en base) : eleves, foyers, classes, enseignants, evaluations, absences,
  seances, devoirs, reglements, emploi du temps et annee identiques a avant le depart ; 7 comptes recrees (bons
  roles) ; ecarts normaux = traces d'usage non semees (messages, notifications, bulletins archives et leurs PDF,
  journal, taux de presence saisis a la main, une echeance de moins car calculee depuis le jour). Autres ecoles :
  307 lignes identiques. Test du depart CONCLUANT.
- **Decision utilisateur, generalisee a tout etablissement** : un prospect essaie soit dans l'ecole de
  demonstration (donnees fictives, effacees a la remise a zero, jamais de donnees reelles), soit dans SON
  etablissement, borne par une echeance et/ou une limite d'eleves, ses donnees conservees. Le « Jour J » devient
  le passage en service : on leve la borne et on remplit la facturation, sans rien effacer (seules les saisies
  d'essai qu'il designe, sur liste validee) ; sinon creation de son etablissement ; s'il ne signe pas, depart.
  L'ancien plan « effacer les donnees de test » est abandonne : il aurait fait ressaisir des donnees reelles.

#### 23 octobre 2026 — Securite : React2Shell, Node2Shell, zod

- **React2Shell** (CVE-2025-55182 / CVE-2025-66478, RCE React Server Components, decembre 2025) : NON concernes
  (Next 16.4.2 > 16.0.7, React 19.2.7 > 19.2.1).
- **Node2Shell** (CVE-2026-111497, ecriture hors limites du decodeur Brotli de Node.js, RCE ; corrige le 21/10 en
  22.23.4 / 24.22.1 / 26.12.1). Vecteurs : corps `Content-Encoding: br` decompresses (Express 5, body-parser 2 :
  non utilises), `fetch()` serveur vers une adresse hostile (nos appels : Supabase, notre site, SMTP ; `web-push`
  passe par `https.request`, sans decompression), `zlib.brotliDecompress` (aucun). Exposition faible.
  - Poste de travail : Node 24.13.1 -> **24.22.1** (winget), marqueur Brotli = -17 (corrige). npm 11.19 bloque
    desormais les scripts d'installation (avertissement `unrs-resolver`, sans effet : lint OK).
  - Serveur : la branche n'etait fixee nulle part (reglage du projet Vercel) -> `"engines": { "node": "24.x" }`.
    La version reellement executee s'affiche dans la console (infobulle de la pastille de version, editeur seul)
    pour verifier que Vercel sert 24.22.1 ou plus.
- **zod** 4.3.6 -> **4.6.7** (GHSA-mrhx-c7xc-m3w5, epuisement memoire sur grandes collections ; valide les
  saisies serveur des Utilisateurs, Enseignants, Parents). `npm audit` : reste postcss-selector-parser (Tailwind 4,
  ecarte).
- Controles : type-check OK, lint 0 erreur, 129 tests OK, build OK (Node 24.22.1).

#### 23 octobre 2026 (soir) — Node2Shell : production pas encore corrigee

- La console affiche **Node.js v24.21.0** en production : Vercel n'avait pas encore deploye 24.22.1. D'apres des
  sources secondaires, Vercel corrige lui-meme les projets 22.x / 24.x (deploiement en cours le 22/10) et son WAF
  bloque les schemas d'attaque connus en attendant (pas les reponses que le code va chercher). Exposition faible
  (appels sortants vers des serveurs de confiance, pas de decompression Brotli dans le code).
- A la reprise : survoler la pastille de version ; si < 24.22.1, redeployer, puis verifier le reglage Node.js du
  projet Vercel.

#### 26 octobre 2026 — Node2Shell en attente de Vercel ; mouvements d'inscription (lot 1)

**Node2Shell** : apres un « Redeploy » sans cache, la production reste en Node 24.21.0. Le projet est bien en
24.x (`engines` et reglage Vercel) : le PATCH depend de Vercel seul. Redeployer ne sert a rien tant que Vercel n'a
pas publie 24.22.1 ; pare-feu Vercel actif, exposition faible. zod 4.6.7 verifie (Utilisateur, Enseignant, Foyer).

**`family_fees.subtotal` : le signalement etait en grande partie perime.** Depuis le 06/10, les 4 RPC d'argent
reecrivent le sous-total a chaque passage, et l'audit Financements rafraichit les dossiers divergents. Restait un
cas etroit (foyer sans inscription : le sous-total enregistre fait foi), et l'audit ne le voit PAS (le « vivant »
y repart du stocke) — je l'avais d'abord affirme a tort.

**La vraie question etait metier.** Retirer un enfant SUPPRIME son inscription : sa cotisation disparait du du,
en totalite, sans trace. L'application tranchait seule ce qui appartient a l'etablissement, et un etablissement
qui voulait facturer quand meme ne le pouvait pas (ajustements negatifs seulement).

**Decisions de l'utilisateur** : reglage PAR ETABLISSEMENT (Sans ajustement · Due en totalite · Au prorata · Au cas
par cas), meme regle pour arrivees et departs, defaut = comportement actuel (« Sans ajustement » : l'enfant present
doit l'annee, l'enfant parti ne doit plus rien — « Annulee » lu au pied de la lettre aurait rendu gratuite toute
inscription faite apres la rentree), prorata au mois commence, frais d'inscription toujours dus, enfant parti garde
sa place dans la remise fratrie, transfert le meme jour, regle appliquee seulement apres la rentree. **Tout
mouvement est trace**, date, heure, auteur.

**Lot 1 (migration `add-mouvements-inscription.sql`, controle 21)** : aucun effet sur les montants.
- Declencheurs plutot que code applicatif : Affectations, statuts en lot, fiche foyer, RPC passent tous par la
  base ; la trace est dans la meme transaction que le mouvement.
- Table propre plutot que `audit_logs` : le journal ne trace ni les admins ni l'editeur (16/10), une trace
  financiere ne peut pas avoir de trous.
- `date_effet` distincte de `survenu_le` : une arrivee prend la date d'inscription (la demonstration la pose a la
  rentree), c'est elle que la regle comparera a la rentree.
- Non trace : effacement d'ecole (`fn_effacement_en_cours`), cascades (fiche disparue), annee close.
- Controle 21 vu ROUGE (declencheur retire, policy de fuite ajoutee : 2 KO) avant d'etre cru vert ; controles 08
  (depart, la table est exportee et effacee d'office) et 09 (demonstration) verts avec la migration.
- Encadre « Informations sur mouvements » dans Reglements, en lecture, SANS regle ni montant tant que le calcul
  ne les applique pas (sinon il laisserait croire a un prorata).

#### 26 octobre 2026 (suite) — Depart en cours d'annee (lot 2)

**LE TROU QUE LA LECTURE DU CODE A REVELE** : un enfant qui a frequente sa classe ne pouvait pas partir. Le
retrait est refuse des qu'il porte une note, une absence ou un bulletin (`fn_block_student_unenroll`), et
« Rendre inactif » exige qu'il ne soit plus affecte. Le seul retrait possible etait donc celui d'une affectation
faite PAR ERREUR. Le lot 2 tel que concu aurait applique la regle a des corrections (frais d'inscription factures
pour une erreur de saisie) et n'aurait jamais vu un vrai depart. Arret, puis decision de l'utilisateur.

**DEUX GESTES, UNE SEULE VOIE POUR CHAQUE CAS** (decision utilisateur) : CORRECTION (Affectations, enfant sans
donnees, aucun montant) / DEPART (« Declarer un depart », possible SEULEMENT si l'enfant a les donnees qui bloquent
le retrait ; bouton grise sinon). Le depart passe l'inscription en `withdrawn` (statut prevu en base, jamais
utilise) avec sa date et rend l'eleve inactif, dans la meme transaction : AUCUN garde-fou n'est contourne, rien
n'est supprime, et il n'existe aucun instant ou l'eleve serait inactif et encore affecte.
- Bulletins : avertissement NON bloquant dans la fenetre si une periode terminee n'a pas son bulletin (« s'il part
  avant les examens, on ne va pas lui demander de les passer ») ; l'audit Bulletins ne lit que les actifs, il ne
  reclame donc rien a un enfant parti.
- Historique : l'archive de cloture garde l'enfant parti (`student_year_history.date_depart`), la fiche eleve
  affiche « Parti le ».

**LE CALCUL, ENFIN UNIQUE** : `lignesCotisation` (`compute.ts`) remplace les trois assemblages (Reglements,
`family-financials`, archive) qui appelaient chacun `siblingDiscounts` + `lineTotal`.
- Ordre de la fratrie FIXE (anciennete de la fiche) : il dependait de l'ordre de lecture de la base. Mesure avant :
  aucun foyer, dans aucune ecole, ne melange des cotisations aux remises differentes, aucun montant ne bouge.
- L'archive ne lisait pas l'`id` des cotisations : la remise « meme type » y comptait tous les enfants comme un
  seul type. Corrige au passage.
- Le transfert n'a plus de cas particulier : avec des donnees, on ne change pas de classe ; sans donnees, c'est
  une correction.

**PREUVES** : controle 22 (12 cas) vu ROUGE (« a des donnees » neutralise : 2 KO) ; 21 adapte (« correction »),
08 et 09 verts avec la migration ; 6 tests de calcul vus rouges (mois du depart retire : 3 echecs) ; build de
production. Le controle 07 echoue AVANT la migration (jeu de donnees insuffisant) : sans rapport.

**SIGNALE, NON TRAITE** : Reglements lit les cours adultes sans filtre d'annee, les statistiques filtrent ; sans
effet tant qu'une seule annee existe.

#### 26 octobre 2026 (fin) — Regle de cotisation : « Due en totalite » par defaut

Retour de l'utilisateur sur la page Cotisations : encadre renomme « Regle de cotisation pour depart en cours
d'annee » (le titre propose citait les arrivees, que la regle ne concerne pas), ordre du switch Due en totalite ·
Au prorata · Au cas par cas · Sans ajustement, et « Due en totalite » PAR DEFAUT.
- Migration `regle-ajustement-due-par-defaut.sql` : defaut de colonne, ecoles qui n'ont JAMAIS choisi passees a
  `due` (ECOLE BILAL ; la demonstration garde son choix), repli de `fn_mouvement_inscrire`. Aucun montant ne
  bouge : la regle est figee sur chaque depart deja trace.
- Code : `REGLE_PAR_DEFAUT` (`compute.ts`) remplace les replis ecrits en dur ; l'ordre de `LIBELLES_REGLE` est
  celui de l'ecran.
- Controle 21 : attend `due` ; vu ROUGE sans la migration (1 KO), vert avec ; 22 vert.

#### 26 octobre 2026 (soir) — Departs : retour dans l'annee, regle appliquee aux departs deja declares

- **Affichage** (Reglements) : un parti n'a plus de pastille (elle deformait le tableau) ; nom et classe en
  rouge barre, « Parti le … » en infobulle. Montants NON barres : ce que la regle retient entre dans le total.
- **Retour** : un eleve ou un adulte reaffecte dans l'annee ne compte qu'une fois (sa classe active prend le
  relais) ; parti plusieurs fois, seul le dernier depart compte. Regle pure `departsRetenus` (`compute.ts`,
  testee, vue rouge), appliquee par `chargerDeparts` : Reglements, dossier financier, archivage, audit.
  Un depart qui ne compte plus garde sa ligne de mouvement, sans montant ni « Decider ».
- **Bugs trouves en verifiant le retour** : la reaffectation laissait `date_depart` (effacee desormais) ; un
  adulte reinscrit au meme cours heurtait l'unicite (insert -> upsert). Sans eux, un enfant revenu dans une
  autre classe etait facture deux fois.
- **Regle modifiee en cours d'annee (option B de l'utilisateur)** : la regle restait figee sur chaque depart.
  Desormais, si des departs de l'annee sont sous une autre regle, « Enregistrer » ouvre un apercu (participant,
  regle actuelle, montant avant -> apres) : « Appliquer aussi » ou « Prochains departs seulement ».
  Migration `regle-ajustement-retroactive.sql` : `definir_regle_ajustement(p_regle, p_retroactif)` (rend le
  nombre de departs mis a jour ; annees closes jamais touchees), trace `regle_initiale` (gardee a la premiere
  modification) + `regle_modifiee_par|_nom|_le`. Une decision au cas par cas est conservee (elle ne compte que
  sous « Au cas par cas »). Option A (regle toujours vivante) ecartee : un paiement deja fait pouvait basculer
  en trop percu sans que personne le voie.
- **Controle 23** : 5 cas (sans retroactivite, secretaire refusee, cas par cas, due avec regle initiale
  gardee et decision conservee, annee close / correction / autre ecole intactes). Vu ROUGE sans la migration,
  vert avec ; 21 et 22 restent verts.

#### 26 octobre 2026 (soir, suite) — Import : la limite d'inscrits n'a plus qu'un juge

- **Constat** (signale le 07/10) : `import_foyer` verifiait la limite en ne comptant que les eleves actifs ;
  le declencheur `fn_guard_limite_inscrits` compte la base facturable (eleves + adultes) et refuse de toute
  facon. Deux juges, deux messages : celui du pre-controle (SQL sans accents, adultes ignores, sans repere)
  ou celui du declencheur, traduit par l'app (`messageLimiteInscrits`, repere `limite_inscrits`).
- **Fait** : migration `import-foyer-sans-precontrole-limite.sql`, qui RAPIECE la definition reelle (comme
  `add-medical-notes-to-import.sql`) : bloc et variables retires, LEVE si l'ancrage a bouge, sans effet si
  rejouee. Fin de ligne de la source respectee (la fonction est en CRLF). Aucun code applicatif.
- **Piege** : une expression PostgreSQL est paresseuse DANS SON ENSEMBLE si son premier quantificateur l'est
  (`.*?`) ; le `\s*` final ne mangeait rien. Ancre par anticipation `(?=-- ── 1\. )`.
- **Controle 24** : 3 cas (2 + 2 > 3 refuse AVEC repere, 2 + 1 = 3 accepte, adultes comptes). Vu ROUGE sans
  la migration (le premier cas levait sans repere), vert avec.

#### 26 octobre 2026 (soir, suite) — Fonctions : plus d'execution anonyme

- **Inventaire** : aucune page publique n'interroge la base sous `anon` (middleware, route publique de
  l'etablissement et notifications passent par le service-role ; reinitialisation et 2FA sont sous session).
  Neuf fonctions d'ACTION ou de DONNEES etaient executables sans connexion (`import_foyer`,
  `create_profile_and_parent`, `cleanup_*`, `set_teacher_profile_active`, `get_verified_totp_user_ids`,
  `fn_ensure_reserved_presence_types`, `is_admin` inutilisee). Aucune faille : chacune garde son role ou
  s'execute sous la RLS (le controle le montre : avant la migration, l'appel anonyme est refuse PAR LA
  FONCTION, « Acces refuse »).
- **Cause** : privileges par defaut du projet, toute fonction creee dans `public` est executable par PUBLIC
  et `anon`. Les migrations recentes revoquaient a la main.
- **Fait** : migration `revoke-anon-fonctions.sql` : EXECUTE retire a PUBLIC et `anon` sur les neuf ; defauts
  changes (retrait de PUBLIC GLOBAL pour `postgres` : un defaut par schema ne peut qu'AJOUTER a la regle
  globale ; `anon` retire du defaut de `public`). `authenticated` et `service_role` gardent leur octroi.
  GARDEES pour `anon` : les fonctions des regles d'acces (`current_etablissement_id`, `get_user_role`,
  `teaches_*`, `est_destinataire_annonce`) et les utilitaires `fn_effacement_en_cours`, `norm_name`.
- **Consequence a connaitre** : une NOUVELLE fonction n'est plus executable par `anon`. Si une regle d'acces
  appelle une fonction nouvelle, une requete anonyme sur la table leve « permission denied » au lieu de rendre
  vide (aucune requete anonyme aujourd'hui) ; l'octroyer a `anon` si une page publique en a besoin.
- **Controle 25** : 11 KO sans la migration, 0 avec ; 21 a 24 verts (24 avec la migration d'import).
- **Signale, non traite** : `anon` garde TOUS les droits de TABLE (defaut Supabase) ; la RLS seule protege
  (`TRUNCATE` l'ignore mais l'API ne l'expose pas). Chantier distinct.

#### 26 octobre 2026 (soir, suite) — Accords « (s) », `.card-flush`, cours adultes de l'annee

- **Accords** : une cinquantaine de textes affiches portaient « (s) » (toasts d'envoi, purge, archivage,
  audits de cloture, Journal d'activite, console editeur). Source unique `lib/texte/pluriel.ts` : `pluriel(n,
  mot, pluriel?)` → « 3 foyers », `accord(n, mot, pluriel?)` → le mot seul (participes) ; 0 et 1 au
  singulier ; un compteur absent vaut 0 (plusieurs toasts auraient affiche « undefined fichier(s) »). Les sept
  fonctions recopiees (5 tableaux de bord, Affectations, fiche enseignant ; `limite-inscrits`) la reprennent.
  Verbes accordes aussi (« n'a pas pu / n'ont pas pu », « ne recevra / ne recevront », « Il reste / Ils
  restent ») ; « le(s) type(s) … ce(s) type(s) » reecrit en deux phrases. Testee (`pluriel.test.ts`).
- **Reste** : les accords en GENRE « (e) » (« Ne(e) le » dans Affectations, notification d'absence, message
  de doublon d'apprenant), qui demandent le genre de l'eleve.
- **`.card-flush`** supprimee (inutilisee depuis toujours, doublon de `card p-0`).
- **Reglements** : les cours adultes sont bornes a l'annee en cours, comme le dossier financier. Aucun
  montant n'etait faux (5 inscriptions, toutes 2026-2027), mais apres le passage d'annee la cotisation de l'an
  passe se serait ajoutee au du de l'annee nouvelle dans Reglements, pas dans les statistiques.

#### 27 octobre 2026 — CLAUDE.md allege : historique des chantiers verse ici

CLAUDE.md ne garde que les regles et ce qui reste a faire ; le detail des chantiers termines (section 8 au
26/10) est conserve ci-dessous. Les regles durables (vert de marque, palette de la console) sont passees dans
la section 6 de CLAUDE.md, les regles metier des departs dans sa section 4.

- **Refonte de l'interface** (15/10, page modele `/dashboard/test-design`, a GARDER) : lots 1 a 6 faits
  (champs `bordure`, recherche, en-tete en biais, listes, intitules d'encadres, onglets). Passe PAGE PAR PAGE
  (18/10) : turquoise -> vert de marque, ETATS COMPRIS (decision utilisateur). Script de conversion :
  `scratchpad/marque.py` (a recreer si besoin). Etat au 21/10 au soir : refonte faite sur TOUTES les pages de
  l'ecole (Principal, Vie scolaire, Pedagogie, Gestion, Cloture, Parametres, Mon compte, barre laterale).
  Graphiques : palette dataviz validee CONSERVEE (option A, 21/10).
- **Console editeur, refonte visuelle** (FAITE 23/10) : maquettes https://claude.ai/artifact/EyGde84W1YpvXcxpo31kdJ
  (Serie 3, G/H/I). Connexion minimale (`MarqueConsole` : logo + « Bilal Education » + pastille, AUCUNE
  information pour un visiteur, message d'echec unique) ; `ConsoleBarre` (bande graphite : BILAL EDUCATION,
  pastille, recherche globale `RechercheConsole` Ctrl+K, nom, version, deconnexion ; puis `Onglets navigation`) ;
  liste des etablissements (colonnes Etablissement, Sante, Domaine, Inscrits en jauge, Utilisateurs, Echeance,
  Derniere connexion, Etat ; `FiltreSwitch` Tous / A surveiller / Echeance / Inactifs ; accords au MASCULIN) ;
  page Sante (switch Tous / A surveiller) ; fiche etablissement sans turquoise, retour en grande icone, sans
  defilement. Le 23/10 : pont des beiges ; ecrans 2FA a la maquette I (`CoqueConsoleAuth`,
  `OtpInput variante="console"`, sans version ni carte) ; Facturation (vue « Tous » par defaut, demonstration
  exclue), Support, colonne Interventions et creation d'ecole au format `.liste` / fiche ; recherche des
  COMPTES dans Ctrl+K (`recherche-actions.ts`, 8 max, ni parents ni editeurs, compte mis en evidence via
  `?compte=`).
- **Ecole de demonstration** (FAIT 23/10) : 2FA des comptes enrolee, ordre des Gabarits verifie, DEPART teste
  (export, effacement, reouverture, « Reinitialiser », releve en base avant / apres : concluant, autres ecoles
  intactes).
- **Ajustements en cours d'annee** (FAIT 26/10, lots 1 et 2) : detail dans les entrees du 26/10 ci-dessus.

#### 27 octobre 2026 — Tables : plus aucun droit pour `anon`

- **Mesure d'abord** (lecture seule) : 70 tables, toutes sous RLS, aucune vue qui la contourne. `anon` avait
  les 7 droits sur 61 tables, mais un anonyme simule voyait **0 ligne sur 1 051** (total recoupe : 235 eleves,
  134 foyers) ; les 8 tables de l'editeur lui etaient deja fermees. Les 109 policies qui le concernent exigent
  toutes l'ecole ou le compte, NULL pour lui.
- **Le vrai trou etait l'avenir** : les privileges par defaut de `postgres` ouvraient a `anon` toute table et
  sequence NOUVELLE. Une table creee sans RLS aurait ete lisible et modifiable depuis Internet.
- **Inventaire du code** : aucune lecture anonyme (middleware et `/api/public/etablissement` par la cle
  serveur, autres parcours connectes). Fonctions executables par `anon` : regles d'acces (DEFINER) et
  declencheurs, sans besoin de droit de table.
- **Migration `revoke-anon-tables.sql`** (jouee le 27/10) : `REVOKE ALL` tables et sequences de `public`,
  privileges par defaut de `postgres` retires a `anon`. Ceux de `supabase_admin` ne sont pas modifiables
  (« permission denied to change default privileges », essai en transaction annulee).
- **Controle 26** (`26-anon-tables.sql`) : RLS sur toute table, aucun droit `anon`, `authenticated` intact,
  table nouvelle fermee, lecture anonyme refusee. VU ROUGE avant (3 KO), vert apres (0 KO). Controle 25
  toujours vert, registre 170 / 170.
- **Effet** : une requete anonyme rend « permission denied » au lieu d'un resultat vide.
- **Vu en route, non traite** : bucket `student-photos` PUBLIC et `getPublicUrl` dans `StudentForm` (contraire
  a la regle « jamais d'URL publique sauf logos ») ; 0 photo stockee, donc rien d'expose aujourd'hui.

#### 27 octobre 2026 — Photos d'eleves : bucket prive, et la fonction reparee

- **Constat** : bucket `student-photos` PUBLIC (adresse permanente lisible par quiconque la connait) et AUCUNE
  policy sur `storage.objects` pour lui : l'envoi depuis la fiche etait REFUSE a tous les roles. D'ou 0 photo,
  donc rien d'expose. Le controle 27, joue avant la migration, l'a montre : 9 KO, personne ne lisait ni n'ecrivait.
- **Migration `secure-student-photos.sql`** (jouee le 27/10) : bucket prive, **500 Ko** (decision utilisateur),
  JPEG seul. Droits calques sur `students` : lecture admin / direction / comptable / resp. pedagogique /
  secretaire, enseignant pour SES eleves ; ecriture admin / direction / resp. pedagogique / secretaire.
  L'identifiant du fichier n'est pas toujours l'eleve (photo prise AVANT la creation de la fiche) : l'enseignant
  lit le fichier qu'une fiche visible pour lui reference (`students.photo_url = name`, RLS de `students`).
- **Code** : `photo_url` porte le CHEMIN ; `lib/students/photo.ts` (bucket, 500 Ko, `signerPhotos`). Trombinoscope :
  adresses signees cote serveur en un appel (`createSignedUrls`). Fiche : signature avec la session du navigateur,
  resignee apres un remplacement (meme chemin, l'effet ne se redeclencherait pas). **Validite 1 h** (decision
  utilisateur) : une liste reaffichee casserait une adresse de 60 s.
- **Controle 27** : bucket, 9 identites reelles (dont l'editeur rattache et une direction d'une autre ecole),
  anonyme. Rouge avant (9 KO), vert apres (0 KO). Registre 171 / 171.
- **Piege repaye** : la ligne d'enregistrement prise en ligne 2 de `--ligne` (le commentaire) au lieu de la 3 ;
  la migration est passee sans s'enregistrer, fichier corrige puis rejoue (idempotent).
- **Signale, non traite** : « Supprimer » la photo efface le fichier AVANT l'enregistrement de la fiche.

#### 27 octobre 2026 — Trombinoscope, modales photo, cycle de vie du fichier, accords en genre

- **Trombinoscope** : la photo avait une taille propre (78 x 104) dans un cadre de 60 x 80 a `overflow-hidden` :
  seul le coin haut gauche se voyait (silhouettes coupees aussi). Elle remplit desormais son cadre.
- **Modales photo** : recadrage et webcam en `FormModal`, `FloatButton`, zoom au vert de marque ; bloc photo sans
  icones, vert de marque, suppression en `ConfirmModal`.
- **Fichier photo : rien avant Valider / Modifier** (decision utilisateur) : ajout, remplacement et suppression
  ne sont que de la SAISIE. L'image recadree reste en memoire (apercu local) ; « Supprimer » vide la vignette.
  Au clic : envoi du fichier (neuf, jamais sur place), puis la fiche ; si la fiche echoue, le fichier envoye est
  retire (catch) ; si elle reussit, l'ANCIEN fichier part ensuite (la ligne d'abord). Quitter la page, Annuler,
  fermer l'onglet : rien n'a ete envoye. Seul orphelin possible : une coupure entre l'envoi et la fiche.
  Une premiere version (envoi au recadrage, nettoyage sur Annuler) laissait un fichier si l'on quittait la page
  autrement : refusee.
- **Accords en genre** : source unique `lib/texte/genre.ts` (`accordGenre(genre, masculin, feminin, neutre)`,
  testee). « Ne(e) le » (Affectations), notification d'absence (« marquee absente », « marque en retard »),
  doublon d'apprenant. Hors masculin / feminin, une TOURNURE NEUTRE (« Date de naissance », « Absence enregistree
  pour ... »), jamais « (e) ». Base au 27/10 : 124 garcons, 112 filles, aucun genre vide.
- **`any` mesures** : 676 dans 101 fichiers (et non ~500), 147 dans `lib/dashboard`, 87 dans `lib/closure`.

### 27/10 · Sortie des `any`, lot 1 : la base typee

- **Pourquoi** : `any` coupe la verification du compilateur ; aucun cout a l'execution (types effaces). Premier
  lot : typer les clients Supabase avec la structure REELLE de la base, pour que chaque requete sache ce qu'elle
  rend et qu'une colonne renommee casse le type-check plutot qu'un ecran.
- **Generateur `npm run types-db`** (`scripts/generer-types-db.mjs`) : API de gestion Supabase (jeton
  `SUPABASE_TYPES_TOKEN`, permission Database = Read, ~90 j ; le jeton de sauvegarde n'a pas `database_read`),
  puis quatre complements lus en base par psql, chacun avec un garde-fou qui n'ecrit rien si le compte ne tombe
  pas juste : parametres de fonctions `| null` (PostgreSQL ne sait pas les declarer NOT NULL) ; `etablissement_id`
  facultatif a l'insertion des 19 tables a declencheur `set_etablissement_id` ; 67 CHECK `IN (...)` en unions
  (dont `tutor_number: 1 | 2`) ; colonnes jsonb a forme connue depuis `src/types/json.ts`.
- **`src/types/database.ts` derive** des types generes. Ecarts trouves dans l'ancienne copie a la main :
  `students.gender` a aussi `non_specified`, `teacher_documents.category` a aussi `cv`, et des dizaines de
  colonnes declarees obligatoires que la base accepte vides. 30 types morts retires.
- **119 erreurs au branchement**, toutes traitees. Vrais defauts trouves :
  - creneaux SANS enseignant : decides le 11/10 (titulaire facultatif, EDT « Prof non affecte ») mais
    `schedule_slots.teacher_id` etait reste NOT NULL : retirer le titulaire d'une classe a creneaux, ou creer des
    creneaux sans titulaire, echouait. Migration `schedule-slots-enseignant-facultatif.sql` (decision utilisateur A) ;
  - fiche classe : une affectation avec matiere mais sans enseignant faisait echouer TOUT l'enregistrement apres
    l'effacement des affectations : ignoree ;
  - abonnement push d'un compte sans ecole : 500 -> refus clair ; `student_ids` aurait casse la creation d'un
    foyer (jamais envoye, retire) ; date d'embauche ou bornes d'annee absentes gerees (aucune en base).
- **Sources uniques ajoutees** : `lib/parents/participant.ts` (cle adulte `parentId-tutorNumber`, 6 decoupages a
  la main remplaces, testee) ; types des rendus jsonb des RPC d'argent (`RetourReduction`, `RetourPaiement`,
  `RetourSuppression` dans `compute.ts`), de la purge, de l'export et de l'effacement d'ecole.
- **Colonnes a defaut acceptant NULL** : 57, aucune n'en contient (sauf `evaluations.max_score`, ou NULL a un
  sens). Decision utilisateur A : NULL lu comme le defaut aux 3 endroits concernes ; NOT NULL en base APRES la
  sortie des `any` (quand le type-check couvrira toutes les ecritures). Ecart note, non traite : la fiche classe
  prend 30 eleves par defaut, la base 25.
- Bilan : type-check 0, lint 0 erreur (673 `any`), 145 tests, build OK. Registre 172/172.

### 27/10 · Creneaux : matiere d'un cours, nom d'une activite

- **Constat (test a l'ecran du lot 1)** : la fiche classe ignorait le type des creneaux (cours / activite) :
  liste sans type, « Ajouter » creait TOUJOURS un cours. Or le type decide du code de presence ecrit a la
  validation (Temps de presence). Et « Prof non affecte » disparaissait sur un creneau d'1 h (une condition le
  masquait, contre le commentaire qui l'annoncait toujours visible).
- **Demande utilisateur** : une classe peut avoir une matiere (= unite d'enseignement) sur un creneau et une
  autre sur un autre ; une activite n'a pas de matiere mais peut etre nommee. Matiere et nom FACULTATIFS.
- **Base** (`schedule-slots-matiere-libelle.sql`, controle 28, 10 cas) : `unite_enseignement_id` (RESTRICT),
  `libelle` (60 car., jamais vide), CHECK « chacun sa place » selon `slot_type`, declencheur qui refuse une
  matiere d'une autre ecole (une cle etrangere ne cloisonne pas).
- **Ecrans** : fiche classe (colonnes Type et Intitule, modales avec Cours / Activite fige en modification,
  Matiere ou Nom), EDT (memes champs dans la modale ; titre = matiere ou nom, sinon le type ; vues semaine,
  mois, infobulle du jour), tableaux de bord (seances du jour). Source unique `lib/edt/intitule.ts` (testee).
  Referentiel : une unite qui sert de matiere a des creneaux ne se supprime pas (comptee, toutes annees).
- **« Prof non affecte »** : toujours affiche, sur deux lignes, bordure pointillee 2 px ROUGE (et non ambre :
  l'ambre pointille signale deja une seance modifiee ; rouge = « Sans titulaire » de la fiche classe).
- Hors perimetre, note : la matiere du cahier de texte reste « General » (V1) ; la relier a celle du creneau
  serait l'etape suivante.

### 27/10 · EDT : l'ancien titulaire proposait encore ses creneaux

- **Constat utilisateur** : « Modifier ce creneau uniquement » sur un creneau « Prof non affecte » proposait
  l'ANCIEN titulaire (retire le 27/10). Deux causes : la modale remplacait un enseignant vide par le titulaire
  de la classe (`slot.teacher_id ?? titulaire`) ; et l'EDT prenait le premier `is_main_teacher`, meme clos,
  alors que la fiche classe et la liste ne comptent que celui sans date de fin.
- **Correctif** : source unique `lib/teachers/titulaire.ts` (`titulaireActuel`) pour l'EDT (modale, libelle
  du selecteur de classe) et la liste des classes ; un creneau existant garde SON enseignant, ou aucun.
  Enseignant FACULTATIF dans la modale (creneau « Prof non affecte »), sauf pour modifier une seule seance
  d'un creneau qui en a un. Valider un creneau sans enseignant : refus explicite (avant : message trompeur
  « pas de compte utilisateur »).

### 27/10 · Planning et absences : conception validee, lot 1 (qui assure une seance)

- **Constat utilisateur** : on pouvait modifier un creneau de partout (fiche classe, EDT serie / seance /
  glisser, Temps de presence) ; quatre facons de dire qui enseigne. Conception redigee et validee :
  `docs/CONCEPTION-PLANNING-ABSENCES.md` (une information = un seul ecran qui l'ecrit ; page « Absences
  enseignants » seul chemin des remplacements ; EDT en lecture + actions ponctuelles ; « annulee » et « Prof
  non affecte » distincts ; familles prevenues d'une annulation ; demi-journee ; enseignant voit ses absences).
  Mesure : ecole reelle sans aucun creneau, demo 7 : moment ideal pour changer de modele.
- **Lot 1** : regle unique `lib/edt/seance.ts` (`indexTitulaires`, `enseignantDeSeance`, testee) : l'enseignant
  d'une seance est DEDUIT a sa date (annulee, remplacant de la seance, titulaire EN POSTE ce jour-la, sinon
  personne), plus lu sur `schedule_slots.teacher_id`. Branchee sur l'EDT (6 resolutions semaine / mois),
  les 4 tableaux de bord (`seances.ts`), Temps de presence (`creneauxDuJour`) et l'enregistrement d'une seance
  modifiee. Effet visible : les seances PASSEES d'une classe dont le titulaire est parti portent son nom
  (historiquement juste). Les ecritures de `teacher_id` (report depuis la fiche classe) restent : lot 5.
- **Defaut trouve** : sur une seance recurrente non modifiee, l'absence de l'enseignant etait cherchee a
  `slot.slot_date` (vide pour un recurrent) : jamais detectee (ni hachures ni refus de validation). Corrige
  (date de la seance).

### 27/10 · Planning, lot 2 : l'EDT ne modifie plus la structure

- **Menu « ⋯ »** d'une seance (encadrement), action ABSENTE quand elle ne s'applique pas (decision
  utilisateur, apres avoir envisage du grise) : seance de serie -> Annuler, Changer la salle, Ouvrir la fiche
  classe ; ponctuelle -> + Supprimer ; annulee -> Reactiver (+ Supprimer si ponctuelle), Ouvrir la fiche classe.
- **Annulee = visible** (demande utilisateur) : grisee (jeton `--champ-verrou`), « ANNULÉ », intitule barre,
  sans enseignant ni validation ; reactivable. L'annulation garde la salle changee (reactiver la rend telle
  qu'elle etait). Une seance VALIDEE ne s'annule pas (heures comptees pour une seance annulee).
  Une seance ponctuelle annulee etait auparavant AFFICHEE comme normale (exception ignoree) : corrige.
- **Salle d'une seance** : ponctuelle -> sa ligne ; de serie -> exception `override_room_id`, retiree si
  elle ne change plus rien.
- **Retire** : Modifier (une seance, toute la serie, une ponctuelle), Supprimer toute la serie, clic
  d'edition. Creation dans l'EDT = seance PONCTUELLE seulement, sans champ Enseignant (deduit du titulaire).
  Le glisser-deposer etait deja inactif (`isDndActive = false`).
- Reste du code d'edition dans `SlotFormModal` (modes « toute la serie » / « cette seance ») : inatteignable,
  retire au lot 5 (nettoyage).
- **27/10, retour a l'ecran** : la seance annulee garde TOUTES ses informations (classe, intitule non barre,
  enseignant, horaire), fond gris, gros tampon « ANNULÉ » rouge au centre (fond gris propre pour rester
  lisible sur une seance d'1 h). Vue mois inchangee (« ANNULÉ » devant l'heure).
- **27/10, salle** : sous l'intitule (classe, intitule, salle, enseignant, horaire). Creneau long : sa ligne ;
  creneau d'1 h ou moins : « Intitule · Salle » sur une ligne ; 5 creneaux et plus cote a cote : infobulle
  seulement. Texte plein (l'ancienne ligne a opacite 60 % tombait sous le contraste AA).
- **27/10, double confirmation** (demande utilisateur) : annuler ou supprimer une seance ouvre
  `ConfirmationSeance` : recapitulatif complet (classe, date en toutes lettres, horaire, intitule, enseignant,
  salle) et saisie de « ANNULATION » / « SUPPRESSION » (casse et espaces ignores) qui seule debloque le bouton.
  « Retour » au lieu d'« Annuler » a cote de « Annuler la seance ». Seance validee : refus AVANT la saisie.
- **27/10, salles proposees** (demande utilisateur) : pour UNE seance (« Changer la salle », « Nouvelle seance
  ponctuelle »), seules les salles de COURS libres sur ce creneau a cette date (`lib/edt/salles.ts`, testee :
  autre seance non annulee, salle changee pour la seance comprise, horaire qui chevauche ; la seance elle-meme
  exclue ; la salle actuelle reste proposee). Fiche classe (salle par defaut, valable toute l'annee) : filtre
  « salles de cours » seulement, pas de controle de disponibilite (chantier a part). `seancesDuJour` rend
  desormais la salle reelle de chaque seance (`roomId`).
- **27/10, salle d'une seance** : la fiche classe RECOPIAIT la salle de la classe sur chaque creneau a sa
  creation ; changer la salle de la classe ensuite ne touchait pas les creneaux (classe ADULTES : salle 101,
  creneau sans salle). Decision utilisateur : choix dans la fiche classe, « Meme salle pour tous les creneaux »
  (salle de la classe) ou salle creneau par creneau (champ Salle dans la modale du creneau, colonne Salle).
  Deduit de la classe (salle renseignee = unique), sans migration. Passage unique -> par creneau : chaque
  creneau part de l'ancienne salle ; inverse : confirmation, salles des creneaux effacees. Salle d'une seance
  DEDUITE (`salleDeSeance`, testee) dans l'EDT et le calcul des salles libres : seance, ponctuelle, classe,
  creneau. Plus de copie a la creation d'un creneau en salle unique.
- **27/10** : en mode « meme salle », la salle de la classe est OBLIGATOIRE (le mode se deduit de sa
  presence) ; classe nouvelle : mode « creneau par creneau » par defaut (decision utilisateur).
- **27/10, salle 101 fantome (demo)** : classe ADULTES sans salle rattachee (`room_id` vide) mais texte
  `room_number = '101'` (copie du nom, conservee quand « Oui » restait sans salle) : la liste l'affichait, la
  fiche rouvrait en « Non ». Texte efface en base (demo, demande utilisateur). Cause de fond (`room_number`,
  copie lue par la liste des classes, Affectations, archive) : correction proposee, en attente.
- **27/10, `room_number` abandonne** : la liste des classes affiche la salle DEDIEE a la classe (relation
  `room_id`), sinon « · » (decision utilisateur) ; l'archive du passage d'annee fige la salle deduite (classe,
  sinon creneau) ; Affectations ne lisait la copie que pour rien (retiree). La fiche classe ecrit desormais
  `room_number = NULL` (copies perimees videes a l'enregistrement) ; colonne supprimee au lot 5.
- **27/10, confirmation** : la phrase de rappel est retiree ; la consigne « Saisissez ANNULATION pour
  confirmer. » (mot-cle en gras) prend sa place en texte, le champ n'a plus de libelle visible
  (`FloatInput libelleMasque` : libelle lu par les lecteurs d'ecran seulement, sans encoche dans le cadre).
- **27/10** : la salle d'une seance s'affiche « Salle 101 » (`libelleSalle`, testee ; un nom commencant deja par
  « Salle » n'est pas double) : capsule, infobulles, lecture vocale, vue mois. Recapitulatif de confirmation
  inchange (sa ligne s'intitule deja « Salle »).
- **27/10, jour actuel (essai)** : l'ambre (avertissement dans la charte) remplace par le vert de marque :
  fond de colonne `--brand-tint` (8 %), en-tete en vert de marque gras, vue mois rond vert plein. Essai demande
  par l'utilisateur ; reserve exprimee : le gris d'une seance annulee est proche de ce fond.
- **27/10, nom dans la capsule** : « Mme BENSAID » (civilite + NOM, `nomCourtEnseignant`, une ligne quelle que
  soit la duree) ; infobulles et lecture vocale : « Mme BENSAID Yasmina » (`nomCompletEnseignant`). Civilite
  absente : NOM seul, jamais « M. » par defaut. Revient sur NOM / Prenom en deux lignes (29/09).
- **27/10** : colonne du jour plus pale (demande utilisateur) : jeton `--edt-jour` (vert de marque 4 % ; 6 % de
  l'accent en sombre), `--brand-tint` (8 %) restant celui des selections.

### 27/10 au soir · Arret

Tout est pousse, aucune migration en attente. Reprise : section 8 de CLAUDE.md (lot 3 « Absences enseignants »
a CONFIRMER point par point avant de coder ; colonne du jour `--edt-jour` en essai, a faire voir).

### 28/10 · Reprise

- **28/10, verification a l'ecran** : corrections EDT du 27/10 validees (colonne du jour `--edt-jour` gardee,
  seance annulee visible et reactivable). Precision de l'utilisateur : le « go avec tes preconisations » ne
  portait PAS sur le lot 3 ; ses points restent tous a trancher.
- **28/10, saisies de confirmation** : le mot-cle ANNULATION se collait et acceptait des espaces. Les 4 saisies
  (EDT ANNULATION / SUPPRESSION, nom de la classe, nom du compte utilisateur, slug de l'ecole dans la console)
  passent par `ui/SaisieConfirmation` : collage, depot et texte du correcteur refuses (`paste`, `drop`,
  `beforeinput` natif), espace acceptee seulement entre deux mots (choix de l'utilisateur : jamais au debut,
  jamais doublee, retiree a la fin en quittant le champ, une espace finale bloque le bouton). Regle pure
  `lib/texte/saisie-confirmation.ts` (testee) : casse ignoree, accents compris. Placeholder qui affichait la
  reponse (classe, utilisateur) retire. `FloatInputProps` declare `ref` (prop en React 19).

### 28/10 · Planning, lot 3a : absences enseignants, la base

- **Decisions de l'utilisateur (point par point, 28/10)** : 3 decisions par seance (Remplacee par / Annulee /
  A decider par defaut ; « Assuree » ecartee) ; absence en date + HEURE exactes, bornes comprises (les
  demi-journees proposees sont abandonnees a sa demande) ; declarent l'encadrement et la secretaire ; remplacant =
  tout membre de l'equipe ; heures du remplacant a la VALIDATION ; familles prevenues d'une annulation (case
  cochee) et d'un retablissement apres email (case cochee aussi, contre ma proposition decochee) ; seance validee
  intouchable ; alerte de la saisie au dernier jour d'absence ; motif conge / maladie / personnel / formation /
  autre ; remplacement long par la meme page ; remplacant occupe et absences qui se chevauchent : refuses.
- **Migration `add-absences-enseignants.sql`** (additive, jouee par l'utilisateur) : `absences_enseignants`
  (`debut` / `fin` en `timestamp` local, `motif`) et `absences_enseignants_seances` (une ligne par seance DECIDEE,
  « a decider » = aucune ligne ; `remplacant_profile_id` vers `profiles` : un remplacant n'a pas forcement de fiche
  enseignant, d'ou une colonne nouvelle plutot que `schedule_exceptions.override_teacher_id`, qui pointe vers
  `teachers` et partira au lot 5 ; `familles_prevenues_le` pour 3c). Lecture : encadrement + secretaire, enseignant
  pour SES absences ; decisions lues par les roles de l'EDT (sans motif), comptable exclu des absences. Aucune
  policy d'ecriture : 3 fonctions (`enregistrer_absence_enseignant`, `supprimer_absence_enseignant`,
  `decider_seances_absence`, tout ou rien), refus codes `ABSENCE_*` avec HINT et DETAIL (seance en cause).
  Regles internes `fn_seance_a_lieu`, `fn_titulaire_de` (memes regles que `lib/edt/seance.ts`), `fn_membre_occupe`.
  Choix pris sans avoir ete soumis (signales a l'utilisateur) : fiche enseignant ou compte lies a une absence en
  RESTRICT ; enseignant d'une absence fige ; seance deja annulee dans l'EDT sans decision d'absence ; absence
  declaree apres coup sur une seance que l'absent a validee refusee.
- **Controle 29** : 35 essais (cas limites, refus, effets, droits par role) ; vu ROUGE (7 KO) sur une copie
  faussee (comparaisons larges), vert sur la vraie, avant et apres application. `lib/edt/absences.ts`
  (`chevaucheAbsence`, `joursDeLAbsence`, `seancesTouchees` sur `creneauxDuJour`), 6 tests. Types regeneres.

### 28/10 · Planning, lot 3b-1 : page Absences enseignants

- **Remarque de l'utilisateur** : la modale d'ajout de Temps de presence ne doit plus saisir l'absence. Constat :
  elle ne servait QU'AUX enseignants (le premier select ne proposait que ceux ayant cours), avec creneaux manques,
  remplacant par creneau et heures du remplacant ecrites aussitot. Tout est retire (type absence filtre, case « En
  remplacement de » retiree) ; une saisie existante qui porte un remplacement le garde a la modification.
  Aucune saisie en base (ni absence, ni remplacement) : rien a reprendre.
- **Migration `absences-enseignants-remplacants.sql`** : `remplacants_possibles(absence, seances)` rend, par
  seance, les membres admissibles et la raison de ceux qui sont pris (`fn_membre_occupe`, la regle de la base) ;
  `fn_role_remplacant` partagee avec `decider_seances_absence`, retouchee par ancrage. Compte `admin` ecarte des
  remplacants (il ne pointe pas son temps : ses heures n'apparaitraient nulle part), ecart signale. Controle 30
  (9 essais), vu rouge (2 KO) sur une copie qui admettait l'admin.
- **Page** `/dashboard/absences-enseignants` (menu Gestion) : liste (`FiltreSwitch` en cours et a venir / passees /
  toutes, memorise ; pastille « N a decider »), modale de declaration (« Journee entiere » = 00:00 / 23:59, par
  defaut), fiche `[id]` (seances groupees par creneau de la semaine, decision par seance, « meme decision » par
  creneau et pour toutes, membres pris grises avec la raison, seance validee verrouillee, enregistrement d'un
  coup). Refus `ABSENCE_*` traduits (`lib/absences-enseignants/libelles.ts`), seances touchees calculees une fois
  par page (`lib/absences-enseignants/contexte.ts` sur `seancesTouchees`). Enseignant : ses absences en lecture
  (recommandation retenue sur un « go » sans reponse aux questions ; questions 2 et 3, cahier de texte et fiche
  classe, a reconfirmer avant 3b-2). `horodatageParis` ajoute a `lib/dates.ts` ; `Personne` (`lib/teachers/nom`)
  accepte une civilite NULL.
- L'EDT ne lit pas encore les decisions (3b-2) : seule la demonstration a des creneaux.

### 28/10 · Planning, lot 3b-2a : validation par la base, EDT et cahier de texte

- **Accords de l'utilisateur** : cahier de texte du remplacant de 7 j avant a 7 j apres la seance ; retrait de
  l'ajout de remplacant de la fiche classe (3b-2c). 3b-2 decoupe en trois livraisons (a : base + EDT + cahier,
  b : tableaux de bord, c : fiche classe et refus de suppression).
- **Migration `absences-enseignants-validation.sql`** : `valider_seance(creneau, date)` decide qui recoit l'heure
  (remplacant de la decision, sinon titulaire en poste ; ancien `override_teacher_id` honore jusqu'au lot 5),
  refuse annulee / a decider / future / deja validee / sans enseignant, ecrit l'heure (`is_replacement`,
  `replaced_profile_id`) et la validation d'un coup ; encadrement pour tous, enseignant pour ce qu'il assure.
  `retirer_validation_seance` efface les deux. `fn_remplace_classe` + 6 policies permissives (cahier de texte,
  devoirs, statuts) pour l'enseignant qui remplace une seance de la classe. Controle 31 (17 essais, dates
  relatives a CURRENT_DATE), vu rouge sur une copie qui laissait le cahier ouvert.
- **Regle commune** : `enseignantDeSeance` rend `remplacantProfileId` (remplacant sans fiche = ni titulaire ni
  « Prof non affecte ») ; `fusionnerDecisions` fond les decisions dans les exceptions (annulee = cancelled,
  remplacee = type `remplacement` sauf exception existante, salle conservee, `par_absence`, `absence_id`).
- **EDT** : lit `absences_enseignants` + decisions (noms des remplacants par la cle serveur, ids deja lus) ; plus
  les absences de Temps de presence ni les remplacants `class_teachers` (`jEnseigneCetteClasse`,
  `remplacementActif`, `remplacantDeLaClasse` retires). Capsule : « Remplace par », « Remplacement de » pour le
  remplacant (qui a le bouton), « Absent · a decider » en ambre + marque sans validation ; vue mois « rempl. » et
  « absent ». Menu d'une seance touchee : « Regler l'absence » (ouvre la fiche, meme decision) et « Changer la
  salle », plus d'annulation EDT. Validation et retrait par les RPC ; type de presence choisi par la base.
- **Cahier de texte** : la page ajoute aux classes de l'enseignant celles ou il remplace une seance (meme fenetre
  que la RLS) ; il est l'auteur de ce qu'il ecrit (`moi`), plus le titulaire.

### 28/10 · Planning, lots 3b-2b et 3b-2c : tableaux de bord, fiche classe, Temps de presence

- **Temps de presence (demande utilisateur)** : les types RESERVES cours et activite ne se saisissent plus (une
  heure de seance nait de l'EDT et de sa validation). Constat en passant : la liste proposait Modifier / Supprimer
  sur ces heures ; supprimer laissait la seance « validee » sans heure (FK `time_entry_id` ON DELETE SET NULL).
  Boutons retires, icone + infobulle « Heure validée dans l'emploi du temps » (texte choisi par l'utilisateur).
  Fermer aussi l'ecriture directe en base (RLS) : au lot 5.
- **3b-2b** : `lib/absences-enseignants/tableau-de-bord.ts` (`chargerAbsencesFenetre` : absences + decisions de
  la fenetre, `estAbsent`, `fusionner`, noms des remplacants sans fiche ; `chargerAlerteAbsences` : absences pas
  finies et seances a decider via `seancesTouchees`). Les 4 tableaux de bord ne lisent plus les absences de Temps
  de presence ; `Seance` porte `remplacantProfileId`. Alerte `LigneAbsencesEnseignants` dans « A traiter »
  (direction / admin, resp. pedago a la place de « non remplacees », secretaire) : compteur = absences en cours ou
  a venir, libelle « N seances a decider » en ambre tant qu'il en reste. Encadre « Equipe » du resp. pedago :
  « A decider » (ambre) / « Remplacement assure », lien vers Absences enseignants.
- **3b-2c** : fiche classe sans declaration de remplacant (lien « Absences enseignants » ; les remplacants
  `class_teachers` existants restent affiches jusqu'au lot 5) ; refus de suppression d'une fiche enseignant ou
  d'un compte : absences declarees et seances remplacees comptees et nommees dans les modales.

- **Temps de presence, « Ajouter » grise** : le bouton ne se grisait que sans AUCUN type ; la demonstration n'a que
  cours, activite et absence, aucun saisissable. Regle unique `lib/temps-presence/saisie.ts` (`estTypeSaisissable`,
  absence comprise, signale par l'utilisateur), partagee avec la modale. Infobulle « Aucun type de présence à
  saisir : cours et activités viennent de l'emploi du temps », sans bandeau (une ecole peut le vouloir ainsi).
- **Tableaux de bord, en-tete** (demande du 28/10) : raccourcis retires des 5 variantes (et la classe `.raccourci`,
  le type `Raccourci` de `lib/mobile.ts`, devenus morts) ; date et periode a droite du bonjour, sous lui faute de place.
- **3c, familles prevenues** : migration `absences-enseignants-familles.sql` (type de notification `seance`,
  `marquer_familles_prevenues` sur les seules seances ANNULEES, `decider_seances_absence` rapiecee par ancrage :
  une seance qui n'est plus annulee perd sa date d'annonce, une re-annulation repart par email). Controle 32
  (15 essais ; vu rouge sans la migration, 11 KO, et sans le rapiecage, 1 KO « date effacee »). Cote app :
  `lib/absences-enseignants/familles.ts` (1 email par foyer ET par classe listant ses seances, a venir seulement,
  ni motif ni nom de l'absent, valeurs echappees ; « prevenue » = au moins un email parti pour sa classe),
  `destinatairesDeLaClasse` extrait du cahier de texte vers `lib/email/destinataires-classe.ts` (2e usage).
  Actions : ce qui etait annonce est lu AVANT l'ecriture (la ligne peut disparaitre : suppression, periode
  raccourcie), l'envoi suit, un echec revient en avertissement. Fiche : confirmation « Prévenir les familles »
  (case cochee, `CasePrevenir`, grisee sans messagerie), « Familles prévenues le JJ/MM » ; meme case a la
  suppression et dans le formulaire quand la nouvelle periode rend ordinaires des seances annoncees
  (`chevaucheAbsence`, meme regle que la base). Choix tenus (preconisations acceptees par « go ») : pas de CCI
  direction, aucun email pour une seance remplacee. Hors perimetre : une annulation directe dans l'EDT ne previent
  personne.
- **Plein ecran** (demande du 28/10) : `components/layout/BoutonPleinEcran.tsx`, partie blanche de la barre du haut a
  gauche de la coupe en biais, ordinateur seulement (`lg`), masque si le navigateur n'offre pas le plein ecran ;
  icone qui suit `fullscreenchange` (Echap compris). Ecoles seulement (la console a sa propre barre).
- **EDT, capsule** (remarques du 28/10) : une seule infobulle par capsule, toutes tailles, toutes les informations
  (etat compris) ; les libelles d'etat n'en portent plus (une bulle vide s'ouvrait au survol du libelle rouge).
  Accord sur la civilite du titulaire (`genreCivilite` dans `lib/teachers/nom.ts` + `accordGenre`) : « Remplacé /
  Remplacée par », neutre « Remplacement : » ; « Absent / Absente / Absence · à décider ». Chez le remplacant,
  « Remplacement de Mme NOM ». Libelles d'etat centres en hauteur entre les informations et l'horaire (ambre compris,
  preconisation acceptee par « go »). « Prof non affecté » ne s'ecrit plus sous le tampon « ANNULÉ » (reste en infobulle).

### 29/10 · Lot 4 du chantier Planning / absences, infobulle de validation

- **Capsule EDT** (signale le 28/10) : la case de validation dit « Valider ma présence » / « Annuler ma validation »
  sur SA seance (titulaire en poste ou remplacant, `isOwnSlot`), « Valider la séance » / « Annuler la validation »
  sur celle d'un autre (encadrement) ; `aria-label` idem.
- **Source unique des absences** : `seancesManquees` (`lib/absences-enseignants/seances-manquees.ts`, module pur
  teste) donne chaque seance touchee avec sa duree et sa decision (remplacee + remplacant, annulee, a decider) ;
  `chargerAbsencesEtSeances` (`contexte.ts`) la sert a la liste des absences (rebranchee), Temps de presence et
  l'assiduite. Une absence pese les heures des SEANCES manquees, pas sa duree brute (preconisation acceptee par
  « go »).
- **Temps de presence** : recaps mensuel / annuel et PDF comptent ces seances (rattachees au compte par
  `teachers.user_id`) ; ni motif ni decision vers l'ecran. Code mort retire (retrait des remplacements
  `schedule_exceptions` a la suppression d'une absence saisie ici, 4 requetes de page). Les anciennes absences de
  `staff_time_entries` restent lues (aucune en base au 29/10, dans aucune ecole).
- **Assiduite** (fiche enseignant, Mon compte) : une ligne par seance manquee, colonne « Remplacé par » = nom,
  « Séance annulée » ou « À décider » (ambre), ligne cliquable vers la fiche de l'absence ; compteur = nombre
  d'ABSENCES (`nbAbsences`), pas de seances.
- **Fiche classe** : encadre Remplacements = seances remplacees ou annulees du jour (Paris) et a venir, en lecture,
  ligne vers l'absence. Le bloc des remplacants `class_teachers` reste jusqu'au lot 5 (aucun en base).
- **Migration** `absences-enseignants-comptable.sql` (additive) : le comptable lit `absences_enseignants` (le motif
  ne part pas vers son ecran) ; controle 29 mis a jour, vu ROUGE avant (comptable ok:0), vert apres (0 KO).
  Appliquee par l'utilisateur (l'ecriture en production est refusee a l'agent par le garde-fou).
- **Demande suivante** (29/10) : absences des enseignants dans le calendrier et le panneau du jour de Temps de
  presence.

### 29/10 · Absences des enseignants dans le calendrier de Temps de presence

- **Decisions de l'utilisateur** : les absences d'enseignant sont visibles de TOUT le personnel, enseignants compris,
  avec les memes informations (seances, decision, remplacant) ; jamais le motif (preconisation). Rendu inspire d'une
  capture fournie (barres sur les jours) ; calendrier jusqu'en bas de la page.
- **Base** : `absences_enseignants_information(p_debut, p_fin)` (SECURITY DEFINER, tout le personnel, jamais un parent,
  ecole par `current_etablissement_id()`), sans motif, avec le nom (la fiche `teachers` d'un collegue est fermee a
  l'enseignant). La table reste fermee. Migration `absences-enseignants-information.sql`, controle 33 (vu rouge, vert
  en transaction annulee, vert apres application par l'utilisateur).
- **Ecran** : `chargerAbsencesInformation` (contexte.ts) ; `barresDeLaSemaine` / `joursCouverts`
  (`lib/temps-presence/barres-absences.ts`, teste : coupe aux bords de semaine, rangement sans chevauchement, minuit
  pile = jour non couvert). Barre « NOM P. » (`nomInitialeEnseignant`, NOM avant Prenom malgre la capture), fond
  neutre, trait de la couleur du type reserve « absence », ambre s'il reste des seances a decider ; infobulle (nom,
  periode, seances et decisions, 8 au plus) ; clic = fiche de l'absence (encadrement, ou l'enseignant pour les siennes),
  sinon selection du jour. Lignes de barres deduites de la hauteur MESUREE (ResizeObserver), « +N » au-dela.
  Panneau du jour : une ligne en lecture par absent (part du jour, seances du jour, decision). Recapitulatifs :
  l'enseignant n'y voit toujours que ses heures.

### 29/10 · Calendrier de Temps de presence, retouches apres essai ; remplacements dans l'assiduite

- **Motif visible de tout le personnel** (decision de l'utilisateur, revient sur « jamais le motif ») : jamais aux
  parents. Migration `absences-enseignants-information-motif.sql` (la fonction rend `motif`, supprimee puis recreee,
  droits compris) ; controle 33 inverse (un collegue lit les motifs), vu rouge, vert apres application.
- **Infobulle d'une barre** : le nom et le motif seulement (la liste des seances etait trop massive) ; le motif aussi
  sur la ligne du panneau du jour. **Pastilles d'heures** gardees, ecart de 6 px sous la derniere barre.
- **Lien vers l'absence** : retire des barres du calendrier (le clic ouvre le jour), garde dans le panneau du jour.
- **Assiduite, remplacements** : « 0 remplacement assuré » pour une remplacante designee sur deux seances a venir
  (vrai mais trompeur : les heures naissent de la validation). L'assiduite lit desormais les remplacements DECIDES
  (`absences_enseignants_seances`), etat Assuré (seance validee) / À venir / Non validé (passee sans validation),
  classe, absent (nom par `absences_enseignants_information`) ; compteur « N remplacements · X assurés · Y à venir » ;
  une heure de remplacement nee d'une seance decidee ne s'affiche pas deux fois. Lien vers l'absence sur la fiche
  enseignant seulement (pas sur Mon compte : un enseignant ne lit pas l'absence d'un collegue).

### 29/10 · Temps de presence sans lien vers l'absence ; fiche d'une absence en cartes

- **Temps de presence** (demande de l'utilisateur) : aucun lien vers la fiche d'une absence d'enseignant, ni sur les
  barres (le clic sautait au premier jour de l'absence), ni dans le panneau du jour. La barre n'est plus un bouton :
  un clic selectionne la case qu'elle recouvre SOUS le pointeur, comme un clic sur la case. Prop `peutOuvrirAbsence`
  retiree.
- **Fiche d'une absence** : les seances touchees passent du tableau aux CARTES (date, horaire, liste « Décision »,
  « Familles prévenues le »), alignees en grille qui se replie (14 rem minimum), couleur selon la decision CHOISIE
  avant meme d'enregistrer, jetons d'etat de la charte : À décider `ton-attente`, Annulée `ton-danger`, Remplacée
  `ton-remplacement`, Validée `ton-ok` (decision en lecture). Index des couleurs en tete du bloc.
- **Fiche d'une absence, alignement** (capture du 29/10) : les listes « Même décision » depassaient du cadre (celle
  « pour toutes » de la hauteur fixe du bandeau, celles des creneaux du bord droit). Colonne de gauche de largeur
  fixe (`COLONNE_TITRE`, 22 rem des `sm`) pour l'index des couleurs et les titres de creneau ; chaque liste suit a la
  meme distance. « Même décision pour toutes » sous le bandeau, a cote de l'index ; Enregistrer reste dans le bandeau.
- **Fiche d'une absence, Annuler** (demande du 29/10) : bouton « Annuler » (secondaire) a gauche d'Enregistrer, qui
  remet les listes sur les decisions enregistrees ; grise tant que rien n'est modifie ou pendant l'enregistrement.
- **Familles prevenues d'un remplacement** (demande du 29/10, revient sur « aucun email pour une seance remplacee »
  du 28/10) : a l'enregistrement, une seance A VENIR qui passe a « Remplacée par » (ou change de remplacant) ouvre la
  confirmation avec la case « Prévenir les familles du remplacement », DECOCHEE par defaut (preconisation acceptee par
  « go » : rien ne change pour les familles, une longue absence multiplierait les emails). Email par foyer et par
  classe (`prevenirFamilles`, sorte `remplacee`) : « assurée par un enseignant remplaçant », sans motif, sans
  l'absent, sans le remplacant (il peut changer). Une seance annoncee annulee qui passe a remplacee ne recoit que
  « maintenue ». Rien n'est note en base pour cet envoi.
- **Ecart barres / pastilles** (capture du 29/10) : 2 px au lieu de 6. Le numero du jour fait 16 px (20 px seulement
  pour le jour courant, pastille ronde) alors que les barres sont posees a 24 px (4 + 20) : la ligne du numero prend
  `min-h-5` dans toutes les cases.

## 29/10 · Lot 5 du chantier Planning / absences : le nettoyage

- **Pourquoi** : qui assure une seance se DEDUIT a la date (`lib/edt/seance.ts`) ; les copies sur le creneau
  (`schedule_slots.teacher_id`) et sur la seance (`override_teacher_id`, horaires modifies) ne servaient plus et
  pouvaient contredire la deduction. Le FK de `schedule_slots.teacher_id` etait en ON DELETE CASCADE : supprimer
  une fiche enseignant effacait ses creneaux.
- **Code** : fiche classe sans cascade du titulaire sur les creneaux ni bloc remplacants / historique ; modale EDT
  en creation seule (seance ponctuelle, conflits aussi contre les series du jour) ; `handleSaveException` mort
  supprime ; remplacant en memoire renomme `remplacant_teacher_id` / `remplacant_profil_id` (rempli par
  `fusionnerDecisions`, jamais lu en base) ; horaires d'une seance = ceux du creneau ; suppression d'un enseignant
  sans dependance EDT.
- **Migration** `lot5-nettoyage.sql` : `valider_seance` et `fn_demo_peupler` rapiecees par ancrage, colonnes
  retirees, gardes `schedule_exceptions_modifiee_salle` et `class_teachers_titulaire_seul`. Controle 34.
- **Incident** : premier essai dans l'editeur SQL Supabase refuse (« ancrage 3 introuvable ») : le corps en base est
  en CRLF (normalise), mais le collage sous Windows remettait l'ancre multi-ligne en CRLF. Ancres normalisees aussi.
  Puis la migration a ete jouee AVANT le deploiement du code (production en erreur quelques minutes, corrigee par
  le push). Lecon : un changement restrictif = pousser le code, attendre le deploiement Vercel, PUIS jouer.

## 29/10 · Emploi du temps casse apres le lot 5 ; sortie des `any`, lot 2 (`lib/dashboard`)

- **Incident (corrige, commit `add7be2`)** : la page Emploi du temps et son rechargement demandaient encore
  `teachers(...)` a travers `schedule_slots.teacher_id`, supprimee par `lot5-nettoyage.sql`. PostgREST refusait la
  requete (PGRST200) : emploi du temps vide sur toutes les ecoles jusqu'au deploiement du correctif. Le compilateur ne
  l'avait pas vu : resultat force en `as any`. Le nom etait deja deduit (`quiAssure`) : imbrication et bloc de
  completion du nom (code mort) retires, `teacher_id` retire de `SlotData` et `SlotSource`. Verifie : aucune autre
  requete ni fonction de la base ne lit les colonnes retirees. Lecon : avant de retirer une colonne, chercher aussi les
  IMBRICATIONS PostgREST qui passent par sa cle etrangere (`table(...)` dans un `select`), pas seulement son nom.
- **Lot 2 des `any`** : les 5 chargeurs de tableau de bord recoivent `SupabaseClient<Database>` ; 91 `any` et toutes
  les conversions forcees (`as SlotSource[]`, `as ExceptionSource[]`, `as string`, `.count as number | null`)
  retirees : chaque ligne est typee par sa requete. Replis des requetes conditionnelles a la forme de la reponse
  (`error: null` la ou il est lu). Trouves en chemin : parenthese en trop dans la requete des creneaux du tableau de
  bord enseignant (toleree par PostgREST, corrigee) ; cle adulte des notes par `cleAdulte` (source unique) ; dates
  d'inscription et d'evaluation NULL possibles en base ecartees par le filtre qui les supposait presentes.
  Comportement inchange. Bilan : 520 `any` (lint 0 erreur, 527 avertissements), 178 tests, build OK.

## 29/10 · Absences enseignants : lecture pour l'enseignant et le comptable

- **Demande** : hors encadrement et secretaire, le personnel voit les absences d'enseignant en lecture. Remplace le
  choix du lot 3b-1 (« l'enseignant voit SES absences », pris par defaut). Le comptable est inclus (reponse du 29/10).
- **Sans migration** : pour ces roles, la liste et la fiche lisent `absences_enseignants_information` (SECURITY
  DEFINER, ouverte a tout le personnel, jamais aux parents), deja source du calendrier de Temps de presence. La RLS de
  `absences_enseignants` reste celle du lot 3 (l'enseignant n'y lit que les siennes), et celle de `teachers` ne lui
  rendrait pas le nom d'un collegue. `AbsenceInformation` porte aussi `teacherId`, `nomCivilite`, `motifCle` ;
  `TOUTES_DATES` = liste et fiche non bornees a une annee. Menu ouvert au comptable.
- **Limite acceptee** : un enseignant ne lit que SES validations de seance ; sur la fiche d'un collegue, une seance
  validee montre sa decision sans l'etat « validee ».

## 29/10 · Tableaux de bord : action urgente mise en valeur ; icone du plein ecran

- **Demande** : l'alerte des seances d'absence a decider etait presente mais peu visible ; les actions urgentes
  doivent ressortir. Seule ligne jugee urgente (proposition acceptee) : « Absences d'enseignant » tant qu'une seance
  reste a decider (echeance : une classe sans enseignant le jour J). Les autres lignes restent du suivi.
- **Rendu** (direction / admin, resp. pedagogique, secretaire) : la ligne passe en TETE de « A traiter »
  (`absencesUrgentes`), bandeau `.ton-attente` + barre ambre de 3 px (`.ligne-urgente`, sans marge negative : les
  listes a defilement la couperaient), triangle d'avertissement decoratif, libelle en gras avec la plus proche seance
  a decider (« prochaine sam. 07/11 », `AlerteAbsences.prochaine`, calculee sans requete de plus). Sans seance a
  decider : ligne neutre « en cours ou a venir », a sa place.
- **Plein ecran** : `Maximize2` / `Minimize2` (fleches diagonales) au lieu de `Maximize` / `Minimize` (choix A).

## 29/10 · Sortie des `any`, lot 3 (`lib/closure`, passage d'annee)

- **Pourquoi d'abord ici** : l'archivage n'a lieu qu'une fois par an ; ses lignes (`any[]`) n'etaient verifiees par
  personne avant le jour J.
- **Fait** : les 6 audits et `generateArchive` recoivent `SupabaseClient<Database>` ; 81 `any` retires. Les lignes
  d'archive sont typees par leurs tables (`TablesInsert<'student_year_history' | 'family_year_finance' |
  'class_year_history'>`), RETOUR DE `.map` ANNOTE : sans annotation, TypeScript ne signale pas une colonne en trop ou
  mal orthographiee dans un `.map` (seulement une colonne obligatoire manquante). Essai rouge : `year_lable` -> 4
  erreurs, une par type de ligne. Colonnes jsonb de l'historique declarees dans `src/types/json.ts` (`ArchiveBulletin`,
  `ArchivePaiement`, `ArchiveAjustement`, `ArchiveCotisation`, `ArchivePeriode`, `ArchiveCreneau`, `ArchiveParticipant`)
  et reportees par `npm run types-db` ; l'Historique des classes les reutilise (copie a la main et conversion retirees).
  Cle adulte par `cleAdulte`. Evaluations sans periode ecartees explicitement (filtrees par periode, jamais vides).
- **Signale, non traite** : depuis le lot 5, `class_teachers` ne contient que des titulaires ; la colonne
  `class_year_history.remplacements` (lue dans `class_teachers`) sera donc toujours vide. Les remplacements vivent
  dans `absences_enseignants_seances` : les archiver de la sont une decision a prendre.
- Bilan : 433 `any` (lint 0 erreur), 178 tests, build OK, aucune migration.

## 29/10 · Sortie des `any`, lot 4 (financements)

- **Calculs** (`family-financials`, `departs`, `cout-heures`) : le client maison `type SB = { from: (table) => any }`
  remplace par `SupabaseClient<Database>` ; toutes les requetes du calcul d'argent partage (tableaux de bord,
  Reglements, Synthese, archivage) sont desormais verifiees. `EleveParti` / `AdultePartie` DEDUITS de la requete de
  `chargerDeparts` (selections `as const`), plus de copie a la main. Un enfant ou un adulte present porte
  `depart: null` (le calcul ne distingue plus par `'depart' in`). `chargerCoutHeures` sans bornes d'annee rend un
  cout nul sans lire (la lecture bornee par NULL rendait deja vide).
- **Reglements** : les lectures de la page passent dans `lib/financements/reglements.ts` (`chargerReglements`,
  deplacees telles quelles) ; `ReglementsShell` et `FinancementsClient` tirent leurs types de `DonneesReglements`
  (le `Mouvement` recopie a la main est retire). Historique des annees passees en `ArchivePaiement` (lot 3).
- **Defauts trouves** : l'infobulle de classe des Reglements prevoyait « Niveau ... » mais les requetes eleves et
  adultes ne lisaient pas `classes.level` (seuls les enfants partis l'avaient) : ajoute. Archives d'un foyer supprime
  (`family_year_finance.parent_id` NULL) rangees sous une cle `"null"` jamais affichee : ecartees.
- **Source unique** : `lib/erreur.ts` (`messageErreur`), car une erreur PostgREST n'est pas une `Error`.
  Synthese : depenses et revenus typees par leurs tables (`Pick<Tables<...>>`), charges utiles sans `any`.
  Infobulle Recharts typee.
- Bilan : 325 `any` (lint 0 erreur), 178 tests, build OK, aucune migration.

## 30/10 · Sortie des `any`, lot 5 (eleves, parents, affectation)

- **Fiche eleve** : les lectures de la page passent dans `lib/students/fiche.ts` (`chargerFicheEleve`, selections
  `as const`, `SELECTION_PARENTS` partagee avec la creation) ; `StudentDetail` et ses onglets (Scolarite, Discipline,
  Documents, Historique, formulaire) tirent leurs types de `FicheEleve` (copies locales retirees). `ContexteDepart`
  vit dans ce module.
- **Fiche parent** : `buildAdultCurrent` devient `chargerScolariteAdulte` (`lib/parents/fiche.ts`, client type) ;
  `ParentDetail` et `ParentAdultHistory` typent par `ScolariteAdulte` et `Tables<'student_year_history'>`.
- **Affectation, actions, liste des parents** : types tires des requetes ; `catch` du formulaire eleve en `unknown`
  (`messageErreur`, erreur PostgREST en `Partial<PostgrestError>`). Controle vu ROUGE (colonne retiree d'une selection).
- **Defauts trouves** (colonnes NULLABLES jamais NULL en pratique) : statut ou date d'affectation NULL n'affichent plus
  rien de casse (onglet Scolarite) ; `classes.max_students` NULL faisait paraitre la classe PLEINE en affectation
  (`n >= null` vaut `n >= 0`) : repli sur le defaut de la base (25), comme la liste des classes. Mesure : 0 classe sur 4.
- **Signale, non traite** : le professeur principal est pris sans `titulaireActuel` (un ancien titulaire peut
  s'afficher) dans la fiche eleve (infobulle, fratrie), la fiche parent (cours adulte), le depliant des enfants de la
  liste des parents et les deux ecrans d'affectation.
- Bilan : 226 `any` (lint 0 erreur), 178 tests, build OK, aucune migration.

## 30/10 · Titulaire : temps reel contre historique

- **Decision de l'utilisateur** : les ecrans en TEMPS REEL nomment le titulaire EN POSTE (`titulaireActuel`, jamais un
  ancien) ; les ecrans RECAPITULATIF / HISTORIQUE nomment « initial puis remplacant » (premier et dernier par date
  d'effet, ceux du milieu omis, un seul nom sans changement). Source unique : `libelleTitulaires`
  (`lib/teachers/titulaire.ts`, teste). Proposition « partout » refusee.
- **Temps reel** : fiche eleve (infobulle de l'en-tete, fratrie, carte de l'annee en cours), fiche parent (cours
  adulte), depliant des enfants de la liste des parents, affectation enfants et adultes (liste, en-tete, badge). Les
  requetes lisent desormais `effective_until` (avant : premier `is_main_teacher` venu, ancien titulaire possible).
- **Historique** : onglet Scolarite de la fiche eleve (cartes des annees passees), colonne Titulaire de l'Historique
  des classes (le detail garde la liste datee). Aucun cas en base au 30/10 (aucune classe n'a change de titulaire).
- **Signale, non traite** : la carte fratrie prend la PREMIERE affectation du frere ou de la soeur, sans filtre
  d'annee ni de statut (classe passee ou quittee possible).
- Bilan : 185 tests, lint 0 erreur, build OK, aucune migration.

## 30/10 · Carte fratrie de la fiche eleve

- **Decision de l'utilisateur** : la carte liste TOUS les freres et soeurs enregistres (inchange) ; la classe affichee
  est celle de l'ANNEE EN COURS (affectation active), plus la premiere affectation trouvee (classe passee ou quittee
  possible). Mentions accordees au genre (`accordGenre`) : « Non affecte / Non affectee » (actif sans classe cette
  annee), « Non actif / Non active » (inactif) ; tournures neutres « Sans classe cette annee » / « Fiche inactive ».
- Jour de la seance en francais par `seanceDeClasse` (s'affichait en anglais brut : « monday »). Titulaire en poste.
- Etiquette « inactif » a cote du nom retiree (doublon de la mention, non accordee) ; le nom reste grise.
- Bilan : 185 tests, lint 0 erreur, build OK, aucune migration.

## 30/10 · Sortie des `any`, lot 6 : cahier de texte

- Lectures de la page deplacees dans `lib/cahier-texte/donnees.ts` (`chargerCahierTexte`) ; l'ecran, les deux fenetres
  de detail et les deux formulaires tirent leurs types de ces requetes (`SeanceCahier`, `DevoirCahier`, `ClasseCahier`).
  43 `any` -> 0 dans le dossier (183 restants dans `src`).
- Copies retirees : nom de l'enseignant (4 copies) -> `nomCompletEnseignant` ; infobulle de classe (2 copies avec leur
  table des jours) -> `classInfoWithTeacher` (rendu identique : civilite = « M. » ou « Mme » seulement en base) ;
  cles adultes -> `cleAdulte` / `lireCleAdulte` ; `catch` des formulaires -> `messageErreur`.
- **Defauts trouves en typant** :
  - Pointage « vu / fait » d'un devoir d'ENFANT : l'insertion `homework_status` n'envoyait pas `parent_id` (NOT NULL,
    sans declencheur), echec silencieux. Table vide en base, seuls les parents pointent (comptes suspendus en V1) :
    aucun effet aujourd'hui. L'ecran envoie desormais le foyer du parent connecte.
  - Auteur propose a l'encadrement : premier titulaire venu (ancien possible) -> `titulaireActuel`.
  - Jour des cartes en anglais brut -> `seanceDeClasse`.
  - Fenetre de lecture de l'enseignant calculee par `toISOString` (UTC) -> jour de Paris (`horodatageParis`).
- Bilan : 185 tests, lint 0 erreur (199 avertissements), build OK, aucune migration.

## 30/10 · Sortie des `any`, lot 7 : communications et notifications

- Lectures dans `lib/communications/donnees.ts` (liste, detail, ecran d'envoi) et `lib/communications/notifications.ts`
  (liste et detail) ; 6 composants tirent leurs types de ces requetes (copies a la main supprimees). Action d'envoi et
  routes `api/notifications` typees (`catch` -> `messageErreur`, enseignant de l'email de devoir -> `nomCompletEnseignant`).
- Jointure `classes:classes!target_class_id(...)` : le raccourci `classes:target_class_id(...)` ne se type pas quand il
  porte une relation imbriquee (`class_teachers`). Verifie en lecture seule : PostgREST accepte l'indice (un indice
  bidon leve PGRST200).
- **Defauts trouves en typant** :
  - Detail d'un message de classe : titulaire lu en `.maybeSingle()` sur `is_main_teacher` -> erreur muette (ligne
    « Enseignant » absente) des qu'une classe a change de titulaire.
  - Messages envoyes (filtre par classe, detail) : premier titulaire venu -> HISTORIQUE, `libelleTitulaires`
    (« initial puis remplacant »), a confirmer par l'utilisateur.
  - Ecran d'envoi (select classe) : ancien titulaire possible -> `titulaireActuel` (temps reel).
  - Horaire du detail et de l'ecran d'envoi en anglais brut -> `seanceDeClasse`.
  - Aucun effet en production au 30/10 (aucun changement de titulaire, aucun message en base).
- Bilan : 153 `any` au lint (191 au debut du lot), lint 0 erreur (161 avertissements), 185 tests, build OK, aucune
  migration.

## 30/10 · Sortie des `any` terminee (lots 8 et suivants)

- Demande de l'utilisateur : « on fait toutes les corrections et je ferai les tests ensuite » (lots enchaines sans
  arret pour tests). Resultat : 0 `any` dans `src` (226 au debut du chantier), lint 0 erreur 0 avertissement.
- Tableau de bord : en-tete commun (periode, notifications) dans `lib/dashboard/commun.ts`, parent dans
  `lib/dashboard/parent.ts` ; `recentNotifs` type `NotifRecente` dans les 6 variantes et `DashboardHeader`.
- Fiche classe, EDT, appel enfants et adultes, cotisations, bulletins (+ PDF : types `jspdf-autotable`,
  `lib/pdf/tableau.ts` `finDuTableau` aussi pour l'attestation), passage d'annee, notes, ressources, types de
  presence, sidebar (`LucideIcon`), routes et `catch` (`messageErreur`), `classInfo.ts` et `VizTooltip` types.
- `year_audits.recap_json` declare dans `ColonnesJson` (`AuditResult`) ; `npm run types-db` : seule cette colonne change.
- Bulletins : la relecture apres archivage / appreciation ne demande plus que les colonnes communes (la cle du
  participant est connue) ; la selection conditionnelle « adulte ou eleve » ne se typait pas.
- **Defauts trouves** :
  - SECURITE : l'enrolement TOTP ecrivait la reponse complete de `mfa.enroll` (secret TOTP, URI otpauth) dans la
    console du navigateur. Journaux retires.
  - Tableau de bord parent (dormant) : classe = premiere affectation (-> annee en cours, active), devoirs de classes
    passees, « aujourd'hui » en UTC (-> `jourParis`), genre compare a 'M' / 'F' (base : male / female, pastille
    toujours grise ; neutre desormais, bleu et rose hors charte).
  - Liste des enseignants : « Classe actuelle » au jour UTC -> `jourParis`.
  - `grades.is_absent` (defaut false, 0 NULL) normalise a la lecture ; jour des creneaux et `vacations` (0 NULL)
    admis NULL dans les types de la fiche classe.
- Nettoyage : imports et prop inutilises, `useCallback` inutile (React Compiler) dans l'affectation adultes.
- **Signale, non traite** : email de devoir qui recopie `destinataires-classe` ; copie des periodes et cotisations a
  la creation d'une annee sans verification d'ecriture.
- Bilan : 185 tests, build OK, aucune migration.

## 30/10 · Colonnes a valeur par defaut : NOT NULL

- Decision du 27/10 (NOT NULL apres la sortie des `any`) executee : 72 colonnes (57 comptees le 27/10, des tables
  ajoutees depuis). Exclue : `evaluations.max_score`, ou NULL a un sens (diagnostique, 4 lignes sur 12).
- Preuves avant migration : 0 NULL en base (lecture seule) ; types simules NOT NULL (216 lignes) -> 0 erreur au
  type-check, donc aucune ecriture du code n'envoie NULL ; fonctions de la base lues (creation de comptes,
  `import_foyer`, `fn_demo_peupler`, `declarer_depart_eleve`) : valeur ou repli partout.
- Migration `colonnes-defaut-not-null.sql`, controle 35 (rouge avant, vert dans une transaction annulee, puis vert
  apres la migration jouee par l'utilisateur). Le controle refuse aussi toute AUTRE colonne a defaut acceptant NULL :
  une colonne nouvelle a defaut se declare NOT NULL, ou devient une exception justifiee du controle.
- Code : `npm run types-db` (216 lignes), replis retires (`max_students ?? 25` / `?? 30`, `is_absent ?? false`,
  titulaire, eleve actif, statut d'envoi, nombre de destinataires, premier jour de semaine, coefficient) ; vacances et
  feries lus par leur type (fin des `as never[]` et d'un type de requete ecrit a la main). Reperage par la regle
  `no-unnecessary-condition` lancee a part (config temporaire, non conservee).
- Ecart fiche classe 30 / base 25 : regle le meme jour (25, voir plus bas).
- Bilan : type-check 0, lint 0 erreur 0 avertissement, 185 tests, build OK.

## 30/10 · Fiche classe : effectif propose aligne sur la base

- Decision de l'utilisateur (« a corriger / aligner ») : une nouvelle classe est proposee avec 25 eleves, le defaut de
  `classes.max_students` en base (30 auparavant). Constante `EFFECTIF_PAR_DEFAUT` de `ClassForm.tsx`, aussi repli d'un
  champ vide a l'enregistrement. Classes existantes inchangees.

## 30/10 · Fiches : on reste sur la fiche apres une modification

- Decision de l'utilisateur : apres validation / modification d'une fiche ouverte depuis une liste, on RESTE sur la
  fiche ; le retour a la liste devient manuel (« Retour a la liste », « Annuler », filtres et origine conserves).
  Seule exception : apres une CREATION, retour a la liste (choix B). Une suppression y ramene aussi (fiche disparue).
- Six fiches : Classe, Apprenant, Parents, Enseignant, Utilisateur, Annee scolaire. Message de confirmation ajoute la
  ou il manquait (Apprenant, Enseignant, Parents). Fiche parents ouverte en fenetre : fermeture inchangee.
- Piege evite : rester sur la fiche avec l'etat local du formulaire aurait recree, au second enregistrement, les
  creneaux ajoutes (sans id). Le formulaire porte `key={ligne.updated_at}` (declencheur `update_updated_at_column`
  sur classes, students, parents, teachers, profiles) : la page rechargee le remonte avec les donnees enregistrees.
  `school_years` n'a pas `updated_at`, mais periodes et types d'evaluation y sont remplaces a chaque enregistrement.
- Regle de CLAUDE.md (section 6) reecrite ; en-tete de `lib/navigation/retour.ts` mis a jour.
- Bilan : type-check 0, lint 0, 185 tests, build OK.

## 30/10 · Signales traites : email de devoir, cahier de texte, `prepareNextYear`

- Email d'un nouveau devoir (`api/notifications/homework`) : passe par la source unique `destinatairesDeLaClasse`
  (la route recopiait la resolution). La source gagne `noms` (« Eleve » / « Eleves ») et `tutor_number` (metadonnee
  de la notification adulte) : email inchange.
- `cahier-texte/actions.ts` : 9 conversions de type ecrites a la main retirees (`modifierDevoir`, `modifierSeance`),
  enseignant par `nomCompletEnseignant`.
- `prepareNextYear` supprime (accord de l'utilisateur) : plus appele depuis la refonte du passage d'annee (09/08) ; ses
  copies de periodes et cotisations ne verifiaient pas leur ecriture. Code seul, aucune donnee touchee.
- CLAUDE.md, point 4 : `npm audit` (0 vulnerabilite) et « email a la modification d'un devoir » (deja en place) retires.
- Demande suivante de l'utilisateur : avant la purge, s'assurer que chaque donnee purgee a bien ete historisee.
- Bilan : type-check 0, lint 0, 185 tests, build OK.

## 30/10 (soir) · Chantier ouvert : historisation avant purge et bilan financier annuel

- Demandes de l'utilisateur, rien n'est code : s'assurer que chaque donnee purgee a ete historisee ; un bilan
  financier pour la comptabilite avant la purge ; un historique financier annee par annee.
- Etat des lieux, plan propose et questions en attente : CLAUDE.md, section 8, point 1 (« ENSUITE »).

## 02/11 · Node2Shell corrige en production

- La pastille de version de la console affiche **Node.js v24.22.2** (capture de l'utilisateur) : Vercel a publie une
  version >= 24.22.1, la CVE-2026-111497 est corrigee en production sans redeploiement. Point 0 de CLAUDE.md
  (verification a chaque reprise) retire.

## 02/11 · Historisation avant purge et bilan financier annuel

Reponses de l'utilisateur aux questions du 30/10 : (a) ventiler par mois et par moyen de paiement ; (b) PDF et
Excel ; (c) cahier de texte historise, consultable dans l'Historique des classes ; (d) messages et notifications :
perte acceptee ; (e) remplacements historises. Bilans dans un SOUS-MENU de Financements (admin, direction,
comptable). « go » sans reponse aux deux questions suivantes = preconisations acceptees : `write-excel-file`
(4.1.1, meme auteur que `read-excel-file`, seule dependance `fflate`) et bilan PROVISOIRE de l'annee en cours.

- Constat de lecture : la purge supprime les creneaux, et `absences_enseignants_seances` part en CASCADE : les
  decisions d'absence (remplacant, seance annulee) disparaissaient sans trace (historique vide depuis le lot 5).
- Migration `historisation-avant-purge.sql` (additive) : table `bilans_financiers` (ecole x annee, `chiffres`
  figes, `comptages`, date, auteur ; lecture trio Financements, ecriture admin / direction) ; colonne
  `class_year_history.cahier_texte` ; `releve_historisation(annee)` (comptage des donnees purgees ou resumees) ;
  `verifier_historisation(annee)` (manques : participants, bulletins, foyers soldes, classes, bilan, releve
  different = ajout OU suppression depuis l'archivage, modification posterieure par date) ; `purge_school_year`
  rapiecee (ancre verifiee) : refuse tant que la liste n'est pas vide, dans sa transaction.
- Controle 36 (ecole jetable) : 9 essais, vu ROUGE sans la migration. Controles 05, 25, 26 rejoues avec la
  migration : rien ne change.
- Archivage (`archiveYear`) : bilan fige (`etablirBilan(chargerEntreesBilan(...))`, meme calcul que la Situation
  financiere) et releve pris au meme instant ; remplacements seance par seance (date, horaire, absent, remplacant
  ou annulee) ; cahier de texte (seances + devoirs rattaches, devoir hors seance a sa date de creation). Titulaires :
  `class_teachers` filtre sur `is_main_teacher`. « Annuler la cloture » supprime aussi le bilan.
- `chargerCoutHeures` : detail par personne et par type (`byPerson`), heures par type.
- Carte de purge (fiche de l'annee) : liste des manques (`lib/closure/historisation.ts`, libelles accentues) et
  bouton grise avec infobulle.
- Financements -> Bilans annuels (`/dashboard/financements/bilans`) : selecteur d'annee (`?bilan=`), synthese,
  cotisations, encaissements par mois et par moyen, depenses, autres revenus, cout du personnel ; PDF (nouvel
  onglet) et Excel (Synthese, Paiements, Ajustements, Depenses, Autres revenus, Personnel). Une annee archivee lit
  ses paiements dans `family_year_finance` : l'Excel reste reproductible apres la purge.
- Historique des classes : colonne Remplacements resumee, detail en onglets (Eleves, Remplacements, Cahier de texte).
- `lib/financements/libelles.ts` : moyens de paiement (3 copies retirees) et types d'ajustement.
- Limite connue : une decision d'absence RETIREE apres l'archivage ne se voit que par le releve (nombre), pas par
  une date.

## 02/11 · PDF : montants de 1 000 € et plus mal affiches

- Capture du bilan PDF de l'utilisateur : « 7 /990,00 € », cellules debordees. Cause : `toLocaleString('fr-FR')`
  separe les milliers par U+202F et colle « € » par U+00A0 ; Helvetica (police standard de jsPDF) n'a pas ces
  glyphes. Meme defaut latent dans l'attestation de paiement et le PDF du Temps de presence (jamais vu : montants
  inferieurs a 1 000 €).
- `lib/pdf/nombres.ts` (source unique : `eurosPdf`, `nombrePdf`, `textePdf`) dans les 3 PDF ; test (le format brut
  contient bien U+202F, verifie). Montant, mois et libelle de cotisation d'ecran dans `lib/financements/libelles.ts`.
- « ADULTES (adultes) » : la mention n'est ajoutee que si le libelle ne dit pas deja « adulte » (`libelleCotisation`).
- Bilan : type-check 0, lint 0, 192 tests, build OK.

## 02/11 · Passe « valeurs en dur », tirets longs, matiere du cahier de texte

- **Valeurs en dur** : les codes de presence (`'ABS'`...) avaient deja disparu ; les chaines `'cours'`, `'activite'`,
  `'absence'` restantes sont des valeurs de CHECK lues en unions par les types generes (une faute de frappe ne compile
  pas) : laissees. Corrige ce qui etait RECOPIE : plafond des pieces jointes (4 copies -> `lib/communications/limites.ts`,
  messages et jauge compris) ; choix Cours / Activite (2 copies -> `OPTIONS_TYPE_CRENEAU`) ; regle « heure nee de
  l'EDT » (Temps de presence -> `estHeureDeLEdt`, reutilisee par `estTypeSaisissable`) ; domaine des comptes de
  demonstration (2 copies -> `lib/tenant/demo-comptes.ts`) ; adresse de l'ecole dans l'email de support
  (`schoolUrl`). Gardes en dur a dessein (commentes) : adresses de l'editeur (`contact@`, `superadmin@`).
- **Tirets longs et « (s) »** : inventaire par l'analyseur TypeScript (chaines et texte JSX seulement, hors
  commentaires). Aucun « (s) » ni « (e) » affiche. Tirets retires : aide de la messagerie (5), lien de
  reinitialisation tronque, apercu de l'email de support, gabarit « Reset Password » (regenere : a recoller dans
  Supabase). Restent ceux des journaux console et des scripts (non affiches).
- **Matiere du cahier de texte** : n'est plus forcee a « Général ». Deduite des creneaux de cours de la classe
  (unite d'enseignement) en vigueur a la date : aucune -> « Général » ; une -> verrouillee ; plusieurs -> choix,
  propose sur celle du jour, « Général » possible. En creation la valeur suit la date de la seance tant que rien
  n'est choisi ; en modification la matiere enregistree est conservee meme sortie de l'EDT. Regle pure et testee
  (`lib/cahier-texte/matiere.ts`, 6 tests), champ commun `ChampMatiere`. Valeurs stockees inchangees (pas de
  migration). L'archive du cahier de texte porte desormais la matiere (champ facultatif, anciennes archives sans).
- Bilan : type-check 0, lint 0, 198 tests, build OK.

## 02/11 · Aide integree : procedures utilisateur par ecran (cadre + Reglements)

- Demande : moins d'emails sur l'utilisation. Un assistant conversationnel a ete ecarte par l'utilisateur au profit
  d'un MODE D'EMPLOI integre : une procedure detaillee par fonctionnalite, consultee par l'utilisateur.
- Affichage : un panneau qui POUSSE le contenu aurait casse les ecrans concus sans defilement (EDT, listes,
  Reglements). Retenu (option 3) : tiroir SUPERPOSE au bord droit (420 px, plein ecran sur telephone, porte dans
  `<body>`, `role="dialog"` sous le pont du theme sombre, sans fond ni verrou, Echap ferme) + lien « Ouvrir dans un
  onglet » pour suivre une procedure en manipulant. Icone masquee sur un ecran sans procedure.
- Menu « Aide » (bas de la barre laterale, au-dessus du support, tout le personnel) : procedures par module, recherche
  sans accents, « Guide PDF » (procedures du role, sommaire, pagination). La fin d'abonnement reste reservee a
  admin / direction (le bloc du bas s'affiche desormais pour tout le personnel).
- Contenu en TypeScript type (`lib/aide/types.ts`) plutot qu'en Markdown : filtrage par role element par element,
  meme source pour l'ecran, la recherche et le PDF, aucune dependance. Gabarit : a quoi sert l'ecran, pas a pas,
  regles, bouton grise ou absent, questions frequentes, voir aussi. Rubrique « Qui peut faire quoi » RETIREE a la
  relecture de l'utilisateur : qui accede a l'ecran y a droit (le filtrage par role retire le reste).
- Premiere procedure : Reglements (9 taches, relue contre `FinancementsClient`, `PaymentModal`, `ImpayesAnterieurs`).
  A valider par l'utilisateur avant les lots suivants. Console editeur : pas d'aide (decision).
- Bilan : type-check 0, lint 0, 205 tests, build OK.

- Revu le meme jour a la demande de l'utilisateur : l'icone « ? » de la barre du haut devient un INTERCALAIRE.
  Languette « ? » au bord droit de la page, sous la zone profil, a la hauteur de la premiere ligne (`top-[81px]` =
  barre 61 px + marge 20 px), logee dans la marge droite (24 px sur ordinateur, 16 px en dessous de 1024 px). Le
  panneau coulisse de droite a gauche, languette accrochee a son bord ; second clic = rangement. Panneau `inert`
  une fois range. Signal : 3 pulsations (`.languette-signal`, halo `--brand-focus`) la premiere fois qu'un ecran est
  ouvert dans la session (`sessionStorage`), coupe par `prefers-reduced-motion`. Icone seule, masquee sans procedure.
  Le panneau commence sous la barre du haut (`top-[61px]`) : la zone profil n'est jamais recouverte.
- Retouches : infobulle de la languette a GAUCHE (nouvelle position `left` de `Tooltip`, ancree par la droite pour
  ne pas etre comprimee contre le bord) ; chevron au-dessus du « ? » (‹ rangee, › depliee) ; couleur : vert de marque
  rangee, orange dore `amber-500` + encre `secondary-800` depliee (couleur vive voulue par l'utilisateur ; l'orange
  sert ici d'ETAT, pas d'avertissement).
- Lot 1 ecrit (8 procedures au total) : Situation financiere, Statistiques sur reglements, Bilans annuels
  (`financements.ts`), Cotisations et taux, Audits & Passage d'annee (purge comprise, depuis la fiche de l'annee),
  Absences enseignants (liste + fiches `/*` ; taches de gestion reservees a direction / resp. pedago / secretaire,
  lecture seule pour enseignant et comptable), Etablissement et messagerie. Chaque procedure relue contre son ecran
  (libelles des boutons et champs releves dans le code). Test : fiche d'absence couverte par prefixe, taches de
  gestion absentes de la version enseignant.
- Lot 2 ecrit (15 procedures au total) : Apprenants (liste + fiche, taches de gestion hors enseignant), Parents et
  foyers, Affectations (enfants + adultes, retrait = correction sans donnees), Feuille d'appel (enfants + adultes),
  Cahier de texte (matiere deduite de l'EDT), Emploi du temps (validation, actions de seance, seance ponctuelle ;
  le glisser-deposer, desactive, n'est pas decrit), Temps de presence (saisie direction / secretaire / resp. pedago,
  couts selon le role). Releve : la liste des apprenants montre a l'enseignant « Ajouter » et « Mettre a jour les
  statuts », que la RLS lui refuse (non corrige, signale).
- Lot 3 ecrit (33 procedures, tous les ecrans du personnel) : Tableau de bord, Notifications, Mon compte, Support,
  Importation, Gabarits, Saisie des notes, Bulletins, Classes archivees, Message aux parents, Message a l'equipe,
  Messages envoyes (le `/*` couvre la fiche d'un message ; ecriture placee AVANT dans le registre), Annees scolaires,
  Utilisateurs, Enseignants, Classes, Referentiel des cours, Types de presence, Ressources, Journal d'activite.
- Demande de l'utilisateur : le guide complet presente d'abord l'application et l'ordre de parametrage. Ajoute :
  « Mise en route de l'etablissement » (direction, 10 etapes dans l'ordre impose par les dependances : etablissement
  et messagerie, annee, salles, types de presence et cotisations, referentiel, equipe, classes, familles,
  affectations, puis chacun dans son role), en tete du menu Aide et du guide ; page « Presentation de l'application »
  du guide PDF : un tableau par module (fonctionnalite, a quoi elle sert, roles qui y accedent), tire des procedures
  (`presentationParModule`), pour tout lecteur. Guide genere hors navigateur pour chaque role (direction 49 pages)
  sans erreur ; rendu visuel non controle (aucun outil de rendu PDF sur le poste).

## 02/11 · Liste des apprenants en lecture seule pour l'enseignant

- Releve pendant l'aide (lot 2) : l'enseignant voyait « Ajouter », « Mettre a jour les statuts », la limite d'inscrits
  et les actions de ligne (modifier, supprimer), que la RLS lui refuse. Masques (jamais possibles pour ce role).
  La page de creation renvoie a la liste. Regle unique `lib/students/droits.ts` (`peutEcrireEleves`), reprise par la
  fiche (qui la portait seule). La ligne ouvre toujours la fiche, en lecture.

## 02/11 · CLAUDE.md allege

- Recettes « A TESTER » sorties vers `docs/A-TESTER.md` (classees par module ; un point verifie s'en retire, un
  chantier livre y ajoute la sienne). Historique de la sortie des `any` retire de la section 8 (il est plus haut dans
  ce journal). Dates et mentions d'historique retirees des regles (sections 1, 3, 4, 5). Aucune regle supprimee.
  486 -> 425 lignes, 41 -> 35 Ko.

## 03/11 · Espace famille, lot 1 : fondations

- Decision : l'acces parent devient une OPTION PAYANTE par ecole (tarif propre, forfait + prix par inscrit, fige au
  releve mensuel), developpee a l'abri (demonstration seule) ; plan, decisions et lots : `docs/ESPACE-FAMILLE.md`.
- Constat : le lien compte -> foyer etait casse. Les comptes s'ecrivaient en `tutor1/2_user_id`, mais les 7 regles
  parent et 6 lectures du code cherchaient `parents.user_id`, jamais remplie : aucun parent n'aurait rien vu, et le
  tuteur 2 n'etait prevu nulle part. `journal_parent_select` ouvrait en outre les SEANCES (internes) aux familles.
- Migration `espace-famille-fondations.sql` (jouee) : `etablissements.option_espace_famille`, tarif de l'option et
  releve (`fn_releve_facturation` reecrite, ancre md5), un compte = tuteur d'un seul foyer a une seule place (index
  uniques + declencheur), `foyer_du_compte` / `tuteur_du_compte` / `classes_du_compte` (annee en cours : enfants
  actifs + cours adultes de CE tuteur) / `devoir_de_mon_enfant` / `devoir_de_mon_cours` (fonctions et non
  sous-requetes : la RLS de `students` ne laisse rien lire au parent). Regles parent reecrites, seances retirees.
- Controle 37 (33 essais) : rouge avant (22 KO), vert apres ; controles 16, 25, 26, 35 verts avec la migration.
- Code : `lib/parents/foyer.ts` remplace les 6 lectures ; le cahier de texte parent prend ses classes de la base
  (cours adultes compris) ; le push part vers les comptes des tuteurs vises, option active seulement.
- Apres deploiement : `espace-famille-retrait-user-id.sql` jouee (`parents.user_id` supprimee), types regeneres, controle 37 vert.

## 03/11 · Espace famille, lot 2 : lecture « mon foyer »

- Migration `espace-famille-lecture.sql` (jouee). Deux voies : regles d'acces pour les tables sans donnee interne
  (enfants, classes, creneaux, exceptions, salles, matieres, annees, periodes, absences avec leur commentaire,
  absences et inscriptions adultes, bulletins archives et leur fichier, messages du foyer et pieces jointes) ;
  fonctions `famille_*` a colonnes choisies pour les autres (fiche sans `notes`, enseignants sans telephone ni
  email, seances annulees / remplacees sans absence ni motif, donnees brutes du calcul financier sans notes ni
  auteur). Decision 5 par `foyer_actif()` : foyer sans classe = noms des enfants et bulletins de l'annee jusqu'a
  `end_date`. Bulletins : annee en cours seulement.
- Releve en passant : `rooms_select` et `materials_select` sans role (tout compte de l'ecole, parent compris) ;
  reservees au personnel. Les documents requis restent lisibles du parent (decision du controle 12).
- Controle 38 (57 essais) : rouge avant (47 KO), vert apres. Tous les controles rejoues avec la migration : 12 et
  14 ont bouge (decision documents requis ; dossier racine et role sur les regles de stockage), corriges avant de
  jouer. Types regeneres.

## 03/11 · Espace famille, lot 3 : devoir fait

- Migration `espace-famille-devoir-fait.sql` (RESTRICTIVE, jouee apres deploiement du code) : declencheur
  `fn_statut_devoir` sur `homework_status` et `adult_homework_status` (gel de « Effectue » apres la date de rendu,
  « Vu » libre ; horodatage par la base, la valeur du navigateur est ignoree ; devoir, foyer, enfant et numero de
  tuteur figes) ; le participant adulte ne supprime plus son statut (contournait le gel).
- Fenetre du devoir : « Vu » pose a l'ouverture (etat, plus un bouton) ; « Effectue » par enfant, grise avec la
  raison apres la date de rendu (`Tooltip` + `RaisonBloquee`) ; ecriture par upsert sur la cle unique (deux tuteurs
  du meme enfant), erreur affichee (la creation echouait sans un mot) ; seuls les enfants de la classe du devoir.
- Controle 39 (15 essais) : rouge avant (11 KO), vert avec la migration en transaction annulee ; tous les controles
  rejoues, seul le 37 a bouge (refus par le gel avant la regle d'acces), corrige. Aide : « Donner un devoir » relue.

## 03/11 · Espace famille, lot 4 revise : push des parents en sommeil

- Decision utilisateur : « Bulletin disponible » reste une action MANUELLE de l'equipe (Communications > Parents),
  aucune automatisation ; le lot 4 prevu (notification posee par la base a l'archivage) est abandonne. Pas de
  notification du navigateur pour les familles (ni SMS) : email et notification dans l'espace seulement.
- Le push ne servait qu'aux parents. Interrupteur unique `PUSH_ACTIF = false` (`lib/push-actif.ts`, module a part
  de `lib/push.ts` qui charge `web-push`) : plus d'envoi depuis `createNotification`, bouton d'abonnement masque,
  `/api/notifications/subscribe` refuse. Code conserve, aucune migration.

## 03/11 · Espace famille, lot 5a : invitations

- Decisions utilisateur (12 a 16) : invitation 7 jours ; inviter = direction, secretaire, resp. pedagogique, envoi en
  lot = direction ; pas de case « Acces en ligne » mais un badge quand le compte est CONFIGURE ; statut et boutons
  dans Utilisateurs > Parents ; plus de mot de passe temporaire.
- Pourquoi pas le lien Supabase du personnel : gabarit unique a la marque de l'editeur, valable 1 heure, envoi par
  le SMTP du projet (plafonne). Ici : jeton propre (empreinte seule en base, 7 jours, usage unique), email par le
  SMTP de l'ecole, page « Activer mon acces » en POST ; le lien de reinitialisation Supabase est genere et verifie
  cote serveur au clic (son heure ne court qu'a partir de la), puis l'ecran de mot de passe existant.
- Migration `espace-famille-invitations.sql` (jouee) : dates d'invitation et de configuration sur `parents`,
  `foyer_du_compte()` exige un profil actif, table serveur `invitations_famille`, garde « compte parent de la meme
  ecole », RPC `preparer_invitation_tuteur` et `marquer_acces_configure`. Controle 40 (20 essais) rouge avant, vert
  apres ; tous les controles rejoues : le 26 liste maintenant la nouvelle table serveur.
- Middleware : compte `parent` d'une ecole sans l'option = connexion, message dedie (role EXPLICITE : verifie qu'aucun
  compte n'a de jeton sans role). Ancien code V1 retire (comptes a la creation de fiche, mots de passe temporaires).

## 03/11 · Espace famille, lot 5b : comptes parents, envoi en lot, demonstration

- Migrations jouees : `espace-famille-comptes-parents.sql` (`comptes_parents_ecole`, admin / direction : comptes,
  dates, derniere connexion lue dans `auth.users`, controle 41) ; `espace-famille-depart.sql` (rapiecage ancre de
  `fn_depart_tables` : `invitations_famille` effacee au depart, jamais exportee ; controle 08 vert, 62 tables).
- Utilisateurs > Parents (statut, derniere connexion, renvoyer, desactiver / reactiver), fenetre « Inviter les
  familles » (modele cours adultes en lot, envoi par paquets), colonne et badge « Acces en ligne » ; rien sans
  l'option.
- Releve en chemin : supprimer un foyer laissait ses comptes en ligne orphelins (supprimes desormais) ; l'email d'un
  tuteur modifie ne suivait pas sur son compte (adresse du compte changee AVANT la fiche, retour arriere si la fiche
  echoue, alerte a l'ancienne adresse).
- Demonstration : comptes `parent1` / `parent2` ajoutes a la liste, relies apres chaque peuplement.
- Constat : Utilisateurs reserve a admin / direction, donc seule la direction invite en pratique. Aide reportee au
  lot 7 (pas de condition d'option dans l'aide).

## 03/11 · Espace famille : invitations ouvertes a la secretaire et au resp. pedagogique, aide conditionnee

- Decision utilisateur : la secretaire et le responsable pedagogique invitent et renvoient (onglet « Parents »
  d'Utilisateurs, seul, option active) ; « Desactiver » / « Reactiver » restent a la direction (la garde des profils
  en base n'est pas assouplie), grises avec la raison. Migration `espace-famille-comptes-parents-roles.sql` (jouee,
  rapiecage ancre), controle 41 adapte (rouge avant, vert apres). La fenetre en lot lit l'etat des comptes par
  `comptes_parents_ecole` (la secretaire ne lit pas les profils parents).
- Aide : une procedure ou un element peut dependre d'une OPTION de l'ecole (`option: 'espace_famille'`) ; filtre
  dans `procedurePour`, `procedureDeLaPage` (premiere procedure LISIBLE de l'ecran), `proceduresDuRole`,
  `presentationParModule`, guide PDF. Procedure « Comptes parents (espace famille) » (direction, secretaire,
  resp. pedagogique), tache d'orientation dans « Utilisateurs », regles dans « Parents ». Test : un ecran ne se
  partage qu'avec une procedure complementaire d'option.

## 03/11 · Espace famille, lot 6a : ecrans du parent

- Migration `espace-famille-ecrans.sql` (jouee) : `famille_enfants()` (le parent ne lit pas `enrollments`, colonne
  `notes` interne) et `marquer_notification_lue` (le marquage « lu » d'un parent echouait : aucune regle
  d'ecriture). Controle 42 (10 essais), rouge avant, vert apres ; aucun autre controle n'a bouge.
- Menu parent propre (Mes enfants, Devoirs, Absences), retire des ecrans du personnel ; middleware : un parent
  n'atteint que ses ecrans ; `famille/layout.tsx` ferme l'espace au personnel.
- Tableau de bord parent refait sur les composants des autres tableaux de bord (l'ancien lisait les NOTES, hors
  decision 2, et des tables fermees au parent). Ecrans `famille/enfants`, `famille/devoirs` (lecture du cahier de
  texte en role parent, fenetre du devoir du lot 3), `famille/absences`.

## 03/11 · Espace famille, lot 6b : emploi du temps, bulletins, reglements, cours adulte fusionne

- Decision utilisateur : le cours adulte du tuteur est FUSIONNE avec les enfants (participant « Moi »), pas de menu
  « Mes cours » ; les reglements montrent chaque paiement.
- Emploi du temps : calcul pur `lib/espace-famille/semaine.ts` (6 tests) sur les briques de l'EDT de l'ecole.
  Bulletins : archives de l'annee, adresse signee. Reglements : `lib/espace-famille/finances.ts` (4 tests).
- Extractions pour une source unique du calcul : `sousTotalFoyer` (`lib/financements/foyer.ts`, repris par
  `family-financials.ts`), `departSelonMouvements` et les cles de depart (`compute.ts`, repris par `chargerDeparts`).
  Calcul de l'ecole inchange (memes operations, meme ordre) : a verifier a l'ecran (A-TESTER).
- Menu : champ `section` d'une entree. Aucune migration.

## 03/11 · Espace famille, lot 7 : deux interrupteurs, console, facturation, faille de la fiche ecole

- Decisions utilisateur (17 a 20) : interrupteur de la console (option facturee) PUIS interrupteur de l'ecole
  (Parametres · Etablissement, acces reel, coupure temporaire possible), la console ne coupe pas tant que l'ecole est
  ouverte ; « Inviter les familles » devient « Envoyer les invitations » (il n'ouvre rien) ; facturation sur
  l'option, mois commence du ; supplement sur la meme base que le tarif de base.
- Migration `espace-famille-lancement.sql` (jouee), controle 43. FAILLE PREEXISTANTE : `authenticated` ecrivait toutes
  les colonnes de `etablissements` et la direction pouvait, par une requete directe, prolonger son abonnement,
  rouvrir son ecole, changer sa limite d'inscrits ou s'activer l'option ; seul `est_demo` etait garde. Garde
  `fn_guard_etablissement_editeur` (requetes de l'application refusees ; service role et maintenance passent).
  Controle 24 ajuste (identite residuelle), controles 37 a 42 ouvrent l'espace.
- Console (encadre, tarif, compteurs, verrou de developpement), facturation (`montantReleve`, tests), encadre de
  l'ecole, boutons d'envoi grises, RGPD, aide, phase 9 de `MISE_EN_PRODUCTION.md`.

## 04/11 · Demonstration : comptes crees a la main supprimes a la remise a zero

- Constat (campagne de tests) : un enseignant de test cree a la main (`nberra+7@`) survivait a « Reinitialiser » et ne
  pouvait plus etre supprime. Cause : `fn_demo_peupler` creait une fiche pour CHAQUE compte enseignant de l'ecole, il
  etait donc « reembauche » a chaque remise a zero (classe, evaluations fictives = dependances bloquantes).
- Migration `demo-comptes-a-la-main.sql` (jouee) : fiche enseignant pour les seuls comptes `@demonstration.invalid`
  (prospects deja retablis avant le peuplement). Correctif par ancrage sur la definition en base ; garde de rejeu sur
  le texte remplace (`@demonstration.invalid` figurait deja dans la fonction, adresses des tuteurs : premiere garde
  fausse, vue a l'essai).
- Console : `supprimerComptesAjoutes` (`demo-actions.ts`) supprime, APRES le vidage, les comptes de l'ecole hors
  `@demonstration.invalid` et hors `super_admin` (editeur en intervention) ; echec non bloquant, signale et trace.

## 04/11 · Plan de tests complet, messagerie de la demonstration

- `docs/PLAN-DE-TESTS.md` reecrit : recette de toute l'application par session de connexion (S1 console a S9
  interrupteurs), transactions sensibles marquees et regroupees (S10 console, S11 securite transverse), S13
  messagerie. Donnees de la demonstration decrites (fil rouge foyer CHEN = `parent1`, foyer RUSSO pour l'argent).
  Releve en le redigeant : aucun refus d'un paiement superieur au reste (S2.44, decision a prendre).
- Garde-fou d'envoi : `estAdresseFictive` (`lib/tenant/demo-comptes.ts`, teste) ; `sendNotificationEmail` ecarte
  les adresses `@demonstration.invalid` et refuse avec sa raison si elles etaient seules (chaque ecran l'affiche
  dans ses echecs). Une demonstration dotee d'une messagerie n'envoie donc jamais vers une adresse inventee.
- Migration `demo-garder-messagerie.sql` (a jouer par l'utilisateur) : `fn_demo_vider` ne vide plus
  `etablissement_smtp` ; le depart d'une ecole l'efface toujours.
- Decision utilisateur (meme jour) : la messagerie de la demonstration NE survit PAS a « Reinitialiser ». Migration
  `demo-garder-messagerie.sql` retiree du depot sans avoir ete jouee (registre intact) ; le plan (S13, fin de
  campagne) dit de la ressaisir apres chaque remise a zero. Le garde-fou des adresses fictives reste.

## 15/11 · Secretaire : emploi du temps, cahier de texte, Reglements complet, referentiel des cours

- Decision utilisateur : la secretaire recoit ces 4 ecrans ; Reglements COMPLET (paiements, suppressions,
  reductions, relances, attestations, « Decider » un depart), cahier de texte comme l'encadrement, referentiel en
  ecriture. Restent fermes : Statistiques, Situation financiere, Bilans, Cotisations et la regle de depart.
- Emploi du temps : page et RLS l'autorisaient deja (creneaux, exceptions, validations), seul le menu manquait.
- Migration `secretaire-ecrans.sql` (a jouer par l'utilisateur, additive donc AVANT le push) : policies de
  `family_fees`, `fee_installments`, `fee_adjustments`, `financement_communications` (lecture + ecriture),
  `family_year_finance`, `mouvements_inscription` (lecture), `class_journal`, `homework`, suivi des devoirs, et
  referentiel ; gardes `fin_garde_dossier` et `decider_mouvement` par ancrage. Controle 44 (20 essais, vu ROUGE
  avant : 14 KO, puis vert) ; controles 21 et 22 alignes (la secretaire lit les mouvements et decide ; le refus
  de decision porte desormais sur l'enseignant) ; 06, 16, 25 verts avec la migration.
- Code : `REGLEMENTS_ROLES` / `isReglementsRole` (`lib/financements/roles.ts`) pour la page et 4 actions,
  `definirRegleAjustement` reste a `FINANCE_ROLES` ; `ENCADREMENT_CAHIER` (`components/cahier-texte/commun.ts`)
  remplace 5 copies de la liste de l'encadrement. Aide : 4 procedures ouvertes, test de l'aide aligne.
- Releve, NON traite (hors perimetre) : `/dashboard/cotisations` n'a aucune garde de page ; tout role du personnel
  qui tape l'adresse lit les cotisations (ecritures refusees par la RLS).
- Plan de tests : S3 reecrite ; S2.44 corrigee (le trop-percu est prevu par la base : statut `overpaid`).
- Decision utilisateur (meme jour) : `/dashboard/cotisations` reserve a admin, direction, comptable (garde de page
  `isFinanceRole`, comme les autres ecrans financiers) ; un autre role qui tape l'adresse revient au tableau de bord.

## 23/11 · 2FA : cle de configuration sous le QR code

- Signalement utilisateur : a la premiere connexion depuis un TELEPHONE, l'ecran d'enrolement ne montrait que le QR
  code ; l'application d'authentification du meme telephone ne peut pas le scanner. La console affichait deja la
  cle, pas l'ecole.
- Propose : lien `otpauth://` (ouvre l'application) + cle + textes selon l'appareil. Decision utilisateur : garder
  le bouton « Generer le QR code » et afficher SEULEMENT la cle sous le QR code, sur tous les appareils, sans lien.
- `auth/enroll-totp/page.tsx` : cle en groupes de 4 (blocs sans espace reel : la selection copie la cle d'un seul
  tenant), `select-all`. Recette dans `docs/A-TESTER.md` (section Connexion). Commit `a128988`.

## 14/12 · Referentiel des cours : Ref facultative, unique dans l'ecole

- Decision utilisateur : la Ref n'est plus obligatoire dans les modales unite / module / cours ; saisie, elle est
  unique sur l'ENSEMBLE du referentiel de l'etablissement (choix (a), plutot que par niveau).
- Constat : aucune unicite n'existait (ni base ni ecran) ; deux doublons dans l'ecole reelle (`COMP` unite + cours,
  `ELD` deux cours), corriges par l'utilisateur a l'ecran AVANT la migration, verifies en base.
- Migration `referentiel-ref-unique.sql` (jouee par l'utilisateur) : declencheur `fn_referentiel_ref_unique` sur les
  3 tables (modules et cours n'ont pas d'`etablissement_id` : pas d'index possible), casse et espaces de bord
  ignores, Ref vide = NULL, verrou consultatif par ecole, SECURITY DEFINER, message pret pour l'ecran (23505).
  Controle 45 (15 essais, rouge sans migration, vert avec ; 10, 25, 44 verts). Commit `d037012`, teste a l'ecran.
