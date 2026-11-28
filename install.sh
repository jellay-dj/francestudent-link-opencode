#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo " Installation du pont France Student <-> OpenCode"
echo "============================================================"
echo

# Verifier Python
if ! command -v python3 &>/dev/null && ! command -v python &>/dev/null; then
    echo "ERREUR : Python n'est pas installe."
    echo "         Installez-le depuis https://www.python.org/downloads/"
    exit 1
fi

PYTHON_CMD="python3"
command -v python3 >/dev/null 2>&1 || PYTHON_CMD="python"

echo "[1/6] Installation des dependances Python..."
$PYTHON_CMD -m pip install -r requirements.txt
echo "        OK"

# Verifier Node.js
if ! command -v node &>/dev/null; then
    echo "AVERTISSEMENT : Node.js n'est pas installe."
    echo "         Installez-le depuis https://nodejs.org/ pour pouvoir"
    echo "         exporter votre session France Student."
    echo ""
else
    echo "[2/6] Verification de Node.js... OK"
fi

echo "[3/6] Application de la configuration OpenCode..."
$PYTHON_CMD scripts/export_opencode_config.py \
    --apply-config "$HOME/.config/opencode/opencode.json" \
    --default-model gpt-6-astra
echo "        OK"

echo "[4/6] Installation des agents OpenCode (@majfs, @test, @usage, @relance)..."
$PYTHON_CMD scripts/export_opencode_config.py \
    --apply-config "$HOME/.config/opencode/opencode.json" \
    --default-model gpt-6-astra
echo "        OK"

echo
echo "============================================================"
echo " Installation terminee avec succes !"
echo "============================================================"
echo
echo "ETAPES SUIVANTES :"
echo "  1. Exporter votre session France Student :"
echo "     node scripts/fs_session_login.js"
echo "     (connectez-vous dans Chrome, puis revenez ici et appuyez sur Entree)"
echo ""
echo "  2. Lancer le pont :"
echo "     python bridge_server.py"
echo ""
echo "  3. Verifier :"
echo "     curl http://localhost:8765/health"
echo ""
echo "  4. Utiliser dans OpenCode :"
echo "     @majfs  @test  @usage  @relance"
echo