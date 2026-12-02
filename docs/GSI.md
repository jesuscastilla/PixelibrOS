# PixelibrOS GSI — Diario de construcción

## Contexto
- Dispositivo: Pixel Tablet (`tangorpro`), Android 17 (build `DP11.261030.003`,
  canal beta), bootloader bloqueado, AVB verde, DSU disponible (70 GB libres).
- Objetivo: GSI PixelibrOS arrancable por DSU sin sustituir el sistema instalado.

## Vías
1. **Repack de la GSI oficial de Google** (con GMS): solo overlays/flags/apps.
2. **Build LineageOS 24 + `pc` + `vendor/pc/ui`**: la v1 completa, sin GMS.

## Decisiones fijadas
- Base de la v1: LineageOS 24 (Android 17), porque las ramas `pc` son suyas.
- `aosp_arm64` + `gsi_release.mk` = la GSI; vendor de la tablet.
- `PRODUCT_CHARACTERISTICS := desktop` + `pc_core_hardware.xml` (FEATURE_PC).
- `PixelibrCore` como app platform-signed en la v1; app normal + Shizuku en el repack.
- Firma AVB propia → desbloqueo del bootloader solo al probar (wipe).
- HSUM/`PcLogin` = variante opcional aparte. `PcViewer`/DocumentsUI `pc` no públicos.

## GSI oficial de Google localizada (mismo build que la tablet)
- Build tablet: `DP11.261030.003`, incremental `16847878` (codename Android 17: cinnamonbun).
- GSI con GMS (arm64): `https://dl.google.com/developers/android/cinnamonbun/images/gsi/gsi_gms_arm64-exp-DP11.261030.003-16847878-8022f123.zip`
- GSI sin GMS (arm64): `https://dl.google.com/developers/android/cinnamonbun/images/gsi/aosp_arm64-exp-DP11.261030.003-16847878-1cb1c525.zip`

## Probar el paquete DSU (Fase 3, requiere decisión del usuario)
1. **Desbloquear el bootloader** (borra los datos; hacer backup):
   `Settings > Sistema > Opciones de desarrollo > Desbloqueo OEM`, luego
   `adb reboot bootloader` y `fastboot flashing unlock`.
2. Pasar `pixelibr_gsi_gms.zip` a la tablet (por ejemplo, a `Download/`).
3. Abrir **DSU Sideloader** (o `cmd` de DSU), seleccionar el zip local y
   confirmar la instalación (usará Shizuku/ADB; ~2 GiB + userdata).
4. Reiniciar cuando lo pida DSU → arranca la GSI PixelibrOS.
   - Volver al stock: reiniciar de nuevo (o `adb shell gsi_tool disable`).
   - Comprobar: `getprop ro.build.fingerprint`, `cmd overlay list | grep PcDesktop`,
     `cmd window get-display-windowing-mode -d 0`.
5. Si no arranca: reiniciar (DSU es desechable; el stock queda intacto) y
   revisar `logcat`/vbmeta con la GSI oficial sin modificar.

## Notas
- La GSI repackeada está firmada con la clave propia (`gsi/keys/`, ignorada
  en git). Sin desbloquear, DSU solo acepta la GSI firmada por Google.
- El paquete `pixelibr_gsi_gms.zip` solo puede usarse en dispositivos propios
  (licencia GMS+GSI); no redistribuir.

## Build de la GSI (vía LineageOS 24)
1. Esperar a que el `repo sync` termine (log `/mnt/aosp/sync.log`, buscar `SYNC_EXIT=`).
2. Si el VM de WSL se reinició: `wsl --mount --vhd F:\wsl\aosp.vhdx --bare` y
   `wsl -u root -d Ubuntu -- bash /mnt/f/wsl/setup-tree.sh` (re-monta el disco).
3. Copiar los archivos del producto y verificar proyectos:
   `wsl -u root -d Ubuntu -- bash -c "sed -i 's/\r$//' /mnt/g/PixelibrOS/gsi/tools/setup_tree.sh && cd /mnt/aosp && bash vendor/pixelibr/gsi/tools/setup_tree.sh"`
4. Build: `cd /mnt/aosp && source build/envsetup.sh && lunch pixelibr_gsi-cp2a-userdebug && make -j8 systemimage productimage system_extimage`
   (o `bash vendor/pixelibr/gsi/tools/build_gsi.sh`).
5. Firmar y empaquetar: `bash vendor/pixelibr/gsi/tools/sign_dsu.sh` (requiere
   `external/avb` y la clave en `gsi/keys/`).
6. Primera vez: esperar fallos por desajustes del branch `pc` con el resto del
   árbol y arreglar de uno en uno (builds incrementales de 10–30 min).

## Notas del build (problemas encontrados)
- `--groups=default` en `repo init` deja fuera proyectos de grupos como `pdk`;
  el primer sync además murió a medias (~560 de 1245 proyectos en checkout) y
  dejó **objetos git corruptos (archivos de 0 bytes)** en
  `prebuilts/clang/host/linux-x86` (el plugin `soong/` y modelos MLGO).
  - Fix: `repo sync -c -j8 --force-sync` hasta `finished successfully`; para el
    proyecto corrupto: borrar `.repo/projects/<p>.git`,
    `.repo/project-objects/platform/<p>.git` y el árbol, y re-sync.
  - Síntoma si vuelve a pasar: `soong bootstrap failed` con
    `unrecognized module type "llvm_prebuilt_library_static"` (el
    `bootstrap_go_package` del clang está vacío).
- El ext4 de la GSI de Google trae `shared_blocks` (RO_COMPAT 0x4000): el
  kernel de WSL2 no lo monta en escritura. `debugfs -w -R "feature
  -shared_blocks" <img>` lo quita (no se usa en la imagen).
- `avbtool add_hashtree_footer` necesita `--do_not_generate_fec` (falta el
  binario `fec`) y `--hash_algorithm sha256`; la pubkey para `verify_image`
  se genera con `openssl rsa -pubout` (el `.pub` de avbtool es formato binario).

## Estado


- [x] GSI oficial de Google descargada (2,0 GiB, `gsi_gms_arm64-DP11.261030.003`)
- [x] Overlays `PcDesktop*` compilados y firmados (aapt2 37, `gsi/downloads/overlays/`)
- [x] Entorno WSL2: paquetes de build + disco `/mnt/aosp` (177 G) + `avbtool`
- [x] **Repack de la GSI de Google terminado y verificado**: `F:\pixelibr\downloads\pixelibr_gsi_gms.zip` (2,05 GiB; 6 overlays + permisos; firma AVB SHA256_RSA4096 verificada). Nota: se quitó `shared_blocks` del ext4 (kernel WSL2) y se firmó sin FEC.
- [~] Sync LineageOS 24 (resume; quedaban ~685 proyectos por checkout)
- [ ] Build `pixelibr_gsi` (pc + pc_ui + PixelibrCore)
- [ ] Firma + DSU + arranque en tangorpro (requiere desbloquear)
- [ ] Validación (escritorio, taskbar, hardware)
