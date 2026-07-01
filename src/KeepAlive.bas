' =============================================================================
' KeepAlive.bas  (plain code module — no Class_Globals, call directly)
' -----------------------------------------------------------------------------
' Implements the "Always-On" requirement: stops the tablet/screen from
' dimming or sleeping while the dashboard is in the foreground.
' Call KeepAlive.PreventSleep once from MainPage's B4XPage_Created.
' =============================================================================

Public Sub PreventSleep
	#If B4A
		' FLAG_KEEP_SCREEN_ON = 0x00000080 (128). Reflection is required because
		' B4A doesn't expose Window flags directly.
		Dim jo As JavaObject = Activity
		Dim window As JavaObject = jo.RunMethod("getWindow", Null)
		window.RunMethod("addFlags", Array(128))
	#End If

	#If B4I
		' UIApplication.sharedApplication.idleTimerDisabled = true
		Dim appClass As NativeObject
		appClass = appClass.Initialize("UIApplication")
		Dim sharedApp As NativeObject = appClass.RunMethod("sharedApplication", Null)
		sharedApp.SetField("idleTimerDisabled", True)
	#End If
End Sub

' Optional: call this if you ever add a "settings" screen that lets the
' screen sleep normally again (e.g. leaving the dashboard).
Public Sub AllowSleep
	#If B4A
		Dim jo As JavaObject = Activity
		Dim window As JavaObject = jo.RunMethod("getWindow", Null)
		window.RunMethod("clearFlags", Array(128))
	#End If

	#If B4I
		Dim appClass As NativeObject
		appClass = appClass.Initialize("UIApplication")
		Dim sharedApp As NativeObject = appClass.RunMethod("sharedApplication", Null)
		sharedApp.SetField("idleTimerDisabled", False)
	#End If
End Sub
