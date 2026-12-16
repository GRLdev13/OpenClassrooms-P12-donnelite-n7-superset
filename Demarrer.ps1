$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
docker info --format '{{.OSType}}'
if ($LASTEXITCODE) {throw 'Demarrer Docker Desktop en mode Linux.'}
if (!(Test-Path .env)) {
  $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
  $lines=foreach($key in 'SECRET_KEY','META_PASS','PG_PASS','BI_PASS','ADMIN_PASS'){
    $bytes=New-Object byte[] 32
    $rng.GetBytes($bytes)
    $key+'='+[BitConverter]::ToString($bytes).Replace('-','').ToLower()
  }
  $lines | Set-Content .env -Encoding Ascii
}
docker compose config --quiet
if ($LASTEXITCODE) {throw 'Verifier le fichier .env et la version de Compose.'}
docker compose up -d --build
if ($LASTEXITCODE) {throw 'Consulter docker compose logs --tail 60 init web n6'}
for($i=0;$i -lt 90;$i++){
  if ((docker compose ps --format '{{.Health}}' web) -eq 'healthy'){
    Write-Host 'http://127.0.0.1:8088/superset/dashboard/donnelite/'
    Write-Host 'Utilisateur : demo. Mot de passe local : ligne ADMIN_PASS du fichier .env'
    return
  }
  Start-Sleep -Seconds 2
}
throw 'Consulter docker compose logs web'
