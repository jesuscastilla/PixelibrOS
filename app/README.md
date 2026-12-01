# PixelibrCore

App de control de PixelibrOS.

- **En la GSI v1 (LineageOS):** app privilegiada firmada con la clave de
  plataforma (permisos `WRITE_SECURE_SETTINGS`, `WRITE_DEVICE_CONFIG`,
  `CHANGE_OVERLAY_PACKAGES`…), sin necesidad de Shizuku.
- **En el repack de la GSI de Google:** app normal (sistema o instalada) que
  usa Shizuku (shell) para aplicar perfiles (desktop/freeform, taskbar,
  overlays, ajustes).
- Funciones previstas: perfiles Tablet/Escritorio, estado del escritorio,
  QS tile, diagnóstico y restauración.

## Estado
- [x] Esqueleto v0.1 (`MainActivity`, `tools/build-stub.ps1` sin Gradle:
      javac + d8 + aapt2 + apksigner). Salida: `gsi/downloads/PixelibrCore/`.
- [ ] App real (Kotlin + Compose, capa `Platform`/`Shizuku`).

