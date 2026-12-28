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


## Étape 3 : Export/Import partiel et filtres

Export de la structure seule :

```bat
mysqldump -u root -p --default-character-set=utf8mb4 --no-data universite_dev > schema_dev.sql
```

![Structure](07_structure.png)

Export des données de la table ETUDIANT uniquement (`--skip-triggers` évite l’erreur « Trigger already exists » à l’import) :

```bat
mysqldump -u root -p --default-character-set=utf8mb4 --no-create-info --skip-triggers universite_dev ETUDIANT > data_etudiants.sql
```

![Données ETUDIANT](08_donnees_etudiants.png)

Import des deux fragments, la structure en premier :

```bat
mysql -u root -p --default-character-set=utf8mb4 universite_prod < schema_dev.sql
mysql -u root -p --default-character-set=utf8mb4 universite_prod < data_etudiants.sql
```

![Import partiel](09_import_partiel.png)

Résultat : les 3 tables existent, ETUDIANT contient 3 lignes, COURS et INSCRIPTION sont vides.

![Vérification](10_verification_partielle.png)

## Étape 4 : Sauvegarde parallèle avec mysqlpump

Export de la base `universite_dev` seule, avec 4 threads :

```bat
mysqlpump -u root -p --default-character-set=utf8mb4 --default-parallelism=4 --databases universite_dev > universite_dev_pump.sql
```

![mysqlpump](11_mysqlpump.png)

Le fichier désigne la base `universite_dev`. J’ai donc créé une copie où ce nom est remplacé par `universite_prod`, supprimé l’ancienne base `universite_prod`, puis importé :

```bat
powershell -Command "[IO.File]::WriteAllText((Join-Path $PWD 'universite_prod_pump.sql'), [IO.File]::ReadAllText((Join-Path $PWD 'universite_dev_pump.sql')).Replace('universite_dev','universite_prod'))"
mysql -u root -p --default-character-set=utf8mb4 < universite_prod_pump.sql
```

![Import](12_import_pump.png)

Les 3 tables contiennent chacune 3 lignes. Remarque : `mysqlpump` est déprécié depuis MySQL 8.0.34.

![Vérification](13_verification_pump.png)

## Étape 5 : CSV avec SELECT … INTO OUTFILE et LOAD DATA INFILE

Sous Windows, le dossier autorisé est donné par `secure_file_priv`. Export de la table INSCRIPTION :

```sql
USE universite_dev;
SELECT *
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/inscriptions_lab10.csv'
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
FROM INSCRIPTION;
```

![Export CSV](14_export_csv.png)

Import dans une table de travail de même structure :

```sql
CREATE TABLE inscriptions_csv LIKE INSCRIPTION;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/inscriptions_lab10.csv'
INTO TABLE inscriptions_csv
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n';
```

Les 3 lignes sont importées, sans avertissement.

![Import CSV](15_import_csv.png)

## Étape 6 : Clonage et migration avec MySQL Shell

MySQL Shell a été ajouté avec MySQL Installer. La méthode `dba.cloneDatabase` de l’énoncé ne fait pas partie de l’AdminAPI. J’ai donc utilisé les utilitaires officiels `util.dumpSchemas` et `util.loadDump`, sur une base `universite_prod` vide :

```js
session.runSql("SET GLOBAL local_infile = ON")
util.dumpSchemas(['universite_dev'], 'C:/Users/poste/Documents/lab10/dump_dev', {threads: 4})
util.loadDump('C:/Users/poste/Documents/lab10/dump_dev', {schema: 'universite_prod', threads: 4})
```

Résultat : 4 tables et 12 lignes chargées, 0 avertissement.

![Chargement](17_shell_load.png)

Vérification : les tables, le trigger, la procédure et l’événement sont présents.

![Vérification](18_verification_shell.png)

## Étape 7 : Migration Wizard (Workbench)

Lancement par Database > Migration Wizard, avec la connexion locale comme source et comme cible. Seul le schéma `universite_dev` est sélectionné.

![Sélection](19_wizard_schemas.png)

Dans « Manual Editing », le schéma cible est renommé en `universite_prod`.

![Renommage](20_wizard_rename.png)

Le rapport indique 4 tables et 1 trigger, sans problème de migration.

![Rapport](21_wizard_report.png)

La vérification montre aussi la procédure dans `universite_prod`, mais aucun événement.

![Vérification](22_verification_wizard.png)

L’événement `ev_nettoyage` a donc été recréé manuellement :

```sql
USE universite_prod;
CREATE EVENT ev_nettoyage ON SCHEDULE EVERY 1 DAY
DO DELETE FROM INSCRIPTION
WHERE date_inscription < CURDATE() - INTERVAL 10 YEAR;
```

Résultat final : 3 étudiants, 3 cours et 3 inscriptions.

![Événement](23_event_verification.png)

## Étape 8 : Synchronisation incrémentale

Ajout d’une inscription dans `universite_dev`, puis export des seules inscriptions postérieures au 01/01/2025 :

```bat
mysqldump -u root -p --default-character-set=utf8mb4 --no-create-info --skip-triggers --replace universite_dev INSCRIPTION --where="date_inscription > '2025-01-01'" > recent_ins.sql
```

`--no-create-info` évite de supprimer et recréer la table de production. `--replace` évite les erreurs de doublons.

![Export incrémental](24_export_incremental.png)

Import dans la production :

```bat
mysql -u root -p --default-character-set=utf8mb4 universite_prod < recent_ins.sql
```

La table INSCRIPTION de `universite_prod` contient maintenant 4 lignes, dont la nouvelle.

![Import incrémental](25_import_incremental.png)

## Étape 9 : Automatisation par script

Le script `migrate.sh` fait le dump de `universite_dev`, l’importe dans `universite_prod`, puis exporte INSCRIPTION en CSV.

Adaptations pour Windows : exécution avec Git Bash, mot de passe demandé au lancement (non écrit dans le fichier), dossier CSV autorisé par `secure_file_priv`, et nom de CSV horodaté pour éviter l’erreur « file already exists ».

```bash
sed -i 's/\r$//' migrate.sh
chmod +x migrate.sh
./migrate.sh
```

![Script](26_script.png)

## Étape 10 : Livrables

Scripts : `universite_dev_full.sql`, `universite_dev_pump.sql` et `migrate.sh`.

Contenu exporté (SQL et CSV) :

![SQL](27_contenu_sql.png)

![CSV](28_contenu_csv.png)

Base `universite_prod` après import :

![Production](29_prod_final.png)

## Rapport : comparaison des méthodes

**mysqldump** : simple, fiable et flexible (`--no-data`, `--where`). En revanche, il travaille avec un seul thread, donc il est lent sur les grandes bases.

**mysqlpump** : exporte en parallèle. Mais il est déprécié depuis MySQL 8.0.34, et j’ai dû remplacer le nom de la base pour importer dans `universite_prod`.

**MySQL Shell** : rapide (multi-thread), et permet de charger vers un autre nom de schéma. Il demande une installation séparée, l’option `local_infile`, et produit un dossier au lieu d’un seul fichier SQL.

**Workbench (Migration Wizard)** : interface graphique facile. Dans mon test, l’événement n’a pas été migré, et le rapport indiquait 0 procédure alors qu’elle était présente : il faut toujours vérifier. Il est aussi moins adapté à l’automatisation.
