$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
docker compose ps -a
$endpoint=docker compose port web 8088
if ($LASTEXITCODE -or !$endpoint) {throw 'Service web indisponible'}
if ((Invoke-RestMethod "http://$endpoint/health") -ne 'OK'){throw 'Service indisponible'}
$sql="SELECT count(*),sum(dossiers),sum(dossiers) FILTER (WHERE canal='API'),sum(dossiers) FILTER (WHERE canal='CSV'),has_table_privilege('reporting.activite','UPDATE'),has_schema_privilege('public','USAGE') FROM reporting.activite;"
$result=docker compose exec -T n6 psql -U lecteur -d bi -Atc $sql
if ($result -ne '12|4500|3100|1400|f|f'){throw "Donnees ou permissions inattendues : $result"}
$n=docker compose exec -T meta psql -U meta -d superset -Atc "SELECT count(*) FROM dashboards WHERE slug='donnelite';"
if ($n -ne '1'){throw 'Tableau absent ou duplique'}
Write-Host 'OK : HTTP, 12 lignes, 4500 dossiers, droits controles, un tableau. Verifier les deux graphiques dans le navigateur.'
