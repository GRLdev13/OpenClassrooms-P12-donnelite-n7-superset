DONNÉLITE — EX3 — Apache Superset 6.1.0
Démonstration locale Windows uniquement, données fictives.

Premier démarrage après git clone
1. Démarrer Docker Desktop en mode conteneurs Linux avec Docker Compose v2.
2. Dans le dossier cloné, double-cliquer sur Demarrer.cmd. Le premier démarrage
   nécessite Internet pour télécharger les images et les dépendances.
   Le script crée un fichier .env privé avec des secrets aléatoires et un nom
   de projet Docker unique. Chaque nouveau clone possède ainsi ses propres
   conteneurs et volumes PostgreSQL. Aucun fichier à copier depuis un autre poste.
3. Ouvrir le lien affiché par le script et se connecter avec le compte demo.
   Le mot de passe est ADMIN_PASS dans le .env de ce clone. Pour le copier
   dans PowerShell depuis ce dossier, exécuter la commande suivante.
   ((Get-Content .env | Where-Object { $_ -like 'ADMIN_PASS=*' }) -split '=',2)[1] | Set-Clipboard
4. Vérifier les six barres et les parts API 68,89 % et CSV 31,11 %.
   Pour contrôler le service, les données et les droits dans PowerShell,
   exécuter .\Verifier.ps1 depuis le dossier cloné.

Arrêt et reprise
   docker compose stop
   Relancer Demarrer.cmd dans le même dossier. Conserver le .env pour retrouver
   les mêmes volumes et identifiants. Le service init termine normalement
   avec le code 0 après la préparation du tableau de bord.

Adresse locale
   Par défaut, http://127.0.0.1:8088/superset/dashboard/donnelite/
   Si le port 8088 est occupé au premier lancement, DEMO_PORT=0 laisse Docker
   attribuer un port libre. Le port peut changer au redémarrage. Pour le retrouver,
   exécuter docker compose port web 8088. Si 8088 devient indisponible plus tard,
   régler DEMO_PORT=0 dans le .env de ce clone puis relancer Demarrer.cmd.

Anciennes installations
   Un ancien .env sans COMPOSE_PROJECT_NAME conserve le projet donnelite-ex3.
   Si init signale « password authentication failed », vérifier que le .env
   correspond aux volumes d’origine. Pour une nouvelle démo indépendante,
   cloner le dépôt dans un dossier vide puis lancer Demarrer.cmd sans copier
   le .env. Ne pas supprimer les volumes pour résoudre ce conflit.

Ne pas publier le compte administrateur, le fichier .env ni les volumes.
Ne pas remplacer un fichier .env existant. Ne pas utiliser les scripts de
démonstration sur une base réelle.

Les 12 lignes de reporting.activite représentent 6 mois et 2 canaux.
SUM(dossiers) donne 4 500 dossiers, dont 3 100 API et 1 400 CSV.
Le compte demo est administrateur et réservé au pilote local.
