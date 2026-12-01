#!/bin/bash
# Firma system/product con la clave AVB de PixelibrOS y genera el paquete DSU.
# Uso: tools/sign_dsu.sh   (desde la raíz del árbol; requiere external/avb)
set -euo pipefail
OUT="out/target/product/pixelibr_gsi"
KEY="vendor/pixelibr/gsi/keys/pixelibr_avb.pem"
AVBTOOL="external/avb/avbtool"
if [ ! -f "$KEY" ]; then
  echo "Falta $KEY (generar con: openssl genrsa -out $KEY 4096)"
  exit 1
fi
KEYLEN=$(openssl rsa -in "$KEY" -text | grep 'Private-Key' | sed -e 's/.*(\(.*\) bit.*/\1/')
for part in system product; do
  "$AVBTOOL" erase_footer --image "$OUT/$part.img" 2>/dev/null || true
  "$AVBTOOL" add_hashtree_footer --image "$OUT/$part.img" \
    --partition_name "$part" --algorithm "SHA256_RSA${KEYLEN}" --key "$KEY"
done
( cd "$OUT" && zip -q -9 -r pixelibr_gsi.zip system.img product.img )
echo "Paquete DSU: $OUT/pixelibr_gsi.zip"
echo "Instalar con DSU Sideloader (bootloader desbloqueado) y reiniciar."
