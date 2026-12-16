DONNÉLITE — EX3 — Apache Superset 6.1.0
Démonstration locale Windows uniquement, données fictives.

Sur le poste déjà configuré, utiliser le dossier d'origine et son fichier .env.
Une seule installation par moteur Docker sous le nom donnelite-ex3.
Sur un autre poste, extraire le kit complet dans un dossier privé et inscriptible.

1. Démarrer Docker Desktop (conteneurs Linux). Laisser le port 8088 libre.
2. Double-cliquer sur Demarrer.cmd. Attendre la confirmation.
3. Ouvrir http://127.0.0.1:8088/login/ et se connecter avec demo.
   Le mot de passe est la valeur ADMIN_PASS du fichier .env généré au démarrage.
   Pour copier seulement le mot de passe dans PowerShell depuis ce dossier
   ((Get-Content .env | Where-Object { $_ -like 'ADMIN_PASS=*' }) -split '=',2)[1] | Set-Clipboard
4. Ouvrir http://127.0.0.1:8088/superset/dashboard/donnelite/
   Vérifier les six barres et les parts API 68,89 % et CSV 31,11 %.
5. Contrôles dans PowerShell depuis le dossier du kit
   .\Verifier.ps1
6. Arrêt sans supprimer les données
   docker compose stop
   Pour reprendre, utiliser Demarrer.cmd.

Ne pas publier le compte administrateur, le fichier .env ni les volumes.
Ne pas remplacer un fichier .env existant. Ne pas utiliser les scripts de
démonstration sur une base réelle.

Les 12 lignes de reporting.activite représentent 6 mois et 2 canaux.
SUM(dossiers) donne 4 500 dossiers, dont 3 100 API et 1 400 CSV.
Le compte demo est administrateur et réservé au pilote local.
