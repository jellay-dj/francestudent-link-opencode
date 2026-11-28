@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ============================================================
echo  Installation du pont France Student <-> OpenCode
echo ============================================================
echo.

:: Verifier que Python est installe
where python >nul 2>&1
if errorlevel 1 (
    echo ERREUR : Python n'est pas installe ou n'est pas dans le PATH.
    echo        Installez-le depuis https://www.python.org/downloads/
    echo        et cochez "Add Python to PATH" pendant l'installation.
    pause
    exit /b 1
)

echo [1/6] Verification des dependances Python...
pip install -r requirements.txt
if errorlevel 1 (
    echo ERREUR : Echec de l'installation des dependances Python.
    pause
    exit /b 1
)
echo        OK

:: Verifier que Node.js est installe (pour fs_session_login.js)
where node >nul 2>&1
if errorlevel 1 (
    echo AVERTISSEMENT : Node.js n'est pas installe.
    echo        Installez-le depuis https://nodejs.org/ pour pouvoir
    echo        exporter votre session France Student.
    echo.
) else (
    echo [2/6] Verification de Node.js... OK
)

echo [3/6] Application de la configuration OpenCode...
python scripts\export_opencode_config.py --apply-config "%USERPROFILE%\.config\opencode\opencode.json" --default-model gpt-6-astra
if errorlevel 1 (
    echo ERREUR : Echec de l'application de la configuration OpenCode.
    echo        Assurez-vous que le pont tourne (python bridge_server.py)
    echo        puis relancez ce script.
    pause
    exit /b 1
)
echo        OK

echo [4/6] Installation des agents OpenCode (@majfs, @test, @usage, @relance)...
python scripts\export_opencode_config.py --apply-config "%USERPROFILE%\.config\opencode\opencode.json" --default-model gpt-6-astra
echo        OK

echo.
echo ============================================================
echo  Installation terminee avec succes !
echo ============================================================
echo.
echo ETAPES SUIVANTES :
echo  1. Exporter votre session France Student :
echo     node scripts\fs_session_login.js
echo     (connectez-vous dans Chrome, puis revenez ici et appuyez sur Entree)
echo.
echo  2. Lancer le pont :
echo     python bridge_server.py
echo.
echo  3. Vérifier :
echo     curl http://localhost:8765/health
echo.
echo  4. Utiliser dans OpenCode :
echo     @majfs  @test  @usage  @relance
echo.
pause
endlocal