## Étape 1 : Préparation des environnements

Création de deux bases en utf8mb4 : `universite_dev` (source) et `universite_prod` (cible).

![Bases](01_bases.png)

La base `universite_dev` contient les tables ETUDIANT, COURS et INSCRIPTION, avec 3 lignes chacune.

![Données](02_donnees.png)

J’ai ajouté un trigger (`trg_email`), une procédure (`liste_etudiants`) et un événement (`ev_nettoyage`) pour vérifier leur export à l’étape 2.

![Objets](03_objets.png)

## Étape 2 : Export et import avec mysqldump

Export complet de la base de développement, avec les routines, les triggers et les événements. L’option `--single-transaction` donne une copie cohérente des tables InnoDB.

```bat
mysqldump -u root -p --default-character-set=utf8mb4 --routines --triggers --events --single-transaction universite_dev > universite_dev_full.sql
```

![Export](04_export.png)

Import dans la base de production :

```bat
mysql -u root -p --default-character-set=utf8mb4 universite_prod < universite_dev_full.sql
```

![Import](05_import.png)

Vérification dans `universite_prod` : les tables, les données, le trigger, la procédure et l’événement sont présents.

![Vérification](06_verification.png)
