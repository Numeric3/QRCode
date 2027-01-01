# QRC usage guide

Task-oriented recipes for `QRC.au3` (version 1.0.0). The API reference, error-code tables and
verification data are in [README.md](https://github.com/Numeric3/QRCode/blob/main/README.md); this guide shows how to get things done. Every payload
recipe below was encoded, saved to PNG and decoded with zxing-cpp as part of the 1.0.0 checks.

All examples assume the following two lines, except the GUI example which repeats them:

```autoit
#include "QRC.au3"
Opt('MustDeclareVars', 1)
```

## 1. Workflow

```text
data (String or Binary)
  -> _QRC_Encode(...)            returns a QR object (AutoIt array) or 0 with @error
  -> _QRC_GetVersion / ...       inspect the symbol
  -> _QRC_ToString / GetSVG / GetBMP / GetHBITMAP / SavePNG / SaveBMP / SaveSVG / SetClipboard
```

The QR object is self-contained: the renderers and accessors only need that array. Keep the array while
you need it; it is ordinary AutoIt data and is released by the garbage collector.

## 2. Recipe: URL for screen or print

```autoit
Local $aQR = _QRC_Encode('https://example.org/qr-reference', 'Q', 0, 'auto', -1, False, True)
If @error Then Exit ConsoleWrite('encode error ' & @error & ' @extended=' & @extended & @CRLF)

Local $sPng = _QRC_SavePNG($aQR, @ScriptDir & '\qr_url.png', 8, 4)
If @error Then ConsoleWrite('PNG error ' & @error & ' @extended=' & @extended & @CRLF)

ConsoleWrite('version=' & _QRC_GetVersion($aQR) & ' ecc=' & _QRC_GetErrorLevel($aQR) & _
		' mask=' & _QRC_GetMask($aQR) & ' modules=' & _QRC_GetSize($aQR) & @CRLF)
```

This produces version 3, level Q, mask 4, 29 x 29 modules, and `qr_url.png` at 296 x 296 pixels
(module 8, border 4). `$iVersion = 0` picks the smallest version; `$sMode = 'auto'` picks the cheapest
single mode; `$iMask = -1` scores all eight masks; `$bBoostEcc = True` raises Q to H if it still fits
the selected version (it does not for this URL).

## 3. Recipe: Wi-Fi network

The common Wi-Fi payload format is `WIFI:T:<auth>;S:<ssid>;P:<password>;;` where `<auth>` is `WPA`,
`WEP` or `nopass`. Escape `;`, `,`, `:` and `\` inside values with a backslash, and quote a value if
the SSID or password is hexadecimal. Add `H:true;` for a hidden network.

```autoit
Local $sSsid = 'MyNetwork'
Local $sPass = 'secret123'
Local $sWifi = 'WIFI:T:WPA;S:' & $sSsid & ';P:' & $sPass & ';;'
Local $aQR = _QRC_Encode($sWifi, 'M', 0, 'byte', -1)
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\wifi.png', 8, 4)
```

Remember that anyone who scans the code reads the password. Re-generate the code when the password
changes.

## 4. Recipe: vCard contact

```autoit
Local $sVcard = 'BEGIN:VCARD' & @CRLF & 'VERSION:3.0' & @CRLF & 'N:Doe;John;;;' & @CRLF & _
		'FN:John Doe' & @CRLF & 'ORG:Example' & @CRLF & 'TEL:+22300000000' & @CRLF & _
		'EMAIL:john@example.org' & @CRLF & 'END:VCARD'
Local $aQR = _QRC_Encode($sVcard, 'M', 0, 'byte', -1)
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\vcard.png', 8, 4)
```

Use `@CRLF` line endings (vCard 3.0) and keep the payload compact: every extra field can push the symbol
to a larger version and smaller modules.

## 5. Recipe: non-ASCII text with ECI 26

AutoIt strings are converted to UTF-8 bytes in byte mode. Adding the ECI 26 designator (`$bEci = True`,
12 bits) tells the scanner that the bytes are UTF-8. Without it, some decoders guess ISO-8859-1 and
display accented characters incorrectly.

```autoit
; "Gr" + u-umlaut + sharp-s + "e", a space, then the CJK ideographs U+4E2D and U+6587.
Local $sText = 'Gr' & ChrW(0xFC) & ChrW(0xDF) & 'e ' & ChrW(0x4E2D) & ChrW(0x6587)
Local $aQR = _QRC_Encode($sText, 'M', 0, 'byte', -1, True) ; True = ECI 26 (UTF-8)
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\utf8_eci.png', 8, 4)
```

`ChrW` keeps this source file ASCII while producing the intended Unicode string. The decoded text is
the original string; the object reports `$aQR[$QRC_OBJ_ECI] = True`.

## 6. Recipe: Kanji mode

Kanji mode packs Shift-JIS double-byte characters into 13 bits instead of 16. The encoder converts each
character to code page 932 internally; all characters must be valid Shift-JIS double-byte characters,
otherwise forced Kanji mode returns `@error = 8`.

```autoit
Local $i, $sKanji = ''
For $i = 1 To 8
	$sKanji &= ChrW(0x70B9) ; U+70B9
Next
Local $aQR = _QRC_Encode($sKanji, 'M', 0, 'kanji', -1)
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\kanji.png', 8, 4)
```

For mixed Japanese text (Kanji plus Hiragana, Katakana or ASCII), use `'auto'` or `'byte'` with
`$bEci = True` instead; there is only one segment per symbol.

## 7. Recipe: binary payload

Binary input is encoded as raw bytes in byte mode, without UTF-8 conversion. Leave `$bEci` at its
default `False`: ECI 26 declares UTF-8 text and is not meaningful for arbitrary binary data. Use binary
input for custom protocols or fixed binary records; scanners that display text may show the bytes
differently, but the decoded bytes are exact.

```autoit
Local $bData = Binary('0x00010203FEFF')
Local $aQR = _QRC_Encode($bData, 'M', 0, 'byte', -1)
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\binary.png', 8, 4)
```

## 8. Choosing the error correction level

| Level | Recovery capacity (approximate) | Typical use |
| --- | --- | --- |
| L | about 7 percent | clean digital displays, code shown large |
| M | about 15 percent | default for screens and general use |
| Q | about 25 percent | print, stickers, labels handled by people |
| H | about 30 percent | industrial labels, dirty or damaged surfaces, small prints |

Higher levels need more codewords, so the symbol may grow to a larger version or need bigger modules.
Boost ECC (`$bBoostEcc = True`) is a convenience for when you request a minimum level and accept a
stronger one if it still fits the selected version:

```autoit
Local $aQR = _QRC_Encode('HELLO', 'M', 0, 'alphanumeric', -1, False, True)
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
ConsoleWrite('effective ECC: ' & _QRC_GetErrorLevel($aQR) & @CRLF) ; prints H
```

With `$iVersion = 0` the version is chosen for the requested level first, then boost tries H, then Q,
then M inside that version. Read the effective level with `_QRC_GetErrorLevel()`.

## 9. Choosing module size, border and pixel size

Pixel side = `$iModuleSize * (modules + 2 * $iBorder)`. The default border is 4 modules (the standard
quiet zone); keep it unless you have a tight layout and test the result.

| Version | Modules | Total with border 4 | Side at 4 px/module | Side at 8 px/module |
| --- | ---: | ---: | ---: | ---: |
| 1 | 21 | 29 | 116 | 232 |
| 10 | 57 | 65 | 260 | 520 |
| 25 | 117 | 125 | 500 | 1000 |
| 40 | 177 | 185 | 740 | 1480 |

```autoit
Local $aQR = _QRC_Encode('BENCHMARK', 'M', 10, 'byte', -1)
Local $iModules = _QRC_GetSize($aQR) ; 57 for version 10
Local $iSide = 8 * ($iModules + 2 * 4) ; module 8, border 4 -> 520 px
ConsoleWrite($iModules & ' modules -> ' & $iSide & ' px' & @CRLF)
```

- On screen, 3-4 pixels per module is a practical minimum and 6-8 pixels is comfortable.
- In print, start around 0.4-0.5 mm per module, then test with the actual printer and phones. For a
  30 mm wide symbol, version 3 with border 4 has 37 modules, so each module gets 30 / 37 = 0.81 mm.
- Raster limits: module size 1-128, border 0-64, image side at most 4096 pixels. Version 40 with
  border 4 allows at most module size 22 (4070 px). SVG has no such limit (module size up to 1000).
- PNG/BMP output is opaque 24-bit; there is no alpha channel.

## 10. Colors and contrast

Raster functions accept `#RRGGBB`, `RRGGBB` or `0xRRGGBB`; SVG accepts hex or CSS color strings without
`"`, `<`, `>` or `&`. Keep dark modules on a light background: the standard assumes dark on light, and
while some modern decoders read inverted symbols, many older ones do not.

```autoit
Local $aQR = _QRC_Encode('STYLE', 'M')
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\brand.png', 8, 4, '#0B2A4A', '#FFFFFF')
```

For a GUI, pass the window background color as `$sLight` so the symbol blends into the dialog.

## 11. Display in a GUI

Attach the `HBITMAP` from `_QRC_GetHBITMAP()` to a standard Pic control with `STM_SETIMAGE` sent to the
control handle (`GUICtrlGetHandle`), not to the control ID. Destroy the window before freeing the bitmap.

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

`GuiExample.au3` is the complete runnable version with a caption label.

## 12. Exporting files, SVG and clipboard

```autoit
Local $aQR = _QRC_Encode('PAYLOAD', 'Q')
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
_QRC_SavePNG($aQR, @ScriptDir & '\print.png', 10, 4) ; 10 px per module, border 4
_QRC_SaveSVG($aQR, @ScriptDir & '\web.svg', 4, 4) ; vector for the web
If Not _QRC_SetClipboard($aQR, 8, 4) Then ConsoleWrite('clipboard error ' & @error & @CRLF)
```

- `_QRC_SavePNG` uses the GDI+ PNG encoder explicitly; the file extension is free. Good for print and
  documents.
- `_QRC_SaveBMP` writes a 24-bit BMP; `_QRC_GetBMP` returns the same image as binary.
- `_QRC_GetSVG` returns a string (embed it directly in HTML); `_QRC_SaveSVG` writes it to a file.
- `_QRC_SetClipboard` puts a CF_DIB on the clipboard (Windows also exposes CF_BITMAP), so Paint, Word,
  Office and browsers can paste it directly. It replaces the current clipboard contents; if the
  clipboard is busy it retries up to 5 times and then returns `@error = 6`.
- HBITMAP lifecycle:

```autoit
Local $aQR = _QRC_Encode('https://example.org', 'M')
Local $hBmp = _QRC_GetHBITMAP($aQR, 6, 4)
If @error Then Exit ConsoleWrite('error ' & @error & @CRLF)
; ... use $hBmp in a control, then destroy the control/window first ...
If Not _QRC_FreeHBITMAP($hBmp) Then ConsoleWrite('free error ' & @error & @CRLF)
ConsoleWrite('handle after free: ' & $hBmp & @CRLF) ; prints 0
```

`_QRC_FreeHBITMAP` checks that the handle is a bitmap and sets the variable to 0. Calling it again on the
same variable returns `@error = 1` instead of releasing a stale handle.

## 13. Inspect a symbol

```autoit
Local $aQR = _QRC_Encode('https://example.org/qr-reference', 'Q')
If @error Then Exit ConsoleWrite('encode error ' & @error & @CRLF)
ConsoleWrite('version ' & _QRC_GetVersion($aQR) & ', ECC ' & _QRC_GetErrorLevel($aQR) & _
		', mode ' & _QRC_GetMode($aQR) & ', mask ' & _QRC_GetMask($aQR) & _
		', penalty ' & _QRC_GetPenalty($aQR) & ', modules ' & _QRC_GetSize($aQR) & @CRLF)
Local $aMatrix = _QRC_GetMatrix($aQR) ; [y][x], 1 = dark, 0 = light, no quiet zone
ConsoleWrite('top-left module: ' & $aMatrix[0][0] & @CRLF) ; 1 (finder pattern)
```

For a quick console preview use `_QRC_ToString($aQR, 1, '#', ' ')` (one character per module, border 1).
The raw rows are also readable directly: row `y` is `$aQR[$QRC_OBJ_ROW0 + $y]`, a string of `0`/`1`.

## 14. Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| Nothing scans on screen | modules too small, wrong scaling, missing quiet zone | raise module size (6-8 px), save at final pixel size, keep border 4; do not smooth-scale a PNG |
| Scans on a phone, not on an older scanner | inverted colors, ECI not understood, very dense symbol | dark on light colors, test with and without `$bEci`, shorten data or lower version |
| Accented or CJK text is garbled | bytes read as ISO-8859-1 | encode with `$bEci = True` (ECI 26) and byte mode |
| Print does not scan | modules below roughly 0.4 mm, low printer contrast | use a lower version or a larger label, raise ECC for wear, test the actual print |
| GUI shows a white rectangle around the code | `$sLight` differs from the window background | pass the window background color as `$sLight` |
| `_QRC_Encode` returns `@error = 6` | data too long for the requested version | use `$iVersion = 0` or a bigger version; `@extended` is the required bit count |
| `_QRC_Encode` returns `@error = 8` | data invalid for the forced mode | lowercase in alphanumeric, non-Kanji in kanji: use `'auto'` or `'byte'` |
| Raster call returns `@error = 2` | module/border out of range or side above 4096 | reduce module size or border; `@extended` is the computed side |
| Raster call returns `@error = 4` | file cannot be created or saved | check the folder exists and is writable |
| `_QRC_SetClipboard` returns `@error = 6` | clipboard busy | retry after a short delay |
| Encoding takes seconds at high versions | automatic mask scoring of all eight masks | force a mask (`$iMask = 0..7`) or use a smaller version; see Performance in README.md |

## 15. Error handling convention

Every function returns a value and sets `@error` (and sometimes `@extended`); the complete tables are in
[README.md](https://github.com/Numeric3/QRCode/blob/main/README.md). A typical pattern:

```autoit
Local $aQR = _QRC_Encode('https://example.org', 'M')
If @error Then
	ConsoleWrite('encode failed: @error=' & @error & ' @extended=' & @extended & @CRLF)
Else
	If Not _QRC_SavePNG($aQR, @ScriptDir & '\qr.png', 8, 4) Then
		ConsoleWrite('PNG failed: @error=' & @error & ' @extended=' & @extended & @CRLF)
	EndIf
EndIf
```

## 16. Version and compatibility

- `$QRC_VERSION` is `'1.0.0'`; see [CHANGELOG.md](https://github.com/Numeric3/QRCode/blob/main/CHANGELOG.md).
- Tested with AutoIt 3.3.18.0, x86 and x64, on Windows 10. Text and SVG rendering are pure string
  operations; PNG/BMP/HBITMAP/clipboard require Windows (GDI+).
- Single-segment encoder: no mixed-mode splitting, Structured Append, FNC1/GS1, Micro QR or ECI
  designators other than 26.
- Automatic mask scoring evaluates the complete final symbol (format bits included), following the
  Nayuki/ZXing convention; this can differ from Segno's pre-format scoring on rare inputs. Forced masks
  produce identical symbols in every tested case.

## 17. Migrating from DLL wrappers

The AutoIt QR wrappers published before QRC all delegate encoding to a DLL (see [note.md](https://github.com/Numeric3/QRCode/blob/main/note.md)).
Replacing one with QRC removes the DLL dependency and the 32/64-bit DLL selection:

| Wrapper family | Typical calls before | With QRC |
| --- | --- | --- |
| Quricol (`rossati`, BugFix `QRCreator.au3`) | `DllOpen("quricol32.dll")` or embedded DLL binary, `_QR_generatePNG`, `_QR_generateBMP`, `_QR_getHBitmap`, `_QR_copyToClipboard` | `_QRC_SavePNG`, `_QRC_SaveBMP`, `_QRC_GetHBITMAP` with `STM_SETIMAGE`, `_QRC_SetClipboard`; delete the DLL file, binary string and `#AutoIt3Wrapper_UseX64=N` workaround |
| Zint (`UEZ` Zint UDF) | `Zint.dll` wrapper calls with a symbology switch | `_QRC_Encode` plus a renderer for QR Code only; QRC does not replace Zint's 1D, Data Matrix or other symbologies |
| Rust DLL + Nayuki (Kanashius `QRCode.au3`) | `_QRCode_StartUp`, `_QRCode_GetQRCode` / `_QRCode_GetBitmap` / `_QRCode_DrawQRCode`, `_QRCode_ConsoleWrite`, `_QRCode_GetSize` | `#include "QRC.au3"` (no startup call), `_QRC_Encode` gives the QR object, `_QRC_GetHBITMAP` or `_QRC_SavePNG`, `_QRC_ToString`, `_QRC_GetSize` |
| `BarCodeGenerator.dll` (Trong) | `DllCall` wrapper for QR and 1D formats | `_QRC_Encode` plus a renderer for QR Code only; keep the DLL for the 1D formats |

General points when porting:

- Error handling changes from DLL return codes to `@error` / `@extended`; port the checks around each
  call (see section 15 and the tables in [README.md](https://github.com/Numeric3/QRCode/blob/main/README.md)).
- The QR object is plain AutoIt data. There is no global handle to destroy and no shutdown call; only an
  `HBITMAP` from `_QRC_GetHBITMAP()` needs `_QRC_FreeHBITMAP()`.
- ECC, mode, version and mask are arguments of `_QRC_Encode`; read the effective values back with
  `_QRC_GetErrorLevel`, `_QRC_GetMode`, `_QRC_GetVersion` and `_QRC_GetMask`.
- QRC does not draw logos, captions or styled frames inside the symbol; compose those around the
  rendered image in your GUI or document.
