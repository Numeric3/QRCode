; Bench.au3 - timing probe for QRC.au3 (informational; not part of the self-checking suites).
; Run: AutoIt3.exe Tests\Bench.au3   and   AutoIt3_x64.exe Tests\Bench.au3
; Output: one "name|reps|avg_ms" line per benchmark, then DONE.
#include "..\QRC.au3"
Opt('MustDeclareVars', 1)

Func Emit($sName, $iReps, $iTotalMs)
	ConsoleWrite($sName & '|' & $iReps & '|' & StringFormat('%.3f', $iTotalMs / $iReps) & @CRLF)
EndFunc

Local $sDir = @TempDir & '\QRC_Bench'
DirCreate($sDir)
ConsoleWrite('arch=' & (@AutoItX64 ? 'x64' : 'x86') & ' autoit=' & @AutoItVersion & @CRLF)

; --- Encode: forced version, ECC M, byte mode, automatic mask (all eight masks scored).
Local $aVers[4] = [1, 10, 25, 40]
Local $aReps[4] = [30, 20, 8, 3]
Local $aQRs[4]
Local $i, $k, $t, $aQR, $hBmp, $iReps, $sTmp

For $i = 0 To 3
	$aQR = _QRC_Encode('BENCHMARK', 'M', $aVers[$i], 'byte', -1)
	If @error Then
		ConsoleWrite('ENCODE_v' & $aVers[$i] & '|ERROR ' & @error & @CRLF)
		ContinueLoop
	EndIf
	$aQRs[$i] = $aQR
	$iReps = $aReps[$i]
	$t = TimerInit()
	For $k = 1 To $iReps
		$aQR = _QRC_Encode('BENCHMARK', 'M', $aVers[$i], 'byte', -1)
	Next
	Emit('ENCODE_v' & $aVers[$i] & '_M_auto_mask', $iReps, TimerDiff($t))
Next

; --- Encode with a forced mask (mask 0) to show the cost of automatic mask scoring.
For $i = 0 To 3
	$iReps = $aReps[$i]
	$t = TimerInit()
	For $k = 1 To $iReps
		$aQR = _QRC_Encode('BENCHMARK', 'M', $aVers[$i], 'byte', 0)
	Next
	Emit('ENCODE_v' & $aVers[$i] & '_M_mask0', $iReps, TimerDiff($t))
Next

If IsArray($aQRs[1]) Then
	$aQR = $aQRs[1] ; version 10: 57 x 57 modules

	$iReps = 50
	$t = TimerInit()
	For $k = 1 To $iReps
		$sTmp = _QRC_ToString($aQR, 4, '##', '  ')
	Next
	Emit('RENDER_ToString_v10', $iReps, TimerDiff($t))

	$iReps = 50
	$t = TimerInit()
	For $k = 1 To $iReps
		$sTmp = _QRC_GetSVG($aQR, 4, 4)
	Next
	Emit('RENDER_GetSVG_v10', $iReps, TimerDiff($t))

	$iReps = 50
	$t = TimerInit()
	For $k = 1 To $iReps
		$sTmp = _QRC_GetMatrix($aQR)
	Next
	Emit('API_GetMatrix_v10', $iReps, TimerDiff($t))

	$iReps = 10
	$t = TimerInit()
	For $k = 1 To $iReps
		$sTmp = _QRC_GetBMP($aQR, 4, 4)
	Next
	Emit('RENDER_GetBMP_v10', $iReps, TimerDiff($t))

	$sTmp = $sDir & '\bench.bmp'
	$t = TimerInit()
	For $k = 1 To $iReps
		_QRC_SaveBMP($aQR, $sTmp, 4, 4)
	Next
	Emit('RENDER_SaveBMP_v10', $iReps, TimerDiff($t))
	FileDelete($sTmp)

	$sTmp = $sDir & '\bench.png'
	$t = TimerInit()
	For $k = 1 To $iReps
		_QRC_SavePNG($aQR, $sTmp, 4, 4)
	Next
	Emit('RENDER_SavePNG_v10', $iReps, TimerDiff($t))
	FileDelete($sTmp)

	$iReps = 10
	$t = TimerInit()
	For $k = 1 To $iReps
		$hBmp = _QRC_GetHBITMAP($aQR, 4, 4)
		If $hBmp <> 0 Then _QRC_FreeHBITMAP($hBmp)
	Next
	Emit('RENDER_GetHBITMAP_v10', $iReps, TimerDiff($t))
EndIf

ConsoleWrite('DONE' & @CRLF)
