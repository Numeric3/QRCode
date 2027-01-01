# Prior-art study: QR Code UDFs on the AutoIt forums

Study date: 2027-01-01
Question: is `QRC.au3` the reference QR Code UDF in AutoIt, and what came before it?

This note records the evidence found on the two main AutoIt communities:

- English forum: https://www.autoitscript.com/forum/
- German forum: https://autoit.de/

It answers three questions:

1. Which QR Code encoder threads exist there?
2. Do any of them encode QR Code in AutoIt script, or do they all wrap a binary?
3. What makes `QRC` different, and how should it be named so it stays unambiguous?

## 1. Method

Searches were run while logged out, through the forums' own search pages, then each relevant
thread was opened and its first post read.

English forum (Invision Community):

- Title search for `"QR Code"` (exact phrase): 5 topics.
- Title search for `QRCode`: 4 topics.
- Title search for `Barcode`: 39 topics, filtered to QR-related ones.
- Phrase search for `"QR Code"` in title and body to catch threads whose titles omit the term.
- Follow-up links inside the threads (for example BugFix's 2012 thread embeds rossati's 2012 thread).

German forum (WoltLab):

- Search for `QRCode`, `quricol` and `QR-Code`, sorted by time both ascending and descending.
- Old threads referenced by the newer ones were opened as well (`QR-Code Creator` 2012).

Limits of the method:

- Forum search indexes only what is posted and indexed. Private scripts, attachments that were not
  opened, unindexed posts and code hosted elsewhere cannot be ruled out.
- For every encoder thread below, the first post and its stated technique were read; the actual DLL
  source code was not audited. The claim "it is a wrapper" is based on the author's own description.
- The survey is limited to the two forums requested. It is not a claim about the whole internet.

## 2. English forum (autoitscript.com/forum)

| Date (first post) | Thread | Author | Technique stated by the author |
| --- | --- | --- | --- |
| 2009-11-29 | [qr code implementation help](https://www.autoitscript.com/forum/topic/106086-qr-code-implementation-help/) | jennico | Question asking how QR encoding works; no encoder posted. |
| 2012-06-01 | [Barcode - UDF](https://www.autoitscript.com/forum/topic/141103-barcode-udf/) | Zedna | 1D barcodes only (Code 128, EAN 8/13, 2 of 5, Code 39) via TTF fonts. No QR. |
| 2012-06-10 | [QR Code](https://www.autoitscript.com/forum/topic/141346-qr-code/) | rossati | AutoIt wrapper around `quricol32.dll` (Quricol library by Serhiy Perevoznyk); outputs BMP and PNG; no clipboard support. |
| 2012-12-21 | [QR Code Creator (based on script by rossati)](https://www.autoitscript.com/forum/topic/146872-qr-code-creator-based-on-script-by-rossati/) | BugFix | Based on rossati's thread; DLL embedded as a binary string in the `.au3` (about 447 kB); GUI; PNG/BMP/clipboard; observed maximum about 3049 characters. |
| 2015-04-29 | [Barcode Generators](https://www.autoitscript.com/forum/topic/170087-barcode-generators/) | willichan | The `CodeQR` part wraps `quricol32.dll` (author: "just an implementation of a QRcode dll"). Other functions are 1D barcodes. |
| 2017-07-01 | [is it possible to decode (read) QR code?](https://www.autoitscript.com/forum/topic/189202-is-it-possible-to-decode-read-qr-code/) | Inververs | Decoding question, not an encoder. |
| 2020-05-03 | [QRCreator-UDF and Apps](https://www.autoitscript.com/forum/topic/202621-qrcreator-udf-and-apps-qrcreatorui-gui-and-qrcreatorci-commandline-interface/) | BugFix | `QRCreator.au3` wrapper around the newer 32/64-bit `quricol.dll`; PNG, BMP, HBITMAP, clipboard; GUI and CLI. |
| 2020-11-24 | [Reading a swiss qrcode](https://www.autoitscript.com/forum/topic/204483-reading-a-swiss-qrcode/) | loulou2522 | Decoding/reading question, not an encoder. |
| 2022-06-30 | [Zint UDF v0.70 build 2026-07-29 beta](https://www.autoitscript.com/forum/topic/208438-zint-udf-v070-build-2026-07-29-beta/) | UEZ | AutoIt wrapper around `Zint.dll` (Zint library by Robin Stuart, v2.15.09 at first post). |
| 2024-07-02 | [QRCode UDF](https://www.autoitscript.com/forum/topic/212032-qrcode-udf/) | Kanashius | AutoIt front end plus a DLL written in Rust, itself using Project Nayuki's QR Code generator library. Exposes `_QRCode_StartUp`, `_QRCode_GetQRCode`, `_QRCode_GetBitmap`, `_QRCode_DrawQRCode`, `_QRCode_ConsoleWrite`, `_QRCode_GetSize`, `_QRCode_GetECLMaxLoss`. |
| 2024-07-02 | [QRCode generator cli](https://www.autoitscript.com/forum/topic/212033-qrcode-generator-cli/) | Kanashius | Console front end built on the 2024 QRCode UDF (Rust DLL). |
| 2024-07-02 | [Wifi QRCode generator](https://www.autoitscript.com/forum/topic/212034-wifi-qrcode-generator/) | Kanashius | WiFi login QR generator built on the same 2024 QRCode UDF (Rust DLL). |
| 2025-04-30 | [BarCode Generator (QR/Code128/Code39/EAN128) Dll/CLI for Autoit](https://www.autoitscript.com/forum/topic/212865-barcode-generator-qrcode128code39ean128-dllcli-for-autoit/) | Trong | Guide for calling `BarCodeGenerator.dll` (QR and 1D formats) from AutoIt. |

Other threads mentioning QR codes were applications, support questions, barcode scanners or
unrelated posts (the phrase search returns 58 topics in total); none of the others was a QR encoder.

## 3. German forum (autoit.de)

| Date (first post) | Thread | Author | Technique stated by the author |
| --- | --- | --- | --- |
| 2012-11-21 | [QR-Code Creator](https://autoit.de/thread/33947-qr-code-creator/) | BugFix | GUI around `quricol32.dll`; DLL embedded as a binary string in the `.au3` (about 458 kB download); clipboard, BMP, PNG; requires `#AutoIt3Wrapper_UseX64=N`; notes a 3049-character limit of the DLL. |
| 2012-12-22 | [QR-Code Dll - Uebergabe Errorlevel-Parameter, Aufruf: DestroyBuffer() ?](https://autoit.de/thread/35197-qr-code-dll-%C3%BCbergabe-errorlevel-parameter-aufruf-destroybuffer/) | (help thread) | DllCall usage of `quricol32.dll`; asks how to pass the error correction level and how to call `DestroyBuffer()`. |
| 2020-05-01 | [QRCode.au3 & QRCodeUI.au3 & QRCreatorCI.au3 mit aktueller quricol.dll (32 & 64 bit) integriert](https://autoit.de/thread/86911-qrcode-au3-qrcodeui-au3-qrcreatorci-au3-mit-aktueller-quricol-dll-32-64-bit-inte/) | BugFix | Official German thread for the same `quricol.dll` wrapper as the English 2020 thread; `_QR_generatePNG`, `_QR_generateBMP`, `_QR_getHBitmap`, `_QR_copyToClipboard`, `_QR_FileDefault`, `_QR_getLastCall`. |
| 2022-06-21 | [Hilfestellung bei DllCall der zint.dll](https://autoit.de/thread/87719-hilfestellung-bei-dllcall-der-zint-dll/) | Schnuffel / BugFix | Help with `DllCall` structures for `zint.dll` (Data Matrix); not a pure AutoIt encoder. |
| 2023-09-18 | [QR-Code mit Logo und Beschreibung](https://autoit.de/thread/88138-qr-code-mit-logo-und-beschreibung/) | mumpel | Question about logos/description using BugFix's `quricol.dll` wrapper; answer notes that `quricol.dll` does not support such artistic codes. |
| 2024-07-02 | [QRCode UDF](https://autoit.de/thread/88361-qrcode-udf/) | Kanashius | German mirror of the English 2024 QRCode UDF; explicitly uses the Rust DLL based on Nayuki's library. |
| 2024-07-15 | [CMD-Version QRCode.au3 & QRCodeUI.au3 & QRCreatorCI.au3 "Multiline"](https://autoit.de/thread/88370-cmd-version-qrcode-au3-qrcodeui-au3-qrcreatorci-au3-multiline/) | (help thread) | Usage question about BugFix's `quricol.dll` CLI, not a new encoder. |
| 2026-12-01 | [QR-Code (Bankueberweisung)](https://autoit.de/thread/88566-qr-code-bank%C3%BCberweisung/) | entsel | Help thread building an EPC payment QR payload with BugFix's `QRCreator.au3` (`quricol.dll`). |

No German thread was found that encodes QR Code in AutoIt script. Every encoder-related thread
relies on `quricol.dll`, `zint.dll` or the 2024 Rust DLL.

## 4. What the prior art actually is

All QR encoders found fall into one of four families:

| Family | Where | What AutoIt does | What a binary does |
| --- | --- | --- | --- |
| Quricol | English 2012, 2012, 2015, 2020; German 2012, 2012, 2020, 2023, 2024, 2026 | GUI, file/clipboard output, DllCall | `quricol.dll` encodes and renders |
| Zint | English 2022; German 2022 | DllCall wrapper, settings | `Zint.dll` encodes and renders |
| Rust DLL + Nayuki | English and German 2024 (plus CLI/WiFi front ends) | GUI/console front end, GDI+ drawing of returned modules | Rust DLL encodes |
| BarCodeGenerator.dll | English 2025 | DllCall wrapper | DLL encodes and renders |

Consequences:

- In all of them, the QR encoding logic (data encoding, Reed-Solomon, placement, masking) lives in a
  compiled binary shipped or downloaded separately. The AutoIt file alone cannot produce a symbol.
- The two most recent families (2024, 2025) are still DLL wrappers; the 2024 thread even explains
  that an `.exe` was replaced by a `.dll` for speed. None moves the encoder into AutoIt.
- The oldest English QR encoder thread (2012) already relies on `quricol32.dll`; the 2009 thread is
  only a request for information. No pure-AutoIt implementation appears between 2009 and 2027 in
  the threads examined.

## 5. Naming collision and resolution

The review found two established naming conventions that the new UDF originally shared:

- `QRCode.au3` is the include name used by BugFix's German `quricol.dll` wrapper thread (2020) and by
  Kanashius's 2024 wrapper package.
- `_QRCode_` is the function prefix of Kanashius's 2024 UDF, including the exact function name
  `_QRCode_GetSize`, which the new UDF also used.

Sharing those names would make the new UDF ambiguous at best and impossible to include next to the
2024 wrapper at worst (AutoIt rejects two functions with the same name). To make the project unique
and unambiguous, it was renamed to a short, neutral `QRC` identity. (An intermediate name,
`QRCodeRef`/`_QRCodeRef_`, was shortened to `_QRC_` so calls stay compact and the "reference" status
lives in the documentation rather than in every API symbol.)

| Before | After |
| --- | --- |
| File `QRCode.au3` | File `QRC.au3` |
| Prefix `_QRCode_` | Prefix `_QRC_` |
| Private functions `__QRCode_*` | Private functions `__QRC_*` |
| Constants `$QR_OBJ_*`, `$QR_ECC_*` | Constants `$QRC_OBJ_*`, `$QRC_ECC_*` |
| Internal tables `$__g_*QRCode*` | Internal tables `$__g_*QRC*` |

The repository itself is named `QRCode` (as requested), while the UDF file and all its public
symbols carry the `QRC` identity. `_QRC_` shares no prefix with either prior-art family (`_QR_*` and
`_QRCode_*`), so no function name can collide, and a GitHub code search on 2027-01-01 returned no
AutoIt occurrence of `_QRC_`. The final `QRC` code was re-validated: Au3Check, 145-case batch (x86
and x64 identical), 92 API checks (x86 and x64) and 61 render checks (x86 and x64) all pass.

## 6. What makes QRC the reference

| Criterion | Prior art found | QRC |
| --- | --- | --- |
| QR encoder written in AutoIt | none found | yes, complete Model 2 encoder |
| Runtime dependencies | quricol.dll, Zint.dll, Rust DLL, BarCodeGenerator.dll | none; standard AutoIt includes only |
| Versions | delegated to DLL (not exposed as an AutoIt encoder) | 1-40, tested against an oracle for every version |
| Error correction | delegated to DLL | L, M, Q, H, plus optional boost |
| Modes | delegated to DLL | numeric, alphanumeric, byte, Kanji, automatic selection |
| Mask | delegated to DLL | 0-7 forced, or automatic using N1-N4 penalty on the final symbol |
| ECI | not exposed by the wrappers examined | optional ECI 26 (UTF-8) |
| Input | text | String (UTF-8) or arbitrary Binary |
| Outputs | files/clipboard/GDI+ bitmap | ASCII, SVG, 24-bit PNG, 24-bit BMP, HBITMAP, clipboard, plus 2D matrix copy |
| Published verification | feature descriptions in forum posts | 145-case oracle batch, 92 API checks, 61 render checks, x86/x64 identical, zxing-cpp decoding |

Scoped claim: within the English and German forum threads examined on 2027-01-01, `QRC` is
the only pure-AutoIt, full-standard QR Code Model 2 encoder, and the only one whose results are
published together with oracle-verified tests for all 40 versions. It cannot be proven that no
private or unindexed pure-AutoIt implementation exists elsewhere.

The older wrappers remain valid tools for their users; they are simply not AutoIt encoders. Because
`QRC` uses its own file name and prefix, it does not replace or conflict with them.

## 7. Independent verification of QRC

- `Au3Check.exe -d QRC.au3` and `Example.au3`: 0 errors, 0 warnings.
- 145-case batch (versions 1-40, L/M/Q/H, modes, forced/auto masks, ECI, boost, UTF-8, emoji,
  binary, capacity boundaries), x86 and x64 outputs identical:
  - 137 exact matches with the corrected Segno 1.6.6 oracle;
  - 4 overflows rejected by both AutoIt and Segno (141 expected outcomes of 145);
  - 4 automatic-mask differences only, because Segno scores masks before drawing format bits while
    this UDF scores the complete final symbol (the Nayuki/ZXing convention). Every forced-mask case
    matches Segno module for module.
- 56 forced-mask cases across 7 messages checked against a reference penalty calculation: 0
  mismatches.
- 92 API/edge checks and 61 raster/clipboard checks: all pass on x86 and x64.
- Rendered PNG/BMP and the clipboard DIB decode with zxing-cpp 3.2.3; rendering is pixel-exact
  against the Segno matrix; SVG geometry matches; binary payload, UTF-8 with ECI, emoji and Kanji
  round-trip.

Segno 1.6.6 needed a padding patch to serve as oracle (when the post-terminator bit stream is
already byte-aligned it adds an extra zero byte and drops the last pad codeword); the UDF follows
the ISO rule (zero bits to the next byte boundary, then alternating `0xEC`/`0x11`).

## 8. Sources

English forum threads are listed in section 2 with their canonical topic URLs. German forum
threads are listed in section 3. BugFix's 2012 and 2020 threads are cross-posted in both
communities. Access date for all pages: 2027-01-01.

Historical note: the `quricol` library referenced by the 2012-2020 threads is by Serhiy Perevoznyk
(`perevoznyk/quricol`); Zint is by Robin Stuart (zint.org.uk); the 2024 Rust wrapper uses Project
Nayuki's QR Code generator library (nayuki.io). The independent study of `bjguillot/qr` that led to
this implementation is summarized in the repository README.
