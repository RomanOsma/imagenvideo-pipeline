# Reintento de las 2 fotos fallidas usando thumburl de la API de Commons (ASCII puro)
$ErrorActionPreference = 'Continue'
$dir = 'D:\proyectos\ImagenVideo\referencias\caceres'
$api = 'https://commons.wikimedia.org/w/api.php?action=query&prop=imageinfo&iiprop=url&iiurlwidth=960&format=json&titles='
$headers = @{ 'User-Agent' = 'StrataResearchBot/1.0 (local research documentation)' }

$targets = @(
  @{ file = 'File:Caceres%20torre%20del%20palacio%20de%20las%20Ciguenas.jpg'; name = 'torre_las_ciguenas.jpg' },
  @{ file = 'File:Caceres_-_Casa_Mud%C3%A9jar.jpg'; name = 'casa_mudejar.jpg' }
)

foreach ($t in $targets) {
  $out = Join-Path $dir $t.name
  if ((Test-Path $out) -and ((Get-Item $out).Length -gt 20000)) { Write-Host ("SKIP {0}" -f $t.name); continue }
  try {
    $resp = Invoke-RestMethod -Uri ($api + $t.file) -Headers $headers -TimeoutSec 60
    $pages = $resp.query.pages.PSObject.Properties.Value
    $thumb = $pages[0].imageinfo[0].thumburl
    if (-not $thumb) { throw 'API did not return thumburl' }
    Invoke-WebRequest -Uri $thumb -Headers $headers -OutFile $out -TimeoutSec 120
    Write-Host ("OK  {0}  ({1} bytes)" -f $t.name, (Get-Item $out).Length)
  } catch {
    Write-Host ("FAIL {0}: {1}" -f $t.name, $_.Exception.Message)
  }
  Start-Sleep -Seconds 3
}
