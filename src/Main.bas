' =============================================================================
' Main.bas  (B4A Activity module)
' -----------------------------------------------------------------------------
' Entry point for the app. Kept intentionally tiny: all real UI/logic lives in
' MainPage.bas (a B4XPage), so this module only boots the B4XPages framework
' and hands control over. This is the standard B4XPages bootstrap pattern.
' =============================================================================
#Region Project Attributes
	#ApplicationLabel: Mom's Home Dashboard
	#VersionCode: 1
	#VersionName: 1.0
	' Locks the whole app to landscape, as required for the tablet/mounted screen.
	#SupportedOrientations: landscape
	#CanInstallToExternalStorage: False
#End Region

Sub Process_Globals
	' Nothing here - persistent/background state lives in Starter.bas
End Sub

Sub Globals
End Sub

Sub Activity_Create(FirstTime As Boolean)
	' Hand off immediately to the B4XPages-managed dashboard page.
	B4XPages.SetMainPage("MainPage")
End Sub

Sub Activity_Resume
End Sub

Sub Activity_Pause (UserClosed As Boolean)
End Sub

Sub Activity_KeyPress (KeyCode As Int) As Boolean
	' Swallow the physical Back key so Mom can't accidentally exit to the home screen.
	If KeyCode = KeyCodes.KEYCODE_BACK Then Return True
	Return False
End Sub
