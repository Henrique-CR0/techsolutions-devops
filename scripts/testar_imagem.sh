#!/usr/bin/env bash
set -euo pipefail
IMAGEM=${1:?Informe a imagem para teste}
VERSAO=$(tr -d '[:space:]' < VERSION)
CONTAINER="tech-smoke-$$"

trap 'docker rm -f "$CONTAINER" >/dev/null 2>&1 || true' EXIT
docker run -d --name "$CONTAINER" -p 127.0.0.1:8099:80 "$IMAGEM" >/dev/null
sleep 2
PAGINA=$(curl -fsS --retry 10 --retry-delay 1 --retry-all-errors --max-time 5 http://127.0.0.1:8099/)
grep -Fq "<p>versao=${VERSAO}</p>" <<< "$PAGINA"
echo "Smoke test aprovado para $IMAGEM (versao=$VERSAO)"
