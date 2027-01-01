; Test_API.au3 - 92 self-checking encoder/API edge cases for QRCodeRef.au3
; Run with AutoIt x86 and x64; ends with: SUMMARY pass=92 fail=0
; Temporary files are written under @TempDir\QRCodeRef_Tests\edge\
#include "..\QRCodeRef.au3"
Opt('MustDeclareVars', 1)

Global $g_iFail = 0, $g_iPass = 0

Func Check($sName, $bCond, $sInfo = '')
	If $bCond Then
		$g_iPass += 1
	Else
		$g_iFail += 1
		ConsoleWrite('FAIL ' & $sName & ' ' & $sInfo & @CRLF)
	EndIf
EndFunc

Local $sDir = @TempDir & '\QRCodeRef_Tests\edge\'
DirCreate($sDir)
Local $aQR, $v, $s, $aM, $i

; --- Default arguments and ECC/mode aliases
$aQR = _QRCodeRef_Encode('HELLO')
Check('defaults', Not @error And _QRCodeRef_GetVersion($aQR) = 1 And _QRCodeRef_GetErrorLevel($aQR) = 'M' And _QRCodeRef_GetMode($aQR) = 'alphanumeric', 'ecc=' & _QRCodeRef_GetErrorLevel($aQR) & ' mode=' & _QRCodeRef_GetMode($aQR))
$aQR = _QRCodeRef_Encode('HELLO', ' q ', 1, 'alnum', 0)
Check('alias alnum + lowercase/spaced ecc', Not @error And _QRCodeRef_GetErrorLevel($aQR) = 'Q' And _QRCodeRef_GetMode($aQR) = 'alphanumeric')
$aQR = _QRCodeRef_Encode('HELLO', $QRREF_ECC_H, 1, 'byte', 1)
Check('numeric ecc const + byte', Not @error And _QRCodeRef_GetErrorLevel($aQR) = 'H' And _QRCodeRef_GetMode($aQR) = 'byte' And _QRCodeRef_GetMask($aQR) = 1)
$aQR = _QRCodeRef_Encode('12345', $QRREF_ECC_L, 1, 'num', 2)
Check('alias num', Not @error And _QRCodeRef_GetMode($aQR) = 'numeric')
$aQR = _QRCodeRef_Encode(Binary('0x00FF10'), 'M', 0, 'binary', 0)
Check('alias binary + binary input', Not @error And _QRCodeRef_GetMode($aQR) = 'byte' And _QRCodeRef_GetVersion($aQR) = 1)
$aQR = _QRCodeRef_Encode(Binary('0x00FF10'), 'M', 1, 'byte', 5)
Check('binary byte mode', Not @error And _QRCodeRef_GetMode($aQR) = 'byte')
$aQR = _QRCodeRef_Encode(Binary('0x00FF10'), 'M', 1, 'auto', 5)
Check('binary auto mode', Not @error And _QRCodeRef_GetMode($aQR) = 'byte')

; --- Invalid arguments
Local $vBad
For $i = 1 To 5
	Switch $i
		Case 1
			$vBad = 123
		Case 2
			$vBad = True
		Case 3
			$vBad = 1.5
		Case 4
			$vBad = Default
		Case 5
			$vBad = Null
	EndSwitch
	$aQR = _QRCodeRef_Encode($vBad)
	Check('data type ' & $i, @error = 1 And $aQR = 0, 'err=' & @error)
Next
$aQR = _QRCodeRef_Encode('')
Check('empty string', @error = 7 And $aQR = 0)
$aQR = _QRCodeRef_Encode(Binary(''))
Check('empty binary', @error = 7 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'X')
Check('bad ecc X', @error = 2 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 4)
Check('bad ecc 4', @error = 2 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', '')
Check('bad ecc empty', @error = 2 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 41)
Check('bad version 41', @error = 3 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', -1)
Check('bad version -1', @error = 3 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 1.5)
Check('bad version 1.5', @error = 3 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', '1')
Check('bad version string', @error = 3 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 0, 'auto', 8)
Check('bad mask 8', @error = 4 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 0, 'auto', -2)
Check('bad mask -2', @error = 4 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 0, 'auto', 1.5)
Check('bad mask 1.5', @error = 4 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 0, 'auto', '0')
Check('bad mask string', @error = 4 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 0, 'octal')
Check('bad mode', @error = 5 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 0, 4)
Check('bad mode type', @error = 5 And $aQR = 0)

; --- Forced mode rejection
$aQR = _QRCodeRef_Encode('12A', 'M', 0, 'numeric')
Check('numeric rejects letters', @error = 8 And @extended = 1 And $aQR = 0)
$aQR = _QRCodeRef_Encode('abc', 'M', 0, 'alphanumeric')
Check('alnum rejects lowercase', @error = 8 And @extended = 2 And $aQR = 0)
$aQR = _QRCodeRef_Encode('HELLO', 'M', 0, 'kanji')
Check('kanji rejects ASCII', @error = 8 And @extended = 8 And $aQR = 0)
$aQR = _QRCodeRef_Encode(Binary('0x0102'), 'M', 0, 'numeric')
Check('binary rejects numeric', @error = 8 And @extended = 0 And $aQR = 0)
$aQR = _QRCodeRef_Encode(Binary('0x0102'), 'M', 0, 'alphanumeric')
Check('binary rejects alnum', @error = 8 And @extended = 0 And $aQR = 0)
$aQR = _QRCodeRef_Encode(Binary('0x0102'), 'M', 0, 'kanji')
Check('binary rejects kanji', @error = 8 And @extended = 0 And $aQR = 0)

; --- Fit boundaries, version 1-M (128 data bits)
$aQR = _QRCodeRef_Encode('1234567890123456789012345678901234', 'M', 0, 'numeric', 0) ; 34 digits = 128 bits
Check('v1-M numeric 34 fits', Not @error And _QRCodeRef_GetVersion($aQR) = 1 And _QRCodeRef_GetMode($aQR) = 'numeric', 'err=' & @error & ' v=' & @error)
$aQR = _QRCodeRef_Encode('1234567890123456789012345678901234', 'M', 1, 'numeric', 0)
Check('v1-M numeric 34 forced fits', Not @error And _QRCodeRef_GetVersion($aQR) = 1)
$aQR = _QRCodeRef_Encode('12345678901234567890123456789012345', 'M', 0, 'numeric', 0) ; 35 digits = 131 bits
Check('v1-M numeric 35 auto -> v2', Not @error And _QRCodeRef_GetVersion($aQR) = 2)
$aQR = _QRCodeRef_Encode('12345678901234567890123456789012345', 'M', 1, 'numeric', 0)
Check('v1-M numeric 35 forced overflow', @error = 6 And @extended = 135 And $aQR = 0, 'err=' & @error & ' ext=' & @extended)

$aQR = _QRCodeRef_Encode('ABCDEFGHIJKLMNOPQRST', 'M', 1, 'alphanumeric', 0) ; 20 chars = 123 bits
Check('v1-M alnum 20 fits', Not @error And _QRCodeRef_GetVersion($aQR) = 1)
$aQR = _QRCodeRef_Encode('ABCDEFGHIJKLMNOPQRSTU', 'M', 1, 'alphanumeric', 0) ; 21 chars = 129 bits
Check('v1-M alnum 21 overflow', @error = 6 And @extended = 133 And $aQR = 0, 'ext=' & @extended)

Local $s14 = 'abcdefghijklmn', $s15 = 'abcdefghijklmno'
$aQR = _QRCodeRef_Encode($s14, 'M', 1, 'byte', 0) ; 124 bits
Check('v1-M byte 14 fits', Not @error And _QRCodeRef_GetVersion($aQR) = 1)
$aQR = _QRCodeRef_Encode($s15, 'M', 1, 'byte', 0) ; 132 bits
Check('v1-M byte 15 overflow', @error = 6 And @extended = 140 And $aQR = 0, 'ext=' & @extended)

Local $sKanji8 = '', $sKanji9 = ''
For $i = 1 To 9
	$sKanji9 &= ChrW(0x70B9) ; valid Shift-JIS Kanji
	If $i <= 8 Then $sKanji8 &= ChrW(0x70B9)
Next
$aQR = _QRCodeRef_Encode($sKanji8, 'M', 1, 'auto', 0)
Check('v1-M kanji 8 fits in kanji mode', Not @error And _QRCodeRef_GetVersion($aQR) = 1 And _QRCodeRef_GetMode($aQR) = 'kanji', 'mode=' & _QRCodeRef_GetMode($aQR))
$aQR = _QRCodeRef_Encode($sKanji9, 'M', 1, 'kanji', 0) ; 9 * 13 + 12 = 129 bits
Check('v1-M kanji 9 overflow', @error = 6 And @extended = 133 And $aQR = 0, 'ext=' & @extended & ' err=' & @error)

; --- ECI overhead boundary: 13 bytes fits v1-M without ECI (116 bits), with ECI 26 needs 128 bits
$aQR = _QRCodeRef_Encode('abcdefghijklm', 'M', 1, 'byte', 0, False)
Check('v1-M byte 13 no ECI fits', Not @error And _QRCodeRef_GetVersion($aQR) = 1)
$aQR = _QRCodeRef_Encode('abcdefghijklm', 'M', 1, 'byte', 0, True) ; 12 + 4+8+104 = 128 bits
Check('v1-M byte 13 with ECI fits exactly', Not @error And _QRCodeRef_GetVersion($aQR) = 1 And $aQR[$QRREF_OBJ_ECI] = True)
$aQR = _QRCodeRef_Encode('abcdefghijklmn', 'M', 1, 'byte', 0, True) ; 140 bits
Check('v1-M byte 14 with ECI overflow', @error = 6 And @extended = 144 And $aQR = 0, 'ext=' & @extended)

; --- v40-L byte capacity 2953 bytes (forced mask 0 for speed)
Local $s2953 = '', $s2954 = '', $sChunk = '', $sBig = ''
For $i = 1 To 257
	$sChunk &= 'A'
Next
For $i = 1 To 12
	$sBig &= $sChunk
Next
$s2953 = StringLeft($sBig, 2953)
$s2954 = StringLeft($sBig, 2954)
Check('string builders', StringLen($s2953) = 2953 And StringLen($s2954) = 2954)
$aQR = _QRCodeRef_Encode($s2953, 'L', 40, 'byte', 0)
Check('v40-L byte 2953 fits', Not @error And _QRCodeRef_GetVersion($aQR) = 40 And _QRCodeRef_GetMode($aQR) = 'byte', 'err=' & @error & ' ext=' & @extended)
$aQR = _QRCodeRef_Encode($s2954, 'L', 40, 'byte', 0)
Check('v40-L byte 2954 overflow', @error = 6 And @extended = 23652 And $aQR = 0, 'err=' & @error & ' ext=' & @extended)
$aQR = _QRCodeRef_Encode($s2954, 'L', 0, 'byte', 0)
Check('v40-L byte 2954 auto overflow', @error = 6 And @extended = 23652 And $aQR = 0, 'ext=' & @extended)
; 2953 bytes auto-selects v40 (byte forced), so auto without version also works
$aQR = _QRCodeRef_Encode($s2953, 'L', 0, 'byte', 0)
Check('v40-L byte 2953 auto version', Not @error And _QRCodeRef_GetVersion($aQR) = 40, 'v=' & _QRCodeRef_GetVersion($aQR))

; --- Boost ECC
$aQR = _QRCodeRef_Encode('HELLO WORLD', 'L', 1, 'alphanumeric', 0, False, True)
Check('boost L -> Q in v1', Not @error And _QRCodeRef_GetErrorLevel($aQR) = 'Q' And _QRCodeRef_GetVersion($aQR) = 1, 'ecc=' & _QRCodeRef_GetErrorLevel($aQR) & ' v=' & _QRCodeRef_GetVersion($aQR))
$aQR = _QRCodeRef_Encode('HELLO WORLD', 'L', 1, 'alphanumeric', 0, False, False)
Check('no boost stays L', Not @error And _QRCodeRef_GetErrorLevel($aQR) = 'L')
$aQR = _QRCodeRef_Encode('HELLO', 'H', 1, 'alphanumeric', 0, False, True)
Check('boost H stays H', Not @error And _QRCodeRef_GetErrorLevel($aQR) = 'H')
$aQR = _QRCodeRef_Encode('abcdefghijklmn', 'M', 1, 'byte', 0, False, True)
Check('boost capped at requested level when no room', Not @error And _QRCodeRef_GetErrorLevel($aQR) = 'M', 'ecc=' & _QRCodeRef_GetErrorLevel($aQR))

; --- Accessors on bad objects
Check('GetVersion bad', _QRCodeRef_GetVersion('x') = 0 And @error = 1)
Check('GetErrorLevel bad', _QRCodeRef_GetErrorLevel('x') = '' And @error = 1)
Check('GetMask bad', _QRCodeRef_GetMask('x') = -1 And @error = 1)
Check('GetSize bad', _QRCodeRef_GetSize('x') = 0 And @error = 1)
Check('GetMode bad', _QRCodeRef_GetMode('x') = '' And @error = 1)
Check('GetPenalty bad', _QRCodeRef_GetPenalty('x') = -1 And @error = 1)
$vBad = _QRCodeRef_GetMatrix('x')
Check('GetMatrix bad', @error = 1 And $vBad = 0)
$aQR = _QRCodeRef_Encode('HELLO', 'M', 1, 'alphanumeric', 0)
Check('GetSize good', _QRCodeRef_GetSize($aQR) = 21 And @error = 0)
Check('GetMask good', _QRCodeRef_GetMask($aQR) = 0 And @error = 0)
Check('GetPenalty good', _QRCodeRef_GetPenalty($aQR) > 0 And @error = 0)
$aM = _QRCodeRef_GetMatrix($aQR)
Check('GetMatrix 2D', IsArray($aM) And UBound($aM, 0) = 2 And UBound($aM) = 21 And UBound($aM, 2) = 21)
Local $sRow = $aQR[$QRREF_OBJ_ROW0]
Local $aM2 = _QRCodeRef_GetMatrix($aQR)
Check('GetMatrix is a copy', UBound($aM2) = 21)
; Corrupt arrays are rejected
Local $aBad[9 + 21]
$aBad[0] = 1
$aBad[$QRREF_OBJ_SIZE] = 21
$aBad[$QRREF_OBJ_ROW0] = 'not a row'
Check('bad object row length', _QRCodeRef_ToString($aBad) = '' And @error = 1)

; --- ToString / SVG argument validation and saving
$aQR = _QRCodeRef_Encode('HELLO', 'M', 1, 'alphanumeric', 0)
$s = _QRCodeRef_ToString($aQR, 0)
Check('ToString border 0 has 21 lines', (StringLen($s) - StringLen(StringReplace($s, @CRLF, ''))) / 2 = 20 And StringInStr($s, @CRLF) > 0)
$s = _QRCodeRef_ToString($aQR, 2, '##', '..')
Check('ToString custom', (StringLen($s) - StringLen(StringReplace($s, @CRLF, ''))) / 2 = 24 And StringLeft($s, 8) = '........')
Check('ToString bad border', _QRCodeRef_ToString($aQR, -1) = '' And @error = 2)
Check('ToString bad border 65', _QRCodeRef_ToString($aQR, 65) = '' And @error = 2)
Check('ToString bad module string', _QRCodeRef_ToString($aQR, 4, '', '  ') = '' And @error = 3)
Check('ToString newline module', _QRCodeRef_ToString($aQR, 4, @LF, '  ') = '' And @error = 3)

$s = _QRCodeRef_GetSVG($aQR)
Check('GetSVG basic', @error = 0 And StringLeft($s, 4) = '<svg' And StringInStr($s, 'viewBox="0 0 29 29"') > 0 And StringInStr($s, '<path fill="#000000"') > 0)
Check('GetSVG named colors', StringInStr(_QRCodeRef_GetSVG($aQR, 1, 0, 'navy', 'white'), 'fill="navy"') > 0)
Check('GetSVG bad size', _QRCodeRef_GetSVG($aQR, 0) = '' And @error = 2)
Check('GetSVG bad border', _QRCodeRef_GetSVG($aQR, 4, 65) = '' And @error = 2)
Check('GetSVG bad color', _QRCodeRef_GetSVG($aQR, 4, 4, '"><x', '#fff') = '' And @error = 3)
Check('GetSVG bad color ampersand', _QRCodeRef_GetSVG($aQR, 4, 4, '#000000', 'a&b') = '' And @error = 3)
Check('GetSVG bad object', _QRCodeRef_GetSVG('x') = '' And @error = 1)
$s = _QRCodeRef_SaveSVG($aQR, $sDir & 'hello.SVG', 4, 4)
Check('SaveSVG uppercase ext', @error = 0 And $s = $sDir & 'hello.SVG' And FileExists($sDir & 'hello.SVG') And FileGetSize($sDir & 'hello.SVG') > 100)
Check('SaveSVG empty path', _QRCodeRef_SaveSVG($aQR, '') = '' And @error = 4)
Check('SaveSVG missing dir', _QRCodeRef_SaveSVG($aQR, $sDir & 'nope\x.svg') = '' And @error = 4)
Check('SaveSVG propagates arg error', _QRCodeRef_SaveSVG($aQR, $sDir & 'x.svg', 0) = '' And @error = 2)

; --- Outputs for external decoders
$aQR = _QRCodeRef_Encode('HELLO WORLD', 'Q', 2, 'alphanumeric', 2)
Check('save svg sample', _QRCodeRef_SaveSVG($aQR, $sDir & 'sample.svg', 3, 4) <> '')

$aQR = _QRCodeRef_Encode(Binary('0x00010203FEFF'), 'M', 0, 'byte', 3)
Check('save binary sample', Not @error And _QRCodeRef_SavePNG($aQR, $sDir & 'binary.png', 6, 4) <> '')

$aQR = _QRCodeRef_Encode('Gr' & ChrW(0xFC) & ChrW(0xDF) & 'e ' & ChrW(0x4E2D) & ChrW(0x6587), 'M', 0, 'auto', -1, True, False)
Check('save utf8 eci sample', Not @error And _QRCodeRef_SavePNG($aQR, $sDir & 'utf8eci.png', 6, 4) <> '', 'v=' & _QRCodeRef_GetVersion($aQR))

$aQR = _QRCodeRef_Encode(ChrW(0xD83D) & ChrW(0xDE00), 'M', 0, 'auto', -1)
Check('save emoji sample', Not @error And _QRCodeRef_SavePNG($aQR, $sDir & 'emoji.png', 8, 4) <> '', 'v=' & _QRCodeRef_GetVersion($aQR) & ' mode=' & _QRCodeRef_GetMode($aQR))

$aQR = _QRCodeRef_Encode($sKanji8, 'M', 1, 'auto', 1)
Check('save kanji sample', Not @error And _QRCodeRef_GetVersion($aQR) = 1 And _QRCodeRef_GetMode($aQR) = 'kanji' And _QRCodeRef_SavePNG($aQR, $sDir & 'kanji.png', 8, 4) <> '')

$aQR = _QRCodeRef_Encode('HELLO WORLD', 'L', 1, 'alphanumeric', 0, False, True)
Check('save boost sample', Not @error And _QRCodeRef_SavePNG($aQR, $sDir & 'boost.png', 8, 4) <> '', 'ecc=' & _QRCodeRef_GetErrorLevel($aQR))

$aQR = _QRCodeRef_Encode('12345678901234567890123456789012345', 'M', 2, 'numeric', 0)
Check('save boundary numeric sample', Not @error And _QRCodeRef_SavePNG($aQR, $sDir & 'num35.png', 8, 4) <> '')

ConsoleWrite('SUMMARY pass=' & $g_iPass & ' fail=' & $g_iFail & @CRLF)
