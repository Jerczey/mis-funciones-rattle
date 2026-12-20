#!/usr/bin/env bash
# Reproduce los builds demostrados y las demos de cuotas_uf y plazos_legales.
set -euo pipefail

root=$(cd "$(dirname "$0")" && pwd)
export RATTLE_HOME=${RATTLE_HOME:-$HOME/.rattle}
export PATH="$RATTLE_HOME/bin:$PATH"

if [ ! -x "$RATTLE_HOME/bin/rattle-run" ]; then
  echo "Instalando el toolchain Rattle rattle-3237c1496..."
  RATTLEUP_VERSION=rattle-3237c1496 curl -fsSL https://raw.githubusercontent.com/mikamika06/rattleup/main/install.sh | sh
fi

echo "== cuotas_uf: build demostrado =="
rattle-run --proved --build-only "$root/cuotas_uf"
echo "== cuotas_uf: demo =="
rattle-run --proved "$root/cuotas_uf"

echo "== plazos_legales: build demostrado =="
rattle-run --proved --build-only "$root/plazos_legales"
echo "== plazos_legales: demo =="
rattle-run --proved "$root/plazos_legales"

echo "Todas las obligaciones de prueba cerraron y las demos terminaron."
