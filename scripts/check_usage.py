#!/usr/bin/env python3
"""
check_usage.py

Consulte l'usage et les quotas France Student DIRECTEMENT depuis l'API,
sans passer par le pont.

Utile quand le pont est arrêté ou que le quota horaire est atteint.

Lit le jeton d'authentification depuis store.json (cree par le pont lors
de la premiere authentification via scripts/fs_session_login.js).

Usage :
    python check_usage.py
"""

import json
import sys
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen

BASE_DIR = Path(__file__).resolve().parent
STORE_FILE = BASE_DIR / "store.json"
FS_API_BASE = "https://api.francestudent.ai"


def load_token(store_path=STORE_FILE):
    """Charge le jeton d'acces depuis store.json."""
    if not store_path.exists():
        return None
    try:
        data = json.loads(store_path.read_text(encoding="utf-8"))
        return data.get("token")
    except (OSError, ValueError):
        return None


def fetch_usage(token):
    """Appelle GET /user/usage sur l'API France Student."""
    url = f"{FS_API_BASE}/user/usage"
    req = Request(
        url,
        headers={"Authorization": f"Bearer {token}", "Accept": "application/json"},
    )
    with urlopen(req, timeout=30) as response:
        return json.loads(response.read().decode("utf-8"))


def format_usage(data):
    """Formate la reponse de l'API en texte lisible."""
    lines = []
    lines.append("=" * 50)
    lines.append(" USAGE ET QUOTAS FRANCE STUDENT")
    lines.append("=" * 50)
    lines.append("")

    # Chat budget
    chat_budget = data.get("chatBudget", {})
    if chat_budget:
        lines.append("Budget chat :")
        lines.append(f"  Utilise : {chat_budget.get('usedPercent', 0):.1f}%")
        lines.append(f"  Reste   : {chat_budget.get('remainingPercent', 0):.1f}%")
        reset_at = chat_budget.get("resetAt")
        if reset_at:
            lines.append(f"  Remise a zero : {reset_at}")
        lines.append("")

    # Rate limits
    rate_limits = data.get("rateLimits", [])
    if rate_limits:
        lines.append("Limites de taux :")
        for rl in rate_limits:
            name = rl.get("bucket", "inconnu")
            limit = rl.get("limit", "?")
            remaining = rl.get("remaining", "?")
            used = rl.get("used", "?")
            pct = rl.get("remainingPercent", 0)
            lines.append(f"  {name} : {used}/{limit} (reste {remaining}, {pct:.0f}%)")
        lines.append("")

    # Token usage
    tokens = data.get("tokens", {})
    if tokens and any(tokens.values()):
        lines.append("Consommation de tokens :")
        lines.append(f"  Total     : {tokens.get('totalTokenCount', 0):,}")
        lines.append(f"  Prompt    : {tokens.get('promptTokenCount', 0):,}")
        lines.append(f"  Completion: {tokens.get('candidatesTokenCount', 0):,}")
        lines.append(f"  Reasoning : {tokens.get('reasoningTokenCount', 0):,}")

    lines.append("")
    lines.append("=" * 50)
    return "\n".join(lines)


def main():
    token = load_token()
    if not token:
        print("ERREUR : Aucun jeton d'authentification trouve dans store.json.")
        print("         Lancez d'abord : node scripts\\fs_session_login.js")
        sys.exit(1)

    try:
        data = fetch_usage(token)
    except HTTPError as exc:
        print(f"ERREUR HTTP {exc.code} lors de l'appel a l'API France Student.")
        print("         Votre session a peut-être expire.")
        print("         Relancez : node scripts\\fs_session_login.js")
        sys.exit(1)
    except URLError as exc:
        print(f"ERREUR reseau : {exc}")
        print("         Verifiez votre connexion internet.")
        sys.exit(1)

    print(format_usage(data))


if __name__ == "__main__":
    main()