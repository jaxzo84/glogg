# One-click Azure deploy — Glögg-webinar


## Förutsättningar
- az CLI (inloggad)
- SSH publika nyckel i ~/.ssh/id_rsa.pub eller ange annan i SSH_KEY
- Din domän (om du vill ha HTTPS certifikat)


## Körning
1. Placera din `index.html` i `app/public/index.html` (ersätt placeholderen).
2. Uppdatera `deploy.sh`: sätt `SUBSCRIPTION_ID`, `DOMAIN` (valfritt), `RG` etc.
3. Kör:


```bash
bash deploy.sh