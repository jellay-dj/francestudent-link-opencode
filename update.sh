#!/usr/bin/env bash
set -euo pipefail

echo "============================================================"
echo " Mise a jour du pont France Student <-> OpenCode"
echo "============================================================"
echo

# Verifier que nous sommes dans un depot git
if [ ! -d .git ]; then
    echo "ERREUR : Ce dossier n'est pas un depot Git."
    echo "         Clonez d'abord le depot :"
    echo "         git clone https://github.com/jellay-dj/francestudent-link-opencode.git"
    exit 1
fi

echo "[1/4] Recuperation des derniers changements depuis GitHub..."
git pull origin main
echo "        OK"

echo "[2/4] Mise a jour des dependances Python..."
PYTHON_CMD="python3"
command -v python3 >/dev/null 2>&1 || PYTHON_CMD="python"
$PYTHON_CMD -m pip install -r requirements.txt
echo "        OK"

echo "[3/4] Application de la configuration OpenCode mise a jour..."
$PYTHON_CMD scripts/export_opencode_config.py \
    --apply-config "$HOME/.config/opencode/opencode.json" \
    --default-model gpt-6-astra
echo "        OK"

echo "[4/4] Mise a jour des agents OpenCode (@majfs, @test, @usage, @relance)..."
$PYTHON_CMD scripts/export_opencode_config.py \
    --apply-config "$HOME/.config/opencode/opencode.json" \
    --default-model gpt-6-astra
echo "        OK"

echo
echo "============================================================"
echo " Mise a jour terminee avec succes !"
echo "============================================================"
echo
echo "  Redemarrez le pont (Ctrl+C puis python bridge_server.py)"
echo "  pour prendre en compte les changements."
echo