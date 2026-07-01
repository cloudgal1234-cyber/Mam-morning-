' =============================================================================
' Starter.bas  (Service module)
' -----------------------------------------------------------------------------
' Standard B4X "Starter" service. Its Process_Globals survive Activity
' recreation (rotation is disabled here, but this also protects against the
' rare case of the OS reclaiming memory), so it's the right home for the
' MediaEngine instance: audio must keep playing even if the page/view is
' rebuilt.
' =============================================================================
Sub Process_Globals
	Public MediaEngine As MediaEngine
End Sub

Sub Service_Create
	MediaEngine.Initialize
End Sub

Sub Service_Start (StartingIntent As Intent)
End Sub

Sub Service_Destroy
	MediaEngine.Release
End Sub
