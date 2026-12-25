# ==============================================================
#  restart_comfy.ps1 - Reinicia ComfyUI Desktop tras un hang
#  (ej. un sleep que rompio el render y dejo el servidor muerto
#  pero con el puerto ocupado). Mata la app y los servidores
#  python huerfanos, relanza y espera al puerto 8188.
#
#  Lanzar desde cualquier terminal:
#    powershell.exe -NoProfile -ExecutionPolicy Bypass -File restart_comfy.ps1
# ==============================================================

$ErrorActionPreference = "Continue"

Write-Host "[1/4] Matando Comfy Desktop (Electron)..."
taskkill /F /IM "Comfy Desktop.exe" 2>&1 | Out-Null
Start-Sleep -Seconds 3

Write-Host "[2/4] Matando servidores python de ComfyUI que sobrevivan..."
$huerfanos = Get-CimInstance Win32_Process -Filter "Name='python.exe'" | Where-Object CommandLine -Match "ComfyUI.main.py"
if ($huerfanos) {
    foreach ($p in $huerfanos) {
        Write-Host ("  matando PID " + $p.ProcessId)
        taskkill /F /PID $p.ProcessId 2>&1 | Out-Null
    }
} else {
    Write-Host "  ninguno sobrevive (bien)"
}
Start-Sleep -Seconds 3

Write-Host "[3/4] Relanzando Comfy Desktop..."
$exe = "C:\Users\roman\AppData\Local\Programs\Comfy Desktop\Comfy Desktop.exe"
if (-not (Test-Path $exe)) {
    Write-Host "[ERROR] No existe $exe. Abre ComfyUI Desktop a mano y vuelve a lanzar el job."
    Read-Host "Presiona Enter para salir"
    exit 1
}
Start-Process -FilePath $exe
Start-Sleep -Seconds 10

Write-Host "[4/4] Esperando a que el servidor responda en el puerto 8188 (hasta 180 s)..."
$intentos = 0
$listo = $false
while ($intentos -lt 90) {
    Start-Sleep -Seconds 2
    try {
        Invoke-WebRequest -Uri "http://127.0.0.1:8188/system_stats" -UseBasicParsing -TimeoutSec 3 | Out-Null
        $listo = $true
        break
    } catch { }
    $intentos++
}
if ($listo) {
    Write-Host "[OK] ComfyUI Desktop reiniciado y respondiendo en el puerto 8188."
} else {
    Write-Host "[ERROR] ComfyUI no responde tras 180 s. Revisa la ventana de Comfy Desktop."
    Read-Host "Presiona Enter para salir"
    exit 1
}
