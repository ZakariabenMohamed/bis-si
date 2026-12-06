#!/usr/bin/env bash
# Usage : ./git-init.sh https://github.com/<user>/bis-si.git
# Pré-requis : dépôt PRIVÉ vide créé sur GitHub/GitLab.
set -euo pipefail
cd "$(dirname "$0")"
REMOTE="${1:?URL du dépôt requise}"
git init -b main
git add .
git commit -m "chore: structure initiale du projet"
git branch develop
git remote add origin "$REMOTE"
git push -u origin main develop
git switch develop
echo "Travaillez maintenant sur develop. A la fin : git switch main && git merge develop && git push"
