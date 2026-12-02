# PixelibrOS GSI

GSI (Generic System Image) de PixelibrOS para la Google Pixel Tablet (`tangorpro`),
arrancable por DSU sin tocar el sistema instalado.

## Dos vías de construcción

### Vía A — Repack de la GSI oficial de Google (rápida, con GMS)
Base: `system.img` de la GSI oficial de Google (Android 17, arm64, con GMS).
Se le inyectan los overlays de `vendor/pc/ui`, los permisos por defecto y la app
`PixelibrCore` (app normal + Shizuku; sin firma de plataforma).

- Límite: solo recursos/flags/apps. **No** incluye el código de `pc`
  (SystemUI, WM Shell, Launcher3, Settings).
- Requiere re-firmar con clave AVB propia → bootloader desbloqueado para DSU.
- Uso personal únicamente: la GSI con GMS no se puede redistribuir modificada.
- Script: `tools/repack_google_gsi.sh` (pendiente de afinar).

### Vía B — Build desde LineageOS 24 (completa, sin GMS)
Base: `aosp_arm64` (GSI) + `vendor/lineage` + branches `pc` de frameworks/base,
Launcher3 y Settings + `vendor/pc/ui` + `PcClocks`. Esta es la v1 real con el
código del escritorio tipo Googlebook.

- Producto: `pixelibr_gsi` (este directorio).
- Lunch: `pixelibr_gsi-cp2a-userdebug`.
- Manifiesto local: `manifest.xml` → `.repo/local_manifests/pixelibr.xml`.
- Firma AVB propia; DSU con bootloader desbloqueado.

## Estado

| Paso | Estado |
|---|---|
| Entorno WSL2 + disco `/mnt/aosp` (177 G) + `avbtool` | ✅ |
| GSI oficial de Google (mismo build DP11.261030.003) | ✅ descargada |
| Overlays `PcDesktop*` (aapt2 + apksigner) | ✅ compilados |
| Repack de la GSI de Google (vía A) | ✅ `F:\pixelibr\downloads\pixelibr_gsi_gms.zip` verificado (AVB) |
| Sync LineageOS 24 + branches `pc` | ✅ (con re-sync por corrupción de clang) |
| Build `pixelibr_gsi` | 🔄 en curso |
| Firma + DSU (requiere desbloquear) | ⏸ pendiente de decisión |
