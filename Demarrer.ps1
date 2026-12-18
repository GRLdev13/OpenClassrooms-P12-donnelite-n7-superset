$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
docker info --format '{{.OSType}}'
if ($LASTEXITCODE) {throw 'Demarrer Docker Desktop en mode Linux.'}
if ($env:COMPOSE_PROJECT_NAME -or $env:DEMO_PORT) {
  throw 'Retirer COMPOSE_PROJECT_NAME et DEMO_PORT de la session pour utiliser le .env local.'
}
if (!(Test-Path .env)) {
  $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
  $lines=foreach($key in 'SECRET_KEY','META_PASS','PG_PASS','BI_PASS','ADMIN_PASS'){
    $bytes=New-Object byte[] 32
    $rng.GetBytes($bytes)
    $key+'='+[BitConverter]::ToString($bytes).Replace('-','').ToLower()
  }
  $project='donnelite-ex3-'+[guid]::NewGuid().ToString('N').Substring(0,12)
  $lines+="COMPOSE_PROJECT_NAME=$project"

  $port=8088
  if ([Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners().Port -contains 8088) {
    $port=0
  }
  $lines+="DEMO_PORT=$port"
  $lines | Out-File .env -Encoding Ascii -NoClobber
}
docker compose config --quiet
if ($LASTEXITCODE) {throw 'Verifier le fichier .env et la version de Compose.'}
docker compose up -d --build
if ($LASTEXITCODE) {throw 'Consulter docker compose logs --tail 60 init web n6'}
for($i=0;$i -lt 90;$i++){
  if ((docker compose ps --format '{{.Health}}' web) -eq 'healthy'){
    $endpoint=docker compose port web 8088
    Write-Host "http://$endpoint/superset/dashboard/donnelite/"
    Write-Host 'Utilisateur : demo. Mot de passe local : ligne ADMIN_PASS du fichier .env'
    return
  }
  Start-Sleep -Seconds 2
}
throw 'Consulter docker compose logs web'
