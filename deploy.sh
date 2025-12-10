#!/usr/bin/env bash
sudo mv ~/nginx/nginx.conf /etc/nginx/sites-available/glogg.conf || true
sudo ln -sf /etc/nginx/sites-available/glogg.conf /etc/nginx/sites-enabled/glogg.conf
sudo rm -f /etc/nginx/sites-enabled/default || true
sudo systemctl restart nginx
EOF


# Hämta Key Vault sekret från Azure och skapa .env.production på VM via az CLI - körs lokalt mot VM med az? Vi använder az vm run-command
# Hämta sekret lokalt
DB_CONN=$(az keyvault secret show --vault-name "$KV_NAME" --name "DbConnectionString" --query value -o tsv)


# Sätt .env.production på VM
ssh "$ADMIN_USER@$VM_IP" "bash -s" <<EOF
cat > ~/app/.env.production <<EOD
PORT=$APP_PORT
DB_CONN='${DB_CONN//"/\"}'
NODE_ENV=production
EOD


# Installera dependencies, bygg och starta pm2
cd ~/app
npm install --production
pm2 start ~/pm2/ecosystem.config.js --env production
pm2 save


# Konfigurera certbot (om domän satt)
EOF


if [[ "$DOMAIN" != "example.com" ]]; then
echo "Konfigurera TLS via certbot för domän: $DOMAIN"
ssh "$ADMIN_USER@$VM_IP" "sudo apt-get install -y certbot python3-certbot-nginx && sudo certbot --nginx -d $DOMAIN --non-interactive --agree-tos -m admin@$DOMAIN || true"
else
echo "Ingen riktig domän angiven (DOMAIN=example.com). Hoppar över certbot. Sätt DOMAIN för att få riktiga certifikat."
fi


# Kör SQL init via mssql-cli eller via sqlcmd — enklast: använd az sql db import eller använd sqlcmd lokalt med pyodbc/hand
# Vi kör en enkel sql client från din lokala maskin via sqlcmd (om installerad). Alternativt kan admin köra manuellt.


# Visa sammanfattning
cat <<SUMMARY
Deployment klar (grundläggande). Viktig info:
- VM IP: $VM_IP
- Azure SQL server: $SQL_SERVER_NAME
- Azure SQL database: $SQL_DB_NAME
- KeyVault: $KV_NAME (secrets: SqlAdminUser, SqlAdminPassword, DbConnectionString)


Följande steg rekommenderas för att initiera databasen (kör lokalt eller via Azure Cloud Shell):
1) Hämta connection string: az keyvault secret show --vault-name $KV_NAME --name DbConnectionString --query value -o tsv
2) Använd sqlcmd eller Azure Data Studio/DBBeaver för att köra filen sql/sql-init.sql


SUMMARY


exit 0