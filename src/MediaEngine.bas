' =============================================================================
' MediaEngine.bas  (Class module)
' -----------------------------------------------------------------------------
' The "DJ" engine behind the 4 playlist buttons + global Play/Pause + volume.
' Lives in Starter (see Starter.bas) so audio survives page rebuilds.
' All platform-specific audio APIs (B4A MediaPlayer / B4i AVAudioPlayer) are
' isolated here behind a small, simple public API - the UI layer never needs
' to know which platform it's running on.
' =============================================================================
Sub Class_Globals
	#If B4A
		Private Player As MediaPlayer
	#End If
	#If B4I
		Private Player As NativeObject   ' wraps an AVAudioPlayer instance
	#End If

	Private CurrentKey As String
	Private mVolume As Float = 0.8
	Private mIsPlaying As Boolean = False
End Sub

Public Sub Initialize
	#If B4A
		Player.Initialize2("Player_Complete")
	#End If
	' B4i: the AVAudioPlayer instance is created on demand in PlayPlaylist,
	' since AVAudioPlayer is built per-file rather than reused.
End Sub

Public Sub Release
	#If B4A
		If Player.IsInitialized Then Player.Release
	#End If
	#If B4I
		If Player.IsInitialized Then Player.RunMethod("stop", Null)
	#End If
End Sub

' >>> REPLACE THESE FILE NAMES with your own audio files, placed in
' Files/Audio (B4A: Files/ / B4i: same, added as Files in the IDE). <<<
Private Sub FileForKey(Key As String) As String
	Select Key
		Case "coffee"
			Return "coffee_mix.mp3"      ' Morning Coffee / קפה של בוקר
		Case "cooking"
			Return "cooking_mix.mp3"     ' Cooking Grooves / מוזיקה לבישולים
		Case "nostalgia"
			Return "nostalgia_mix.mp3"   ' Nostalgia Trip / נוסטלגיה
		Case "relax"
			Return "relax_mix.mp3"       ' Relax & Unwind / רוגע
		Case Else
			Return ""
	End Select
End Sub

' Key is one of: "coffee", "cooking", "nostalgia", "relax"
Public Sub PlayPlaylist(Key As String)
	Dim FileName As String = FileForKey(Key)
	If FileName = "" Then Return
	CurrentKey = Key

	#If B4A
		Player.Stop
		Player.Load(File.DirAssets & "/Audio", FileName)
		Player.Volume(mVolume, mVolume)
		Player.Play
	#End If

	#If B4I
		If Player.IsInitialized Then Player.RunMethod("stop", Null)
		Dim FilePath As String = File.Combine(File.DirAssets & "/Audio", FileName)
		Dim FileURL As NativeObject
		FileURL = FileURL.Initialize("NSURL")
		FileURL = FileURL.RunMethod("fileURLWithPath:", Array(FilePath))

		Player = Player.Initialize("AVAudioPlayer")
		Player = Player.RunMethod("initWithContentsOfURL:error:", Array(FileURL, Null))
		Player.SetField("volume", mVolume)
		Player.RunMethod("play", Null)
	#End If

	mIsPlaying = True
End Sub

Public Sub TogglePlayPause
	If CurrentKey = "" Then Return ' nothing loaded yet - ignore

	#If B4A
		If Player.IsPlaying Then
			Player.Pause
			mIsPlaying = False
		Else
			Player.Play
			mIsPlaying = True
		End If
	#End If

	#If B4I
		If mIsPlaying Then
			Player.RunMethod("pause", Null)
		Else
			Player.RunMethod("play", Null)
		End If
		mIsPlaying = Not(mIsPlaying)
	#End If
End Sub

Public Sub IsPlaying As Boolean
	Return mIsPlaying
End Sub

' Volume: 0.0 - 1.0 (wire this to the volume slider's ValueChanged event)
Public Sub SetVolume(V As Float)
	mVolume = V
	#If B4A
		If Player.IsInitialized Then Player.Volume(mVolume, mVolume)
	#End If
	#If B4I
		If Player.IsInitialized Then Player.SetField("volume", mVolume)
	#End If
End Sub

#If B4A
Private Sub Player_Complete
	' Loop the current mix so the music never abruptly stops.
	Player.Play
End Sub
#End If
