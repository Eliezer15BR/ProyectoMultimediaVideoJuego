#!/bin/sh
# Ejecutar una sola vez despues de clonar el repositorio: sh tools/setup.sh
git config core.hooksPath tools/hooks
chmod +x tools/hooks/pre-commit
echo "Hooks de git activados (revision de estilo antes de cada commit)."
echo "Instala las herramientas con: pip install \"gdtoolkit==4.*\""
