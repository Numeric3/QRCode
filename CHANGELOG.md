# Changelog

All notable changes to QRC are documented in this file. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses semantic versioning.
The version string is also available at runtime as `$QRC_VERSION`.

## [1.0.0] - 2027-01-01

First public release.

### Added

- Pure AutoIt QR Code Model 2 encoder (ISO/IEC 18004) in `QRC.au3`:
  versions 1-40, error correction levels L/M/Q/H, numeric, alphanumeric, byte and Kanji modes,
  automatic version/mode selection, masks 0-7 with N1-N4 penalty scoring, ECI 26, optional error
  correction boosting, String (UTF-8) and Binary input.
- Renderers: ASCII text (`_QRC_ToString`), SVG string/file (`_QRC_GetSVG`, `_QRC_SaveSVG`),
  24-bit BMP binary/file (`_QRC_GetBMP`, `_QRC_SaveBMP`), 24-bit PNG file via GDI+ (`_QRC_SavePNG`),
  GDI HBITMAP (`_QRC_GetHBITMAP`) and clipboard CF_DIB (`_QRC_SetClipboard`).
- 17 public functions under the unique `_QRC_` prefix, public constants `$QRC_VERSION`,
  `$QRC_ECC_L/M/Q/H`, `$QRC_OBJ_*`, and a 1D-array QR object layout with accessors.
- `_QRC_FreeHBITMAP(ByRef $hBmp)`: validates that the handle is a GDI bitmap, releases it, and sets
  the variable to 0 so a second call returns error 1 instead of touching a stale handle.
- `Example.au3` (console, ASCII preview, PNG/BMP/SVG files) and `GuiExample.au3` (native AutoIt GUI
  through a Pic control and `STM_SETIMAGE`, no temporary file).
- Self-checking suites `Tests/Test_API.au3` (92 checks) and `Tests/Test_Render.au3` (65 checks),
  plus the informational timing probe `Tests/Bench.au3`.
- Documentation: `README.md` (reference, prior-art summary, performance, verification),
  `USAGE.md` (task-oriented cookbook and troubleshooting), `CHANGELOG.md`, and `note.md`
  (prior-art study of the English and German AutoIt forums, sources and dates).
- `#INDEX#` block and complete `#FUNCTION#` headers (Name, Description, Syntax, Parameters,
  Return values, Author, Remarks) with `Author: Numeric1` on every public function.

### Changed

- Before the first release, the working names `QRCodeRef.au3` / `_QRCodeRef_` / `$QRREF_*` were
  renamed to `QRC.au3` / `_QRC_` / `$QRC_*` so the API cannot collide with the legacy `_QRCode_`
  (Kanashius 2024) or `_QR_` (BugFix) wrapper families. The GitHub repository remains `Numeric3/QRCode`.

### Verification at 1.0.0

- `Au3Check.exe -d`: 0 errors, 0 warnings for all scripts.
- 145-case oracle batch under x86 and x64 with identical output: 137 exact matches against the
  corrected Segno 1.6.6 oracle, 4 overflows rejected by both encoders, 4 automatic-mask choices that
  follow the Nayuki/ZXing convention (complete symbol with format bits) rather than Segno's pre-format
  scoring; forced masks match Segno module for module.
- `Test_API`: 92/92 and `Test_Render`: 65/65 on x86 and x64.
- PNG/BMP files, clipboard DIB and the captured GUI window decode with zxing-cpp 3.2.3; the
  USAGE.md payload recipes round-trip through zxing-cpp.
