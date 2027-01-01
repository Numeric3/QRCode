#include "QRCodeRef.au3"
Opt('MustDeclareVars', 1)

; 1. Encode: smallest version, automatic mode and mask, boost error correction when it fits.
Local $aQR = _QRCodeRef_Encode('https://example.org/qr-reference', 'Q', 0, 'auto', -1, False, True)
If @error Then
	ConsoleWrite('Encode failed: @error=' & @error & ' @extended=' & @extended & @CRLF)
	Exit 1
EndIf

ConsoleWrite('Version : ' & _QRCodeRef_GetVersion($aQR) & @CRLF)
ConsoleWrite('ECC     : ' & _QRCodeRef_GetErrorLevel($aQR) & @CRLF)
ConsoleWrite('Mode    : ' & _QRCodeRef_GetMode($aQR) & @CRLF)
ConsoleWrite('Mask    : ' & _QRCodeRef_GetMask($aQR) & ' (penalty ' & _QRCodeRef_GetPenalty($aQR) & ')' & @CRLF)
ConsoleWrite('Size    : ' & _QRCodeRef_GetSize($aQR) & ' x ' & _QRCodeRef_GetSize($aQR) & ' modules' & @CRLF)
ConsoleWrite('Codewords: ' & $aQR[$QRREF_OBJ_DATA] & ' data codewords, ECI=' & $aQR[$QRREF_OBJ_ECI] & @CRLF & @CRLF)

; 2. ASCII preview in the console (border 1, compact one-character modules).
ConsoleWrite(_QRCodeRef_ToString($aQR, 1, '#', ' ') & @CRLF & @CRLF)

; 3. Save files next to this script, in a demo_output subfolder.
Local $sDir = @ScriptDir & '\demo_output'
DirCreate($sDir)

Local $sFile = _QRCodeRef_SavePNG($aQR, $sDir & '\example.png', 8, 4)
If @error Then ConsoleWrite('PNG failed: @error=' & @error & ' @extended=' & @extended & @CRLF)

$sFile = _QRCodeRef_SaveBMP($aQR, $sDir & '\example.bmp', 8, 4)
If @error Then ConsoleWrite('BMP failed: @error=' & @error & ' @extended=' & @extended & @CRLF)

$sFile = _QRCodeRef_SaveSVG($aQR, $sDir & '\example.svg', 4, 4)
If @error Then ConsoleWrite('SVG failed: @error=' & @error & ' @extended=' & @extended & @CRLF)

ConsoleWrite('Files written to: ' & $sDir & @CRLF)

; 4. Other useful calls (not run here to avoid side effects):
;    _QRCodeRef_SetClipboard($aQR)              ; CF_DIB + automatic CF_BITMAP, paste into Office/Paint
;    $hBitmap = _QRCodeRef_GetHBITMAP($aQR)     ; caller must free it: _WinAPI_DeleteObject($hBitmap)
;    $bBmp = _QRCodeRef_GetBMP($aQR)            ; 24-bit BMP file image as binary
;    $aMatrix = _QRCodeRef_GetMatrix($aQR)      ; 2D copy [y][x], 1 = dark
