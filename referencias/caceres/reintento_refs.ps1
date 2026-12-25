# Retry con URLs pre-codificadas (ASCII puro, evita el bug de codificacion de PS 5.1)
$ErrorActionPreference = 'Continue'
$dir = 'D:\proyectos\ImagenVideo\referencias\caceres'

$urls = @(
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/C%C3%A1ceres_old_town_2011.jpg'; name = 'caceres_old_town_2011.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Palacio_de_Ovando%2C_C%C3%A1ceres.JPG'; name = 'palacio_de_ovando.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/C%C3%A1ceres_-_Jard%C3%ADn_de_Cristina_de_Ulloa_05.jpg'; name = 'jardin_cristina_de_ulloa.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Adarve_de_la_estrella.jpg'; name = 'adarve_de_la_estrella.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/C%C3%A1ceres_-_Ermita_de_San_Antonio.JPG'; name = 'ermita_de_san_antonio.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Puerta_del_Concejo_C%C3%A1ceres.jpg'; name = 'puerta_del_concejo.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Caceres_torre_del_palacio_de_las_Ciguenas.jpg'; name = 'torre_las_ciguenas.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Caceres_-_Casa_Mud%C3%A9jar.jpg'; name = 'casa_mudejar.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Iglesia_de_San_Francisco_Javier_en_C%C3%A1ceres.jpg'; name = 'san_francisco_javier.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Plaza_mayor_de_C%C3%A1ceres.jpg'; name = 'plaza_mayor_desde_bujaco.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Plaza_mayor_en_C%C3%A1ceres_de_noche.jpg'; name = 'plaza_mayor_noche.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/C%C3%A1ceres._Mayor_square._Extremadura._Spain_%284427792550%29.jpg'; name = 'plaza_mayor_siglo_21.jpg' },
  @{ url = 'https://commons.wikimedia.org/wiki/Special:FilePath/PlazaMayorCaceres.JPG'; name = 'plaza_mayor_noches_balbos.jpg' }
)

$headers = @{ 'User-Agent' = 'StrataResearchBot/1.0 (local research documentation)' }
$ok = 0; $fail = 0
foreach ($item in $urls) {
  $out = Join-Path $dir $item.name
  if (Test-Path $out) {
    $existing = (Get-Item $out).Length
    if ($existing -gt 20000) { Write-Host ("SKIP {0} (ya existe, {1:N0} bytes)" -f $item.name, $existing); $ok++; continue }
  }
  for ($try = 1; $try -le 3; $try++) {
    try {
      Invoke-WebRequest -Uri $item.url -Headers $headers -OutFile $out -TimeoutSec 120
      $size = (Get-Item $out).Length
      Write-Host ("OK  {0}  ({1:N0} bytes)" -f $item.name, $size)
      $ok++
      break
    } catch {
      $code = ''
      if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
      Write-Host ("Intento {0} fallo en {1} (HTTP {2}): {3}" -f $try, $item.name, $code, $_.Exception.Message)
      if ($code -eq 429) { Start-Sleep -Seconds 15 } else { Start-Sleep -Seconds 3 }
    }
  }
  Start-Sleep -Milliseconds 2000
}
Write-Host ("Resumen: {0} OK / {1} FAIL" -f $ok, ($urls.Count - $ok))
Get-ChildItem $dir -File | Sort-Object Name | ForEach-Object { Write-Host ("  {0}  {1:N0} bytes" -f $_.Name, $_.Length) }
