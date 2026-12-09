#!/usr/bin/env bash
# Uso: esperar.sh ARCHIVO_OUT [MAX_SEG=540]
# Bloquea sin gastar tokens hasta que exista ARCHIVO_OUT.done. Si vence MAX_SEG, imprime PENDIENTE
# y el último avance que haya publicado ChatGPT (volver a llamar para seguir esperando).
f="$1.done"; max="${2:-540}"; t=0
while [ ! -f "$f" ]; do
  sleep 5; t=$((t+5))
  if [ $t -ge "$max" ]; then
    n=$("$(dirname "$0")/avances.sh" "$1.log" | grep -c '^AVANCE:')
    echo "PENDIENTE tras ${t}s · avances publicados: $n"
    [ "$n" -gt 0 ] && { echo "Último avance:"; "$(dirname "$0")/avances.sh" "$1.log" --ultimo | head -40; }
    exit 3
  fi
done
cat "$f"
