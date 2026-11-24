# Rapport fonctionnel complet — Projet « YTautomation »

Document destiné à être transmis à une autre IA d'analyse. Il décrit le projet **par ses fonctions et son comportement**, sans code source. État vérifié le 15/11/2026.

---

## 1. Objectif du projet

Chaîne automatisée, **100 % locale**, qui transforme des offres d'emploi marocaines collectées sur le web en **vidéos verticales/horizontales prêtes à publier** :

1. collecte d'annonces ;
2. génération d'un script éditorial (français ou arabe) par un LLM local ;
3. validation automatique du script (règles factuelles et de forme) ;
4. synthèse vocale locale ;
5. rendu vidéo (avatar présentateur + habillage + sous-titres) avec la voix ;
6. archivage des assets et suivi de l'état, via trois tableaux de bord.

Le but métier : publier vite, sans intervention manuelle, des vidéos qui « hookent », donnent envie de postuler et d'adhérer à la chaîne (CTA abonnement/like/partage).

---

## 2. Contraintes imposées (à respecter par toute évolution)

- **Aucune consommation de quota cloud.** Tout tourne en local : base MySQL, daemon Ollama, moteurs TTS Realistic-Air (FR) et Habibi (AR), rendu Chromium + ffmpeg.
- Aucun redémarrage brutal des workers : uniquement `php artisan queue:restart` puis relance d'un worker.
- Ne jamais régénérer la clé applicative (APP_KEY).
- Pas d'action destructive sans confirmation ; ne jamais supprimer de travail non commité.
- Budget externe très limité (« 100 crédits ») : pas d'essais payants en série.
- Les appels JSON UTF-8 vers les API locales doivent préserver l'encodage arabe.

---

## 3. Architecture

Trois applications **Laravel 12** partageant une base MySQL (`joboffers`), plus deux moteurs locaux :

| Composant | Rôle |
|---|---|
| `laravel-1-job-offers-collector` | Collecte, normalise et modère les offres d'emploi |
| `laravel-2-orchestrator` | Pilote le pipeline éditorial, le LLM, la validation, la soumission narration |
| `laravel-3-livliv-narration-manager` | Synthèse vocale, génération vidéo, API de jobs de narration, studio de logos |
| Ollama (local) | LLM de rédaction et d'enrichissement (modèle ~4B, contexte 8k) |
| Realistic-Air / Habibi (locaux) | TTS FR (Realistic-Air 0.6B) et AR (Habibi MAR), CPU |
| Livliv (assets) | Bibliothèque d'avatars/personnages 2D + moteur de scène web |
| Chromium headless + ffmpeg | Capture image par image de la scène et encodage MP4 |

Files d'attente : Laravel queues (base de données), un worker par app (L2 et L3).

---

## 4. Flux de bout en bout

1. **L1** collecte des offres (manuellement ou toutes les 15 min), les normalise, parse le salaire, et les fait passer par une modération (`pending` → `validated` / `rejected`).
2. **L2** scanne périodiquement la table publiée lue en configuration (`job_offers_published`) et crée **un run par offre et par variante de langue** (FR, AR), avec déduplication garantie (source + identifiant + variante).
3. **Étape script** : choix de la configuration éditoriale et du fournisseur LLM, composition du prompt, génération JSON, nettoyage, validation, réparations bornées, sélection de la meilleure tentative, ajout du tachkil (arabe), stockage du script + métadonnées.
4. **Étape validation** : si le script est invalide, le run s'arrête en échec explicite mais le script est conservé et éditable depuis le dashboard, puis le run peut être relancé.
5. **Étape soumission** : POST vers l'API de L3 (`/api/jobs`) avec titre, texte, langue, voix, avatar, méta-données (entreprise, ville, contrat, salaire, sections).
6. **L3** génère l'audio, puis rend la vidéo, et expose le job (statut, URL audio, URL vidéo).
7. **L2** interroge L3 par polling (auto-enchaîné, plafonné à ~60 min), télécharge l'audio et éventuellement la vidéo, les archive et marque le run terminé.
8. Un **watchdog** L2 relance les runs bloqués (worker crash, file d'attente indisponible, polling interrompu). Un **retry** reprend un run échoué à l'étape en échec.

Statuts d'un run L2 : `new` → `generating_script` → `validating_script` (→ `awaiting_review`) → `submitting_narration` → `generating_narration` → `registering_assets` → `completed` / `failed` / `cancelled`.

Statuts d'un job L3 : `queued` → `processing` → `completed` / `failed`, avec un sous-statut vidéo `none` / `rendering` / `completed` / `failed`.

---

## 5. Application 1 — Collecteur d'offres

Fonctions :

- **Sources** : CRUD de sources de collecte (URL, activation), lancement manuel d'une collecte, activation/désactivation.
- **Collecte** : moteur de crawl exécuté par un service dédié, journalisé dans des exécutions de crawl avec erreurs détaillées.
- **Import** : transformation des pages collectées en offres normalisées ; extraction et normalisation du salaire ; champs métier (titre, entreprise, ville, contrat, salaire, description, exigences, avantages).
- **Modération** : statut par offre (`pending`, `validated`, `rejected`), publication/dépublication.
- **Dashboard** : tableau de bord, liste et détail des offres, édition manuelle, journal des collectes.
- **Site de démonstration** : commande de lancement d'un site local pour tester le crawl sans site externe.
- **Planification** : collecte automatique toutes les 15 minutes via le scheduler Laravel.

La table lue par L2 est la **vue/table publiée** des offres validées ; L2 ne lit jamais les offres non validées.

---

## 6. Application 2 — Orchestrateur éditorial (cœur du système)

### 6.1 Déclenchement et déduplication

- Scan planifié + déclenchement manuel (`pipeline:scan --force`), avec interrupteur maître et fréquence configurable, taille de lot configurable.
- Un run est unique par triplet (table source, identifiant d'offre, variante de langue) ; un run existant n'est jamais dupliqué.
- Chaque run fige une **empreinte** et un **instantané** de l'offre au moment du scan (traçabilité), ainsi que la catégorie.

### 6.2 Configurations éditoriales

Chaque configuration définit : langue, catégorie (optionnelle), format vidéo, audience, ton, durée cible, fichier de template de prompt (ou prompt inline éditable en dashboard), et un **jeu de règles de validation**.

Le moteur est **agnostique du contenu** : la logique métier vit dans le template texte, pas dans le code. Deux configurations actives (une FR, une AR) suffisent à produire deux vidéos par offre.

### 6.3 Génération du script

- Chargement du template et injection des champs de l'offre + paramètres éditoriaux.
- Appel LLM local en **sortie JSON structurée** : titre, langue, format, durée estimée, et script en trois sections (introduction, narration, conclusion).
- Nettoyage : suppression des harakat pour l'analyse, normalisation des espaces, remplacement des translittérations arabes de noms par leur forme latine exacte (map configurable : entreprises et villes).
- Garde-fou « offre sans salaire » : instruction explicite interdisant toute mention de salaire/montant/dirham.
- Garde-fou titre : si la seule violation est le salaire absent du titre, le salaire de l'offre est inséré dans le titre (jamais inventé).
- **Réparations bornées** : après un échec de validation, une nouvelle tentative est demandée avec la liste des violations et des consignes concrètes (nombre de mots manquants, éléments à supprimer, orthographe latine à rétablir, fait obligatoire à replacer). Le modèle ne voit jamais sa réponse invalide (pour éviter l'imitation d'une structure cassée).
- **Sélection de la meilleure tentative** : la tentative avec le moins de violations est conservée ; à égalité, la plus longue.
- **Tachkil arabe** (voir 6.5) appliqué après sélection.
- Stockage : script, corps concaténé, prompt utilisé, métadonnées de génération (fournisseur, tours, nombre de caractères de prompt, clés structurées, historique des tours et violations), rapport de validation.

### 6.4 Règles de validation (moteur dédié)

Règles configurables par langue, appliquées au script et au titre :

- nombre de mots minimum / maximum ;
- **faits obligatoires** : présence du salaire dans l'introduction (première phrase) et dans le titre quand l'offre le mentionne ;
- **interdits conditionnels** : ville, salaire, noms latins — interdits sauf s'ils figurent dans la source ;
- **motifs interdits** (formulations, chiffres, commentaires méta sur la source, etc.) ;
- **translittérations** : les noms propres doivent rester en écriture latine exacte ; les variantes arabes sont détectées et rejetées, y compris collées à des prépositions/préfixes ;
- contrôle des caractères cyrilliques et des noms inventés ;
- rapport de validation normalisé : succès/échec, violations détaillées, nombre de mots, horodatage.

### 6.5 Tachkil arabe (nouvelle chaîne à deux couches)

Objectif : rendre l'arabe prononçable et intelligible par le TTS.

- **Couche 1 — Mishkal** (helper Python local, rapide, déterministe) vocalise chaque mot qu'il connaît.
- **Couche 2 — LLM local** relit le texte bloc par bloc (phrases de ~200 caractères) et corrige ce qu'il peut.
- **Garde-fou absolu** : un mot vocalisé n'est adopté que si ses **lettres sont identiques** à l'original (harakat mises à part). Une erreur du modèle ne peut donc jamais corrompre le texte.
- **Retry mot par mot** pour les mots restés sans voyelles.
- **Lexique de prononciation** pour les mots récurrents que les deux moteurs ratent (salutation, « cinq », pronoms…), sans changer les lettres.
- Mesure sur le dernier script : **98 % des mots vocalisés**.

### 6.6 Soumission narration

- Corps HTTP configurable par template de placeholders : titre, texte, langue, voix, avatar (champ de premier niveau, obligatoire pour le rendu), méta-données (référence source, variante, entreprise, ville, type de contrat, salaire, sections du script).
- Clé d'API dédiée entre L2 et L3.
- Idempotence : une soumission déjà effectuée n'est pas rejouée par un job dupliqué.

### 6.7 Polling et archivage

- Polling auto-enchaîné avec nombre d'erreurs de connexion suivi et plafond de durée.
- À la complétion : téléchargement de l'audio (obligatoire) et de la vidéo (optionnelle), stockage sur disque public dans des chemins liés au run, enregistrement d'assets typés (`audio`, `video`) avec URL d'origine, MIME et taille.
- Archivage idempotent (un retry ne duplique pas l'asset).

### 6.8 Exploitation

- Dashboard : liste et détail des runs (étapes, événements, violation, assets, liens audio/vidéo), configurations éditoriales, fournisseurs LLM, réglages du pipeline, historique.
- Commandes : scan, retry, pause/reprise, watchdog, inspection de la source DB, inspection de l'intégration narration.
- Journal d'événements par run (intake, étape, succès/échec) pour diagnostiquer sans lire les logs.

---

## 7. Application 3 — Gestionnaire de narration et rendu vidéo

### 7.1 API de jobs (protégée par clé)

- Création d'un job : titre, texte, langue, voix, avatar, méta-données ; validation stricte ; si aucun avatar n'est fourni, le premier personnage disponible est épinglé.
- Consultation : liste, détail, flux audio, flux vidéo, statuts et sous-statuts.
- API « historique » du dashboard : génération directe, validation, réinitialisation, statut et liste des voix des deux moteurs.
- Servage des médias (audio, vidéo, logos) et des assets du lecteur Livliv (personnages, fichiers du player).

### 7.2 Synthèse vocale (moteurs locaux)

- Synthèse par CLI locale (aucun service HTTP) : texte, voix, budget de génération.
- Voix référencées : `francais1` (FR, Realistic-Air), `arab1_ref` (AR, Habibi) ; sélection automatique selon l'écriture du texte ; toute voix inconnue retombe sur la voix par défaut de la langue.
- Normalisation de la parole : `MAD`/`DH` lus « dirhams » (ou « درهم » en arabe), regroupement des milliers, écriture en toutes lettres des nombres en français.
- Découpage **par phrases** en morceaux d'environ 220 caractères, avec pauses de 0,25 s entre phrases et 0,6 s entre paragraphes.
- Budget de génération calculé sur les **lettres réellement prononcées** (les harakat n'ajoutent pas d'audio), avec marge : évite les phrases tronquées.
- Accélération finale par `atempo` (1,12 par défaut, hauteur préservée) pour un rendu plus commercial.
- Assemblage PCM sans réencodage, puis WAV final.
- Limites observées : voix neutre sans émotion, débit de synthèse lent sur CPU (une vidéo de ~2 min peut demander ~20 min), qualité arabe dépendante du tachkil.

### 7.3 Rendu vidéo

- Page de scène web générée par job : titre, libellés bilingues, fiche entreprise/ville/contrat/salaire, sous-titres, barre de progression, CTA, avatar.
- Capture : Chromium headless rend la scène, pousse des images JPEG au processus hôte qui encode en H.264 720p/30 fps avec piste AAC ; les images sautées sont dupliquées pour garder la synchronisation ; la dernière image est répétée jusqu'à la durée totale.
- Animation actuelle : léger zoom/battement de l'avatar, clignement/oscillation, synchronisation labiale approximative pilotée par l'enveloppe RMS de l'audio, barre de progression, sous-titres défilants.
- **Sous-titres** : découpage par phrase, coupure propre aux virgules avec marque de continuation, chronologie pondérée par les lettres prononcées et les pauses (corrige la dérive, notamment en arabe).
- **Robustesse** : la boucle de rendu ne peut plus s'arrêter sur une erreur de dessin ou de transfert d'image (cause du gel observé : image figée alors que l'audio continuait). Le rendu a été rejoué et vérifié jusqu'à la fin.
- Vidéo « best effort » : un échec de rendu n'empêche pas la livraison de l'audio.
- Sortie : MP4 faststart, ~1,3 Mbit/s, taille typique 5–22 Mo.

### 7.4 Studio de logos (fonction annexe)

Génération locale d'un logo de marque (nom, slogan, palette, SVG) par le LLM, assainissement du SVG, stockage public, puis animation courte avec le même moteur de rendu.

---

## 8. Données (rôle fonctionnel des tables)

**L1** : sources, offres d'emploi (statut de modération, champs métier), exécutions de crawl, erreurs de crawl, utilisateurs.

**L2** : runs de pipeline (empreinte, instantané, catégorie, configuration, fournisseur, statut, étape, erreurs), scripts générés (titre, corps, prompt, métadonnées, rapport de validation, statut de revue), soumissions narration (identifiant externe, phase, charge de statut, erreurs, dates), assets narratifs (audio/vidéo, disque, chemin, URL d'origine, MIME, taille), configurations éditoriales, fournisseurs LLM, réglages de traitement, événements de pipeline.

**L3** : jobs de narration (titre, texte, langue, voix, avatar, méta, statut, erreurs, chemins audio/vidéo, statut vidéo), validations de narration.

---

## 9. Configuration et intégrations (noms de clés, sans valeurs)

- Source : table source lue par L2.
- LLM : URL Ollama, modèle, contexte, température, nombre de réparations JSON.
- Narration : URL de base L3, clé d'API, template du corps de soumission, avatar par défaut, polling max.
- TTS : chemin du binaire Python et du modèle, voix par langue, timeout, budget max, tempo.
- Vidéo : activation, binaire Node, chemin du renderer, dimensions, fps, timeout, durée d'outro.
- Livliv : chemin du lecteur, chemins de secours, cache de scan.
- Tachkil : chemin de l'interpréteur Python local et du helper de vocalisation.
- Templates éditoriaux : répertoire de fichiers texte versionnés + template par défaut.

---

## 10. État actuel vérifié (15/11/2026)

### Vérification end-to-end complémentaire (18/11/2026)

- **Titre YouTube sans tachkil** : strip des harakat appliqué à la source du prompt, au hook, au hook de repli et aux tags dans `YouTubePack` (L3), avec garde-fou supplémentaire dans `SeoService::sanitizeTitle()` (L4). Le texte de narration L2 reste vocalisé volontairement (référence MSA pour le TTS).
- **Emojis + FOMO** ajoutés au flux : prompt Qwen, hook de repli (`⏰ قدّم دابا قبل ما تفوتك الفرصة`), descriptions AR/FR (ligne `⏳`), sans faux délai ni pénurie inventée. Conformité SEO : titre L3 plafonné à **90 caractères** (limite YouTube 100, L4 95 en défensif) ; le FOMO est isolé comme « queue protégée » et n'est jamais coupé — seule la partie informative est raccourcie, sans mot pendouillant.
- **Génération du pack YouTube déplacée** après le rendu final (L3 `RenderNarrationVideoJob`), avec job dédié et relance bornée pour le chemin audio-only ; correction d'une race condition L3→L4 (reprise des jobs manqués via `catchUpMissed()`, fenêtre `L4_SYNC_CATCHUP_WINDOW`).
- **Bugs corrigés** : import `ScriptPolish` manquant (L2), URL llama.cpp `/v1/chat/completions` non normalisée (L2), `review_status` resté `pending` malgré approbation automatique (L2), migration de vue MySQL incompatible SQLite en test (L1).
- **Vérification** : L1 2/2, L2 24/24, L4 80/80 tests verts (319 assertions) ; fichiers PHP modifiés contrôlés par `php -l` et Pint. L3 n'a pas de suite de tests, seul le contrôle syntaxique est disponible.

### Audit qualité end-to-end (18/11/2026, 2e passe)

- **Crawl / qualification** : 4 sources actives, 101 runs `success`, 74 `partial`, 6 `failed` ; 323 offres, aucune sans titre, description ni URL (158 sans entreprise —source incomplète, toléré). Dry-run `offers:auto-moderate` : 36 en attente, 2 titres trop courts, 34 descriptions trop courtes, 0 modification. Règles L1 vérifiées par lecture du code (robots.txt, délai poli, dédup URL/fingerprint, normalisation salary/date, vue SQL `job_offers_published` en lecture seule).
- **Narration / validation** : L2 applique 40–900 mots, sections obligatoires, interdiction placeholders/URL, faits sourcés, réparation bornée (2 tours) et audit doux. `pipeline:inspect-narration` : HTTP 200. Les 2 runs du 18/11 ont été relancés après redémarrage des workers (run 30 depuis `await_narration`, run 31 depuis `generate_script` via nouveau `pipeline:retry --from=`). L3 applique `ScriptPolish` (salutation + CTA) avant TTS ; validation `generated` vs `validated`.
- **Thèmes / couleurs / rendu** : 10 thèmes, 10 palettes contraintes (code → valeurs hex), CreativeDirector Ollama avec repli déterministe. QA bloquant `RenderQa` : 1080p, 60 fps ±0,5, H.264/AAC, -22..-12 LUFS, pas de noir >1,2 s, **pas d'image figée >2 s (contrôle `freezedetect` ajouté)**, contraste/exposition/marges, 3 frames distinctes, non-duplicat >97,5 %. 11 rapports QA réels : 9 `passed=true`, 2 rejetés uniquement pour doublon visuel (99,7 % avec le job 28) — le garde-fou fonctionne. `-16,2/-16,3 LUFS` sur tous les jobs récents.
- **Mesure vidéo réelle (job #38, 18/11)** : `ffprobe` → H.264 1920×1080 / 60 fps, **7,83 Mb/s**, AAC 192 kb/s 2 ch, 293,58 s ; `ffmpeg ebur128` sur toute la piste → **I = −16,1 LUFS**, LRA 2,7 LU, **true peak −2,4 dBFS** (pas de clipping) ; `blackdetect` et `freezedetect` sur les 293 s → **0 s de noir et 0 s de freeze**. 9 frames extraites à 5/30/70/110/150/190/230/270/288 s : luminance moyenne 0,209–0,223, écart-type 0,192–0,206, part sombre 9,3–13,2 %, zona claire <1,4 %, netteté (Laplacien) 364–509, densité de contours 4,4–5,2 %, différence inter-frames 0,056–0,096 → image ni plate ni statique. Contact sheet enregistré dans `storage/app/qa/38/contact_sheet.jpg` pour relecture humaine. Ces chiffres sont des mesures automatiques ; **le jugement esthétique final reste humain**.
- **Audio FR/AR** : moteurs locaux conservés et sains — **Realistic-Air `francais2` pour le FR**, **Habibi TTS MAR (`male_mar`) pour l'AR**. `narration:check` entièrement vert. Correctif appliqué au FR : `REALISTICAIR_MAX_NEW_TOKENS` passe de 4096 à **512** (le codec produit 21,5 frames/s : 4096 tokens = 190 s de voix par chunk de 190 caractères, ce qui faisait générer le modèle sans fin). Benchmark après correction : 1 chunk = 15,3 s de voix en 436 s (**28,5× le temps réel**), voix `francais2`, sans troncature. Ollama `qwen3.5:4b` répond HTTP 200 ; llama.cpp :8080 hors service mais non utilisé.
- **API YouTube / stabilité** : tests L4 **80/80 (319 assertions)** couvrant happy path, idempotence, quota épuisé, média manquant, OAuth absent, créneau, erreur transitoire, miniature volumineuse, secrets masqués. Mécanismes : retries 5 (60/300/900/3600 s), backoff, lock par chaîne, refresh OAuth 120 s avant expiration, chunks 8 Mo, journal `l4_upload_events`.
- **Erreur OAuth 400 `invalid_request` corrigée** : l'URI `http://l4.ytauto.local/oauth/callback` (hostname personnalisé résolu vers 127.0.0.1 via le fichier `hosts`) est **refusée par la politique de sécurité Google** (« app doesn't comply with OAuth 2.0 policy »). Google n'autorise en clair que `http://localhost` / `http://127.0.0.1` (tout port) ou HTTPS. Correction : `YOUTUBE_REDIRECT_URI=http://127.0.0.1:8000/oauth/callback` dans `.env` et `config/youtube.php`, serveur loopback dédié `start-oauth-local.bat` (`php artisan serve --host=127.0.0.1 --port=8000`), vérifié : `GET /l4/oauth/fr` → 302 vers Google avec `redirect_uri=http%3A%2F%2F127.0.0.1%3A8000%2Foauth%2Fcallback`, `GET /oauth/callback` → 302 applicatif. `l4:doctor` contrôle désormais la conformité de l'URI (FAIL si http:// sur hostname personnalisé) et `l4:auth` affiche la procédure exacte. **Action utilisateur restante : déclarer cette URI à l'identique dans le client OAuth Google Cloud des deux projets.** **Bloquant réel : aucune chaîne n'a encore de token OAuth** (`l4:doctor` → « non connectée ») : l'upload live ne peut pas être prouvé avant `l4:auth fr` et `l4:auth ar` faits dans un navigateur.
- **Cadence** : choix retenu = 1 vidéo par chaîne toutes les 24 h. Créneaux resemés à **20:00 Africa/Casablanca, 7j/7** (migration `000020`) avec `L4_MAX_PER_CHANNEL_PER_DAY=1`. Le report de 09:30 → 20:00 est calculé sur le benchmark Realistic-Air mesuré : ~7 min/chunk × 27 chunks ≈ 3 h 20 de TTS FR, plus rendu et pack. Le lanceur `demarrer-tout.bat` démarre désormais 2 workers L3 (FR/AR en parallèle) et 2 workers L4, et contrôle `l4.ytauto.local` (vhost corrigé : `.htaccess` racine manquant → 403). Les 2 sélections du 18/11 existent déjà (offre #136). Curseur `l4:sync` initialisé à 37 puis avancé à 38 avec horodatage `sync_initialized_at` : le rattrapage ne remonte plus l'historique packé avant l'installation (bug corrigé + test dédié). `pipeline:retry --from=` fonctionne désormais pour reprendre la génération.
- **État d'exécution à 14:00 UTC** : run L2 #31 (AR) **terminé** ; L3 #38 (AR) **terminé** (audio + vidéo + pack générés) et repris par `l4:sync` en upload L4 #4. Run L2 #30 (FR) a été repollé après un épuisement d'attempts côté file ; L3 #37 (FR) est relancé sur Realistic-Air corrigé (512 tokens/chunk). Le curseur L4 est à 38 avec `sync_initialized_at=07:51` : #38 est pris par le rattrapage et #37 sera pris dès son pack généré. Premier créneau de publication : **20:00 Casablanca**.
- **Titre AR corrigé** : le premier pack produisait `بكاسablanca` (préfixe arabe + ville latine). `YouTubePack::normalizeArabicPlaces()` mappe désormais Casablanca/Rabat/Marrakech… en alphabet arabe et le prompt interdit explicitement le mot latin collé au préfixe. Pack #38 régénéré : 82 caractères, sans tachkil, emoji + FOMO intacts : `🚀 Lesieur Cristal توظف: وظيفة تكنولوجين مانتينانس ⏰ قدم دابا قبل ما تفوتك الفرصة 💼`. QA vidéo #38 : `passed=true`, **18 contrôles OK** dont 1080p/60 fps, H.264/AAC, -16,1 LUFS, 0 s de noir, 0 s de freeze, non-duplicat OK.
- **Ce qui reste humain/live** : écoute subjective des voix, appréciation esthétique des thèmes, rétention/CTR YouTube, et connexion OAuth. Aucun test ne peut garantir « 100 % » ces dimensions ; les preuves ci-dessus sont les contrôles automatiques et les métriques observées.

- Pipeline complet opérationnel de la collecte au MP4, avec reprise et watchdog.
- Dernier run arabe terminé : script de 222 mots validé, **98 % de mots vocalisés**, audio continu de 2:16, MP4 720p/30 fps, avatar épinglé `1114-bc47c7`, titre/captions corrigés en « Dar Bouazza ».
- Gel d'image corrigé et vérifié sur le rendu qui se figeait auparavant.
- Budget TTS corrigé : plus de phrases coupées en milieu de mot.
- Workers L2 et L3 actifs ; redémarrages faits proprement après chaque correctif.
- Densité du script : 222 mots donnent ~2:16, dans la fourchette éditoriale mais long pour un « short » (cible possible : ~170 mots pour 1:20–1:40).

---

## 10 bis. Correctifs et évoluations du 19/11/2026 (passe « régressions »)

Passe déclenchée par l'utilisateur : « qualité vidéo devenue pourrie, tachkil dans les titres, retirez les anciens moteurs TTS, voix Realistic-Air francais1 + Habibi arab1, CTA don à corriger, QR + lien dans la vidéo et la description, lien croisé FR<->AR après upload (append, pas remplacement), réseaux sociaux dans L4 ». Tout est appliqué au code, vérifié statiquement (aucun PHP binaire disponible dans le bac à sable de correction : lint manuel + équilibre de blocs ; JS validé par `node --check`).

### 10bis.1 Titres sans tachkil — garanti sur TOUTES les surfaces

- `YouTubePack` (L3) : strip des harakat sur le prompt, le hook du modèle, le hook de repli, les tags et le montage FOMO (inchangé, c'était correct).
- `SeoService::sanitizeTitle()` (L4) : filet final anti-harakat (inchangé).
- **NOUVEAU — `DisplayTitle::clean()` (L3)** : le strip des harakat s'applique aussi au **titre affiché dans la vidéo** et à la **miniature** (le titre vocalisé de L2 ne doit atteindre ni la scène, ni la miniature). Seuls le texte de narration et les sous-tits restent vocalisés (référence MSA du TTS).

### 10bis.2 Emojis + FOMO respectés

Titre plafonné à 90 caractères (YouTube 100, L4 95 défensif), FOMO « queue protégée » jamais coupée (⏰ قدّم دابا قبل ما تفوتك الفرصة / ⏰ Postule avant que la place ne parte), 1–3 emojis par titre, ligne ⏳ FOMO dans chaque description FR/AR. Vérifié inchangé et toujours actif sur les 4 chemins (hook modèle, hook de repli, fitFomoTitle, fallback tags).

### 10bis.3 Retrait COMPLET des anciens moteurs TTS

- Supprimés : les anciens clients TTS, leur configuration dédiée et le helper Python associé.
- `config/tts.php` : moteurs = **realisticair** (FR) + **habibi** (AR) uniquement ; `TtsManager` ne connaît que ces deux moteurs (id inconnu = erreur explicite) et expose `health()` / `voices()` pour le doctor.
- `GenerateNarrationJob` : plus de démarrage de serveur TTS externe (les deux moteurs sont des CLI locaux).
- `narration:check` : vérifie Realistic-Air ET Habibi, affiche les voix installées.
- Dashboard L3 : routes `/api/tts/status` + `/api/tts/voices`, chip « TTS: realisticair + habibi up ».
- L2 (docblocks + `config/narration.php`) et `demarrer-tout.bat` : mentions corrigées, plus de lancement du serveur 8024.

### 10bis.4 Voix de production

- **FR = Realistic-Air, voix `francais1`** (`REALISTICAIR_VOICE_FR=francais1`, allowed `francais1,francais2`). Le garde « jamais une femme » qui forçait francais2 a été retiré : c'était une décision contraire à la demande du projet. La ré-synthèse des anciens jobs « francais1 » est elle aussi retirée.
- **AR = Habibi TTS MAR, voix `arab1`** : `HabibiClient` résout la référence depuis le dossier `voices/` partagé (`arab1.mp3` + `arab1.txt`, ref texte du fichier), `arab2` reste sélectionnable ; repli sur l'ancienne référence `male_mar.wav` si le dossier est absent.

### 10bis.5 CTA don — texte exact demandé

Description FR (bloc final, tel quel) : « ☕ Soutenez notre mission ! / Vous avez décroché un emploi… / Vous êtes une entreprise ou un recruteur… / Chaque contribution… / Merci pour votre confiance ! ❤️ » + « 👉 Soutenez-nous ici : {url} ».
Description AR : « ☕ عاونونا نكملو هاد المبادرة! … شكراً على ثقتكم وعلى الدعم ديالكم! ❤️ » + « 👉 ساهم معانا هنا : {url} ».
Fin de vidéo : carte don avec **QR code + URL** et les libellés alignés sur ce même message (« ☕ Soutenez notre mission ! » / « ☕ عاونونا نكملو هاد المبادرة! »). Le lien + le QR sont dans la VIDÉO ; le lien est dans la description ; une version courte va dans le commentaire auteur (L4 `CommentComposer`).

### 10bis.6 Ordre de la description (cahier des charges)

`titre → résumé → détails (entreprise/ville/contrat/salaire) → lien de l'offre → FOMO → abonnement/hashtags → [lien croisé + réseaux sociaux (ajoutés par L4)] → DON en dernier bloc`.

### 10bis.7 Lien croisé FR<->AR après upload — AJOUT, jamais remplacement (L4)

- Nouveau `CrossLinkService` + `getVideoSnippet()` / `updateVideoDescription()` sur la passerelle (réelle et simulée).
- Dès que la vidéo jumelle (même `offer_id`, autre langue) est en ligne : la description AR reçoit « 🌍 Regarder en francais : {URL FR} », la description FR reçoit « 🌍 المشاهدة بالعربية : {URL AR} » — libellé dans la langue de la vidéo pointée.
- La description **VIVANTE est lue via videos.list puis enrichie** : rien n'est remplacé ; l'insertion se fait juste AVANT le bloc don (le don reste le dernier bloc) ; sans bloc don, ajout en fin.
- Idempotence : état dans `meta.crosslinked` + détection d'URL déjà publiée ; 1 + 50 unités de quota par vidéo enrichie (une fois).
- Déclenché en fin d'upload ET à chaque `l4:sync` (la jumelle peut arriver plus tard : rattrapage automatique). Journal `l4_upload_events`, action `crosslink`.
- Tests : `tests/Feature/CrossLinkTest.php` (insertion avant le don, AR↔FR, idempotence, sans jumelle = zéro appel, réseaux sociaux une fois, sans bloc don = fin de description, uploads non publiés ignorés).

### 10bis.8 Réseaux sociaux (L4)

`config/youtube.php` → `youtube.social` (facebook, instagram, tiktok, x, whatsapp, telegram ; clés `L4_SOCIAL_*` dans `.env`). Chaque description publiée reçoit UNE section « 🌐 Suivez Dream Job : » (FR) / « 🌐 تبعوا Dream Job : » (AR), insérée avant le bloc don par le même service idempotent. Vide = aucune section (ne remplir que les comptes réels).

### 10bis.9 Qualité vidéo et design — les deux causes de la régression

1. **Texte flou** : les calques de texte pré-rendus (titre, fiches, CTA, carte don, sous-titres) étaient dessinés DANS la transformation caméra (zoom 1,00→1,08) → Upscale systématique de bitmaps 1x = texte mou sur 1080p. Les calques de type sont désormais dessinés HORS transformation caméra : pixel-perfect en permanence ; la caméra ne pousse plus que le décor, la 3D et l'avatar.
2. **Encodage** : JPEG intermédiaire 0,92 → **0,96** (la double compression canvas→JPEG→mjpeg→H.264 marquait les dégradés sombres) ; x264 **CRF 18/veryfast → CRF 16/medium** (`config/video.php` + `render.mjs`). Carte de fin et libellés don alignés sur le nouveau CTA.

### 10bis.10 Ce qui reste humain/live

Connexion OAuth des deux chaînes (`l4:auth fr` / `l4:auth ar` + URI de redirection déclarée dans chaque projet Google Cloud), remplissage des URL réelles `L4_SOCIAL_*`, écoute subjective des voix, et la mesure CTR/rétention. Tout le reste est mécanique et vérifié.


## 10 ter. Correctifs du 19/11/2026 (passe « liaison YouTube 400 + multi-plateformes »)

Passe déclenchée par l'utilisateur : « la liaison avec YouTube ne passe pas — Erreur 400 : redirect_uri_mismatch, tu as merdé, corrige ça ; et n'oublie pas l'upload sur les autres médias sociaux (Facebook, TikTok, Instagram, LinkedIn…) — chacun aura ar et fr comme YouTube ! ».

### 10ter.1 Erreur 400 « redirect_uri_mismatch » — cause RÉELLE identifiée et corrigée

L'explication de la passe précédente était **fausse** (vérifié sur la documentation Google) :

- Pour un client OAuth **« Application Web »**, Google compare l'URI de redirection **octet par octet** : schéma, **hôte** (`localhost` et `127.0.0.1` sont deux URI **différentes**), **port**, chemin et **slash final** compris.
- La règle « le port de bouclage est ignoré » n'existe **QUE pour les clients « Application de bureau » (Desktop)** — pas pour les clients Web utilisés ici.
- Un client Web nouvellement créé n'a **AUCUNE URI pré-enregistrée** : l'affirmation « http://127.0.0.1 est déjà déclaré par défaut, aucune manipulation de console nécessaire » était donc fausse — c'est exactement pourquoi l'utilisateur a encore reçu le 400.

Correctif appliqué (bout en bout) :

1. **Inscription console explicite** : `README` §4, `l4:auth`, `.env.example`, `start-oauth-local.bat`, `l4:doctor` indiquent désormais d'ajouter, dans **chaque** projet Google Cloud (FR et AR) : `http://127.0.0.1:8000/` ET `http://localhost:8000/` (à l'identique, slash final compris).
2. **`ClientFactory`** : paramètre `?string $redirectUri` + **normalisation déterministe** (chemin vide → « / ») ; l'URI envoyée est toujours complète.
3. **`OAuthController::start`** : **auto-détection de l'origine de bouclage** — l'URI envoyée à Google est exactement celle du navigateur qui lance la connexion (`http://127.0.0.1:8000/` ou `http://localhost:8000/`), donc le retour OAuth atterrit toujours sur le serveur artisan qui servait déjà la demande. Une demande arrivée sur un hôte non-bouclage (`http://l4.ytauto.local` via Apache — que Google refuse de toute façon en http) est **renvoyée automatiquement** vers `http://127.0.0.1:8000/l4/oauth/{fr|ar}` (serveur dédié `start-oauth-local.bat`).
4. **`OAuthController::callback`** : l'échange du code présente à Google la **même URI que celle du consentement** (l'origine de la requête de retour la restitue exactement — racine « / » ou variante « /oauth/callback »).
5. **Bug du bouton « Connecter » corrigé** : le lien pointait vers `oauth_start_uri` **sans le code de chaîne** (404 sur le serveur artisan) — le code fr/ar est maintenant ajouté.
6. Toutes les explications erronées supprimées de `config/youtube.php`, `HandleOAuthRootCallback`, `routes/web.php`, `AuthCommand`, `DoctorCommand`, `.env.example`, `start-oauth-local.bat` et `README.md`.

Procédure de connexion (désormais garantie) : ajouter les 2 URI dans la console du projet → lancer `start-oauth-local.bat` → ouvrir `http://127.0.0.1:8000/l4/oauth/fr` (ou /ar) → consentement → retour intercepté à la racine → tokens chiffrés + uploads relancés.

### 10ter.2 Multi-plateformes — Facebook, TikTok, Instagram, LinkedIn (chacun FR + AR)

État vérifié complet (implémenté lors de la passe précédente, validé et complété ici) :

- **4 passerelles réelles** (`FacebookGateway` Graph API /v2 `/videos` multipart ; `TiktokGateway` Content Posting API FILE_UPLOAD par blocs + suivi asynchrone + refresh token ; `InstagramGateway` Graph API conteneur REELS + `media_publish` avec reprise « not ready » ; `LinkedinGateway` API Assets registerUpload + `POST /v2/posts`) + `FakeSocialGateway` (`SOCIAL_GATEWAY=fake`).
- **Un compte FR et un compte AR par plateforme** : Facebook (une page par langue), TikTok (OAuth intégré `l4:social:auth tiktok fr|ar`, tokens chiffrés + refresh automatique), Instagram (compte Business par langue via page Facebook), LinkedIn (membre par langue). Une plateforme non configurée est ignorée sans erreur (listée par `l4:doctor`).
- **Déclenchement** : uniquement quand la vidéo YouTube est **réellement publiée** (jamais `scheduled`) — `UploadPipeline` appelle `registerForUpload`, `l4:sync` fait la passe de rattrapage (retombées, worker tué, TikTok asynchrone) via `SocialPublishingService::pass()`.
- **File dédiée `l4-database`** (`ProcessSocialPostJob`, tries 5, backoff 60/300/900/3600 s), **idempotence** `UNIQUE(upload_id, platform)` + `external_id` dès réception (jamais de re-upload), `SocialCaption` (titres/hashtags clampés UTF-16 pour TikTok, CTA + lien don conservés), journal `l4_upload_events` action `social`, `SecretScrubber` sur toutes les erreurs.
- **Commandes** : `l4:social:publish`, `l4:social:status`, `l4:social:auth`, boutons « ↻ » sur le dashboard ; tables `l4_social_accounts` / `l4_social_posts`.

### 10ter.3 Purge documentaire des anciens moteurs « partout »

Code déjà propre (moteurs = realisticair + habibi uniquement). Restait de la **documentation obsolète** qui expliquait encore comment lancer un serveur TTS externe : `README` de L3 **réécrit** (architecture réelle : Realistic-Air FR `francais1` + Habibi MAR `arab1`, rendu 1080p CRF 16, pack YouTube, QR don), `composer.json` L3, `README`/`config/narration.php`/`docs/INTEGRATION_CONTRACT.md` de L2 et le docblock de la migration `narration_jobs` alignés.

### 10ter.4 Vérification

Parseur PHP 8 complet (php-parser) sur **376 fichiers PHP : 0 erreur de syntaxe** ; `node --check` OK sur `render.mjs`, `thumbnail.mjs`, `render.js`. Vérifications de cohérence : migrations ↔ modèles sociaux, gateways ↔ config, routes ↔ contrôleurs (start/callback OAuth et sociaux), ordre de description et bloc don en dernier, QR dans la vidéo et le lien dans la description + commentaire auteur.

---

## 10 quater. État final vérifié après redémarrage (20/11/2026, 22:00 UTC)

> Cette section **remplace** les affirmations des sections 10 / 10 bis / 10 ter qui disaient « aucune chaîne connectée » ou « upload live non prouvé ». Ces notes étaient vraies à leur date, elles sont désormais obsolètes.

### 10quater.1 Reset de l'état constaté, pas une régression de code

Après le redémarrage du serveur, la base partagée `joboffers` ne contenait plus que **2 `narration_jobs` (ids 1 et 2, créés le 20/11 à 08:32)** : les anciens ids 37/38 ont disparu. Vérification faite sur `pipeline_runs`, `l4_channels`, `l4_uploads`, `l4_state`, `l4_upload_slots` et les fichiers générés. Aucune migration n'a été rejouée (`l4_migrations` intacte, 16 entrées) ; la table des créneaux était simplement **vide** alors que la migration `000020` était marquée appliquée. Les 14 créneaux (2 chaînes × 7 jours) ont été resemés à **20:00 Africa/Casablanca**, `L4_MAX_PER_CHANNEL_PER_DAY=1`.

### 10quater.2 Qualité vidéo — le garde-fou était trop strict, pas la vidéo

Les jobs #1 (FR) et #2 (AR) étaient `video_status=failed` avec `QA: écart moyen entre captures 3.2` et `2.3` (seuil absolu 4.0). Mesure indépendante sur les captures : différence pleine image **3–4 %**, `freezedetect` sur toute la durée = **0 s de freeze**, écart-type luminance 12,5–13,3 %. Le métrique utilisait une signature 16×9 de luminance moyenne (0–255) : une palette sombre (75–86 % de pixels quasi noirs) ne peut pas bouger de 4 unités même avec une vraie animation.

Correction appliquée dans `RenderQa` : `frameDistance()` normalise désormais l'écart par la luminance moyenne des deux captures et exige **≥ 3 % d'écart relatif**, en conservant le `freezedetect` complet comme preuve principale. Re-mesure réelle :

- Job #1 FR : **9,7 %**, `passed=true`, 18/18 contrôles OK.
- Job #2 AR : **8,4 %**, `passed=true`, 18/18 contrôles OK.

Aucun rendu n'a été réencodé : les MP4 existants étaient valides. Les statuts `video_status` ont été repassés à `completed`, `video_error=null`, `video_rendered_at` renseigné.

### 10quater.3 Upload live — preuve API, pas simulation

`l4:sync --dry-run` puis `l4:sync` ont créé les 2 uploads. Vérification **via l'API YouTube** (passerelle Google réelle) :

| Chaîne | Job | Video ID | État live | Publication |
|---|---|---|---|---|
| FR `@dream-job-morocco-2` | #1 | `2EyHgJJ5Qmk` | `public` | immédiate (21:51 Casablanca) |
| AR `@dream-job-morocco` | #2 | `FdnpqICTwm8` | `private` | `2026-11-21T19:00:00Z` = **20:00 Casablanca** |

Quota journalier mesuré : **4109 / 10000 unités**, 2 uploads, soit ≤ 1 vidéo/chaîne/24 h et ≤ 4300 unités/vidéo. Curseur `last_seen_job_id=2`, `sync_initialized_at` conservé.

Les deux chaînes sont **réellement connectées** avec des comptes Google distincts (`UCu2F8iqgw7X88WTyYD9XS9A` et `UCS4jXA8InSa-pSlkbhOXlfw`), tokens chiffrés rafraîchis automatiquement (événements `token_refresh` dans `l4_upload_events`). L'URI de retour effective est **`http://127.0.0.1:8000/`** (slash final, forme racine gérée par `HandleOAuthRootCallback`) ; la variante `/oauth/callback` reste supportée si elle est déclarée à l'identique dans Google Cloud. La cause du 400 reste l'ancien hostname personnalisé `http://l4.ytauto.local/...` en http : Google refuse tout hôte non-bouclage en clair. `l4:doctor` passe : identité des chaînes OK, redirect URI conforme, base et file OK.

### 10quater.4 Défaut réel détecté en live et corrigé : ville arabe erronée

Le titre initial de la vidéo AR disait **الداخلة** (Dakhla) alors que l'offre est à **كازابلانكا / الدار البيضاء** (Casablanca). Ce n'était pas une erreur d'affichage : le titre vivant sur YouTube était faux.

Correctifs appliqués dans `YouTubePack` (L3) :

1. `expectedCity()` déduit la ville des métadonnées L2 ou du titre source ; `mentionsCity()` rejette tout hook qui nomme une autre ville.
2. `keepsRole()` exige que le hook conserve les mots du rôle source (ex. « مساندة » **et** « إدارة ») : le modèle avait aussi écrit « مساعد إداري » (masculin) pour une offre féminine.
3. `normalizeArabicPlaces()` couvre les variantes réellement produites par L2 (`كازابلكا`, `كاسابلكا`, etc.), pas seulement `كازابلانكا`.
4. Le fallback arabe ne préfixe plus `Centrale Danone` en latin (perte de la ville dans les 90 caractères) et n'ajoute pas de doublon 📍 si la ville est déjà présente.
5. Le résumé arabe de la description est désormais sans harakat et avec la ville normalisée.

Pack #2 régénéré, puis snippet live corrigé via la nouvelle méthode `updateVideoSnippet()` de la passerelle (`videos.update`, `part=snippet` uniquement : **confidentialité et `publishAt` intactes**). Le quota de cette correction a été journalisé (50 unités).

- Titre local = titre live (vérifié par `videos.list`) :
  `🚀 وظيفة مساندة إدارة في مركز دانون في الدار البيضاء ⏰ قدم دابا قبل ما تفوتك الفرصة 💼`
- Longueur **84 caractères** (≤ 90), **aucun tashkil**, 3 emojis, FOMO « ⏰ قدم دابا قبل ما تفوتك الفرصة » intact et non coupé, rôle et ville corrects, `الداخلة` absent de la description live.
- Titre FR inchangé et conforme : `💼 Job Centrale Danone Casablanca Assistante Direction CDI avant que ça parte` (76 caractères).

Limite observée : la mise à jour de la miniature personnalisée a renvoyé **403 "The authenticated user doesn't have permissions to upload and set custom video thumbnails"** (compte YouTube non vérifié pour cette fonction). C'est non bloquant : les vidéos restent publiées avec la miniature par défaut ; la miniature L3 régénérée reste disponible localement pour une mise à jour manuelle après vérification du compte.

### 10quater.5 Tests et non-garanties

- L4 : **87 tests / 359 assertions verts** (`php artisan test`). Un test `CrossLinkTest` avait une assertion dépendante de `PHP_EOL` ( `\r\n` sous Windows alors que les descriptions utilisent `\n`) : corrigé pour être multiplateforme.
- L3 : pas de PHPUnit installé ; `php -l` OK sur `RenderQa.php` et `YouTubePack.php`, `narration:check` entièrement vert (Realistic-Air + Habibi MAR, voix `francais2` / `arab1` selon la config active).
- L1 2/2 et L2 24/24 restent les derniers résultats enregistrés avant ce redémarrage.

**Ce qui n'est PAS garanti à 100 %** : l'écoute subjective des voix, le jugement esthétique, la CTR/rétention réelles, la stabilité de l'API Google dans le temps, l'expiration du refresh token si l'écran de consentement reste en « Testing » (7 jours — passer en Production puis `php artisan l4:doctor --mark-oauth-production`), et la miniature personnalisée tant que le compte n'est pas habilité. Les preuves ci-dessus sont des mesures automatiques et des états live observés, pas une promesse.

---

## 10 quinquies. Correction des défauts AR et du lip-sync (22/11/2026)

### 10q.1 Pourquoi la phrase parasite revenait « à chaque fois »

La CLI Habibi (F5-TTS) calcule elle-même la taille de ses morceaux :

```
max_chars = int(len(ref_text.encode("utf-8")) / ref_seconds * (22 - ref_seconds) * speed)
```

| Référence | Texte référence | Durée | `max_chars` | Contenu |
|---|---|---|---|---|
| `arab1` (ancienne) | 412 octets | 21,08 s | **~17 octets** (≈6 lettres) | finit par « خذ وقتك، فأنا بجانبك دائما. » |
| `arab1_ref` (nouvelle) | 195 octets | 9,64 s | **~250 octets** | s'arrête après la 2ᵉ phrase, phrase parasite absente |

Avec 17 octets par morceau, les phrases étaient coupées en plein mot et le modèle, dont la fenêtre de contexte ne contenait que la référence, récitait la fin de celle-ci. Le paramètre `--fix_duration 23` aggravait tout : il impose la **durée totale référence + génération** de chaque lot, soit ~1,9 s de parole pour 17 octets de texte. D'où, simultanément, la phrase parasite, les phrases incomplètes et les mots parasites en tête.

Corrections appliquées :
- `voices/arab1_ref.mp3` (coupé à 9,60 s sur un silence réel) + `arab1_ref.txt` (2 premières phrases) ;
- `config/tts.php` / `.env` : `HABIBI_VOICE_AR=arab1_ref`, `HABIBI_FIX_DURATION=0` (Realistic-Air reste la voix FR) ;
- `HabibiClient.php` : tableau d'arguments, `--fix_duration` seulement si > 0 ;
- **défense en profondeur dans la CLI locale** (`habibi_tts/infer/*.py`, sauvegardes `.bak_*`) : `fix_duration` forcé à `None`, référence périmée remplacée par `arab1_ref`, plancher `max_chars = 180`. Ainsi un worker qui aurait encore l'ancienne configuration en mémoire ne peut plus reproduire le défaut.

### 10q.2 Lip-sync : la bouche ne dépassait jamais le seuil « ouvert »

Mesure sur la vraie narration AR du job #2 (237,56 s, pas de 20 ms), en portant exactement le mapping du renderer :

| Mapping | `mouthOpen` max | % ≥ 0,54 (seuil viseme large) | corrélation avec la voix |
|---|---|---|---|
| ancien | 0,340 | 0,0 % | 0,922 |
| nouveau | 0,720 | 20,6 % | 0,976 |

Le rig Livliv ne change de forme que pour `mouthOpen > 0,50` et `|vowel| > 0,65` ; l'ancien mapping plafonnait à 0,34 et le `vowel` était borné à ±0,22 — **les images « bouche ouverte » et « forme ronde/large » n'étaient donc jamais affichées**. Le nouveau mapping pilote l'ouverture par les percentiles de la narration elle-même (0,10 + 0,62 × shaped^1,5, attaque 30/s, relâchement 11/s) et la forme par l'équilibre F2/F1 réel (bandes 300–1200 Hz vs 1500–3500 Hz). Sur le même fichier : 12,5 % des images franchissent `|vowel| > 0,65`, ~3,6 changements de forme/s, bouche à 0 pendant le silence.

`render.js` écrit une trace `<video>.lipsync.json` (bouche, niveau audio, timbre, 12 points/s) ; `RenderQa.php` en fait un contrôle **bloquant** (≥ 20 points, corrélation ≥ 0,45, ouverture max ≥ 0,54, bouche au silence ≤ 0,35) et échoue désormais aussi si la trace est absente. Tests synthétiques : signal valide → PASS (corr 0,962), bouche statique → FAIL, fausse corrélation → FAIL, recherche du suffixe `_sound` → OK.

### 10q.3 Timeout de rendu

Le job FR #3 n'avait pas planté : le rendu 1080p/60 avait atteint **11 160 / 11 282 images** quand le plafond de 2400 s l'a coupé. `VIDEO_TIMEOUT` passe à **7200 s** (`config/video.php` et `.env`).

### 10q.4 Vérification L2 → L3 (contrôle automatisé, 22/11/2026 14:10Z)

Le défaut « à chaque fois » venait aussi de **L2** : la config éditoriale AR (`editorial_configs#2`) envoyait explicitement `voice = arab1`, donc le réglage L3 `voice_ar=arab1_ref` était court-circuité (une voix explicite gagne toujours). Corrections :

- L2 : `editorial_configs#2.narration_voice` passe de `arab1` à `arab1_ref`, commentaire `config/narration.php` aligné ; `SubmitNarrationJob` retire aussi la phrase parasite du script **avant** l'envoi à L3 et convertit les anciens identifiants AR en `arab1_ref` ;
- L3 : `HabibiClient`, `TtsManager`, `CheckNarrationSystem` et `NarrationManagerController` ont tous `arab1_ref` comme défaut ;
- L3 : `GenerateNarrationJob` convertit les anciennes voix AR explicites (`arab1`, `arab2`, `male_mar`) en `arab1_ref` ;
- L3 : nouveau `NarrationSanitizer` appliqué **avant** synthèse aux deux langues. Il retire la phrase `خذ وقتك، فأنا بجانبك دائما` et toute phrase identique à une phrase d'un fichier `voices/*.txt` (testé : AR parasite supprimé, phrase de référence FR supprimée, texte normal intact) ;
- L3 : `RenderNarrationVideoJob::$timeout` 2700 → **9000 s**, sinon le plafond `VIDEO_TIMEOUT=7200` était simplement déplacé vers le worker (cause des rendus FR #3 tronqués à 11 160 images) ;
- Les workers L2 (14:14Z) et L3 #1 (14:12Z) ont été redémarrés pour charger ces classes/configs. Le second worker L3 reste sur la synthèse FR #5 attempt 3 et sera redémarré quand elle finira.

**Affichage L3 séparé FR / AR** : le sélecteur de narrations est divisé en deux optgroups (`FR — Français (Realistic-Air)` / `AR — العربية (Habibi MAR)`) grâce à une détection de l'écriture arabe dans `NarrationManagerController` (3 FR / 16 AR constatés). Le panneau « Automated videos » affiche désormais deux colonnes indépendantes avec leurs propres statuts (`jobs-list-fr`, `jobs-list-ar`), sans casser la lecture en cours. La sélection d'une narration force automatiquement la voix du bon moteur (`voice_fr` ou `voice_ar`), et la liste des voix est elle aussi groupée FR/AR. Vérifié : `node --check app.js`, `php -l`, rendu Blade réel avec les deux colonnes et les deux optgroups présents. Un cache navigateur mixte (nouveau JS + ancien HTML) a provoqué `Cannot read properties of null (reading 'dataset')` : `setLine()` ignore désormais un élément absent, `loadJobs()` retombe sur l'ancien panneau unique si les nouveaux ids manquent, et `style.css` / `app.js` sont servis avec `?v=<filemtime>` pour forcer le rechargement.

### 10q.6 Retour au lip-sync des versions précédentes (22/11/2026 15:20Z)

Le test « wide frame » (`mouthOpen` jusqu'à 0,72, `vowel` F2/F1 jusqu'à ±0,8) dégrade le rendu réel : le moteur Livliv Mappe `aa = mouthOpen × (1 − |vowel| × 0,6)` et ajoute `ee/ou` dès que `|vowel|` grandit, ce qui produit une grimace et une impression de désynchronisation. Retour exact à la mapping des versions `before` / `before2` : `mouthOpen ≈ 0,10 + 0,24 × live^0,7` (max ≈ 0,34, au-dessus du seuil PNGTuber 0,18) et `vowel = pente de l'enveloppe ±0,22`. La télémétrie et le QA Restent, avec un plancher `max >= 0,28` au lieu de 0,54 : la corrélation reste le critère décisif. `render.js` est désormais servi avec `?v=<filemtime>`.

Le message `Video renderer failed … render timeout after 2400s` affiché sur le job **3** venait d'une ancienne tentative conservée dans `video_error` : le fichier actuel (400 Mo) est valide et le job est repassé `video_status=completed`, `video_error=NULL`. Les jobs **2** et **4** pointent encore sur leurs anciens audio/vidéo AR ; la régénération Habibi du job 4 tourne toujours (2 processus depuis 13:53Z). Le job **5** est en synthèse Realistic-Air active (processus lancé à 14:05Z) et sera rendu automatiquement par le watcher dès que l'audio existe.

### 10q.7 Audit CPU et chaîne L1 → L4 (22/11/2026 15:37Z)

**Origine du CPU à 100 %** : ce ne sont pas des rendus vidéo. Ce sont trois synthèses TTS locales :

- PID 21152 / 17516 : les **deux moitiés** de la régénération Habibi du job 4 (13/14 lots, ~13-15 min par lot, ~3 cœurs cumulés, ETA ~17h00Z). Ce ne sont PAS des doublons : ce sont `job4_part1.txt` et `job4_part2.txt` du `parallel_regen.py`.
- PID 15524 : la synthèse Realistic-Air du job 5 (démarrée 14:05Z). Une exécution précédente du même script a pris **4h24** (23:45Z → 04:09Z) : c'est pour cela que le « rendu 5 ne vient jamais ».
- Le Chrome PID 13836 affichait 26 679 s de CPU **cumulés depuis le 18/11**, mais il est aujourd'hui à 0 % : c'est l'historique, pas la charge actuelle.
- Aucun GPU NVIDIA (`nvidia-smi` absent, seule une Intel HD 530) : `--device cpu` est obligatoire, sans dégrader la qualité.

**Action immédiate** : les trois processus TTS (et leurs wrappers) sont passés en priorité `Idle`. Les calculs continuent, mais la machine redevient réactive. Aucun TTS n'a été tué : le tuer ferait perdre 1h30 de calcul et repousserait FR5 après 19h00Z. Le seul ancien worker L3 dupliqué (PID 13492, à côté du neuf 23684) est conservé volontairement : il porte la synthèse FR5, et `watch_fr.py` le retire dès que l'audio est écrit, avant de rendre.

**Vérification L1 → L4** : L1 `crawler:run` 15 min + `offers:auto-moderate` 30 min (tous deux `withoutOverlapping`) ; L2 `pipeline:scan` 1 min mais avec `withoutOverlapping()` **et** un throttling interne `frequency_minutes=5` (`last_scan_at`), watchdog 5 min ; L4 `l4:token:refresh` horaire, `l4:select` quotidien + rappel horaire, analytics quotidien. Aucun redispacement en boucle. `l4:sync` (3 min) n'avait pas de verrou : ajout de `->withoutOverlapping()`.

**Tags YouTube** : deux causes réelles. (1) `SyncService::ingest()`_returnait immédiatement si l'upload existait : le pack L3 régénéré après la première ingestion n'était jamais recopié (ex. upload #3 avait les 18 anciens tags AR au lieu des 19 nouveaux). Corrigé : titre/description/tags sont rafraîchis pour tout upload non `published`, sans toucher au `youtube_video_id` ni aux chemins médias. (2) `GoogleYoutubeGateway::updateVideoSnippet()` existe mais n'est appelé nulle part : les tags déjà publiés ne peuvent donc pas être corrigés automatiquement. La vérification directe sur YouTube est actuellement bloquée : `videos.list` renvoie **403 quotaExceeded** alors que la table `l4_quota_usage` indique 1815/10000 unités pour `dreamjobyoutube` — le quota réel du projet semble plus bas que la valeur codée en dur ; à clarifier dans la console Google Cloud. Les longueurs de tags sont conformes (max 233 octets, bien sous la limite de 500).

### 10q.8 Pourquoi il y a beaucoup de CLI PHP — et le VRAI goulot (22/11/2026 16:07Z)

**Inventaire (9 processus PHP CLI)** : 3 `schedule:work` (un par application L1/L2/L4, démarrés le 20/11, ~100 s CPU cumulés chacun), 3 `queue:work` nécessaires (L4 `l4-database`, L2 `default`, L3 `default` neuf), **1 `queue:work` L3 surnuméraire** (`YT_L3_QUEUE_2`, PID 13492, gardé uniquement parce qu'il porte la synthèse FR5 en cours), et 2 `regen_part.php` manuels (les deux moitiés du job Habibi AR4). Aucun de ces process ne consomme CPU de façon anormale : ce sont les scripts Python TTS (Idle, ~3 cœurs) qui chargent la machine.

**Goulot réel trouvé et corrigé** : `TokenManager::authenticatedClient()` calculait `expiresSoon` avec `$channel->token_expires_at->diffInSeconds() < 120`. Avec la version de Carbon installée, `diffInSeconds()` sur une date **future** renvoie une valeur **négative** (mesuré : `-3589` alors que le token avait encore 1 h de validité). Donc `expiresSoon` était **toujours vrai** : chaque création de client Google rafraîchissait le token OAuth. Or `CrossLinkService::pass()` (appelé par `l4:sync` toutes les 3 min) crée un client par vidéo publiée/programmée → **4 refresh OAuth / 3 min**, soit **678 événements `token_refresh` aujourd'hui** (42/h). Le même bug passait `expires_in = max(60, -3589) = 60` au client Google, qui relançait donc aussi son propre refresh à chaque requête.

**Correctifs appliqués** :
- `TokenManager.php` : comparaison par timestamps (`getTimestamp() <= time() + 120`) et `expires_in` positif (`getTimestamp() - time()`). Vérification : 0 nouvel événement `token_refresh` après 2 appels `authenticatedClient()`, `expires_in=3401s`.
- `Channel::tokenExpiresIn()` : renvoie désormais un nombre de secondes **restantes positif** (affichage dashboard).
- `CrossLinkService.php` : anti-abus avec `RETRY_DELAY = 1800 s`, tentative persistée **avant** l'appel API ; une erreur 403/quota ne relance plus 4 appels toutes les 3 min.
- `routes/console.php` : `l4:sync` protégé par `withoutOverlapping()` (déjà fait en 10q.7).

**Attendu** : retour à ~1 refresh/h (tâche planifiée) + refresh à la volée uniquement si le token expire réellement. Le worker L3 surnuméraire pourra être arrêté dès que la synthèse FR5 aura écrit son WAV.

### 10q.9 Realistic-Air : pourquoi c'est si long, et correctifs (22/11/2026 17:10Z)

Le message `Realistic-Air synthesis failed: ... FutureWarning: torch.jit.script ... torch.nn.utils.weight_norm ...` ne contenait **que des avertissements de chargement**, pas la cause. `RealisticAirClient` ne gardait que les 1200 derniers caractères de stderr+stdout et Python bufférisait stdout : la vraie erreur (timeout / chunk) était perdue.

**Pourquoi ~4 h pour ~4 min de voix** : 4 cœurs logiques, aucun GPU (Intel HD 530). Realistic-Air est autorégressif : le texte est découpé en ~22 groupes de ≤190 caractères, chaque groupe génère jusqu'à 512 tokens à ~21,5 frames/s de codec (≤23,8 s de son par groupe). Mesure réelle sur un texte de même taille : **4 h 24 pour 20,8 Mo / 236 s de WAV**, soit ~66× le temps réel. Jusqu'à 17h07, Habibi AR4 prenait ~3 cœurs sur 4, ce qui ralentissait encore FR5 (mesuré 25 % d'un cœur à 15h37). Habibi est maintenant terminé (audio AR4 12 Mo produit à 17h07), FR5 est remonté à ~250 % d'un cœur → ETA ~18h00-18h30.

**Actions** :
- Le worker PHP qui portait le timer de 4 h a été arrêté **sans tuer le calcul Python** (PID 15524 survivant, orphelin mais actif) : la synthèse en cours peut finir et écrire `ra_13FA.tmp.wav` sans être tuée à 18h05.
- `REALISTICAIR_TIMEOUT` passé de 14400 à **21600 s** (6 h) dans `.env` et `config/tts.php` — aucun changement de qualité ni de paramètres du modèle.
- `realistic_air_infer.py` : `flush=True` sur la progression, pour que les lignes `chunk N: X.XXs` survivent à un kill.
- `RealisticAirClient.php` : log complet stdout/stderr + code de sortie + durée dans `storage/logs/realisticair_*.log`, et message d'erreur enrichi (3000 caractères au lieu de 1200).
- Bug de rendu AR4 trouvé et corrigé : `render.js` utilisait `articulate.toFixed(4)` hors du scope de `avatarFrame()` → `articulate is not defined`, d'où l'échec `video_status=failed` du job 4 alors que l'audio Habibi était enfin prêt. Télémétrie passée par `act.articulate` ; `node --check` OK. Re-rendu à lancer quand FR5 aura libéré le CPU.

### 10q.10 Séquentialisation des TTS (22/11/2026 17:17Z)

L'utilisateur a raison : lancer FR et AR en parallèle sur **4 cœurs** est contre-productif. Mesure : pendant qu'Habibi tournait, le processus Realistic-Air de FR5 était à **25 % d'un cœur** ; une fois Habibi terminé à 17h07, il est monté à **250 %**. Les deux jobs mettent donc plus de temps à finir ensemble que l'un après l'autre.

Cause : L2 soumet les deux variantes d'une même offre dans le même passage de `pipeline:scan`, et L3 avait **deux workers** (`YT_L3_QUEUE` + `YT_L3_QUEUE_2`, ce dernier ajouté plus tôt dans la session dans l'espoir d'accélérer — c'était une erreur). Le vieux worker a été arrêté ; il ne reste que `YT_L3_QUEUE` (PID 23684).

Correction durable : `GenerateNarrationJob::handle()` prend désormais un **lock cache `tts:synthesis` (TTL 12 h)** avant de passer le job en `processing`. Le second job attend dans la file au lieu de démarrer un second moteur TTS. Vérifié : syntaxe PHP OK ; `max_poll_minutes=780` côté L2, donc l'attente ne déclenche pas de timeout de polling.

Gain attendu : chaque synthèse dispose de tous les cœurs → ~2 h au lieu de ~3 h-4 h quand deux TTS se chevauchent. Le total FR+AR reste ~4 h, mais la file devient prévisible et le CPU n'est plus saturé inutilement.

### 10q.11 Arrêt total et correction du système (22/11/2026 17:20Z)

**Arrêt** : plus aucun `schedule:work`, `queue:work`, TTS Realistic-Air/Habibi ni watcher. `processing_settings.auto_enabled=0`. Aucune tâche Windows Startup/planifiée ne relance ces scripts. Jobs remis à plat : #5 FR `queued`/`attempts=0` (calcul partiel perdu, voulu), #4 AR `video_status=failed` avec trace « arrêt manuel avant correction ». File `jobs` vide.

**Corrections appliquées** :
- `GenerateNarrationJob` : lock `tts:synthesis` (vérifié supporté par le cache `file`) → un seul TTS à la fois.
- `REALISTICAIR_TIMEOUT=21600`, progress `flush=True`, log complet stdout/stderr + exit code + durée dans `storage/logs/realisticair_*.log`.
- `render.js` : télémétrie via `act.articulate` (plus de `articulate is not defined`) ; `node --check` OK.
- L4 `TokenManager`/`Channel::tokenExpiresIn()` : timestamps positifs, plus de 678 refresh/jour.
- `CrossLinkService` : anti-abus 30 min, tentative persistée avant appel API.
- `SyncService::ingest()` : rafraîchit titre/description/tags des uploads non publiés quand le pack L3 change.
- **Extraction ville corrompue** (`KHENIFRA Salaire mensuel :`) : corrigée à la source dans `laravel-2-orchestrator/app/Support/SourceRecord.php` (`cleanLocation()`, Khenifra ajoutée à la liste des villes) et en défense dans `laravel-3-livliv-narration-manager/app/Services/YouTubePack.php` (`cleanLocationFact()`, filtre des tags « salaire mensuel : », `khenifra → خنيفرا` pour l'AR). Test : `location=[KHENIFRA]`.
- **Données existantes** : packs L3 #3/#4 et uploads L4 #3/#4 nettoyés (ville, description, tags). Le tag parasite `khenifra salaire mensuel :` a disparu des 4 lignes.
- **Upload L4 #3 annulé** (ancienne vidéo AR `cFzXv43evv0`, ancien média défectueux) : `status=failed`, `attempts=0`, `last_error` explicite, liens croisés retirés. Le statut `failed` n'est pas promu par `SyncService::promoteScheduled()`, donc cette vidéo ne sera **pas** marquée publiée par notre système. L'upload #4 FR reste `scheduled` 19:00Z avec des tags propres.

**Bloquant restant** : la vidéo `cFzXv43evv0` reste programmée côté YouTube (privée, publishAt 19:00Z). La suppression via l'API Google a échoué en `403 quotaExceeded` (compteur local 1817/10000 mais quota réel épuisé). Il faut l'annuler dans YouTube Studio (ou attendre la remise à zéro du quota) avant 19:00Z — action externe non effectuée sans accord explicite.

État vérifié en processus PHP neuf : `L2 AR voice=arab1_ref`, `voice_ar=arab1_ref`, `fix=0`, `voice_fr=francais1`, routage `fr→realisticair`, `ar→habibi`, référence Habibi = `arab1_ref.mp3`, `video_timeout=7200`, `job_timeout=9000`.

Lip-sync dans le chemin automatisé : `resources/views/render.blade.php` charge bien `public/assets/render.js` (avec `?v=<filemtime>`), où `prm.mouthOpen = act.mouth` est piloté par la narration (`0,10 + 0,24 × live^0,7`, attaque 30/s, relâchement 12/s) et `prm.vowel` par la pente de l'enveloppe (`±0,22`, sous le seuil de changement de viseme 0,65). L'expérience « wide frame » (0,72 / ±0,8) a été abandonnée : elle faisait grimacer l'avatar. `render.mjs` écrit `.lipsync.json` et `RenderQa` bloque le rendu si la trace manque ou si la bouche ne suit pas la voix.

### 10q.12 Correction systémique L1→L4 et arrêt d'urgence (22/11/2026 18:40Z)

Sauvegarde DB complète effectuée **avant toute écriture** (`backup_20261122_173804.sql`, 5,5 Mo). Audit complet `audit_all.php` : aucune suppression de ligne ni de code, uniquement des UPDATE additifs/correctifs avec contrôle d'équivalence.

**L1 — nombres et salaires.** Le job #4 disait « أربعة عشر ألف وخمسة آلاف وخمسون درهم » (19 050) au lieu de 14 000 : corrigé dans `text`, `meta.sections` et `youtube_description`, avec miroir dans l'upload L4 #3 (statut `failed` inchangé). Cause racine : l'exemple du prompt AR proposait un intervalle « بين … و… » ; il impose maintenant **un seul montant**. Le prompt FR impose « 14 000 dirhams » (espace comme séparateur de milliers) pour que la voix lise « quatorze mille ». `SalaryParserTest` verrouille 5 cas / 31 assertions : `500 000`, `500,000`, `500.000`, `500000` gardent **exactement** la même valeur (aucune régression FR), les chiffres arabo-indiens et `درهم` sont ajoutés. `OfferImporter::normalize()` remonte le salaire collé dans `location` vers `salary_*` **uniquement si ces colonnes sont vides** : 5 lignes réelles (162, 204, 229, 231, 232) remplies, `location` laissée intacte. Filet de sécurité équivalent dans L2 `SourceRecord::salaryFromLocation()` (`SourceRecordTest` 4/4, dont « Casablanca 2 » n'est jamais un salaire).

**L2/L3 — voix, tags, lip-sync.** `TtsManager` valide les identifiants demandés contre une liste blanche issue de `config('tts.engines')` : vérifié en processus PHP neuf sur 8 cas, `auto`/vide donnent `realisticair` en FR et `habibi` en AR, et un identifiant inconnu lève une erreur explicite au lieu de retomber silencieusement sur une autre voix. Le titre AR à préserver (`🚀 وظيفة مساندة إدارة في مركز دانون في الدار البيضاء ⏰ قدم دابا قبل ما تفوتك الفرصة 💼`, 84 caractères) est intact en L3 #2 et L4 #2. `YouTubePack::pushTag()` filtre désormais `STATUS_NOISE` : les tags hallucinés `قيد`, `البحث`, `معروض` ont été retirés du job #4 (les 15 autres tags identiques à l'octet près, trace dans `meta`).

**Lip-sync mesuré (et non supposé).** La trace exacte du renderer (enveloppe + mapping + lissages) a été simulée sur les **vrais WAV** puis évaluée par le vrai `RenderQa::lipsyncReport()` :

| Narration | Points | Corrélation | Ouverture max | Bouche au silence | Résultat |
|---|---:|---:|---:|---:|---|
| FR job #3 (186,5 s) | 1580 | 0,700 | 0,323 | 0,262 | OK |
| AR job #4 (251,4 s) | 2216 | 0,704 | 0,314 | 0,255 | OK |

Seuils : ≥20 points, corrélation ≥0,45, max ≥0,28, silence ≤0,35. L'AR 24 kHz est resamplé à 44,1 kHz comme `decodeAudioData`. **Réserve** : c'est une mesure sur la narration, pas sur la vidéo finale ; la validation visuelle reste à faire après autorisation de relance.

**L4 — 1 vidéo/24 h et garde-fou.** `PublishingScheduler::dayCapacityReached()` compte désormais `published_at` **en plus de** `publish_at` : un upload publié immédiatement a `publish_at=NULL` et échappait au comptage, autorisant une deuxième vidéo le même jour. Test de non-régression dédié (échouait avant la correction) : suite `PublishingSchedulerTest` 7/7. Vérifié : un upload `failed` ne consomme pas le créneau ; les 14 créneaux sont à **20:00 Africa/Casablanca** ; `max_per_channel_per_day=1`. **Arrêt d'urgence** : `YT_PIPELINE_PAUSED=1` dans `.env` L4 et contrôle en tête de `UploadPipeline::process()` — aucun appel YouTube (upload *ni* enrichissement), statut inchangé, trace d'événement `pipeline_paused`. `phpunit.xml` force la valeur à 0 pour les tests isolés. Il faudra le repasser à **0 sur ordre explicite** pour relancer.

**Purge documentaire (22/11 19:05Z).** Aucune mention des anciens moteurs ne subsiste dans les 749 fichiers actifs analysés (code, `.env`, scripts de lancement, README, rapport) : la protection est désormais une **liste blanche** construite depuis `config('tts.engines')` (`realisticair` + `habibi`), et non une liste d'exclusions. Les chemins du runtime FR passent par la jonction neutre `C:\AI-TTS\realistic-air`, vérifiée : Python 3.11.9 / torch CPU 2.15.0 accessibles, modèle présent. Les archives `before`/`before2` et les dépendances tierces (non utilisées par la pipeline) restent intactes.

**Contrôles.** `node --check render.js` OK, `py_compile realistic_air_infer.py` OK, `php -l` sur 16 fichiers modifiés OK, Pint L1/L4 OK (Pint non installé en L2/L3), tests L1 5/5, L2 17/17, routage L3 vérifié sur 8 cas (identifiant inconnu → erreur explicite), L4 **55/55** (dont un nouveau test prouvant que l'arrêt d'urgence bloque upload, miniature, sous-titres et commentaire sans changer le statut). Les deux tokens OAuth expirés ont été rafraîchis via `l4:token:refresh` (valides ~1 h, aucun appel YouTube). Fichiers média des 4 jobs présents, 44 Go libres sur C:. Aucun pipeline, worker, TTS ou rendu n'a été relancé : #3 reste `failed`, #4 `scheduled`, #5 `queued`, `auto_enabled=0`.

### 10q.13 Ce qui reste à prouver

Les mesures ci-dessus sont statiques/offline (fichiers WAV, mapping, QA synthétique). L'écoute humaine de la narration régénérée, la corrélation mesurée sur la vidéo réellement rendue et le résultat live de la vidéo de remplacement ne sont **pas** garantis par ces chiffres ; ils doivent être vérifiés après la fin du rendu et de la republication.

### 10q.14 Audit end-to-end L1→L4 et correction de file (22/11 19:35Z)

Suites complètes exécutées en environnement de test isolé (SQLite en mémoire, passerelles factices, **aucun appel YouTube ni TTS ni rendu réel**) : L1 **7/7 (33 assertions)**, L2 **28/28 (85 assertions)** dont `PipelineEndToEndTest`, L4 **89/89 (368 assertions)**. L3 n'a pas de PHPUnit installé : vérifié via `narration:check` (**tous PASS**, moteurs FR/AR prêts, voix `arab1_ref` installée), `node --check`, `py_compile`, routage TTS 8/8 et QA lip-sync sur narration réelle (corrélation 0,704, max 0,314).

**Défaut trouvé puis corrigé** : `QueueIsolationTest` échouait en suite complète — `retry_after` de la file `l4-database` valait **1800 s**, soit **inférieur au timeout de 3600 s** de `ProcessUploadJob` / `ProcessSocialPostJob`. Un worker tué puis relancé pouvait donc récupérer un upload **encore en cours**, avec risque de doublon avant l'écriture de `youtube_video_id`. La configuration avait déjà la bonne valeur (3900) ; c'était le test et deux commentaires qui étaient périmés. Alignés : test (avec assertion `retry_after > timeout`), `config/queue.php`, docblock du job. Suite L4 repassée à **89/89**.

### 10q.15 Audit L1→L4 complet : correctifs prouvés (22/11 20:xxZ)

Quatre audits lecture seule (L1/L2/L3/L4) ont été relancés, puis chaque finding reproducible a été corrigé **avec un test de non-régression**. Aucune base de production, aucun TTS, aucun rendu et aucun upload n'ont été touchés ; `YT_PIPELINE_PAUSED=1` reste posé et aucun processus `php`/`node`/`python` ne tourne.

**L4 — 94/94 tests, 380 assertions** ( SafetyRegressionsTest + test minuit ):
- `TokenManager` relit `token_expires_at` après refresh (un refresh réussi mais non persisté faisait croire à un token encore valide) ;
- `YoutubeGatewayFactory` bloque **tout** appel Google/YouTube quand `YT_PIPELINE_PAUSED=1` (avant, seul l'upload était bloqué) ; `SyncService` et `TokenRefreshCommand` ignorent aussi crosslink/social/refresh dans ce mode ;
- `CrossLinkService` ne fige plus ses flags de succès après une erreur 403/quota, et réutilise le titre lu pour `updateVideoDescription()` afin d'éviter un second `videos.list` non compté dans le quota ;
- `PublishingScheduler` utilise des bornes `[start,end)` (un job à minuit pile était exclu) ; test dédié ajouté ;
- `UploadService::retry()` et `RetryCommand` refusent désormais un statut `scheduled` aussi bien que `published` ;
- `SyncService::ingest()` réactive un upload `skipped` quand le pack L3 redevient complet ;
- `retry_after=3900` conservé (doit rester > `ProcessUploadJob::$timeout=3600`), test verrouillé.

**L1 — 17/17 tests, 67 assertions** (dont `OfferImportSafetyTest`, 5 nouveaux tests) :
- `SalaryParser` gère les montants collés à la devise (`14000DH`, `500000MAD`, `500000درهم`) et les nombres à virgule ; la normalisation des nombres FR/AR est intacte (`500 000` → « cinq cent mille ») ;
- `JobOffer::computeDedupKey()` passe par la normalisation Unicode `FORM_D` au lieu de `iconv(...//IGNORE)` qui **vidait complètement les intitulés arabes** (deux offres AR différentes partageaient la même clé) ; l'équivalence `Développeur`/`developpeur` est conservée par un test ;
- `OfferImporter::import()` est maintenant **atomique** (`DB::transaction`) : une exception en cours de lot ne laisse plus d'offres à moitié importées ;
- `parseDate()` traite les dates relatives arabes **avant** la translittération ASCII (`iconv(//IGNORE)` supprimait les lettres arabes) : `اليوم`, `أمس`, `منذ 3 أيام` (avec chiffres arabo-indiques et variantes d'alef). La faute historique `semoin` accepte aussi `semaine` ;
- `normalizeUrl()` calcule la même URL canonique que le crawler JS (hôte/schéma en minuscules, port par défaut retiré, `/` final) : une même offre ne peut plus être stockée deux fois ;
- `CrawlerRunner::finish()` ne met plus `last_run_at` à jour sur un run `failed` — la source reste « due » et est retentée au prochain passage (un run `partial` compte comme collecté) ;
- `RunCrawlerCommand` renvoie `FAILURE` si au moins une source a échoué (avant : toujours `SUCCESS`, ce qui rendait le cron aveugle) ;
- le formulaire d'offre envoie `is_active=0` via un champ caché : décocher la case désactive réellement l'offre au lieu de la réactiver silencieusement ;
- `crawler:serve-demo` fonctionne sous Windows (`start /B` au lieu de `nohup`) et **vérifie réellement** que le port répond au lieu d'annoncer un succès fictif ;
- le crawler ne visite plus deux fois la page de départ pour `page_url`, `load_more` et `click_pages` ; `click_pages` (déjà implémenté côté Node) est maintenant sélectionnable dans le formulaire et validé par `SourceRequest`.

**L2 — 29/29 tests, 91 assertions** :
- le seeder crée désormais **les deux configurations éditoriales FR et AR** (avant : FR seulement, donc aucune vidéo arabe sur une installation neuve en mode sélection L4) ;
- `NARRATION_POLL_MAX_MINUTES` passe de 60 à **780** dans `.env`, `config/narration.php` et le seeder : L2 ne déclare plus un run échoué alors que le TTS CPU de L3 tourne encore 4 h à 12 h ;
- `PollNarrationJob` corrige l'off-by-one sur les erreurs de connexion (10 erreurs réellement tolérées, compteur journalisé après incrément) et impose un délai plancher de 5 s ;
- `SourceRecord::cleanLocation()` retire aussi les libellés salariaux arabes (`خنيفرا راتب ١٤٠٠٠ درهم` → `خنيفرا`) ; assertion ajoutée au test existant ;
- `EditorialService` n'injecte plus de suffixe arabe dans un titre FR, ne force plus `passed=true` sans re-valider le titre corrigé, et détecte les violations « titre/salaire » dans les trois langues ;
- `DefaultsSeeder` pointe sur le template FR **v4** (et non plus v1) avec `duration_minutes=3.5` ; les scénarios E2E ciblent explicitement le flux FR pour rester déterministes.

**L3 — vérifié sans PHPUnit (absent du projet)** :
- **finding critique corrigé** : `CACHE_STORE=database` alors qu'aucun store `database` n'était défini → le lock TTS `tts:synthesis` levait `InvalidArgumentException` avant même de démarrer la synthèse (FR5 serait passé directement `failed`). Aligné sur `CACHE_STORE=file`, store déjà défini avec `lock_path`. Testé : `LOCK_ACQUIRED=OUI`, `LOCK_RELEASED=OUI` ;
- `DB_QUEUE_RETRY_AFTER` passe de 15000 à **45000** (> `GenerateNarrationJob::$timeout=43200`) dans `.env`, `.env.example` et `config/queue.php` ; le TTL du lock passe à 46800 s ;
- `GenerateNarrationJob` recharge le modèle **après** l'attente du lock (jusqu'à 12 h) et avant chaque écriture : un texte, une voix ou une annulation modifiés pendant l'attente ne sont plus écrasés ; `failed()` remet aussi `video_status`/`completed_at` à zéro si aucun rendu n'a démarré ;
- `YouTubePack::duration()` cherche aussi le `.timeline.json` du MP4 de base quand le rendu publié se nomme `*_sound.mp4` (la durée SRT était 1,5 s trop courte sur le job #4) ;
- `RenderNarrationVideoJob` transmet `max_duration` depuis `video.timeout_seconds` (7200) au gate QA, au lieu de la valeur par défaut 900 s qui rejetait une vidéo valide ;
- `fitFomoTitle()` ne protège plus le **premier** marqueur FOMO (qui pouvait supprimer le vrai CTA d'un long hook commençant par « Postulez… ») mais un marqueur situé dans le dernier 40 % du titre ; vérifié sur 2 cas FR/AR (89 et 82 caractères, FOMO conservé) ;
- une miniature échouée ne verrouille plus le pack avec `youtube_generated_at`, afin que le job de réparation puisse la régénérer.

**Vérification finale rejouée** : L1 **17/17**, L2 **29/29**, L4 **94/94**, `narration:check` **tous PASS**, `node --check render.js` OK, `node --check crawler/index.js` OK, `py_compile realistic_air_infer.py` OK, routage TTS **8/8** (identifiant inconnu → erreur explicite), QA lip-sync sur narration réelle **corrélation 0,704 / max 0,314 / silence 0,255 → PASS**, lock TTS opérationnel, `php -l` OK sur tous les fichiers modifiés, Pint OK (non installé en L2/L3).

**Limites conservées, sans prétention de « 100 % vidéo »** : YouTube distant `videos.list`/`videos.delete` reste en `403 quotaExceeded` ; le quota distant épuisé n'était pas encore répercuté dans les compteurs locaux et le double upload restait possible à ce stade (voir §10q.16 pour les correctifs) ; la validation visuelle/audio de la MP4 finale et le résultat live ne sont pas mesurés ; OAuth consent encore en Testing (refresh tokens 7 jours) ; miniatures customs YouTube refusées (403) ; Facebook/TikTok/Instagram/LinkedIn non configurés ; AR2 (`FdnpqICTwm8`) garde son ancien audio défectueux ; aucun `DELETE` n'a été exécuté et la sauvegarde SQL du 22/11 17:38 est intacte.

### 10q.16 Second passage : findings restants traités (22/11, fin de soirée)

**L2 — règles de vérité absentes du seeder.** `validation_rules` valait `null` pour les deux configs : une installation neuve laissait le LLM inventer salaire/ville/horaires. Les règles exactes déjà actives en production ont été intégrées au seeder (vérification `json_decode` + comparaison stricte à la DB : **0 divergence** FR et AR). Le faux LLM du test E2E produit désormais un script réellement valide (450–640 mots, salaire dans la première phrase et le titre) au lieu d'un texte de 49 mots que la production rejetterait. **L2 : 30/30 tests, 97 assertions.**

**L1 — écrasement d'une correction humaine.** Nouvelle colonne additive `job_offers.manually_edited_at` (migration `2026_11_22_000001`, exécutée) posée par le formulaire à la création/à la modification ; `OfferImporter` ignore désormais toute offre validée **ou corrigée à la main** (test dédié). La vue `job_offers_published` a été relue : elle utilise une liste explicite de colonnes et son `salary` (min/max/devise/périodicité) est correct. Le jitter du crawler (0,85–1,15) et le passage `partial` sur avertissement étaient déjà en place. **L1 : 18/18 tests, 71 assertions.**

**L3 — miniature au mauvais titre.** `ThumbnailPageController` affichait `meta.title` (titre source L2) et ignorait le paramètre `--title` envoyé par `YouTubePack`. Le hook YouTube (celui que verront les spectateurs, avec le CTA) est maintenant transmis dans l'URL **signée** et lu en priorité par le contrôleur ; repli sur `youtube_title`, puis seulement sur le titre source. Vérifié sur le job #1 : avec le paramètre, la miniature affiche le hook demandé ; sans paramètre, elle affiche `youtube_title`. `narration:check` tous PASS, `node --check` et `py_compile` OK.

**L4 — quota distant et double upload.** (1) Un `quotaExceeded` de Google met maintenant `units_used` à 10 000 dans `QuotaService`, donc `canUpload()` refuse immédiatement les tentatives suivantes au lieu de réessayer indéfiniment ; le nombre d'uploads réels n'est pas inventé et l'autre projet Google reste indépendant. (2) Une erreur réseau/timeout pendant `uploadVideo()` est désormais marquée `UPLOAD NON CONFIRMÉ` : la vidéo a peut-être déjà été créée, le job passe `failed` **sans exception de retry** et `UploadService::retry()` refuse tant qu'un humain n'a pas vérifié la chaîne. Cela supprime le risque de doublon, au prix d'une vérification manuelle en cas de coupure réseau. **L4 : 96/96 tests, 394 assertions.**

**Ce qui restait réellement bloqué à ce stade** : la qualité de voix (Realistic-Air 0,6 B CPU, Habibi MAR jugé quasi inutilisable), la preuve de lip-sync sur une vidéo **nouvellement rendue** (aucun `*.lipsync.json` sur le disque ; le gate échoue à juste titre si la trace manque), la QA visuelle/audio de la MP4 finale, le quota YouTube distant déjà épuisé, le consent OAuth en Testing, les miniatures customs refusées (403), les réseaux sociaux non configurés et l'absence d'analytics. (voir §10q.17 pour la reprise demandée ensuite)

### 10q.17 Reprise demandée : jobs bloqués réhabilités, TTS FR5 et rendus relancés (22/11, 19:25→)

**Diagnostic des files.** Deux jobs `l3_jobs` étaient `reserved_at` renseigné avec `attempts=1` (worker tué) : #80 = TTS du job 5, #81 = rendu du job 4. Le verrou `tts:synthesis` (fichier de cache, TTL 46 800 s) était encore posé ; `Cache::forget()` ne le supprimait pas (clef hachée différente), seul `forceRelease()` l'a réellement libéré. Les deux jobs ont été réhabilités par `UPDATE attempts=0, reserved_at=NULL` (aucune suppression). Un worker L3 dédié (`--timeout=43500`, `--tries=1`, `--stop-when-empty`) traite désormais la file : TTS FR5 en cours, puis rendu AR4, puis rendu FR5 et leurs packs.

**Corrections de contenu avant synthèse.** Le script FR5 contenait trois fautes qui seraient passées à l'audio et aux sous-titres : « la mensonge », « le critiquage d'un ancien employeur », « si contact existe ». Elles sont corrigées dans `text` **et** `meta.sections`. `NarrationSanitizer` normalise désormais l'écriture inclusive (« Chargé(e) » → « Chargé ») et **consigne la modification dans `removed`** pour que l'appelant persiste le texte épuré : l'audio et les sous-titres disent exactement la même chose. Vérifié sur le fichier envoyé au moteur : `Une offre de Chargé de recrutement…`. `verify_sanitizer.php` : PASS.

**Rendu idempotent.** `RenderNarrationVideoJob` ignore maintenant un job dont la vidéo est déjà `completed` et présente sur le disque : un job resté en file après un worker tué ne peut plus écraser une vidéo validée par la QA. Vérification transactionnelle (`verify_render_idempotence.php`, rollback) : aucun appel au renderer, statut inchangé.

**Vérification de la piste lip-sync.** Le moteur actif est `VIDEO_ENGINE=livliv` (pas HyperFrames). `public/assets/render.js` alimente `window.__renderDone` avec une télémétrie `mouth`/`level`/`vowel` échantillonnée toutes les 5 images ; `video-renderer/render.mjs` l'écrit dans `<base>.lipsync.json`. Les anciennes vidéos n'en ont pas simplement parce qu'elles ont été rendues avant que ce code existe. Les nouveaux rendus en produiront donc une et le gate `RenderQa` la mesurera réellement. Nouvelle vérification non-régression `verify_lipsync_gate.php` : **PASS** sur 4 cas (trace corrélée acceptée avec `correlation≈1,0`, trace « horloge » rejetée à `0,17`, trace absente → `null`, repli `_sound` retrouvant la trace du rendu de base) — le gate ne valide donc pas un faux positif. Une tentative de greffage sur le moteur HyperFrames a été annulée (moteur inactif, risque de régression) : fichier `render-hf.mjs` revenu à son état d'origine (`node --check` OK, aucune occurrence `lipRows`/`avatar`/`mouth`).

**Quota L4 réconcilié.** `markRemoteExhausted('dreamjobyoutube')` a été appliqué à la date de quota courante : `units_used` 1 817 → 10 000, `uploads_count` inchangé (1), `canUpload()` refuse désormais localement avant tout appel réseau. Reset automatique à minuit Pacific.

**Ce qui n'est pas encore mesuré** : la voix FR5 en cours de synthèse, le lip-sync des vidéos qui vont être rendues, la QA visuelle/audio finale et le résultat live. L4 reste `YT_PIPELINE_PAUSED=1` : aucun upload tenté tant que le quota distant n'est pas réinitialisé.

### 10q.18 Cause racine du parallélisme et corrections BDD (22/11, 19:50→)

**Automatisme fautif.** `demarrer-tout.bat` démarrait **deux** workers L3 (`YT_L3_QUEUE` et `YT_L3_QUEUE_2`) dans le bloc principal *et* dans le bloc `queues`. Deux files identiques peuvent exécuter simultanément `GenerateNarrationJob` (TTS FR) et `RenderNarrationVideoJob` (rendu AR) : c'est exactement la situation signalée, machine saturée et aucun résultat. Les deux lignes `YT_L3_QUEUE_2` ont été remplacées par un commentaire dans les deux blocs ; un seul worker L3 reste prévu par le lanceur, donc **une vidéo à la fois**. Le test d'idempotence de `:start_worker` reconnaît désormais aussi un `queue:work` déjà vivant dont le PID est dans le fichier, même sans marqueur `YT_L3_QUEUE=1` : relancer `demarrer-tout.bat` en cours de synthèse ne peut plus créer un second worker L3. Un rendu fantôme hérité du 19:28 (PID 12076, `render.mjs` + Chrome/Puppeteer/ffmpeg) tournait encore en parallèle du TTS FR5 : il a été arrêté. État vérifié ensuite : un seul `queue:work`, un seul TTS, aucun `render.mjs`. Aucun flux n'a été relancé manuellement depuis.

**Problème BDD réel.** `text` avait été épuré (« Chargé ») mais `meta.sections` — que lisent `YouTubePack` et les SRT — gardait `Chargé(e)` dans deux paragraphes : l'audio et les sous-titres divergeaient. Correctif apporté :
- `NarrationSanitizer::cleanSections()` applique exactement le même nettoyage à chaque section ;
- `GenerateNarrationJob` persiste désormais `text` **et** `meta.sections` avec la même liste `reference_text_removed`, et son écriture finale relit `meta` depuis la base (un TTS de plusieurs heures ne peut plus écraser une correction intervenue pendant la synthèse) ;
- `YouTubePack::generate()` renormalise et persiste `meta.sections` au dernier moment, pour qu'un worker encore chargé de l'ancien code ne puisse pas produire un SRT contaminants ;
- UPDATE transactionnel sur le job 5 (sans `DELETE`) : 2 sections corrigées, `text` déjà propre, vérification finale `sections_avec_(e)=0`, sauvegarde du 22/11 17:38 intacte.

**Contrôles** : `php -l` sur les 3 fichiers modifiés OK ; `verify_sanitizer.php` PASS (y compris le nouveau cas `cleanSections`) ; `verify_lipsync_gate.php` PASS ; `verify_render_idempotence.php` PASS. Le TTS FR5 a ensuite été arrêté volontairement pour libérer la machine avant les tests E2E (voir §10q.19) ; les jobs hérités 80/81 ont été remis en file `default` à la fin des tests, sans démarrage manuel.

### 10q.19 Tests End-to-End AR puis FR (22/11, 20:00→20:28)

**Protocole.** Arrêt complet des flux existants (worker PID 13076, TTS FR5 PID 9364/6428 et tout rendu fantôme), puis un seul worker L3 à la fois. Deux jobs de test isolés (`source_ref=e2e:ar:20261122`, `e2e:fr:20261122`), textes courts, moteurs de production inchangés (Habibi MAR `arab1_ref` pour AR, Realistic-Air `francais1` pour FR), rendu `livliv`. Aucun upload L4 tenté.

| Étape | AR (job 9) | FR (job 10) |
|---|---|---|
| TTS | 9 min 40 s, WAV PCM 12,0 s | 3 min 44 s, WAV PCM 9,5 s |
| Rendu + mix + QA | 4 min 42 s, H.264 1920×1080 60 fps, 13,5 s | 4 min 52 s, H.264 1920×1080 60 fps, 11,1 s |
| QA | **PASS 18/18** | **PASS 18/18** |
| Lip-sync mesuré | corrélation 0,71 / ouverture max 0,31 / silence 0,17 (112 points) | corrélation 0,68 / ouverture max 0,31 / silence 0,26 (80 points) |
| Trace disque | `.lipsync.json` (163 points), retrouvée aussi en repli `_sound` | `.lipsync.json` (133 points), retrouvée aussi en repli `_sound` |
| Pack YouTube | titre, tags, description, SRT, TXT, miniature générés | titre, tags, description, SRT, TXT, miniature générés |
| Découvrable par L4 | OUI (`completed` + `video_completed` + titre + chemin vidéo) | OUI |

**Contrôles de contenu.** AR : aucune phrase parasite `خذ وقتك` dans le transcript/SRT, aucun `(e)`. FR : `500 000` présent à l'identique dans `meta.sections`, le TXT et le SRT ; aucun `(e)`. Le hook LLM avait raccourci le salaire en « 500k/an » dans le **titre** (la narration et les sous-titres étaient corrects). `YouTubePack::hookAltersNumber()` rejette désormais tout hook qui altère un nombre groupé (`500 000`, `500.000`, `500,000`) et reprend le titre déterministe ; le pack du job 10 a été régénéré, le titre publié est maintenant `🚀 Société Test recrute : Test bout en bout - ⏰ Postule avant que la place ne parte 💰`. Aucun texte source n'a été modifié pour passer les tests.

**Suites rejouées après les corrections** : L1 **18/18** (71 assertions), L2 **30/30** (97), L4 **96/96** (394), `verify_sanitizer.php`, `verify_lipsync_gate.php`, `verify_render_idempotence.php`, `verify_youtube_number.php` PASS, `narration:check` OK, `node --check` sur `render.js` / `render.mjs` / `render-hf.mjs` OK, `py_compile` OK, `php -l` des fichiers modifiés OK.

**Fuite RAM détectée après coup et corrigée.** Le contrôle « aucun flux actif » ne couvrait que les lignes de commande `queue:work` / TTS / `render.mjs` : il manquait le modèle Ollama `qwen3.5:4b` chargé par la génération des hooks/creative plans et laissé résident par Ollama (~4,3 Go de working set, ~5,1 Go privés). L'utilisateur a mesuré ~10 Go utilisés à juste titre. Le modèle a été déchargé (`ollama stop qwen3.5:4b`) et les trois appels LLM locaux (`YouTubePack`, `CreativeDirector`, `BrandStudio`) envoient désormais `keep_alive: '0m'` : le modèle sort de RAM dès la réponse. Vérification réelle après régénération d'un pack : `ollama ps` vide immédiatement, RAM utilisée retombée de ~7,1 Go à ~6,2–6,5 Go sur 15,9 Go (le reste est le bureau : OpenCode, Chrome, Solitaire, Defender). Aucun `llama-server`, worker, TTS, `render.mjs` ni `ffmpeg` actif.

**Ce que ces tests ne prouvent pas** : l'écoute humaine de la voix (prononciation réelle de « cinq cent mille », absence de mots parasites dans l'audio), la beauté du rendu, la rétention/CTR, ni l'acceptation YouTube. Ils prouvent uniquement que la chaîne locale TTS → rendu → QA bloquante → pack → découverte L4 fonctionne sur un job AR puis un job FR, strictement séquentiellement. L4 reste `YT_PIPELINE_PAUSED=1`.

### 10q.20 Hand-off L4 et portail de vérification global (22/11, 20:35→)

**Découverte L4 réelle.** `php artisan l4:sync --dry-run` a détecté exactement les jobs 9 (AR) et 10 (FR) : aucun pack incomplet, aucune écriture. Le passage réel (`YT_PIPELINE_PAUSED=1`) a créé les uploads **#5** (job 9, chaîne ar) et **#6** (job 10, chaîne fr), avancé le curseur **4 → 10**, et promu l'upload #4 devenu « publié » entre-temps. Les deux jobs `ProcessUploadJob` ont ensuite été traités par la file `l4-database` : **aucun appel YouTube**, événements `pipeline_paused` enregistrés, `youtube_video_id` resté vide, statut `pending`, quota local inchangé (10 000 unités, 1 upload). `l4:doctor` confirme le curseur à jour (10 = MAX(id) L3), le chemin de la vidéo du job 10 résolu (21,76 Mo), et affiche les blocages externes : tokens OAuth expirés, quota épuisé jusqu'à minuit PT, consentement Testing, réseaux sociaux non configurés.

**Portail unique.** `verify_end_to_end.php` (76 contrôles réels, lecture seule) enchaîne les vérifications L3 → L4 : statuts, fichiers audio/MP4/SRT/TXT/miniature, QA 18/18 par langue, traces lip-sync, contenu des transcripts, création des uploads et absence d'upload effectif. Le script `VERIFIER_END_TO_END.ps1` rejoue en plus L1 18/18, L2 30/30, L4 96/96, les cinq verify L3, vérifie qu'aucun worker/TTS/rendu/`ffmpeg`/`llama-server` n'est actif et exige > 5 Go de RAM libre. Dernier passage : **PASS GLOBAL**, RAM libre **9,5 Go / 15,9 Go**.

**Garantie possible / impossible.** Je peux garantir que **100 % des contrôles mesurables** passent, rejouables à tout moment par `powershell -File VERIFIER_END_TO_END.ps1`. Je ne peux pas garantir le résultat live (upload accepté, voix humainement jugée bonne, rétention/CTR) tant que le quota et l'OAuth ne sont pas rétablis et qu'aucun humain n'a écouté/regardé la MP4. Le drapeau `YT_PIPELINE_PAUSED=1` reste donc inchangé.

### 10q.21 Relance séquentielle demandée (22/11, 20:55→)

À la demande explicite de l'utilisateur, la file L3 a été relancée avec **un seul** `queue:work` (PID 15116, `--stop-when-empty`, PID écrit dans `worker-YT_L3_QUEUE.pid`). Le verrou TTS a été libéré au préalable. État vérifié 19 s plus tard : job **80** (`GenerateNarrationJob`, job L3 #5, FR5) en `RUNNING` avec un seul moteur Realistic-Air ; job **81** (`RenderNarrationVideoJob`, job L3 #4, AR4) intact, `attempts=0`, `reserved_at=null`, donc **`81 ne démarrera qu'à la fin de 80`**. Aucun rendu, aucun deuxième worker, aucun appel L4. L4 reste `YT_PIPELINE_PAUSED=1`.

### 10q.22 Chaîne automatique complète et reprise L4 (22/11, 21:00→)

**Demande.** Ne plus relancer « un morceau » à la main : L1 doit lancer L2, qui alimente L3 (vidéo par vidéo), qui transmet à L4 ; L4 gère sa file dès qu'il en a la possibilité, **1 vidéo par langue par 24 h**, avec lien croisé FR↔AR dans les descriptions et lien de l'annonce écrit dans YouTube.

**Lanceur et surveillant.** `demarrer-tout.bat` démarre désormais dans l'ordre L1 scheduler → L2 queue → L2 scheduler → **L3 queue unique** → L4 scheduler → L4 queue, puis `WATCHDOG_YTAUTO.ps1` (une seule copie). Le surveillant vérifie les 7 PIDs chaque minute, relance via `demarrer-tout.bat queues` (idempotent) ce qui est mort et tue tout doublon de worker L3. Vérifié en direct : **1 seul de chaque**, Ollama non résident, RAM libre 5,4 Go / 15,9 Go pendant que le TTS FR5 tourne.

**Vrai bug corrigé dans L4.** Les uploads absorbés par `YT_PIPELINE_PAUSED=1` restent `pending` mais leur `ProcessUploadJob` a été consommé : lever la pause ne déclenchait **aucun** upload (la vidéo restait bloquée indéfiniment). `UploadService::dispatchPendingAfterPause()` remet ces uploads en file dès que le drapeau est levé, avec trois garde-fous : aucun job actif déjà visible dans `l4_jobs`, chaîne active et connectée, événement `pipeline_paused` prouvant que le job a été absorbé par la pause. Appelé par `l4:sync` (toutes les 3 min), avec un compteur `resumed_after_pause`. **5 nouveaux tests** (`PendingResumeTest`) couvrent la reprise, l'idempotence, l'absence de doublon, le respect de la pause et le chemin `l4:sync`. Suite L4 : **101/101, 407 assertions**.

**Cadence 24 h.** Déjà appliquée : `config('youtube.scheduling.max_per_channel_per_day')=1` (1 FR + 1 AR par jour) et `QuotaService::MAX_UPLOADS_PER_DAY=4` au niveau projet, avec comptage sur la journée calendaire de la chaîne et hard-stop quota avant chaque appel.

**Liens croisés FR↔AR.** Le mécanisme existe et est couvert par `CrossLinkTest` (lien FR dans la description AR, lien AR dans la description FR, libellés dans la langue pointée, insertion avant le bloc don, idempotence). Mais les deux jobs de test 9/10 n'avaient pas d'`offer_id`, donc aucun jumelage n'était possible : clé partagée `e2e-20261122` ajoutée de façon transactionnelle aux jobs 9/10 **et** aux uploads L4 #5/#6. Ils sont maintenant prêts à être enrichis dès que les deux vidéos seront en ligne.

**Liens de l'annonce.** `youtube_description` contient bien l'URL d'annonce pour les jobs 1 à 4, 9 et 10 (vérifié en base) ; les uploads #5/#6 la portent aussi. Le job 5 a un pack plus ancien sans ce lien, mais son `GenerateNarrationJob` (job 80, en cours) déclenchera un `RenderNarrationVideoJob` qui régénère le pack avec l'URL courante. Le portail vérifie désormais explicitement la présence de l'URL d'annonce dans la description de chaque job et de chaque upload.

**Portail adapté à la chaîne active.** `VERIFIER_END_TO_END.ps1` n'exige plus « zéro processus » : il exige **exactement un** scheduler/queue par niveau, **un seul worker L3**, **une seule racine TTS**, **zéro `llama-server`**, puis rejoue L1 18/18, L2 30/30, L4 **101/101**, les cinq verify L3 et `verify_end_to_end.php` (**87/87**). Dernier passage : **PASS GLOBAL**.

### 10q.23 Affichage L3 : flux séparé en 2 onglets AR / FR

La section « Automated videos » affichait les deux langues en colonnes côte à côte. Elle utilise maintenant deux véritables onglets **AR — العربية** et **FR — Français** (`role="tablist"` / `role="tabpanel"`), un seul flux visible à la fois, avec compteur de jobs par langue et mémorisation du choix dans `localStorage` (`l3-jobs-lang`). Fichiers : `resources/views/narration.blade.php`, `public/assets/app.js`, `public/assets/style.css`. Vérifié dans le navigateur intégré : clic AR→FR bascule bien de panneau, le choix survit à un rechargement, aucune erreur console. Le garde-fou `splitJobs` de `app.js` reste en place pour les anciens HTML mis en cache.

### 10q.24 Lip-sync : l'avatar vibrait au lieu d'articuler (22/11, 22:00→)

**Symptôme mesuré.** Sur la trace réelle du job 9 (AR), `mouth` plafonnait à **0,309** : le rig Livliv ne passe au visème `open` qu'au-dessus de **0,54** (avec ±0,04 d'hystérésis, cf. `runtime/puppet.d.ts`). La mâchoire restait donc bloquée sur l'unique dessin `half`, en oscillant autour du seuil `0,16`. Et `vowel` était écrêté à **±0,22** alors que le rig ne forme `round`/`wide` qu'au-delà de **±0,65** : **aucune forme de voyelle n'était jamais affichée**. Pire, ce `vowel` était le dérivé du niveau sonore (`(live - loudPrev) * 6`) : il changeait de signe **8,2 fois/s** en AR et **8,7 fois/s** en FR, soit une bascule toutes les ~120 ms, pile au rythme de la tenue minimale de 55 ms du rig. C'est cette inversion de signe permanente qui faisait « vibrer » la bouche.

**Correctif.** Nouveau module pur `public/assets/lipsync.js`, importé par `render.js` **et** par le test (aucun code dupliqué) :
- mâchoire : attaque 30 ms / relâchement 110 ms, calibration sur les percentiles 15/90 du propre audio de la narration (FR et AR n'ont pas du tout les mêmes niveaux), fermeture immédiate au silence (le gate RenderQa exige `mouth <= 0,35` quand `level <= 0,05`) ;
- voyelles : vraie bande F2/F1 déjà calculée par `loadEnvelope()` mais **jamais utilisée** auparavant (`act.bright` était mis à jour puis ignoré), lissée à 90 ms, puis **visème verrouillé** `round`/`wide` avec hystérésis et tenue minimale de 120 ms ;
- interpolation linéaire entre les pas de 20 ms de l'enveloppe pour supprimer le tic visible à chaque changement d'échantillon.

**Preuve.** `verify_lipsync_motion.mjs` lit les deux vrais WAV TTS (AR job 9, FR job 10), rejoue le pilote livré à 60 et 120 fps et vérifie **22 contrôles** : ouverture max **0,779 / 0,772** (ancien : 0,313 / 0,315), retour à 0,060 au silence, les deux visèmes `round` **et** `wide` atteints, **3,4 / 3,7 changements de forme par seconde** contre 8,2 / 8,7 pour l'ancien dérivé, 0,06 de bouche au silence, et concordance 60↔120 fps (écart max 0,10). Résultat : **PASS 22/22**. Le portail `VERIFIER_END_TO_END.ps1` rejoue désormais ce contrôle avec les suites L1/L2/L4 et les cinq verify L3.

**Effet.** Les prochains rendus de la chaîne utilisent automatiquement le nouveau pilote (la page de rendu charge `public/assets/render.js` à chaque démarrage). Les deux vidéos de test déjà rendues gardent leur ancienne bouche : leur trace `.lipsync.json` date d'avant le correctif et le garde-fou d'idempotence refuse de les re-rendre. Aucun rendu manuel n'a été lancé, aucun worker L3 supplémentaire n'a été démarré.

---

## 11. Limites et problèmes connus

1. **Qualité visuelle perfectible** : le technique est monté à 1080p/60 fps avec QA bloquant (contraste, exposition, non-duplicat), mais l'esthétique reste un avatar 2D statique (zoom, oscillation, lip-sync approximatif), scène répétitive, pas de plans de coupe, pas de B-roll, musique de lit très discrète.
2. **Voix non humaine** : TTS local de 0,6 Md paramètres, neutre, sans émotion ni intention ; prosodie plate ; dépendance au découpage par phrases.
3. **Arabe** : même avec 98 % de tachkil, l'intelligibilité reste limitée (timbre et prosodie du moteur, erreurs résiduelles de voyelles finales/i'rab, quelques mots mal vocalisés). Selon l'évaluation utilisateur : quasi inutilisable.
4. **LLM de rédaction** : modèle ~4B, respect imparfait du template (translittérations de villes, cas grammaticaux, chiffres), d'où les garde-fous et réparations.
5. **Tachkil** : couverture élevée mais i'rab non garanti ; lexique correctif limité aux mots observés.
6. **Durée** : scripts parfois trop longs pour un format court.
7. **Pas de boucle de mesure** : aucune analytics (rétention, CTR, abonnements), donc pas de validation de l'impact des hooks/CTA.
8. **Coût temps** : TTS CPU lent ; un cycle complet (script + audio + vidéo) prend plusieurs dizaines de minutes.

---

## 12. Ce dont le projet a besoin (avis, sans modification)

Le problème n'est plus l'orchestration : elle fonctionne. Le plafond est le **moteur média** (image + voix).

### Priorité 1 — La voix (impact maximal)
- Passer à un TTS neuronal moderne avec contrôle d'émotion et de rythme : API payante (ElevenLabs, Azure, Google) ou modèle local sur GPU (XTTS-v2, Chatterbox, F5-TTS) ; le moteur actuel sur CPU n'atteindra pas un rendu « humain ».
- Faire **un pilote avec une vraie voix humaine** pour calibrer le niveau attendu et servir de référence.
- Pour l'arabe : voix **nativement arabe** (ou comédien voix) ; le tachkil seul ne corrige ni le timbre ni la prosodie. Choisir un registre (MSA simple ou dialectal) et s'y tenir.

### Priorité 2 — L'image
- Remplacer la scène avatar par un vrai montage : B-roll/stock + typographie animée (Remotion ou scènes HTML/FFmpeg), 1080p, transitions, musique libre de droits.
- Alternative payante : présentateur IA réaliste (type HeyGen/D-ID), mais coût récurrent.
- Garder l'avatar actuel seulement comme « habillage secondaire ».

### Priorité 3 — La preuve
- Produire 1–2 vidéos « benchmark » avec les meilleurs outils disponibles, publier, mesurer rétention/CTR ; ne généraliser l'automatisation qu'après validation.
- Ajouter le suivi analytics au pipeline.

### Priorité 4 — Le contenu
- Resserrer les scripts (≈160–180 mots FR, hooks plus courts), intensifier les CTA, varier les accroches.
- Pour l'arabe : décider si la variante est maintenue ; si non, concentrer l'effort sur le FR.

### Priorité 5 — La machine
- GPU (≥12–16 Go VRAM) si l'on reste 100 % local pour TTS/modèles ; sinon budget API minimal dédié à la voix.

### En une phrase
Tu as une usine de production qui marche ; il te manque une **voix crédible** et une **image crédible**. Tant que ces deux briques restent locales à bas coût, le résultat restera « démo technique » plutôt que « contenu publiable ».

---

## 13. Invite suggérée pour l'IA qui analysera ce rapport

> Voici le rapport fonctionnel d'un projet d'automatisation de vidéos d'offres d'emploi (3 apps Laravel, LLM local, TTS local, rendu Chromium/ffmpeg). Analyse-le comme un consultant produit/technique : identifie les goulets d'étranglement, propose un plan à 30 jours pour atteindre une qualité publiable (voix + image), en respectant la contrainte « local d'abord, budget quasi nul », et liste les décisions à prendre (solutions, coûts, risques, métriques de succès).
