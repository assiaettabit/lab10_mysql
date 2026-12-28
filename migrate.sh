#!/bin/bash
set -e
export PATH="$PATH:/c/Program Files/MySQL/MySQL Server 8.0/bin"
read -s -p "Mot de passe root : " MYSQL_PWD
export MYSQL_PWD
echo

# Dump complet
mysqldump -u root -p"$MYSQL_PWD" --default-character-set=utf8mb4 --single-transaction --routines --events universite_dev > dump.sql

# Import en prod
mysql -u root -p"$MYSQL_PWD" --default-character-set=utf8mb4 universite_prod < dump.sql

# Sauvegarde CSV des inscriptions
CSV="C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/ins_$(date +%Y%m%d_%H%M%S).csv"
mysql -u root -p"$MYSQL_PWD" -e "SELECT * INTO OUTFILE '$CSV' FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '\"' LINES TERMINATED BY '\n' FROM universite_dev.INSCRIPTION"

echo "Migration et export CSV terminés."