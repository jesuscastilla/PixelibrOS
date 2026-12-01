#!/bin/bash
# Build de la GSI PixelibrOS. Ejecutar dentro del árbol LineageOS 24.
set -euo pipefail
. build/envsetup.sh
lunch pixelibr_gsi-cp2a-userdebug
make -j"${JOBS:-8}" systemimage productimage system_extimage 2>&1 | tee build-gsi.log
echo "Imágenes: out/target/product/pixelibr_gsi/{system,product,system_ext}.img"
