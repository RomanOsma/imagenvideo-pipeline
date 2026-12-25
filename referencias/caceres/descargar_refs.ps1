# Descarga de fotos de referencia de Caceres (Wikimedia Commons) - solo documentacion, no generacion
$ErrorActionPreference = 'Stop'
$dir = 'D:\proyectos\ImagenVideo\referencias\caceres'
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }

$files = @(
  'Cáceres old town 2011.jpg',
  'Caceres Iglesia de San Mateo.jpg',
  'Caceres-Gulliveria.jpg',
  'Palacio de Ovando, Cáceres.JPG',
  'Cáceres - Jardín de Cristina de Ulloa 05.jpg',
  'Caceres palacio de las Veletas.jpg',
  'Adarve de la estrella.jpg',
  'Cáceres - Ermita de San Antonio.JPG',
  'Puerta del Concejo Cáceres.jpg',
  'Caceres torre del palacio de las Ciguenas.jpg',
  'Caceres palacio de los Golfines de Abajo.jpg',
  'Caceres - Casa Mudéjar.jpg',
  'Palacio Provincial Caceres.JPG',
  'Iglesia de San Francisco Javier en Cáceres.jpg'
)

$headers = @{ 'User-Agent' = 'StrataResearchBot/1.0 (local research; open source documentation)' }

$ok = 0; $fail = 0
foreach ($f in $files) {
  $name = $f
  $url  = 'https://commons.wikimedia.org/wiki/Special:FilePath/' + [uri]::EscapeDataString($name)
  $out  = Join-Path $dir $name
  try {
    Invoke-WebRequest -Uri $url -Headers $headers -OutFile $out -TimeoutSec 120
    $size = (Get-Item $out).Length
    Write-Host ("OK  {0}  ({1:N0} bytes)" -f $name, $size)
    $ok++
  } catch {
    Write-Host ("FAIL {0}: {1}" -f $name, $_.Exception.Message)
    $fail++
  }
  Start-Sleep -Milliseconds 500
}
Write-Host ("Resumen: {0} OK / {1} FAIL" -f $ok, $fail)
