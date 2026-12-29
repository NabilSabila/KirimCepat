#!/bin/bash
set -e

RG=rg-k13-kirimcepat-iac
PLAN=asp-k13-kirimcepat-iac
WEB=web-k13-kirimcepat-iac
DB=db-k13-kirimcepat-iac
LOKASI=indonesiacentral
TAG="kelompok=K13 matakuliah=komputasi-awan"

read -s -p "Password database: " DB_PASSWORD
echo

echo "1. Membuat resource group"
az group create -n $RG -l $LOKASI --tags $TAG -o none

echo "2. Membuat App Service Plan"
az appservice plan create -g $RG -n $PLAN -l $LOKASI --is-linux --sku F1 --tags $TAG -o none

echo "3. Membuat Web App"
az webapp create -g $RG -p $PLAN -n $WEB --runtime "NODE:24-lts" --tags $TAG -o none

echo "4. Membuat database (sekitar 5-10 menit)"
az mysql flexible-server create -g $RG -n $DB -l $LOKASI \
  --tier Burstable --sku-name Standard_B1ms --storage-size 32 \
  --admin-user kirimadmin --admin-password "$DB_PASSWORD" \
  --database-name kirimcepat --public-access 0.0.0.0 \
  --tags $TAG --yes -o none

echo "5. Mengisi App settings"
az webapp config appsettings set -g $RG -n $WEB -o none --settings \
  DB_HOST=$DB.mysql.database.azure.com DB_PORT=3306 DB_USER=kirimadmin \
  DB_PASSWORD="$DB_PASSWORD" DB_NAME=kirimcepat DB_SSL=true

echo "Selesai. Daftar resource:"
az resource list -g $RG -o table