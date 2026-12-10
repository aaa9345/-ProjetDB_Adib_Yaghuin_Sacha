# Projet Base de Données – Plateforme de programmation compétitive

**Module :** XTI107 – Bases de données 1 : Concepts de base
**Groupe :** Adib Mozumder· Yaghuin Monga · Sacha Bergé
**Sujet choisi :** Sujet n°2 – Programmation compétitive
**Outil de modélisation :** Looping

---

## Sommaire

1. [Présentation du sujet](#1-présentation-du-sujet)
2. [MCD](#2-mcd)
3. [Dictionnaire des entités](#3-dictionnaire-des-entités)
4. [Choix de modélisation](#4-choix-de-modélisation)
5. [Respect de la 3FN](#5-respect-de-la-3fn)
6. [Règles de gestion non exprimables dans le MCD](#6-règles-de-gestion-non-exprimables-dans-le-mcd)

---

## 1. Présentation du sujet

Un département informatique souhaite organiser des concours internes de programmation compétitive. Des équipes de candidats résolvent des problèmes algorithmiques en soumettant des programmes. Un juge automatique les exécute sur des jeux de tests et rend un verdict. Le classement dépend du nombre de problèmes résolus, puis de la pénalité de temps.

La base de données doit gérer les utilisateurs (candidats et organisateurs), les équipes, les concours, les problèmes et leurs jeux de tests, les langages acceptés et les soumissions.

---

## 2. MCD

![MCD](mcd.png.png)

---

## 3. Dictionnaire des entités

| Entité | Identifiant | Attributs principaux |
|---|---|---|
| **Utilisateur** | `u_email` | pseudo (unique), empreinte du mot de passe, statut (candidat / organisateur), date d'inscription, établissement (facultatif), date d'arrivée dans l'équipe (facultative) |
| **Équipe** | `e_nom` | — |
| **Concours** | `c_id` | nom, description, date de début, heure de début, durée (minutes) |
| **Problème** | `p_id` | lettre, titre, énoncé, limite de temps (s), limite mémoire (Mo) |
| **Thématique** | `t_type` | — |
| **Jeu de test** | `j_id` | entrée, sortie attendue, visible par les candidats (booléen) |
| **Langage** | `l_nom` | version du compilateur / interpréteur |
| **Soumission** | `s_id` | date, heure, code source, verdict global |

---

## 4. Choix de modélisation

### 4.1 Rôle de l'utilisateur : un attribut plutôt qu'une spécialisation

Candidats et organisateurs ont exactement les mêmes informations (pseudo, e-mail, mot de passe, date d'inscription, établissement). Les séparer en deux entités dupliquerait toutes ces propriétés. Une spécialisation (héritage) alourdirait le modèle sans rien apporter. Un attribut `u_statut` à valeur unique garantit en plus qu'un utilisateur n'a **qu'un seul rôle**, comme le demande l'énoncé.

En contrepartie, la règle « seul un organisateur peut créer un concours ou rédiger un problème » n'est pas visible dans le MCD. Elle sera assurée par une contrainte en partie 2 (voir §6).

### 4.2 Appartenance à une équipe : une association fonctionnelle, la date dans Utilisateur

L'association **appartient** (Utilisateur 0,1 — Équipe 1,n) exprime qu'un candidat appartient à au plus une équipe **à la fois**, et qu'une équipe a au moins un membre. C'est une association fonctionnelle (cardinalité maximale 1 côté Utilisateur). Elle ne génère pas de table : elle deviendra une clé étrangère vers l'équipe dans Utilisateur.

La date à laquelle le candidat a rejoint son équipe (`u_date equipe rejoint`) est donc placée dans **Utilisateur**. Comme un candidat n'a qu'une seule équipe à la fois, cette date dépend uniquement du candidat. La placer dans Utilisateur respecte donc la 3FN. Elle sera nulle, comme la clé étrangère vers l'équipe, pour un candidat sans équipe.

Une association plusieurs-à-plusieurs porteuse de la date aurait permis de conserver l'**historique** de toutes les équipes d'un candidat. Mais l'énoncé ne demande que l'équipe actuelle, et ce choix aurait ajouté une table sans nécessité.

### 4.3 Chef d'équipe : une association plutôt qu'un booléen

Un booléen « est chef » dans Utilisateur permettrait d'avoir zéro ou plusieurs chefs dans une même équipe. L'association **dirige** (Équipe 1,1 — Utilisateur 0,1) garantit par ses cardinalités que **chaque équipe a exactement un chef**, et qu'un candidat dirige au plus une équipe.

### 4.4 Inscription et exclusion : deux associations distinctes

L'inscription (**s'inscrit**, avec sa date) et l'exclusion (**exclure**, avec sa date et son motif) sont deux associations plusieurs-à-plusieurs entre Équipe et Concours. On aurait pu ajouter les attributs d'exclusion directement sur l'inscription. Mais la grande majorité des inscriptions ne donne lieu à aucune exclusion, et ces attributs seraient presque toujours vides. Séparer les deux associations évite ces valeurs nulles. Cela distingue aussi clairement deux faits métier différents : une équipe s'inscrit d'elle-même, alors qu'un organisateur l'exclut.

### 4.5 Identifiant du problème : un identifiant technique plutôt que la lettre

La lettre (A, B, C…) n'est unique **qu'au sein d'un concours** : deux concours ont chacun un problème « A ». Elle ne peut donc pas identifier un problème à elle seule. Utiliser un identifiant `p_id` permet de désigner chaque problème sans ambiguïté. L'unicité du couple (concours, lettre) sera imposée par une contrainte d'unicité en partie 2.

### 4.6 Thématiques et jeux de tests : des entités plutôt que des attributs

Un problème porte sur **plusieurs** thématiques et possède **plusieurs** jeux de tests. Des attributs multivalués violeraient la 1FN.

- **Thématique** est une entité reliée par **porte sur** (1,n — 1,n). Elle est identifiée par un nom unique, ce qui évite les doublons et les fautes de frappe (« graphe » / « graphes »). Cela permet aussi de rechercher tous les problèmes d'une thématique.
- **Jeu de test** est une entité reliée à un seul problème (**associé**, 1,1 côté jeu de test). La visibilité est un booléen : il suffit à distinguer les exemples de l'énoncé des tests cachés.

### 4.7 Limite de temps par langage : une association porteuse facultative

La limite de temps spécifique est portée par l'association **limite temps** entre Problème et Langage (0,n — 0,n). La valeur dépend à la fois du problème et du langage. Elle ne peut donc appartenir à aucune des deux entités seule. Les cardinalités minimales à 0 traduisent la règle de l'énoncé : **si aucune occurrence n'existe pour un couple, la limite générale du problème s'applique**. On ne stocke ainsi que les exceptions, et non une ligne pour chaque couple problème/langage.

### 4.8 Langage : une entité pour garantir les langages acceptés

Une entité **Langage** reliée à la soumission (**utilise**, 1,1 côté soumission) garantit que le langage d'une soumission fait partie des langages acceptés par la plateforme. C'est une règle de l'énoncé. Un simple attribut texte dans Soumission accepterait n'importe quelle valeur.

### 4.9 Soumission : liée à l'utilisateur ET à l'équipe

Une soumission est reliée à l'utilisateur qui l'a envoyée (**effectue**), au problème visé (**concerne**), au langage (**utilise**) et à l'équipe (**soumettre**).

Le lien vers l'équipe peut sembler redondant, puisqu'on connaît l'équipe de l'utilisateur. Ce n'est pas le cas : un candidat peut **changer d'équipe** après un concours. Sans ce lien, ses anciennes soumissions seraient attribuées à sa nouvelle équipe, ce qui fausserait les classements passés. Le lien conserve l'historique.

En revanche, le concours n'est **pas** relié directement à la soumission. On le retrouve par le problème (un problème appartient à un seul concours). Le stocker une seconde fois créerait une dépendance transitive (voir §5).

### 4.10 Score et classement : calculés plutôt que stockés

Le nombre de problèmes résolus et la pénalité totale se **déduisent entièrement des soumissions** : verdict, date et heure comparées au début du concours, nombre de refus précédents. Les stocker créerait une redondance qui risque de devenir incohérente, par exemple si un verdict est corrigé ou si une équipe est exclue. Le score et le classement seront donc calculés par des requêtes ou une vue SQL en partie 2.

### 4.11 Verdict : une liste de valeurs fixes

Le verdict global prend ses valeurs dans une liste fermée (Accepté, Mauvaise réponse, Temps dépassé, Mémoire dépassée, Erreur d'exécution, Erreur de compilation). C'est un attribut de Soumission, contraint par un `CHECK` en partie 2. Ces valeurs ne portent aucune information propre, donc en faire une entité n'apporterait rien.

---

## 5. Respect de la 3FN

**1FN – attributs atomiques et non répétés.**
Chaque attribut contient une seule valeur. Les informations multiples (thématiques d'un problème, jeux de tests, limites par langage, membres d'une équipe) sont sorties dans des entités ou des associations au lieu d'être des listes dans un attribut.

**2FN – dépendance de l'identifiant entier.**
Toutes les entités ont un identifiant composé d'un seul attribut. Elles sont donc en 2FN dès qu'elles sont en 1FN. Pour les associations porteuses, chaque attribut dépend du **couple complet** :
- la date d'inscription dépend de (équipe, concours), pas de l'équipe seule ;
- la date et le motif d'exclusion dépendent de (équipe, concours) ;
- la limite de temps spécifique dépend de (problème, langage).

**3FN – aucune dépendance transitive.**
Aucun attribut non-clé ne dépend d'un autre attribut non-clé :
- le concours d'une soumission n'est pas stocké dans Soumission, car il se déduit du problème ;
- le score et le classement ne sont pas stockés, car ils se calculent à partir des soumissions ;
- le chef d'équipe n'est pas un attribut de l'utilisateur mais une association ;
- la version d'un langage est dans Langage et non répétée dans chaque soumission ;
- la date d'arrivée dans l'équipe dépend directement du candidat, car il n'a qu'une équipe à la fois. Ce n'est donc pas une dépendance transitive ;
- l'équipe d'une soumission ne dépend **pas** fonctionnellement de l'utilisateur dans le temps (il peut changer d'équipe). Son lien est donc une information à part entière, pas une dépendance transitive.

---

## 6. Règles de gestion non exprimables dans le MCD

Certaines règles de l'énoncé ne peuvent pas être représentées par des cardinalités. Elles seront mises en œuvre en partie 2 (contraintes `CHECK`, `UNIQUE`, triggers ou requêtes) :

| Règle | Mise en œuvre prévue |
|---|---|
| Pseudo et e-mail uniques | `UNIQUE` / clé primaire |
| Une équipe compte au plus 3 membres | Trigger à l'insertion dans *appartient* |
| Le chef d'équipe est membre de son équipe | Trigger / contrainte |
| Seuls les candidats font partie d'une équipe ; seuls les organisateurs créent des concours, rédigent des problèmes et excluent des équipes | Trigger vérifiant `u_statut` |
| Lettre du problème unique au sein du concours | `UNIQUE (c_id, p_lettre)` |
| Une soumission n'est acceptée que pendant la durée du concours | Trigger comparant la date et l'heure de la soumission à début + durée |
| L'équipe doit être inscrite au concours du problème pour soumettre | Trigger |
| Une équipe ne peut être exclue que d'un concours auquel elle est inscrite | Trigger / clé étrangère composite |
| Les soumissions d'une équipe exclue ne comptent plus dans le classement | Filtre dans la requête de classement |
| Verdict dans la liste autorisée | `CHECK` |
