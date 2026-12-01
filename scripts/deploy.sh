#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname -- "$0")/.."

AMBIENTE=${1:?Informe o ambiente (hml ou prod)}
IMAGEM=${2:?Informe a referencia da imagem com digest}
VERSAO=${3:?Informe a versao esperada}

case "$AMBIENTE" in
  hml)  PORTA=8090; PROJETO="techsolutions-hml" ;;
  prod) PORTA=8092; PROJETO="techsolutions-prod" ;;
  *) echo "Ambiente invalido: use hml ou prod" >&2; exit 2 ;;
esac

ESTADO=".deploy-${AMBIENTE}"
ANTERIOR=""
VERSAO_ANTERIOR=""
if [[ -s "$ESTADO" ]]; then
  read -r ANTERIOR VERSAO_ANTERIOR < "$ESTADO"
fi

dc() {
  APP_IMAGE="$1" APP_PORT="$PORTA" docker compose -p "$PROJETO" -f compose.deploy.yaml "${@:2}"
}

aplicar_e_validar() {
  local pagina
  dc "$1" pull app &&
  dc "$1" up -d --no-build --wait --wait-timeout 60 app &&
  pagina=$(curl -fsS --max-time 5 "http://127.0.0.1:${PORTA}/") &&
  grep -Fq "<p>versao=${2}</p>" <<< "$pagina"
}

if aplicar_e_validar "$IMAGEM" "$VERSAO"; then
  printf '%s %s\n' "$IMAGEM" "$VERSAO" > "${ESTADO}.tmp"
  mv "${ESTADO}.tmp" "$ESTADO"
  echo "Deploy validado em ${AMBIENTE} (porta ${PORTA}): ${VERSAO}"
  exit 0
fi

echo "Candidata rejeitada em ${AMBIENTE}: ${VERSAO}" >&2
if [[ -z "$ANTERIOR" ]]; then
  echo "Sem versao anterior para recuperar." >&2
elif aplicar_e_validar "$ANTERIOR" "$VERSAO_ANTERIOR"; then
  echo "Rollback confirmado em ${AMBIENTE}: ${VERSAO_ANTERIOR}"
else
  echo "Falha no rollback. Verifique o Compose e os logs." >&2
fi
exit 1
