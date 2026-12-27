## Étape 1 : Préparation des environnements

Création de deux bases en utf8mb4 : `universite_dev` (source) et `universite_prod` (cible).

![Bases](01_bases.png)

La base `universite_dev` contient les tables ETUDIANT, COURS et INSCRIPTION, avec 3 lignes chacune.

![Données](02_donnees.png)

J’ai ajouté un trigger (`trg_email`), une procédure (`liste_etudiants`) et un événement (`ev_nettoyage`) pour vérifier leur export à l’étape 2.

![Objets](03_objets.png)
