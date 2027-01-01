; Test_Render.au3 - 65 self-checking raster/clipboard/error cases for QRC.au3
; Run with AutoIt x86 and x64; ends with: SUMMARY pass=65 fail=0
; Temporary files are written under @TempDir\QRC_Tests\render\
; Note: this test replaces the clipboard content (CF_DIB) several times.
#include "..\QRC.au3"
Opt('MustDeclareVars', 1)

Global $g_iFail = 0, $g_iPass = 0

Func Check($sName, $bCond, $sInfo = '')
	If $bCond Then
		$g_iPass += 1
		ConsoleWrite('PASS ' & $sName & ' ' & $sInfo & @CRLF)
	Else
		$g_iFail += 1
		ConsoleWrite('FAIL ' & $sName & ' ' & $sInfo & @CRLF)
	EndIf
EndFunc

Local $sDir = @TempDir & '\QRC_Tests\render\'
DirCreate($sDir)
Local $aQR, $sRet, $bBmp, $bRet, $iE, $iX

; --- Basic saves, default module size 8, border 4
$aQR = _QRC_Encode('Hello World', 'M', 1, 'byte', 3)
Check('encode', Not @error And _QRC_GetMask($aQR) = 3)

$sRet = _QRC_SavePNG($aQR, $sDir & 'basic.png')
Check('SavePNG basic', $sRet = $sDir & 'basic.png' And @error = 0 And FileExists($sDir & 'basic.png'), 'size=' & FileGetSize($sDir & 'basic.png'))

$sRet = _QRC_SaveBMP($aQR, $sDir & 'basic.bmp')
Check('SaveBMP basic', $sRet = $sDir & 'basic.bmp' And @error = 0 And FileExists($sDir & 'basic.bmp'), 'size=' & FileGetSize($sDir & 'basic.bmp'))

; Uppercase extensions and explicit encoders
$sRet = _QRC_SavePNG($aQR, $sDir & 'upper.PNG', 8, 4)
Check('SavePNG uppercase ext', $sRet <> '' And @error = 0 And FileExists($sDir & 'upper.PNG'))
$sRet = _QRC_SaveBMP($aQR, $sDir & 'upper.BMP', 8, 4)
Check('SaveBMP uppercase ext', $sRet <> '' And @error = 0 And FileExists($sDir & 'upper.BMP'))

; No extension at all (encoder chosen explicitly)
$sRet = _QRC_SavePNG($aQR, $sDir & 'noext', 8, 4)
Check('SavePNG no extension', $sRet <> '' And @error = 0 And FileExists($sDir & 'noext'))

; Custom colors, module 5, border 2
$sRet = _QRC_SavePNG($aQR, $sDir & 'color.png', 5, 2, '#102030', '#f0e0d0')
Check('SavePNG custom colors', $sRet <> '' And @error = 0)
$sRet = _QRC_SaveBMP($aQR, $sDir & 'color.bmp', 5, 2, '102030', '0xF0E0D0')
Check('SaveBMP custom colors alt formats', $sRet <> '' And @error = 0)

; Module size 1, border 0 (smallest possible)
$sRet = _QRC_SavePNG($aQR, $sDir & 'tiny.png', 1, 0)
Check('SavePNG module 1 border 0', $sRet <> '' And @error = 0)
$sRet = _QRC_SaveBMP($aQR, $sDir & 'tiny.bmp', 1, 0)
Check('SaveBMP module 1 border 0', $sRet <> '' And @error = 0)

; Larger symbol, v40
$aQR = _QRC_Encode('QR-REFERENCE-2026', 'L', 40, 'byte', -1)
Check('encode v40', Not @error And _QRC_GetVersion($aQR) = 40)
$sRet = _QRC_SavePNG($aQR, $sDir & 'v40.png', 2, 4)
Check('SavePNG v40', $sRet <> '' And @error = 0, 'size=' & FileGetSize($sDir & 'v40.png'))
$sRet = _QRC_SaveBMP($aQR, $sDir & 'v40.bmp', 2, 4)
Check('SaveBMP v40', $sRet <> '' And @error = 0, 'size=' & FileGetSize($sDir & 'v40.bmp'))

; GetBMP binary and file write by hand
$aQR = _QRC_Encode('Hello World', 'M', 1, 'byte', 3)
$bBmp = _QRC_GetBMP($aQR, 8, 4)
Check('GetBMP binary', @error = 0 And IsBinary($bBmp) And BinaryLen($bBmp) > 54 And BinaryMid($bBmp, 1, 2) = 'BM', 'len=' & BinaryLen($bBmp))
Local $hF = FileOpen($sDir & 'frombin.bmp', 18)
FileWrite($hF, $bBmp)
FileClose($hF)
Check('GetBMP file matches SaveBMP', FileGetSize($sDir & 'frombin.bmp') = FileGetSize($sDir & 'basic.bmp'))

; HBITMAP handle
Local $hHB = _QRC_GetHBITMAP($aQR, 8, 4)
Check('GetHBITMAP handle', @error = 0 And $hHB <> 0, 'h=' & $hHB)
If $hHB <> 0 Then
	_GDIPlus_Startup()
	Local $hBack = _GDIPlus_BitmapCreateFromHBITMAP($hHB)
	ConsoleWrite('INFO HBITMAP readback h=' & $hBack & ' err=' & @error & ' ext=' & @extended & @CRLF)
	If $hBack <> 0 Then
		Local $aDim = _GDIPlus_ImageGetDimension($hBack)
		Check('HBITMAP dimensions', IsArray($aDim) And $aDim[0] = 232 And $aDim[1] = 232, IsArray($aDim) ? $aDim[0] & 'x' & $aDim[1] : 'no dims')
		Local $bSaved = _GDIPlus_ImageSaveToFileEx($hBack, $sDir & 'fromhb.png', _GDIPlus_EncodersGetCLSID('PNG'))
		Check('HBITMAP save back', $bSaved)
		_GDIPlus_BitmapDispose($hBack)
	EndIf
	_GDIPlus_Shutdown()
	Check('FreeHBITMAP', _QRC_FreeHBITMAP($hHB) And @error = 0 And $hHB = 0)
	Check('FreeHBITMAP double release', Not _QRC_FreeHBITMAP($hHB) And @error = 1 And $hHB = 0)
EndIf

; _QRC_FreeHBITMAP guards: null handle, non-pointer, non-bitmap GDI object
Local $vZero = 0
Check('Err FreeHBITMAP zero handle', Not _QRC_FreeHBITMAP($vZero) And @error = 1 And $vZero = 0)
Local $vText = 'not a handle'
Check('Err FreeHBITMAP non-pointer', Not _QRC_FreeHBITMAP($vText) And @error = 1, 'err=' & @error)
Local $hPen = _WinAPI_CreatePen(0, 1, 0)
Check('Err FreeHBITMAP non-bitmap', Not _QRC_FreeHBITMAP($hPen) And @error = 2 And $hPen <> 0, 'h=' & $hPen)
If $hPen <> 0 Then _WinAPI_DeleteObject($hPen)

; Clipboard
$bRet = _QRC_SetClipboard($aQR, 8, 4)
Check('SetClipboard', $bRet = True And @error = 0)
Local $bRet2 = _QRC_SetClipboard($aQR, 4, 2, '#000000', '#ffffff')
Check('SetClipboard overwrite', $bRet2 = True And @error = 0)

; --- Error handling: bad QR object
$sRet = _QRC_SavePNG('not a qr', $sDir & 'bad.png')
Check('Err SavePNG bad object', @error = 1 And $sRet = '')
$sRet = _QRC_SaveBMP(123, $sDir & 'bad.bmp')
Check('Err SaveBMP bad object', @error = 1 And $sRet = '')
$bBmp = _QRC_GetBMP(0)
Check('Err GetBMP bad object', @error = 1 And BinaryLen($bBmp) = 0)
$hHB = _QRC_GetHBITMAP(0)
Check('Err GetHBITMAP bad object', @error = 1 And $hHB = 0)
$bRet = _QRC_SetClipboard(0)
Check('Err SetClipboard bad object', @error = 1 And $bRet = False)

; Invalid module size / border / pixel limit
$sRet = _QRC_SavePNG($aQR, $sDir & 'bad.png', 0, 4)
Check('Err SavePNG module 0', @error = 2 And $sRet = '')
$sRet = _QRC_SavePNG($aQR, $sDir & 'bad.png', 129, 4)
Check('Err SavePNG module 129', @error = 2 And $sRet = '')
$sRet = _QRC_SavePNG($aQR, $sDir & 'bad.png', 8, 65)
Check('Err SavePNG border 65', @error = 2 And $sRet = '')
$sRet = _QRC_SavePNG($aQR, $sDir & 'bad.png', 8, -1)
Check('Err SavePNG border -1', @error = 2 And $sRet = '')
$sRet = _QRC_SaveBMP($aQR, $sDir & 'bad.bmp', 8.5, 4)
Check('Err SaveBMP fractional module', @error = 2 And $sRet = '')
$sRet = _QRC_SavePNG($aQR, $sDir & 'bad.png', 128, 64)
Check('Err SavePNG pixel cap', @error = 2 And @extended = 19072 And $sRet = '', 'ext=' & @extended)
; v40 border 4 module 23 -> (177 + 8) * 23 = 4255 > 4096
Local $aQR40 = _QRC_Encode('QR-REFERENCE-2026', 'L', 40, 'byte', -1)
$sRet = _QRC_SavePNG($aQR40, $sDir & 'bad.png', 23, 4)
Check('Err SavePNG pixel cap module 23', @error = 2 And @extended = 4255 And $sRet = '', 'ext=' & @extended)
; v40 border 4 module 22 -> 4070 allowed
$sRet = _QRC_SavePNG($aQR40, $sDir & 'max.png', 22, 4)
Check('SavePNG max side 4070', @error = 0 And $sRet <> '', 'err=' & @error & ' ext=' & @extended)
$hHB = _QRC_GetHBITMAP($aQR40, 23, 4)
Check('Err GetHBITMAP pixel cap module 23', @error = 2 And @extended = 4255 And $hHB = 0, 'ext=' & @extended)

; Invalid colors
For $iX = 1 To 5
	Local $aBad[5] = ['red', '#12345', '#GGGGGG', '', '#1234567']
	$sRet = _QRC_SavePNG($aQR, $sDir & 'bad.png', 8, 4, $aBad[$iX - 1], '#ffffff')
	Check('Err SavePNG bad dark color ' & $iX, @error = 3 And $sRet = '')
	$sRet = _QRC_SaveBMP($aQR, $sDir & 'bad.bmp', 8, 4, '#000000', $aBad[$iX - 1])
	Check('Err SaveBMP bad light color ' & $iX, @error = 3 And $sRet = '')
Next
$bBmp = _QRC_GetBMP($aQR, 8, 4, '#000000', 'nope')
Check('Err GetBMP bad color', @error = 3 And BinaryLen($bBmp) = 0)
$hHB = _QRC_GetHBITMAP($aQR, 8, 4, 'nope', '#ffffff')
Check('Err GetHBITMAP bad color', @error = 3 And $hHB = 0)
$bRet = _QRC_SetClipboard($aQR, 8, 4, 'nope', '#ffffff')
Check('Err SetClipboard bad color', @error = 3 And $bRet = False)

; Invalid path
$sRet = _QRC_SavePNG($aQR, '')
Check('Err SavePNG empty path', @error = 4 And $sRet = '')
$sRet = _QRC_SavePNG($aQR, $sDir & 'missing_dir\out.png')
Check('Err SavePNG missing dir', @error = 4 And $sRet = '')
$sRet = _QRC_SaveBMP($aQR, '')
Check('Err SaveBMP empty path', @error = 4 And $sRet = '')
$sRet = _QRC_SaveBMP($aQR, $sDir & 'missing_dir\out.bmp')
Check('Err SaveBMP missing dir', @error = 4 And $sRet = '')
$sRet = _QRC_SaveBMP($aQR, $sDir)
Check('Err SaveBMP directory as path', @error = 4 And $sRet = '')

; Overwrite existing file
$sRet = _QRC_SavePNG($aQR, $sDir & 'basic.png', 3, 1)
Check('SavePNG overwrite', @error = 0 And $sRet <> '')
$sRet = _QRC_SaveBMP($aQR, $sDir & 'basic.bmp', 8, 4)
Check('Restore basic files', @error = 0)
$sRet = _QRC_SavePNG($aQR, $sDir & 'basic.png', 8, 4)
Check('Restore basic png', @error = 0)

; Repeated handle allocations must not break
Local $iOk = 0, $hTmp
For $iX = 1 To 25
	$hTmp = _QRC_GetHBITMAP($aQR, 4, 2)
	If Not @error And $hTmp <> 0 Then
		If _QRC_FreeHBITMAP($hTmp) And $hTmp = 0 Then $iOk += 1
	EndIf
Next
Check('HBITMAP alloc/free loop', $iOk = 25, 'ok=' & $iOk)

; Different content / ECI / kanji to files for decoder checks
Local $aMore[4][2] = [ _
	['https://example.org/qr?x=1&y=2', 'M'], _
	['0123456789012345678901234567890123456789', 'H'], _
	['HELLO WORLD 123', 'Q'], _
	['Gr' & ChrW(0xFC) & ChrW(0xDF) & 'e ' & ChrW(0x4E2D) & ChrW(0x6587), 'H']]
For $iX = 0 To 3
	$aQR = _QRC_Encode($aMore[$iX][0], $aMore[$iX][1], 0, 'auto', -1, ($iX = 3), True)
	If @error Then
		Check('encode extra ' & $iX, False, 'err=' & @error)
	Else
		$sRet = _QRC_SavePNG($aQR, $sDir & 'extra' & $iX & '.png', 6, 4)
		Check('SavePNG extra ' & $iX, @error = 0, 'v=' & _QRC_GetVersion($aQR) & ' mode=' & _QRC_GetMode($aQR))
	EndIf
Next

ConsoleWrite('SUMMARY pass=' & $g_iPass & ' fail=' & $g_iFail & @CRLF)
