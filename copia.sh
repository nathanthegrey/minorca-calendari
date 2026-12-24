#!/usr/bin/env bash
# Copia i calendari del sito. Se uno non arriva o non è intero si ferma, e resta la copia precedente.
set -euo pipefail
base=${BASE:-https://www.minorca.it/calendario}
senza_ora() { grep -v '^DTSTAMP' "$1" 2>/dev/null || true; }
for v in erica:erica-2c93e14f5b245d031a7db892 fucsia:fucsia-48600233a7a78911d6f5d234; do
  nome=${v%%:*}; nuovo=$(mktemp)
  curl -fsS --retry 3 --retry-delay 5 --max-time 30 -o "$nuovo" "$base/${v#*:}.ics"
  [ "$(head -1 "$nuovo" | tr -d '\r')" = BEGIN:VCALENDAR ] && [ "$(tail -1 "$nuovo" | tr -d '\r')" = END:VCALENDAR ] || { echo "$nome: calendario non intero" >&2; exit 1; }
  # L'ora di creazione cambia a ogni lettura: da sola non è una novità
  if [ "$(senza_ora "$nuovo")" != "$(senza_ora "$nome.ics")" ]; then cat "$nuovo" > "$nome.ics"; echo "$nome: aggiornato"; else echo "$nome: uguale"; fi
done
