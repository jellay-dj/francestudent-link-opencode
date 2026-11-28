@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ============================================================
echo  Mise a jour du pont France Student <-> OpenCode
echo ============================================================
echo.

:: Verifier que nous sommes dans un depot git
if not exist .git (
    echo ERREUR : Ce dossier n'est pas un depot Git.
    echo        Clonez d'abord le depot :
    echo        git clone https://github.com/jellay-dj/francestudent-link-opencode.git
    pause
    exit /b 1
)

echo [1/4] Recuperation des derniers changements depuis GitHub...
git pull origin main
if errorlevel 1 (
    echo ERREUR : Echec du pull Git. Verifiez votre connexion internet.
    pause
    exit /b 1
)
echo        OK

echo [2/4] Mise a jour des dependances Python...
pip install -r requirements.txt
echo        OK

echo [3/4] Application de la configuration OpenCode mise a jour...
python scripts\export_opencode_config.py --apply-config "%USERPROFILE%\.config\opencode\opencode.json" --default-model gpt-6-astra
if errorlevel 1 (
    echo ERREUR : Echec de l'application de la configuration OpenCode.
    echo        Assurez-vous que le pont tourne (python bridge_server.py).
    pause
    exit /b 1
)
echo        OK

echo [4/4] Mise a jour des agents OpenCode (@majfs, @test, @usage, @relance)...
python scripts\export_opencode_config.py --apply-config "%USERPROFILE%\.config\opencode\opencode.json" --default-model gpt-6-astra
echo        OK

echo.
echo ============================================================
echo  Mise a jour terminee avec succes !
echo ============================================================
echo.
echo  Redemarrez le pont (Ctrl+C puis python bridge_server.py)
echo  pour prendre en compte les changements.
echo.
pause
endlocal