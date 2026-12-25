# Comprobacion de servicios locales (audit del sistema)
function Check($name, $url) {
  try {
    $r = Invoke-WebRequest -Uri $url -TimeoutSec 5 -UseBasicParsing
    Write-Host ("{0} OK: HTTP {1}" -f $name, $r.StatusCode)
  } catch {
    Write-Host ("{0} FAIL: {1}" -f $name, $_.Exception.Message)
  }
}
Check 'LM Studio LAN (192.168.1.18:1234)' 'http://192.168.1.18:1234/v1/models'
Check 'LM Studio local (127.0.0.1:1234)'  'http://127.0.0.1:1234/v1/models'
Check 'ComfyUI (127.0.0.1:8188)'          'http://127.0.0.1:8188'
Check 'Strata (127.0.0.1:8080)'           'http://127.0.0.1:8080/v1/models'
