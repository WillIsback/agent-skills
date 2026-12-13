---
name: codebase-upgrade-sync
description: Synchronisation d'upgrades entre deux codebases proches (méthode de William, WillIsback) : veille croisée qui ne scanne ni ne compare jamais tout. Init (ou reset) avec l'utilisateur : il décrit en langage naturel les briques à synchroniser, l'agent les reformule et enquête de façon ciblée par chemins et mots-clés ; sinon un scan global borné propose des briques candidates. Puis surveillance silencieuse du seul périmètre retenu : diffs backend depuis le dernier passage, captures et comparaison visuelle des écrans équivalents côté frontend, CI qualité et sécurité alignée sur la meilleure des deux, problèmes ouverts communs. Seules les suggestions sont publiées (correctif à porter, divergence, problème commun), datées, numérotées et versionnées dans un registre en artefact lisible par les deux projets. À utiliser pour « init », « reset », un passage de veille, ou quand on demande ce que l'une des deux codebases devrait reprendre de l'autre.
---

# Synchronisation d'upgrades entre deux codebases

Méthode de William Derue (GitHub : WillIsback) pour que deux codebases proches profitent
l'une de l'autre : un correctif, une montée de dépendance ou une amélioration d'écran faite
d'un côté est repérée et proposée de l'autre. On appelle les dépôts **A** et **B**.

Principe : **ne jamais tout scanner ni tout comparer**. Seul le périmètre choisi à l'init
est lu ; la surveillance ne dit rien ; seules les suggestions sortent, dans le registre.

## Vocabulaire et fichiers

- **Brique** : une fonction commune aux deux codebases (ex. « client HTTP de l'API »,
  « écran de réglages »). Elle a un nom, un type (`backend`, `frontend` ou `outillage`),
  des chemins et des mots-clés **dans chaque dépôt**, et pour le frontend la liste des
  écrans équivalents. Une brique `outillage` (CI, contrôle qualité, sécurité, dépendances)
  vise l'**harmonisation** : même pile et mêmes contrôles des deux côtés, au niveau du
  meilleur des deux.
- **Divergence structurelle** : une même brique résolue autrement de chaque côté (autre
  langage, autre couche, autre bibliothèque). Statut : `à étudier`, `assumée` (motif), ou
  `convergence` (n° de la suggestion qui la porte).
- **Périmètre** : la liste des briques et des divergences, dans `perimetre.yml` (gabarit
  `assets/perimetre.yml`), avec les **curseurs** : dernier commit vu dans A et dans B.
- **Registre** : les suggestions et les problèmes communs, publiés en artefact (page,
  document partagé ou fichier d'un dépôt tiers) que les deux projets peuvent lire.

`perimetre.yml` et la source du registre vivent ensemble, hors des deux dépôts surveillés
(fichiers d'un projet commun ou dépôt tiers), pour qu'aucun des deux n'en soit propriétaire.

## 1. Init (ou reset)

Déclenché par « init », « reset » ou l'absence de `perimetre.yml`. Reset repart de zéro sur
le périmètre et les curseurs, mais **garde le registre** (son historique fait foi).

1. **Cadre** : URL et branche suivie de A et de B, lieu du registre, déclencheur des
   passages (recommandé : chaque release de A ou de B ; sinon un rythme fixe). Demander,
   ne pas deviner.
2. **Question clé** : « Sais-tu déjà quelles briques tu veux synchroniser ? »
   - **Oui** : l'utilisateur les décrit avec ses mots. L'agent **reformule** chaque brique
     (nom, type, ce qu'elle fait), puis **enquête de façon ciblée** : `git ls-files` et
     `git grep -l -i` des mots-clés donnés, lecture des seuls fichiers trouvés, dans A puis
     dans B. Il propose pour chaque brique les chemins et mots-clés de chaque côté, avec ce
     qu'il a trouvé (« client HTTP : `src/api/` dans A, `app/net/client.ts` dans B »), et
     signale une brique introuvable d'un côté au lieu de l'inventer. Une brique résolue
     autrement de chaque côté est notée en divergence structurelle `à étudier`.
   - **Non** : **scan global borné**, sans lire le code : arborescence sur deux ou trois
     niveaux, manifestes (dépendances communes et leurs versions), noms de modules, routes,
     écrans et fichiers de configuration. En sortir au plus une dizaine de briques
     candidates classées par recouvrement, et laisser l'utilisateur choisir.
3. **Frontend** : pour chaque brique d'écran, lister les écrans équivalents (route ou
   chemin de navigation, état de départ, taille de fenêtre) et comment lancer chaque
   application pour la capture.
4. **Validation** : montrer le périmètre en tableau (brique · type · A · B · mots-clés) ;
   l'utilisateur corrige ; écrire `perimetre.yml` avec les curseurs au commit de tête de
   chaque branche suivie. Pas de suggestion à l'init, sauf pour une brique `outillage` :
   le tableau des écarts (contrôle · A · B · état de l'art) devient les premières
   suggestions, car l'écart initial est justement ce qu'il faut combler.

## 2. Surveillance (silencieuse)

À chaque passage, sur le seul périmètre :

1. **Filtre** : `git fetch --tags`. Déclenché par une release, comparer son tag au tag
   précédent : `git diff -M --name-status <tag-1>..<tag>`, croisé avec les chemins du
   périmètre. Aucun fichier du périmètre touché : avancer le curseur, rien d'autre. Sinon,
   l'enquête porte sur les seuls fichiers du périmètre modifiés dans la release, plus
   `git log -i --grep=<mot-clé> <tag-1>..<tag>` (commits qui en parlent ailleurs). En
   rythme fixe, même chose entre le curseur et la tête de branche. Un fichier du périmètre
   renommé ou déplacé : corriger son chemin dans `perimetre.yml` si le renommage est sans
   ambiguïté, sinon le signaler dans le registre (« périmètre à revoir »). Si une brique a bougé de plus de quelques centaines de lignes,
   lire les messages et les fichiers touchés avant le diff complet.
2. **Backend** : pour chaque changement, regarder si l'autre dépôt a le même code, le même
   défaut ou déjà le correctif (lecture des seuls chemins de la brique de l'autre côté).
3. **Frontend** : seulement si une brique d'écran a changé, capturer les écrans équivalents
   des deux applications dans le même état et à la même taille, les comparer côte à côte
   et décrire l'écart (libellé, état vide, erreur, accessibilité, mise en page).
4. **Outillage** : si un dépôt ajoute ou durcit un contrôle, suggérer le même à l'autre.
   Une fois par mois au plus, vérifier sur le web que les deux restent à l'état de l'art
   (nouvel outil, outil abandonné, nouvelle règle de la plateforme d'hébergement).
5. **Divergence structurelle** : une brique `à étudier` qui bouge déclenche l'étude
   comparative (§ 3 bis) ; une divergence `assumée` n'est réétudiée que sur fait nouveau
   (ex. le besoin applicatif qui la justifiait change).
6. **Problèmes communs** : issues ouvertes des deux dépôts filtrées par les mots-clés du
   périmètre ; un même symptôme des deux côtés devient une entrée du registre.
7. Avancer les curseurs.

**Silence** : aucun message, commentaire, issue ni PR dans A ou B, aucun compte rendu du
passage. Un passage sans suggestion ne laisse que des curseurs avancés.

## 3. Suggestion

Une suggestion n'est écrite que si elle est **concrète et vérifiée** : le changement existe
d'un côté, l'autre ne l'a pas (vérifié dans son code), et il s'y applique. Pas de « à
surveiller », pas de doublon : une suggestion écartée ne revient qu'avec un fait nouveau.

| Champ | Contenu |
|---|---|
| N° et date | `S-012`, date du passage |
| Brique · sens | `client HTTP` · A → B, B → A, ou commun |
| Nature | correctif à porter · montée de version · divergence de contrat · problème commun · écart d'écran · contrôle manquant · étude comparative |
| Constat | ce qui a changé, avec liens (commits, PR, issues, captures) |
| Piste | ce qu'il faudrait faire dans le dépôt cible, fichiers visés, effort (S/M/L) |
| Statut | nouvelle · retenue · écartée (motif) · faite (lien) |

Un statut passe à « faite » quand le passage suivant voit le correctif dans le dépôt cible.

## 3 bis. Étude comparative

Pour une divergence structurelle, avant toute suggestion de portage :

- les deux solutions en une phrase chacune, avec leurs chemins ;
- pour et contre de chacune : sécurité, fiabilité, performances, maintenance, taille du
  code, et surtout le **besoin applicatif** qui a pu motiver le choix ;
- conclusion, l'une des deux : **convergence** (sens, comment, étapes, effort ; elle
  devient une ou plusieurs suggestions) ou **écart assumé** (motif en une phrase, reporté
  dans `perimetre.yml`). Même assumé, un correctif du comportement commun (codes
  d'erreur, messages, délais) reste portable et se suggère normalement.

L'étude est publiée dans le registre (nature « étude comparative ») ; le propriétaire
tranche, l'agent reporte sa décision dans le statut de la divergence.

## 4. Registre versionné

- **Version du registre** à chaque publication : minor pour de nouvelles suggestions,
  patch pour un changement de statut. Date de publication en tête.
- En tête : suggestions ouvertes par brique et par sens ; puis la table complète ; puis le
  registre des problèmes communs ; en bas, le journal des versions (version · date · ce qui
  a changé).
- Publier au même endroit à chaque version (même lien pour les deux projets) et garder la
  source à côté de `perimetre.yml`. Les statuts décidés par les équipes y sont reportés.

## Règles

- Lecture seule sur A et B : le skill propose, chaque projet décide et porte dans son
  propre workflow (ex. une issue par suggestion retenue, via `semver-batch-workflow`).
- Hors périmètre, rien n'est lu ; une brique qui manque se demande par un « init » ou un
  ajout explicite de l'utilisateur, pas par un élargissement silencieux.
- Données réelles d'utilisateurs exclues des captures et du registre.
