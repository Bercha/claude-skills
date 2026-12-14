#!/usr/bin/env bash
# Uso: preguntar_chatgpt.sh --prompt ARCHIVO --out ARCHIVO [--doc TXT]... [--web] [--timeout SEG]
#                           [--modelo SLUG[,SLUG...]] [--nivel low|medium|high|xhigh|max|ultra] [--sin-avances]
# Envía el prompt (y los documentos) a ChatGPT vía Codex CLI con la suscripción del usuario.
# Pensado para correr en segundo plano: al terminar crea ARCHIVO.done con el estado y,
# si ChatGPT publicó avances, ARCHIVO.avances con todos ellos (sirven aunque se corte).
set -uo pipefail
PROMPT=""; OUT=""; WEB=0; TIMEOUT=""; DOCS=(); AVANCES=1
MODEL="${SEGUNDA_OPINION_MODELO:-gpt-6.3-astra,gpt-6.2-astra}"   # lista: prueba en orden hasta que uno esté habilitado
# Codex: el de la app ChatGPT (se actualiza con la app y habilita los modelos nuevos); si no, el del PATH
CODEX="${SEGUNDA_OPINION_CODEX:-}"
for c in "$CODEX" /Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex "$(command -v codex)"; do
  [ -n "$c" ] && [ -x "$c" ] && { CODEX="$c"; break; }; done
ESFUERZO="${SEGUNDA_OPINION_ESFUERZO:-ultra}"
while [ $# -gt 0 ]; do case "$1" in
  --prompt) PROMPT="$2"; shift 2;; --out) OUT="$2"; shift 2;; --doc) DOCS+=("$2"); shift 2;;
  --web) WEB=1; shift;; --timeout) TIMEOUT="$2"; shift 2;;
  --modelo) MODEL="$2"; shift 2;; --nivel) ESFUERZO="$2"; shift 2;; --sin-avances) AVANCES=0; shift;;
  *) echo "arg desconocido: $1"; exit 2;; esac; done
[ -f "$PROMPT" ] && [ -n "$OUT" ] || { echo "faltan --prompt o --out"; exit 2; }
[ -n "$TIMEOUT" ] || { [ "$ESFUERZO" = ultra ] && TIMEOUT=3600 || TIMEOUT=1800; }
DIR=$(cd "$(dirname "$0")" && pwd)
LOG="$OUT.log"; DONE="$OUT.done"; AV="$OUT.avances"; rm -f "$OUT" "$DONE" "$AV"; : > "$LOG"
IN=$(mktemp); WD=$(mktemp -d)
cat "$PROMPT" > "$IN"
if [ $AVANCES -eq 1 ]; then cat >> "$IN" <<'EOF'

[Forma de trabajo] Si esta tarea te va a llevar mucho tiempo (documentos largos, varias partes o mucha verificación), trabajá por etapas. Al terminar cada etapa, antes de seguir, publicá un mensaje que empiece exactamente con "AVANCE:" y contenga lo ya resuelto en esa etapa, con sustancia (hallazgos, citas, ubicaciones), no solo lo que vas a hacer. Así, si el trabajo se corta por tiempo o por límite de uso, lo hecho no se pierde. Si la tarea es corta, no publiques avances. La respuesta final debe ser completa por sí misma, sin remitir a los avances.
EOF
fi
for d in ${DOCS[@]+"${DOCS[@]}"}; do
  printf '\n\n<<<DOCUMENTO: %s>>>\n' "$(basename "$d")" >> "$IN"; cat "$d" >> "$IN"; printf '\n<<<FIN DEL DOCUMENTO>>>\n' >> "$IN"
done
BASE=(exec --skip-git-repo-check --ephemeral --sandbox read-only --color never -C "$WD" -o "$OUT" -c "model_reasoning_effort=\"$ESFUERZO\"")
[ $WEB -eq 1 ] && BASE+=(-c 'web_search="live"')

correr() { # $@ = args extra; respeta TIMEOUT sin depender de `timeout` (no existe en macOS)
  "$CODEX" "${BASE[@]}" "$@" - < "$IN" >> "$LOG" 2>&1 & local pid=$! t=0
  while kill -0 $pid 2>/dev/null; do
    sleep 5; t=$((t+5))
    if [ $t -ge "$TIMEOUT" ]; then kill $pid 2>/dev/null; sleep 2; kill -9 $pid 2>/dev/null; return 124; fi
  done
  wait $pid
}

inicio=$(date +%s); nota=""
desde=0  # línea del LOG donde empezó el intento actual
no_disp() { tail -n +$((desde+1)) "$LOG" | grep -qiE "model.*(not (found|supported|available)|unknown|invalid|unsupported)|(unknown|invalid|unsupported) model|not in.*catalog"; }
IFS=, read -ra CANDIDATOS <<< "$MODEL"; rc=1; descartados=""
for m in "${CANDIDATOS[@]}"; do
  desde=$(wc -l < "$LOG"); echo "--- modelo $m ---" >> "$LOG"; correr -m "$m"; rc=$?
  if [ $rc -ne 0 ] && [ $rc -ne 124 ] && no_disp; then descartados="$descartados $m"; continue; fi
  break
done
[ -n "$descartados" ] && nota="no habilitados en la cuenta:$descartados"
if [ $rc -ne 0 ] && [ $rc -ne 124 ] && no_disp; then
  nota="$nota; ninguno disponible, se usó el modelo por defecto de Codex"
  desde=$(wc -l < "$LOG"); echo "--- reintento sin -m ---" >> "$LOG"; correr; rc=$?
fi
usado=$(grep -iE "^model:" "$LOG" | tail -1 | sed 's/^[Mm]odel: *//')
nivel=$(grep -iE "^reasoning effort:" "$LOG" | tail -1 | sed 's/^[Rr]easoning effort: *//')
tokens=$(grep -A1 -x "tokens used" "$LOG" | tail -1)
"$DIR/avances.sh" "$LOG" > "$AV"; [ -s "$AV" ] || rm -f "$AV"
navances=$([ -f "$AV" ] && grep -c '^AVANCE:' "$AV" || echo 0)
seg=$(( $(date +%s) - inicio ))
if [ $rc -eq 124 ]; then estado="TIMEOUT tras ${seg}s"
elif [ $rc -ne 0 ]; then estado="ERROR rc=$rc: $(grep -iE "error|limit|rate|usage" "$LOG" | grep -v "code-mode host" | tail -3 | tr '\n' ' ')"
elif [ ! -s "$OUT" ]; then estado="ERROR: respuesta vacía"
else estado="OK"; fi
printf 'estado: %s\nmodelo: %s\nnivel: %s\nsegundos: %s\ntokens: %s\navances: %s\nnota: %s\n' \
  "$estado" "${usado:-no informado}" "${nivel:-no informado}" "$seg" "${tokens:-no informado}" "$navances" "${nota:-}" > "$DONE"
rm -rf "$IN" "$WD"
