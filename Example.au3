#include "QRC.au3"
Opt('MustDeclareVars', 1)

; 1. Encode: smallest version, automatic mode and mask, boost error correction when it fits.
Local $aQR = _QRC_Encode('https://example.org/qr-reference', 'Q', 0, 'auto', -1, False, True)
If @error Then
	ConsoleWrite('Encode failed: @error=' & @error & ' @extended=' & @extended & @CRLF)
	Exit 1
EndIf

ConsoleWrite('Version : ' & _QRC_GetVersion($aQR) & @CRLF)
ConsoleWrite('ECC     : ' & _QRC_GetErrorLevel($aQR) & @CRLF)
ConsoleWrite('Mode    : ' & _QRC_GetMode($aQR) & @CRLF)
ConsoleWrite('Mask    : ' & _QRC_GetMask($aQR) & ' (penalty ' & _QRC_GetPenalty($aQR) & ')' & @CRLF)
ConsoleWrite('Size    : ' & _QRC_GetSize($aQR) & ' x ' & _QRC_GetSize($aQR) & ' modules' & @CRLF)
ConsoleWrite('Codewords: ' & $aQR[$QRC_OBJ_DATA] & ' data codewords, ECI=' & $aQR[$QRC_OBJ_ECI] & @CRLF & @CRLF)

; 2. ASCII preview in the console (border 1, compact one-character modules).
ConsoleWrite(_QRC_ToString($aQR, 1, '#', ' ') & @CRLF & @CRLF)

; 3. Save files next to this script, in a demo_output subfolder.
Local $sDir = @ScriptDir & '\demo_output'
DirCreate($sDir)

Local $sFile = _QRC_SavePNG($aQR, $sDir & '\example.png', 8, 4)
If @error Then ConsoleWrite('PNG failed: @error=' & @error & ' @extended=' & @extended & @CRLF)

$sFile = _QRC_SaveBMP($aQR, $sDir & '\example.bmp', 8, 4)
If @error Then ConsoleWrite('BMP failed: @error=' & @error & ' @extended=' & @extended & @CRLF)

$sFile = _QRC_SaveSVG($aQR, $sDir & '\example.svg', 4, 4)
If @error Then ConsoleWrite('SVG failed: @error=' & @error & ' @extended=' & @extended & @CRLF)

ConsoleWrite('Files written to: ' & $sDir & @CRLF)

; 4. Other useful calls (not run here to avoid side effects):
;    _QRC_SetClipboard($aQR)              ; CF_DIB + automatic CF_BITMAP, paste into Office/Paint
;    $hBitmap = _QRC_GetHBITMAP($aQR)     ; caller must free it: _WinAPI_DeleteObject($hBitmap)
;    $bBmp = _QRC_GetBMP($aQR)            ; 24-bit BMP file image as binary
;    $aMatrix = _QRC_GetMatrix($aQR)      ; 2D copy [y][x], 1 = dark
