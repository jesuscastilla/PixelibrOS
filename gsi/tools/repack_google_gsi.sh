#!/bin/bash
# Repack de una GSI de Google (solo uso personal): inyecta los overlays
# PcDesktop* compilados (gsi/downloads/overlays) y los permisos por defecto de
# vendor/pc/ui, re-firma con la clave AVB de PixelibrOS y genera el paquete DSU.
#
# Uso (dentro de WSL, con la GSI descomprimida en $SRC):
#   SRC=/ruta/a/extracted KEYS=/ruta/a/gsi/keys bash tools/repack_google_gsi.sh
set -e
WORK=${WORK:-/mnt/aosp/gsi-work}
SRC=${SRC:-/mnt/f/pixelibr/downloads}
KEYS=${KEYS:-/mnt/g/PixelibrOS/gsi/keys}
AVB=${AVB:-/mnt/aosp/tools/avbtool.py}
OVERLAYS=${OVERLAYS:-/mnt/g/PixelibrOS/gsi/downloads/overlays}
PERM=${PERM:-/mnt/g/PixelibrOS/sources/android_vendor_pc_ui/permissions/default-permissions-pc-ui.xml}

mkdir -p "$WORK"
echo "COPIA system.img..."
cp "$SRC/extracted/system.img" "$WORK/work.img"
mkdir -p /mnt/gsi
echo "MONTANDO..."
mount -o loop "$WORK/work.img" /mnt/gsi
df -h /mnt/gsi | tail -1
echo "OVERLAYS EXISTENTES:"
ls /mnt/gsi/system/product/overlay
OV=/mnt/gsi/system/product/overlay
for f in "$OVERLAYS"/*-signed.apk; do
  b=$(basename "$f" -signed.apk)
  cp "$f" "$OV/${b}.apk"
  echo "  + ${b}.apk"
done
mkdir -p /mnt/gsi/system/etc/default-permissions
cp "$PERM" /mnt/gsi/system/etc/default-permissions/
chown -R root:root "$OV" /mnt/gsi/system/etc/default-permissions
setfattr -n security.selinux -v u:object_r:system_file:s0 "$OV"/*.apk 2>/dev/null || echo "XATTR_SKIP"
echo "DESMONTANDO..."
umount /mnt/gsi
echo "FIRMANDO (erase + hashtree)..."
python3 "$AVB" erase_footer --image "$WORK/work.img"
python3 "$AVB" add_hashtree_footer --image "$WORK/work.img" --partition_name system \
  --hash_algorithm sha256 --algorithm SHA256_RSA4096 --do_not_generate_fec \
  --key "$KEYS/pixelibr_avb.pem"
openssl rsa -in "$KEYS/pixelibr_avb.pem" -pubout -out "$KEYS/pixelibr_avb_pub.pem" 2>/dev/null
echo "VERIFICANDO..."
( cd "$WORK" && cp work.img dsu/system.img )
python3 "$AVB" verify_image --image "$WORK/dsu/system.img" --key "$KEYS/pixelibr_avb_pub.pem" 2>&1 | tail -3
echo "EMPAQUETANDO..."
rm -rf "$WORK/dsu"; mkdir -p "$WORK/dsu"
cp "$WORK/work.img" "$WORK/dsu/system.img"
( cd "$WORK/dsu" && zip -q -1 ../pixelibr_gsi_gms.zip system.img )
cp "$WORK/pixelibr_gsi_gms.zip" "$SRC/pixelibr_gsi_gms.zip"
ls -l "$SRC/pixelibr_gsi_gms.zip"
echo REPACK_DONE
