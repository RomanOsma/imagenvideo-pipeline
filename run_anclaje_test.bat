@echo off
REM === TEST DE ANCLAJE MULTI-REFERENCIA E1 (FLUX + ReferenceMultiLatent) ===
REM Guion 002 - La Carrera de la Ciudad Monumental (Caceres).
REM Prueba empirica de anclaje de identidad contra las fichas.
REM El orquestador detiene Strata, genera con flux1-schnell + 7 refs y lo rearranca.

cd /d D:\proyectos\ImagenVideo
if not exist logs mkdir logs
echo === TEST ANCLAJE E1 - INICIO ===
echo Fecha: %date% %time% > logs\anclaje_e1_test.log
py .opencode\skills\comfy-artista\generar_comfy.py --modo imagen --flujo flux_ref_test_api.json --prompt "3D animated cartoon film style, Pixar-style CGI rendering, vibrant saturated colors, stylized friendly character bodies, breed-accurate canine heads, warm lighting: a cartoon human runner with the head of a lean scruffy black-and-white border collie with sharp intelligent eyes and an alert determined posture stands at the back of the starting line, a cartoon human runner with the head of a slender fawn greyhound with elegant long legs and tense lean muscle, sleek athletic build stretches his legs beside him, a cartoon human runner with the head of a blue-eyed siberian husky with white and grey fur and a thick mane, mischievous playful grin sits casually against an arcade column, a cartoon human character with the head of a tricolor beagle with floppy ears and a curious nose, sniffing the ground eagerly crouches near the line, a cartoon human character with the head of a small wiry white jack russell terrier with brown patches and an energetic lively posture jumps excitedly cheering, and in the middle of the line a cartoon human runner with the head of a massive dark english mastiff with a broad chest, heavy jowls and a scarred eyebrow, arrogant imposing stance towers over everyone; a joyful cartoon crowd of townspeople strikes joyful exaggerated poses laughing and pointing at the small underdog; UNESCO World Heritage medieval Spanish old town in 3D cartoon style, narrow cobblestone streets, whitewashed facades with stone-framed windows, stone palace-fortress facades with heraldic shields, medieval stone towers above red-tiled roofs, stone arcades of the main plaza, vibrant saturated colors, warm golden hour glow; the medieval stone Torre de Bujaco tower rising in the background; natural human body proportions, fur-covered human limbs, canine heads sitting naturally on human shoulders, every body below the neck is 100 percent human anatomy; warm golden hour light" --salida "assets\frames\escena_01_anclaje_ref.png" --timeout 900 >> logs\anclaje_e1_test.log 2>&1
echo === TEST ANCLAJE E1 - FIN con codigo %errorlevel% ===
echo Fecha fin: %date% %time% >> logs\anclaje_e1_test.log
pause
