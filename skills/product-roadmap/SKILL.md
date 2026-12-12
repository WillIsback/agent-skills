---
name: product-roadmap
description: Méthode de William (WillIsback) pour bâtir la roadmap annuelle d'un produit pilotée par sa valeur, pas par une liste de fonctions — état des lieux depuis les dépôts (issues, PR, releases, docs, mémoire du projet), une métrique de valeur unique comparée à des témoins et des objectifs chiffrés à valider, cinq thèmes, un volet de valeur détaillé par composant (application et moteur), les epics du propriétaire, une cadence de release de 5 à 10 jours avec maîtrise de la taille du code (CodeGraph, budget de lignes), un plan de versions patch / minor / major daté avec jalons à critères, les questions au propriétaire avant de figer, et en livrable principal une timeline interactive (une ligne par thème, piste des releases par type de version, filtres, détail au clic). À utiliser pour définir, reprendre ou réviser une roadmap trimestrielle ou annuelle. Se combine avec beta-metrics (la métrique), semver-batch-workflow (les lots) et agent-team.
---

# Roadmap produit pilotée par la valeur

Méthode de William Derue (GitHub : WillIsback) pour fabriquer la roadmap annuelle d'un
produit. Référence d'implémentation : la roadmap 2027 de **Grammaria**, dont la timeline
est le gabarit `assets/timeline.html` (données d'exemple incluses).

Deux livrables, dans cet ordre d'importance :

1. **La timeline interactive** : la roadmap se lit d'un coup d'œil. C'est elle que le
   propriétaire regarde ; un document long est jugé « trop chiant à lire ».
2. **Le document de référence** : le détail (constats, objectifs, leviers, epics,
   questions), pour qui veut creuser. Il nourrit la timeline, il ne la remplace pas.

Rien n'est figé avant les réponses du propriétaire (§9).

## 1. État des lieux

Partir de l'existant, jamais d'une page blanche. Lire, dans chaque dépôt du produit :

- releases et tags (date, cadence réelle, dernière version), `CHANGELOG` ou page Versions ;
- PR ouvertes, epics et issues ouvertes, milestones (souvent absents : le noter) ;
- la documentation publique : limites connues, page de bêta, démarche du produit ;
- les décisions laissées au propriétaire dans les PR de ménage ;
- la mémoire du projet et les livrables précédents (deck, notes).

En sortir : un tableau des releases passées (date · version · ce qui a changé), la liste
de ce qui est en cours, et les limites publiées. Chaque chiffre est vérifié dans le dépôt.

## 2. Boussole : une seule métrique de valeur

La roadmap sert la promesse du produit, mesurée par **un comportement observable**, pas
par de l'usage ni des traces techniques (pour la trouver : skill `beta-metrics`).

- Mesure avant / après l'intervention, rapportée à un volume (ex. fautes pour 1 000 mots).
- Toujours comparée à des **témoins** (éléments non encore travaillés chez la même
  personne, idéalement tirés au sort) : sans témoin, une baisse ne prouve rien.
- Un tableau d'objectifs : objectif · mesure · cible proposée · échéance. Les cibles sont
  des **propositions à valider**, à confirmer après le premier bilan.
- Les contraintes non négociables du produit (ex. « aucune étape imposée avant Copier »)
  sont écrites comme contraintes, pas comme objectifs.

## 3. Thèmes

Cinq thèmes au plus, chacun avec son « pourquoi » et son contenu envisagé. Les premiers
portent la boussole (prouver l'effet, étendre la valeur) ; les suivants la rendent
possible ou l'élargissent (distribution, fiabilité et version 1.0, outillage et hygiène).
Une ligne « Hors roadmap » dit ce qu'on ne fera pas, et pourquoi.

## 4. Volet de valeur, composant par composant

Une section complète sur ce qui crée la valeur (pour Grammaria : le volet pédagogique) :

- **Ce qui est en place** : mécanique · principe · pour quelles règles ou quels cas.
- **Leviers dans l'application** : levier · ce qui change pour l'utilisateur · comment on
  juge qu'il marche · trimestre.
- **Leviers dans le composant technique** (moteur, API, modèle) : ce qu'il fournit · ce que
  l'application en tire · trimestre. Chercher le levier qui débloque les autres (pour
  Grammaria : que le moteur repère les emplois corrects, pas seulement les fautes).
- **Pistes sans engagement**.
- **Règle de décision** : un levier n'est gardé que s'il fait mieux que les témoins.

## 5. Epics du propriétaire

Le propriétaire ajoute ses epics (distribution, déploiement en entreprise, intégrations).
Pour chacun : ce que l'utilisateur obtient · points à traiter (techniques, sécurité, vie
privée, documentation) · mesure de réussite · trimestre. Si sa liste semble incomplète
(puce vide), le dire et lui demander la suite.

## 6. Cadence et hygiène du code

- **Une release au moins tous les 5 à 10 jours** : lots d'une à trois issues ; si rien
  n'est prêt au 10e jour, publier un correctif ou un lot de ménage. Les gates de CI ne
  bougent pas (`semver-batch-workflow`).
- **Code sans appel** : passe CodeGraph à chaque lot (symboles sans appelant), complétée
  par `knip` ou `cargo machete` ; tout élément listé est retiré ou justifié dans la PR. Un
  code déprécié porte sa version de retrait.
- **Taille du code** : le développement par agents produit trop. Tableau par zone (lignes
  actuelles · cible de fin d'année), données métier comptées à part, tests sans plafond.
  Chaque PR affiche l'écart par zone ; un lot sur quatre est un lot de ménage ; fichiers
  sous la limite du projet ; l'agent relit son diff pour le raccourcir avant la revue.

## 7. Plan de versions et jalons

- Lister **chaque release de l'année** : date · version · thème · ce qu'elle livre. Ordre
  semver respecté ; une seule major prévue en général (la 1.0, derrière son jalon).
- **Vérifier la cadence par un script** avant de publier : aucun écart hors de 5 à 10 jours,
  y compris depuis la fin de l'année précédente et jusqu'à la fin de l'année.
- **Chantiers** : thème · nom · début · fin · version qui le livre (ou aucune, s'il court
  sans release propre, comme une bêta ou une règle d'hygiène permanente).
- **Jalons** de fin de trimestre, chacun avec un critère vérifiable (ex. « écart d'au moins
  30 points avec les témoins ») et ce qui se passe s'il n'est pas atteint.

## 8. La timeline interactive

Partir de `assets/timeline.html` et remplacer ses données (tableaux `TH`, `R`, `C`, `G`,
`Q`, commentés en tête du script) ainsi que le titre et le chapeau.

- **Titre = le constat** (« 2027 : 40 releases, une tous les 5 à 10 jours, et la 1.0 en
  septembre »), chiffres clés dessous (releases, minor, patch, major, écart maximal).
- **Une ligne par thème**, couleur propre ; chaque chantier est un trait sous son nom, qui
  finit sur la release qui le livre, version accolée au nom ; pointillés si pas de release.
  Les libellés ne sont jamais tronqués : les chantiers se répartissent sur plusieurs
  sous-lignes selon la largeur de leur libellé.
- **Piste des releases** : point = patch, cercle = minor, losange = major.
- **Trimestres** en bandes alternées, **jalons** en losanges noirs avec ligne pointillée.
- **Interactions** : filtres par thème et par type de version, survol = résumé, clic sur
  release, chantier ou jalon = panneau de détail (date, écart avec la précédente,
  chantiers livrés).
- Lisible en clair et en sombre, défilement horizontal propre sur téléphone.
- Vérifier le rendu (capture large, sombre, étroite) avant de publier ; publier en
  artefact et donner le lien. Garder une copie de la source dans les fichiers du projet.

## 9. Questions avant de figer

- Une **carte de décision** pour le seul arbitrage qui change le cap (ex. « quel axe au
  premier trimestre ? »), avec une option recommandée.
- Les autres questions en liste à cocher dans le document : temps disponible, échéances
  externes, nombre de testeurs, points d'entrée prioritaires, date et condition de la 1.0,
  réalisme des cibles, modèle économique.
- Chaque réponse est reportée dans le document, la timeline et la mémoire du projet.

## Livrables

- Timeline interactive publiée (artefact) et sa source.
- Document de référence (constat, boussole, thèmes, volet de valeur, epics, cadence et
  hygiène, trimestres, hors roadmap, questions).
- Décisions du propriétaire consignées dans la mémoire du projet.
- Ensuite, les lots se livrent avec `semver-batch-workflow`.
