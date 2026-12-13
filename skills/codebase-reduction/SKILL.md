---
name: codebase-reduction
description: Chantier de réduction de codebase de William (WillIsback) — contenir l'inflation du code produit par les agents en mesurant les lignes par zone, en cherchant le code mort, deprecated ou appelé seulement par les tests (index CodeGraph, knip, compilateur Rust, recherche textuelle), en triant les faux positifs, puis en proposant et en livrant des user stories chiffrées à comportement inchangé. Mode dry (rapport et brouillons d'issues, aucun code touché) ou mode réel (sous-branche du lot). À utiliser pour la tâche de ménage d'un lot minor ou major (§4 ter de semver-batch-workflow), pour un scan de code mort ou deprecated, ou quand on demande de réduire, alléger ou compacter une codebase.
---

# Réduction de codebase

Méthode de William Derue (GitHub : WillIsback) pour garder une codebase claire et compacte
alors que le développement agentique ajoute du code à chaque lot. Elle se branche sur
`semver-batch-workflow` (§4 ter : un ménage avant chaque minor ou major) et livre par lots.
Indépendante du projet ; les outils ci-dessous couvrent TypeScript/JavaScript et Rust, à
remplacer par leurs équivalents pour un autre langage (ex. `vulture` en Python).

Deux modes :

- **dry** : étapes 0 à 5. Rapport et brouillons d'issues, aucun fichier modifié, rien de poussé.
- **réel** : étapes 0 à 7, dans le lot en cours.

## Outils

| Besoin | Outil |
|---|---|
| Lignes par zone, gros fichiers | `scripts/reduction.py mesurer <dépôt> [--seuil 500]` |
| Symboles sans appelant | CodeGraph (`npm i -g @colbymchenry/codegraph`, `codegraph init`), puis `scripts/reduction.py candidats <dépôt> [--json f]` |
| TypeScript : fichiers, exports, dépendances inutilisés | `npx knip` |
| Rust : code mort privé | avertissements `dead_code` de `cargo check` ; dépendances : `cargo machete` ou `cargo udeps` |
| Deprecated | `git grep -n -E '@deprecated|#\[deprecated|#\[allow\(dead_code\)\]'` |

CodeGraph n'a pas de commande « code mort » : le script lit sa base SQLite en lecture seule.
L'index `.codegraph/` reste local (il s'ignore lui-même) ; le supprimer après un scan ponctuel.

## 0. Ne pas refaire ce qui est fait

- Lire les issues de ménage ouvertes et récentes, et leurs sections « Écarté » ou « Laissé à
  la décision du propriétaire » : ne rien reproposer de ce qui y figure sans fait nouveau.
- Scanner la **branche de lot la plus avancée** (ex. `feat/X.Y.0`), pas `main` : les lots en
  cours ont souvent déjà retiré une partie des candidats.

## 1. Mesurer

`reduction.py mesurer` : lignes non vides, production et tests séparés (les tests Rust
inline après `#[cfg(test)]` comptent en tests, sinon un fichier Rust paraît deux fois plus
gros), dix zones les plus lourdes, fichiers de production au-delà du seuil (500 par défaut).
Comparer au total noté dans la PR du lot précédent.

## 2. Lister les candidats

`codegraph init` (ou `codegraph sync`), puis `reduction.py candidats`. Verdicts :

- `mort_probable` : aucun appelant dans l'index et le nom n'apparaît qu'une fois dans le dépôt ;
- `tests_seulement` : appelé uniquement depuis des tests ;
- `a_verifier` : aucun appelant dans l'index mais le nom apparaît ailleurs.

## 3. Croiser

knip pour TypeScript, `cargo check` pour Rust, recherche des marqueurs deprecated. Un
candidat confirmé par deux sources est solide ; un candidat d'une seule source se vérifie à
la main (`codegraph callers <nom>`, `git grep -w`).

## 4. Trier

Chaque candidat reçoit un verdict final avec sa preuve : *mort confirmé*, *tests seulement*,
*export inutile* (retirer le mot `export`), *faux positif* ou *à décider* (choix produit,
ex. un script ponctuel dont le résultat est archivé).

Faux positifs connus, à écarter d'office :

- constructeurs, implémentations de traits Rust (`eq`, `deref`, `write_*`) ;
- méthodes appelées via une interface ou un type de dépendances (l'index ne suit pas l'appel jusqu'à l'implémentation) ;
- méthodes d'objets littéraux appelées dynamiquement ;
- fonctions enregistrées par une macro ou un décorateur (commandes, routes, handlers) ;
- constantes de haut niveau d'un script, employées hors fonction ;
- points d'entrée de framework appelés par convention de nom, et déclarations globales de types ;
- pour knip : outils lancés par un wrapper plutôt que par un script de `package.json`, et
  sous-projets qui ont leur propre `package.json`. Les déclarer dans `knip.json` plutôt que de les retrier.

Les types exportés inutilisés se gardent en général : ils documentent les signatures exportées.

## 5. Proposer (fin du mode dry)

Un rapport court : tableau des zones (étape 1), tableau des candidats retenus (candidat,
lignes, verdict, preuve), liste de ce qui est écarté et pourquoi. Puis une user story par
zone, avec :

- l'impact semver (`refactor` : aucun seul), l'epic du lot ;
- la règle **comportement inchangé** : les tests existants restent verts, sans retirer de test ;
- un **objectif chiffré** de lignes retirées ;
- une story de **compaction** séparée par fichier au-delà du seuil (découper ne réduit pas :
  viser la suppression de doublons et d'abstractions inutiles).

Retirer un symbole public d'une bibliothèque publiée change son API : la story porte alors le
bump correspondant (minor en 0.x, sinon major).

## 6. Réduire (mode réel)

Une sous-branche du lot par story (`<type>/<version>-<tâche>`), puis les vérifications du
dépôt (formatage, lint, typage, tests complets une fois avant le commit). Construire d'abord
ce dont les tests ont besoin (binaire, données ou service lancés par les tests),
sinon des échecs sans rapport masquent le résultat. Mettre à jour la documentation qui cite
le code retiré.

## 7. Noter (mode réel)

Dans la PR : total avant → après (`reduction.py mesurer`), tests passés, ce qui est écarté.
Le nouveau total sert de point de comparaison au lot suivant ; régénérer la carte du code
quand le dépôt en publie une (§4 ter de `semver-batch-workflow`).
