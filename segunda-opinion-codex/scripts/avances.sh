#!/usr/bin/env bash
# Uso: avances.sh ARCHIVO_LOG [--ultimo]
# Extrae del registro de Codex los mensajes intermedios que empiezan con "AVANCE:".
# Con --ultimo imprime solo el más reciente; sin él, todos, separados por "---".
LOG="$1"; [ -f "$LOG" ] || exit 0
awk -v ultimo="${2:-}" '
  /^AVANCE:/ { if (en) bloques[n] = buf; n++; buf = $0; en = 1; next }
  en && (/^(codex|user|exec|thinking|tokens used)$/ || /^[0-9]{4}-[0-9]{2}-[0-9]{2}T/ || /^--- reintento/) { bloques[n] = buf; en = 0; next }
  en { buf = buf "\n" $0 }
  END {
    if (en) bloques[n] = buf
    if (n == 0) exit
    if (ultimo == "--ultimo") { print bloques[n]; exit }
    for (i = 1; i <= n; i++) { if (i > 1) print "---"; print bloques[i] }
  }' "$LOG"
