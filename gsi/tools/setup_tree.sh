#!/bin/bash
# Post-sync dentro del arbol (/mnt/aosp). Idempotente.
set -e
# Asegurar que los archivos del producto estan en el arbol, por si el clone de
# vendor/pixelibr quedo atras respecto al repositorio local de G:.
if [ -d /mnt/g/PixelibrOS/gsi ]; then
  mkdir -p vendor/pixelibr
  cp -r /mnt/g/PixelibrOS/gsi vendor/pixelibr/
  echo "COPIADO gsi/ -> vendor/pixelibr/gsi"
fi
# Verificar los proyectos clave del manifest local.
for p in frameworks/base packages/apps/Launcher3 packages/apps/Settings \
         packages/apps/PcClocks packages/apps/PcLogin vendor/pc/ui vendor/pixelibr; do
  if [ -d "$p/.git" ]; then
    echo "OK  $p ($(git -C "$p" rev-parse --abbrev-ref HEAD 2>/dev/null))"
  else
    echo "MISSING $p"
  fi
done
