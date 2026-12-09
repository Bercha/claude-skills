# segunda-opinion v2 (Codex CLI · macOS)

Basado en el skill de Osvaldo Quintero (licencia MIT, ver LICENSE). Esta versión reemplaza el manejo de la app de ChatGPT por Codex CLI.

## Instalación (una sola vez, en Terminal)

1. Instalar Codex:  `brew install --cask codex`   (o `npm install -g @openai/codex`)
2. Iniciar sesión con la cuenta de ChatGPT:  `codex login`  → elegir "Sign in with ChatGPT".
3. Copiar esta carpeta a `~/.claude/skills/segunda-opinion/`
4. Dar permiso de ejecución:  `chmod +x ~/.claude/skills/segunda-opinion/scripts/*.sh`
5. Probar:  `~/.claude/skills/segunda-opinion/scripts/verificar_entorno.sh`

## Uso (en Claude Code: pestaña Code de Claude desktop, o `claude` en Terminal)

    /segunda-opinion ¿pregunta?
    /segunda-opinion relevo: revisá la cláusula de responsabilidad de ~/Documents/MSA.pdf y el anexo ~/Documents/SOW.docx

## Notas

- Claude elige modelo y nivel en cada pedido (ver SKILL.md, paso 0.6); por defecto `gpt-6.1-sol` en `ultra` (verificado con este plan el 2026-10-21). Si el modelo no está disponible, cae al modelo por defecto de Codex y lo informa. Para cambiar los valores por defecto: `export SEGUNDA_OPINION_MODELO=...` y `export SEGUNDA_OPINION_ESFUERZO=...` (low, medium, high, xhigh, max, ultra).
- El uso consume la cuota de Codex de tu plan. Documentos muy largos pueden agotarla antes que el chat.
- PDFs escaneados sin texto no sirven: hay que pasarlos por OCR antes.
