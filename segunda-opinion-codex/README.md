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

- Claude elige modelo y nivel en cada pedido (ver SKILL.md, paso 0.6). Por defecto usa Astra, la línea de OpenAI para trabajo profesional: `gpt-6.3-astra,gpt-6.2-astra` en `ultra`. Prueba la lista en orden y usa el primero habilitado en la cuenta, porque los modelos nuevos se liberan de a poco (verificado el 2026-12-14: 6.3 todavía no habilitado, corre en 6.2). Para tareas livianas usa `gpt-6.2-sol`. Si ninguno está disponible, cae al modelo por defecto de Codex y lo informa.
- Usa el Codex que trae la app ChatGPT (`/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex`), que se actualiza con la app. Un Codex instalado aparte puede quedar viejo y no acceder a Astra. Para forzar otro: `export SEGUNDA_OPINION_CODEX=/ruta/a/codex`. Para cambiar los valores por defecto: `export SEGUNDA_OPINION_MODELO=...` y `export SEGUNDA_OPINION_ESFUERZO=...` (low, medium, high, xhigh, max, ultra).
- El uso consume la cuota de Codex de tu plan. Documentos muy largos pueden agotarla antes que el chat.
- PDFs escaneados sin texto no sirven: hay que pasarlos por OCR antes.
