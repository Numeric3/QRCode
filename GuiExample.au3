; GuiExample.au3 - display a QR Code inside a native AutoIt GUI.
; Run with AutoIt x86 or x64, then close the window to exit.
; No temporary file is written: the QR symbol is drawn to an HBITMAP and
; attached to a standard Pic control with STM_SETIMAGE.
#include <GUIConstantsEx.au3>
#include <StaticConstants.au3>
#include <SendMessage.au3>
#include "QRC.au3"
Opt('MustDeclareVars', 1)

Global Const $QRC_GUI_MODULE = 6
Global Const $QRC_GUI_BORDER = 4
Global Const $QRC_GUI_BG = 0xf0f0f0
Global Const $QRC_GUI_DARK = '#000000'
Global Const $QRC_GUI_LIGHT = '#f0f0f0'
Global Const $QRC_GUI_MARGIN = 16

; 1. Encode: smallest version, automatic mode and mask, boost error correction when it fits.
Local $aQR = _QRC_Encode('https://example.org/qr-reference', 'Q', 0, 'auto', -1, False, True)
If @error Then
	ConsoleWrite('Encode failed: @error=' & @error & ' @extended=' & @extended & @CRLF)
	Exit 1
EndIf

; 2. Render an opaque 24-bit HBITMAP. Match the light color to the GUI background
;    so the symbol blends into the window instead of sitting on a white square.
Local $iModules = _QRC_GetSize($aQR)
Local $iSide = $QRC_GUI_MODULE * ($iModules + 2 * $QRC_GUI_BORDER)
Local $hBmp = _QRC_GetHBITMAP($aQR, $QRC_GUI_MODULE, $QRC_GUI_BORDER, $QRC_GUI_DARK, $QRC_GUI_LIGHT)
If @error Then
	ConsoleWrite('Render failed: @error=' & @error & ' @extended=' & @extended & @CRLF)
	Exit 1
EndIf

; 3. Build the window and attach the bitmap to the Pic control.
;    STM_SETIMAGE must be sent to the control handle (GUICtrlGetHandle), not to its ID;
;    wParam 0 means IMAGE_BITMAP.
Local $hGUI = GUICreate('QRC - GUI example', $iSide + 2 * $QRC_GUI_MARGIN, $iSide + 2 * $QRC_GUI_MARGIN + 28)
GUISetBkColor($QRC_GUI_BG, $hGUI)
Local $idPic = GUICtrlCreatePic('', $QRC_GUI_MARGIN, $QRC_GUI_MARGIN, $iSide, $iSide, $SS_BITMAP)
_SendMessage(GUICtrlGetHandle($idPic), $STM_SETIMAGE, 0, $hBmp)

Local $sInfo = 'Version ' & _QRC_GetVersion($aQR) & ' - ECC ' & _QRC_GetErrorLevel($aQR) & _
		' - mask ' & _QRC_GetMask($aQR) & ' - ' & $iModules & ' x ' & $iModules & ' modules - ' & _
		$iSide & ' x ' & $iSide & ' px'
GUICtrlCreateLabel($sInfo, $QRC_GUI_MARGIN, $iSide + $QRC_GUI_MARGIN + 4, $iSide, 20, $SS_CENTER)
GUISetState(@SW_SHOW, $hGUI)

While 1
	Switch GUIGetMsg()
		Case $GUI_EVENT_CLOSE
			ExitLoop
	EndSwitch
WEnd

; 4. Destroy the window first, then release the HBITMAP (caller owns it).
;    _QRC_FreeHBITMAP() checks the handle and sets $hBmp to 0, preventing a double release.
GUIDelete($hGUI)
_QRC_FreeHBITMAP($hBmp)
