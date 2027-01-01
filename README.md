# QRC - pure AutoIt QR Code Model 2 reference UDF

**Author:** Numeric1 (Kalilou Sagnon) - **Version:** 1.0.0 - **License:** MIT

`QRC.au3` is a clean-room AutoIt implementation of QR Code Model 2 (ISO/IEC 18004).
It encodes, renders and validates symbols without any third-party library, bundled DLL, ActiveX or
external executable:

- Versions 1 to 40 (21 x 21 to 177 x 177 modules)
- Error correction levels L, M, Q and H, optional error-correction boosting
- Numeric, alphanumeric, byte and Kanji modes, with automatic mode and version selection
- All eight masks with N1-N4 penalty scoring, or a forced mask
- Optional ECI 26 (UTF-8) header
- String (UTF-8) or binary input
- Renderers: ASCII text, SVG, 24-bit PNG, 24-bit BMP, HBITMAP and clipboard (CF_DIB)
- Standard AutoIt includes only: `GDIPlus.au3`, `WinAPI.au3`, `Clipboard.au3`

<p align="center">
  <img src="images/qrc-autoitscript.png" alt="QRC displaying a QR Code for https://www.autoitscript.com/ in a native AutoIt GUI" width="360">
</p>

## Requirements

- AutoIt 3.3.18.0, tested with both the x86 (`AutoIt3.exe`) and x64 (`AutoIt3_x64.exe`) builds;
  `Au3Check -d` reports 0 errors and 0 warnings.
- No third-party library, bundled DLL, ActiveX, COM object or external executable. The standard
  includes `GDIPlus.au3`, `WinAPI.au3` and `Clipboard.au3` are already included by `QRC.au3`; they
  call Windows system libraries only (GDI+, GDI, kernel and user APIs).
- Text and SVG rendering are pure AutoIt string operations. PNG, BMP, HBITMAP and clipboard rendering
  require Windows because they call the GDI+ DLL.
- `$QRC_VERSION` holds the UDF version string (`'1.0.0'`); see [CHANGELOG.md](CHANGELOG.md).
- Task-oriented recipes and scanning tips are in [USAGE.md](USAGE.md).

## Why `QRC`?

A prior-art review of the English AutoIt forum (autoitscript.com/forum) and the German forum
(autoit.de) found many QR generators, but every encoder located there delegates the actual
encoding to a binary: `quricol.dll` (2012-2020), `Zint.dll` (2022), a Rust DLL built on Nayuki's
library (2024), or `BarCodeGenerator.dll` (2025). None of the threads examined implements QR
encoding in AutoIt script. See [note.md](note.md) for the full study, dates and links.

`QRC` was named to stay unambiguous next to those projects, which already use the file name
`QRCode.au3` and the function prefix `_QRCode_`:

| Item | Legacy wrappers | This project |
| --- | --- | --- |
| Include file | `QRCode.au3`, `QRCreator.au3` | `QRC.au3` |
| Function prefix | `_QRCode_`, `_QR_` | `_QRC_` |
| Constants | - | `$QRC_OBJ_*`, `$QRC_ECC_*` |
| Encoder | external DLL | pure AutoIt |

Because every public symbol is prefixed `_QRC_`, it can coexist with the older wrappers in the
same script or project without a function redefinition error. The short neutral prefix keeps calls
compact (`_QRC_Encode`, `_QRC_SavePNG`) and leaves the "reference" status to the documentation.

## Background: study of `bjguillot/qr`

Before writing this UDF, the MIT-licensed C project [bjguillot/qr](https://github.com/bjguillot/qr)
(commit `c9da869`) was studied as a compact reference implementation:

- Pure C, no dependency, no PNG library; tables are hard-coded for one configuration: ECC Q, Byte
  mode and mask 1 only.
- It ships 47 embedded examples covering versions 1 to 40, uses a table-driven layout and validates
  Reed-Solomon with test vectors.
- Its PNG writer is custom: stored (uncompressed) DEFLATE blocks with hand-written CRC32 and Adler32.
- The compiled program produced 46 PNG files (all calls except one missing demo file). All 46 decode
  with zxing-cpp and match Segno module for module in Q / Byte / mask 1.
- Two suspected defects were checked and disproved: alignment-pattern inner white modules are never
  overwritten (reserved modules are simply skipped later), and remainder bits do not leak stale
  data. All 46 matrices are exact.

What this UDF took from it: a table-driven design, test-vector validation and deterministic image
output. What had to be added for a reference implementation: all 8 masks, ECC L/M/Q/H, the 4 modes,
the 40 versions with automatic selection, N1-N4 penalty scoring, ECI, boost and several renderers.

## Files

| File | Purpose |
| --- | --- |
| `QRC.au3` | The UDF. `#include "QRC.au3"` in your script. |
| `Example.au3` | Minimal runnable example; writes `demo_output\example.png/.bmp/.svg`. |
| `GuiExample.au3` | Displays a QR Code in a native AutoIt GUI via `_QRC_GetHBITMAP()` and `STM_SETIMAGE` (no temporary file). |
| `USAGE.md` | Task-oriented cookbook (payloads, sizes, printing, GUI, clipboard, troubleshooting). |
| `CHANGELOG.md` | Version history and verification notes. |
| `Tests/Test_API.au3` | 92 self-checking encoder/API edge cases (x86 and x64). |
| `Tests/Test_Render.au3` | 65 self-checking raster/clipboard/error cases (x86 and x64). |
| `Tests/Bench.au3` | Informational timing probe for encoding and rendering. |
| `note.md` | Prior-art study of the English and German AutoIt forums. |
| `images/qrc-autoitscript.png` | Showcase screenshot of QRC in a native AutoIt GUI (decodes to https://www.autoitscript.com/). |
| `README.md` | This reference. |
| `LICENSE` | MIT license. |

## Quick start

```autoit
#include "QRC.au3"
Opt('MustDeclareVars', 1)

Local $aQR = _QRC_Encode('https://example.org', 'Q')
If @error Then Exit ConsoleWrite('error ' & @error & @CRLF)

ConsoleWrite(_QRC_ToString($aQR, 2) & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\qr.png', 8, 4)
_QRC_SetClipboard($aQR)
```

## Encoding API

### `_QRC_Encode($vData, $sEcc = 'M', $iVersion = 0, $sMode = 'auto', $iMask = -1, $bEci = False, $bBoostEcc = False)`

| Parameter | Values | Meaning |
| --- | --- | --- |
| `$vData` | non-empty String or Binary | Text is encoded as UTF-8 in byte mode; Binary is byte-mode data. |
| `$sEcc` | `'L'`, `'M'`, `'Q'`, `'H'` or `$QRC_ECC_L/M/Q/H` | Requested error correction level. Case and surrounding spaces are ignored. |
| `$iVersion` | `0` or `1..40` | `0` = smallest version that fits; otherwise forced version. |
| `$sMode` | `'auto'`, `'numeric'`/`'num'`, `'alphanumeric'`/`'alnum'`, `'byte'`/`'binary'`, `'kanji'` | `auto` picks the single mode needing the fewest bits for the chosen version. |
| `$iMask` | `-1` or `0..7` | `-1` = evaluate all masks and keep the lowest penalty; otherwise forced mask. |
| `$bEci` | `True`/`False` | Prepend ECI 26 (UTF-8). The header is 12 bits (0111 + 00011010). |
| `$bBoostEcc` | `True`/`False` | Raise the error correction level (H, then Q, then M) while the data still fits the selected version. |

Returns a QR object (1D array) on success. On failure returns `0` and sets `@error`:

| `@error` | Meaning | `@extended` |
| --- | --- | --- |
| 1 | `$vData` is not a String or Binary | 0 |
| 2 | Invalid error correction level | 0 |
| 3 | Invalid version (must be integer 0..40) | 0 |
| 4 | Invalid mask (must be integer -1..7) | 0 |
| 5 | Invalid mode | 0 |
| 6 | Data too long | Required bits at version 40 |
| 7 | Empty data | 0 |
| 8 | Data cannot be encoded in the forced mode | Mode indicator: 0 for binary input, 1 numeric, 2 alphanumeric, 8 Kanji |
| 10 | Internal codeword consistency check failed (should never occur) | 0 |

Notes:

- Auto version tries 1 to 40 and keeps the first version where the selected mode fits.
- Auto mode compares the exact bit cost of numeric, alphanumeric, byte and (when all characters are valid Shift-JIS Kanji) Kanji, for each candidate version. There is one segment only; mixed-mode segmentation is not optimized.
- Kanji mode uses Shift-JIS via Windows code page 932 and only accepts characters whose double-byte code is in the QR Kanji ranges 0x8140-0x9FFC or 0xE040-0xEBBF.
- ECI 26 is emitted before the single data segment; byte mode then carries UTF-8, as expected by decoders.
- `@error = 6` reports the overflow size in version-40 bit terms (the character-count field is 16 bits for byte mode at version 40, 14 bits for numeric, 13 for alphanumeric, 12 for Kanji).
- Data padding: up to 4 terminator zero bits, zero bits to the byte boundary, then alternating `0xEC`, `0x11` pad codewords up to capacity.

### QR object layout

The QR object is a 1D AutoIt array: metadata followed by one string per module row (`'1'` dark, `'0'` light).
A 2D matrix cannot be nested in an AutoIt array, so rows are stored as strings.

| Constant | Index | Content |
| --- | --- | --- |
| `$QRC_OBJ_VERSION` | 0 | Version 1..40 |
| `$QRC_OBJ_ECC` | 1 | Numeric level 0..3 (`$QRC_ECC_L/M/Q/H`) |
| `$QRC_OBJ_MASK` | 2 | Chosen mask 0..7 |
| `$QRC_OBJ_SIZE` | 3 | Modules per side (17 + 4 * version) |
| `$QRC_OBJ_MODE` | 4 | `'numeric'`, `'alphanumeric'`, `'byte'` or `'kanji'` |
| `$QRC_OBJ_PENALTY` | 5 | Penalty score of the chosen mask |
| `$QRC_OBJ_ECI` | 6 | `True` when ECI 26 was emitted |
| `$QRC_OBJ_DATA` | 7 | Number of data codewords |
| `$QRC_OBJ_ROW0` | 8 | First row string; row `y` is `$aQR[$QRC_OBJ_ROW0 + $y]` |

Other public constants: `$QRC_ECC_L/M/Q/H` (numeric levels 0..3) and `$QRC_VERSION` (UDF version string).

Prefer the accessors: `_QRC_GetVersion`, `_QRC_GetErrorLevel` (letter), `_QRC_GetMask`,
`_QRC_GetSize`, `_QRC_GetMode`, `_QRC_GetPenalty`, `_QRC_GetMatrix` (new 2D `[y][x]` copy, 1 = dark).
Accessors return `0`, `-1` or `''` and set `@error = 1` when given something that is not a QR object.

### Mask selection and penalty

For automatic masks, each candidate is evaluated as the complete final symbol, including the format
information bits of that candidate. The selected mask is the one with the lowest total penalty;
ties keep the lower mask number. The penalties follow the four standard rules:

- N1: 3 points for each run of at least 5 same-colored modules (`3 + run - 5`, rows and columns)
- N2: 3 points for each 2 x 2 block of one color
- N3: 40 points for each `1011101` core with 4 light modules before or after it (the quiet zone
  outside the symbol counts as light; both directions are scored)
- N4: `10 * floor(abs(dark * 20 - 10 * total) / total)` where `total = size * size`

## Rendering API

All renderers take the QR object and optional module size, border and colors. Raster functions accept
colors as `#RRGGBB`, `RRGGBB` or `0xRRGGBB` (24-bit RGB, opaque output); SVG accepts hex or CSS color
strings without `"`, `<`, `>` or `&`.

| Function | Returns | Notes |
| --- | --- | --- |
| `_QRC_ToString($aQR, $iBorder = 4, $sDark = '##', $sLight = '  ')` | String | Lines joined by `@CRLF`, no trailing line break. Border 0..64. |
| `_QRC_GetSVG($aQR, $iModuleSize = 4, $iBorder = 4, $sDark = '#000000', $sLight = '#ffffff')` | String | Crisp vector SVG; one `<path>` containing all dark runs. Module size 1..1000, border 0..64. |
| `_QRC_SaveSVG($aQR, $sPath, $iModuleSize = 4, $iBorder = 4, $sDark = '#000000', $sLight = '#ffffff')` | Path or `''` | Error 4 when the file cannot be written. |
| `_QRC_GetBMP($aQR, $iModuleSize = 8, $iBorder = 4, $sDark = '#000000', $sLight = '#ffffff')` | Binary | 24-bit bottom-up BMP file image (header + DIB). |
| `_QRC_SaveBMP($aQR, $sPath, $iModuleSize = 8, $iBorder = 4, $sDark = '#000000', $sLight = '#ffffff')` | Path or `''` | Error 4 when the file cannot be written. |
| `_QRC_SavePNG($aQR, $sPath, $iModuleSize = 8, $iBorder = 4, $sDark = '#000000', $sLight = '#ffffff')` | Path or `''` | GDI+ PNG encoder chosen explicitly; the file extension is free. |
| `_QRC_GetHBITMAP($aQR, $iModuleSize = 8, $iBorder = 4, $sDark = '#000000', $sLight = '#ffffff')` | HBITMAP or `0` | Opaque 24-bit DDB. **Caller owns it: release with `_QRC_FreeHBITMAP()`** (or raw `_WinAPI_DeleteObject()`). |
| `_QRC_FreeHBITMAP(ByRef $hBmp)` | `True`/`False` | Releases an HBITMAP from `_QRC_GetHBITMAP()` and sets `$hBmp` to `0`. Errors: 1 = not a pointer or already `0`, 2 = not a bitmap (handle untouched), 3 = delete failed (handle untouched). |
| `_QRC_SetClipboard($aQR, $iModuleSize = 8, $iBorder = 4, $sDark = '#000000', $sLight = '#ffffff')` | `True`/`False` | Replaces the clipboard with CF_DIB; Windows also exposes CF_BITMAP. |

Raster limits: module size 1..128, border 0..64, resulting image side at most 4096 pixels.
Larger requests fail fast without allocating the bitmap.

Raster error codes (`GetBMP`, `SaveBMP`, `SavePNG`, `GetHBITMAP`, `SetClipboard`):

| `@error` | Meaning |
| --- | --- |
| 1 | Bad QR object |
| 2 | Invalid module size/border, or image side above 4096 (`@extended` = computed side) |
| 3 | Color is not a supported 6-digit hex value |
| 4 | File cannot be created or saved (`SavePNG` also stores the GDI+ status in `@extended`) |
| 5 | GDI+ startup, bitmap, brush or encoder failure |
| 6 | Clipboard busy or refused the data (`SetClipboard`) |

`SaveSVG` uses the string-renderer errors (1, 2, 3) and adds error 4 for writing.
`_QRC_FreeHBITMAP` has its own errors: 1 = not a pointer or already `0`, 2 = GDI object is not a bitmap,
3 = `DeleteObject` failed; in every failure case the variable is left unchanged.
Raster functions call `_GDIPlus_Startup` / `_GDIPlus_Shutdown` themselves and are safe inside a caller
that already uses GDI+ (the standard include keeps a reference count). PNG/BMP/HBITMAP/clipboard are
Windows-only because they rely on the Windows GDI+ DLL.

## Display in a GUI

`_QRC_GetHBITMAP()` returns an opaque 24-bit `HBITMAP` that can be attached directly to a standard
AutoIt Pic control, without writing a temporary file. Send `STM_SETIMAGE` to the control handle
returned by `GUICtrlGetHandle()` (not to the control ID), with `0` (`IMAGE_BITMAP`) as `wParam`:

```autoit
#include <GUIConstantsEx.au3>
#include <StaticConstants.au3>
#include <SendMessage.au3>
#include "QRC.au3"

Opt('MustDeclareVars', 1)
Local $aQR = _QRC_Encode('https://example.org', 'M')
Local $iMod = 6, $iBorder = 4
Local $iSide = $iMod * (_QRC_GetSize($aQR) + 2 * $iBorder)
Local $hBmp = _QRC_GetHBITMAP($aQR, $iMod, $iBorder, '#000000', '#f0f0f0')
If @error Then Exit ConsoleWrite('error ' & @error & @CRLF)

Local $hGUI = GUICreate('QRC preview', $iSide + 32, $iSide + 32)
GUISetBkColor(0xf0f0f0, $hGUI)
Local $idPic = GUICtrlCreatePic('', 16, 16, $iSide, $iSide, $SS_BITMAP)
_SendMessage(GUICtrlGetHandle($idPic), $STM_SETIMAGE, 0, $hBmp)
GUISetState(@SW_SHOW, $hGUI)

While 1
	If GUIGetMsg() = $GUI_EVENT_CLOSE Then ExitLoop
WEnd

GUIDelete($hGUI)
_QRC_FreeHBITMAP($hBmp)
```

- The `HBITMAP` belongs to the caller: release it with `_QRC_FreeHBITMAP($hBmp)` after `GUIDelete()`.
  The helper checks that the handle is a bitmap and clears the variable to `0`, so a double call
  returns error 1 instead of touching a stale handle.
- The bitmap is opaque; pass the window background color as `$sLight` so the symbol blends in.
- Pixel side is `$iModuleSize * (modules + 2 * $iBorder)`; the maximum side is 4096 pixels.
- [GuiExample.au3](GuiExample.au3) is the complete runnable version, with a caption label.
- For an owner-drawn control, `_GDIPlus_BitmapCreateFromHBITMAP()` plus
  `_GDIPlus_GraphicsDrawImageRect()` works as well. SVG output has no native AutoIt control.

## Performance

Measured with `Tests/Bench.au3` on an Intel Core i5-4200M (2.50 GHz), Windows 10 Pro 10.0.19045,
AutoIt 3.3.18.0. Encoding uses forced versions, ECC M, byte mode and the payload `BENCHMARK`; rendering
uses version 10 (57 x 57 modules), module size 4, border 4. Values are milliseconds per call from one run
and are indicative (CPU load, memory pressure and antivirus scanning can move them):

| Operation | x86 (ms) | x64 (ms) |
| --- | ---: | ---: |
| `_QRC_Encode`, v1, automatic mask | 80.3 | 75.5 |
| `_QRC_Encode`, v10, automatic mask | 652.2 | 620.8 |
| `_QRC_Encode`, v25, automatic mask | 2798.7 | 2609.4 |
| `_QRC_Encode`, v40, automatic mask | 6396.5 | 6031.7 |
| `_QRC_Encode`, v1, forced mask 0 | 21.9 | 20.7 |
| `_QRC_Encode`, v10, forced mask 0 | 198.4 | 187.8 |
| `_QRC_Encode`, v25, forced mask 0 | 862.3 | 814.4 |
| `_QRC_Encode`, v40, forced mask 0 | 1982.2 | 1863.0 |
| `_QRC_ToString`, v10 | 9.9 | 9.3 |
| `_QRC_GetSVG`, v10 | 19.8 | 20.2 |
| `_QRC_GetMatrix`, v10 | 12.1 | 11.9 |
| `_QRC_GetBMP`, v10 | 76.0 | 60.8 |
| `_QRC_SaveBMP`, v10 | 74.9 | 72.3 |
| `_QRC_SavePNG`, v10 | 76.3 | 74.7 |
| `_QRC_GetHBITMAP` + `_QRC_FreeHBITMAP`, v10 | 65.5 | 84.0 |

Automatic mask selection evaluates all eight masks on the final symbol and costs roughly 3.2 to 3.7 times
a forced mask. Small symbols stay interactive (about 80 ms at version 1); a version-40 automatic-mask
encode takes about 6 seconds in pure AutoIt, so if encoding time matters at high versions force a mask
(`$iMask = 0..7`) instead of `-1`. Raster renderers include GDI+ startup and shutdown and take about
60-85 ms for version 10 at 4 pixels per module.

## Tests

Task-oriented examples, printing guidance and scanning tips are in [USAGE.md](USAGE.md).

`Tests/Test_API.au3` and `Tests/Test_Render.au3` are self-checking: each prints `FAIL ...` lines for
problems and ends with `SUMMARY pass=N fail=0`. They write temporary files under
`@TempDir\QRC_Tests\` and exercise the clipboard. Run with both AutoIt architectures:

```text
Au3Check.exe -d Tests\Test_API.au3
AutoIt3.exe Tests\Test_API.au3
AutoIt3_x64.exe Tests\Test_API.au3
AutoIt3.exe Tests\Test_Render.au3
AutoIt3_x64.exe Tests\Test_Render.au3
```

## Verification performed

- `Au3Check.exe -d QRC.au3`: 0 errors, 0 warnings.
- 145-case matrix batch (versions 1-40, ECC L/M/Q/H, all modes, forced and automatic masks, ECI 26,
  boost, UTF-8/emoji, binary, boundaries) run under both AutoIt x86 and x64 with identical output:
  - 137 cases produced the exact same modules as the corrected Segno 1.6.6 oracle.
  - 4 more cases overflow the requested version and are rejected by both encoders (141 expected
    outcomes out of 145).
  - The remaining 4 cases are automatic-mask choices that differ from Segno. Segno scores masks before
    drawing format information; this UDF scores the complete final symbol, which is also the convention
    used by Nayuki's qrcodegen and ZXing. Forced-mask output matches Segno module for module in every
    case.
- 92 encoder/API edge checks (invalid arguments, forced-mode rejection, capacity boundaries, ECI
  overhead, boost ECC, accessors, SVG argument checks) under x86 and x64.
- 65 raster/clipboard/error checks under x86 and x64 (including `_QRC_FreeHBITMAP`: normal release,
  double release, null handle, non-pointer and non-bitmap GDI object).
- Rendered PNG/BMP and the clipboard DIB decode with zxing-cpp 3.2.3; rendering is pixel-exact against
  the Segno matrix (including custom colors, border 0, module size 1 and a 4070-pixel v40 PNG).
- SVG geometry (path plus quiet zone) matches the oracle matrix; binary payload, UTF-8 + ECI, emoji and
  Kanji payloads round-trip through zxing-cpp.
- All of the above was re-run after the rename to `QRC`/`_QRC_`.
- `GuiExample.au3` was run under x86 and x64; the displayed window was captured with `PrintWindow` and
  decoded by zxing-cpp to `https://example.org/qr-reference` (level Q).
- `Tests/Bench.au3` was run under x86 and x64; the figures are in the Performance section.
- The showcase screenshot `images/qrc-autoitscript.png` was captured from a native AutoIt GUI window
  with `PrintWindow` and decoded by zxing-cpp to `https://www.autoitscript.com/` (level Q).
- The payload recipes in `USAGE.md` (URL, Wi-Fi, vCard, UTF-8 + ECI, binary, Kanji) were encoded, saved to
  PNG and decoded with zxing-cpp to confirm the expected text and bytes.

The Segno oracle was patched for its 1.6.6 padding bug: when the bit stream after the terminator is
already byte-aligned, Segno adds one extra zero byte and drops the last pad codeword. The corrected
padding follows the standard rule (zero bits to the next byte boundary, then alternate `0xEC`/`0x11`).

## Prior art

The English and German AutoIt forums were searched on 2027-01-01. The complete study, with dates,
authors, links and method, is in [note.md](note.md). Summary:

- Every QR encoder thread found there is a wrapper around a DLL or external binary:
  `quricol.dll` (English 2012-2020, German 2012-2020), `Zint.dll` (English 2022), a Rust DLL using
  Nayuki's QR library (English and German 2024) and `BarCodeGenerator.dll` (English 2025).
- The oldest English QR thread (2009) is a request for information with no encoder. The oldest
  complete English generator found is rossati's 2012 wrapper around `quricol32.dll`.
- No thread was found that implements QR Code Model 2 encoding in AutoIt script, and none of the
  wrappers combines versions 1-40, L/M/Q/H, four modes, automatic version/mode/mask, N1-N4 penalty,
  ECI 26, boost ECC and multiple renderers.

Uniqueness claim, scoped honestly: within the forum threads examined, `QRC` is the only
pure-AutoIt, full-standard QR encoder and the only one with published oracle-verified results for all
40 versions. Private code and unindexed posts cannot be ruled out.

## Scope and limitations

- Single-segment encoding: no automatic mixed-mode splitting for the absolute shortest bit stream.
- No Structured Append, FNC1, Micro QR, Model 1, or ECI designators other than 26.
- Auto version/mode is optimised greedily (first fitting version with its cheapest single mode).
- Raster output is limited to 4096 pixels per side; SVG has no such limit (up to module size 1000).
- Only Windows is supported for raster rendering. Text and SVG rendering are pure string operations.

## Credit

The design was informed by studying the small MIT-licensed C project
[bjguillot/qr](https://github.com/bjguillot/qr): its compact table-driven layout, its test-vector
approach and its custom stored-DEFLATE PNG writer were useful lessons, while this UDF adds full mode,
version, ECC, mask and renderer coverage. Segno 1.6.6 and zxing-cpp 3.2.3 were used only as
independent test oracles, not as runtime dependencies.

## Author

Numeric1 (Kalilou Sagnon) - GitHub: https://github.com/Numeric3

## License

MIT - Copyright (c) 2026-2027 Numeric1 (Kalilou Sagnon). See `LICENSE`.
