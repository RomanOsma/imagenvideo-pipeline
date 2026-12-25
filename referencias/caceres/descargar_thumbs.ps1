# Descarga con las URLs exactas de la API de Commons (tamano estandar 960px, ASCII puro)
$ErrorActionPreference = 'Continue'
$dir = 'D:\proyectos\ImagenVideo\referencias\caceres'

$urls = @(
  @{ url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/7/75/Plaza_mayor_de_C%C3%A1ceres.jpg/960px-Plaza_mayor_de_C%C3%A1ceres.jpg'; name = 'plaza_mayor_desde_bujaco.jpg' },
  @{ url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/69/Plaza_mayor_en_C%C3%A1ceres_de_noche.jpg/960px-Plaza_mayor_en_C%C3%A1ceres_de_noche.jpg'; name = 'plaza_mayor_noche.jpg' },
  @{ url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/13/PlazaMayorCaceres.JPG/960px-PlazaMayorCaceres.JPG'; name = 'plaza_mayor_noches_balbos.jpg' },
  @{ url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/8/86/C%C3%A1ceres_-_Ermita_de_San_Antonio.JPG/960px-C%C3%A1ceres_-_Ermita_de_San_Antonio.JPG'; name = 'ermita_de_san_antonio.jpg' },
  @{ url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/07/Iglesia_de_San_Francisco_Javier_en_C%C3%A1ceres.jpg/960px-Iglesia_de_San_Francisco_Javier_en_C%C3%A1ceres.jpg'; name = 'san_francisco_javier.jpg' },
  @{ url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/Puerta_del_Concejo_C%C3%A1ceres.jpg/960px-Puerta_del_Concejo_C%C3%A1ceres.jpg'; name = 'puerta_del_concejo.jpg' },
  @{ url = 'https://upload.wikimedia.org/wikipedia/commons/9/9d/Caceres_torre_del_palacio_de_las_Ciguenas.jpg'; name = 'torre_las_ciguenas.jpg' },
  @{ url = 'https://upload.wikimedia.org/wikipedia/commons/2/20/Caceres_-_Casa_Mud%C3%A9jar.jpg'; name = 'casa_mudejar.jpg' }
)

$headers = @{ 'User-Agent' = 'StrataResearchBot/1.0 (local research documentation)' }
$ok = 0; $fail = 0
foreach ($item in $urls) {
  $out = Join-Path $dir $item.name
  if ((Test-Path $out) -and ((Get-Item $out).Length -gt 20000)) { Write-Host ("SKIP {0}" -f $item.name); $ok++; continue }
  try {
    Invoke-WebRequest -Uri $item.url -Headers $headers -OutFile $out -TimeoutSec 120
    $size = (Get-Item $out).Length
    Write-Host ("OK  {0}  ({1:N0} bytes)" -f $item.name, $size)
    $ok++
  } catch {
    Write-Host ("FAIL {0}: {1}" -f $item.name, $_.Exception.Message)
    $fail++
  }
  Start-Sleep -Seconds 3
}
Write-Host ("Resumen: {0} OK / {1} FAIL" -f $ok, $fail)
