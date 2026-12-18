#!/usr/bin/env bash
set -euo pipefail
RAW=data/raw
CLEAN=data/clean
mkdir -p "$CLEAN"

# expense: ", " ayracını "," yap, satır sonu boşluklarını sil
sed -e 's/, /,/g' -e 's/[[:space:]]*$//' "$RAW/expense.csv" > "$CLEAN/expense.csv"

# emp: boş alanları ve \000'ı MySQL'in NULL işaretine (\N) çevir
awk 'BEGIN{FS=OFS=","} NR==1{print; next}
     {for(i=1;i<=NF;i++) if($i=="" || $i=="\\000") $i="\\N"; print}' \
     "$RAW/emp.csv" > "$CLEAN/emp.csv"

cp "$RAW/dept.csv" "$CLEAN/dept.csv"

echo "Satır sayıları (başlık dahil):"
wc -l "$CLEAN"/*.csv