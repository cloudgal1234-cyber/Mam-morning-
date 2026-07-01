' =============================================================================
' SlideshowManager.bas  (Class module)
' -----------------------------------------------------------------------------
' Drives the "Digital Memories Frame". Uses two stacked ImageViews and
' cross-fades between them every N seconds via B4XView.SetAlphaAnimated, so
' there's never a hard cut/flash between photos.
' =============================================================================
Sub Class_Globals
	Private xui As XUI
	Private CurrentView As B4XView  ' the ImageView currently visible (alpha = 1)
	Private HiddenView As B4XView   ' the ImageView currently hidden, ready to receive the next photo
	Private Photos() As String
	Private PhotoIndex As Int = 0
	Private tmrSlideshow As Timer
	Private FadeMs As Int = 1500
End Sub

' ImageA/ImageB: two identically-positioned, full-size ImageViews stacked in
' the center panel. IntervalSeconds: how long each photo stays on screen (30s
' per the spec).
Public Sub Initialize(ImageA As B4XView, ImageB As B4XView, IntervalSeconds As Int)
	CurrentView = ImageA
	HiddenView = ImageB
	CurrentView.Alpha = 1
	HiddenView.Alpha = 0

	tmrSlideshow.Initialize("tmrSlideshow_Tick", IntervalSeconds * 1000)

	LoadPhotoList
End Sub

' >>> REPLACE: add your own family/pet photos to Files/Photos and list the
' filenames here (or, for a fully dynamic frame, swap this for a
' File.ListFiles(File.DirAssets & "/Photos") scan). <<<
Private Sub LoadPhotoList
	Photos = Array As String( _
		"family_01.jpg", _
		"pet_01.jpg", _
		"family_02.jpg", _
		"family_03.jpg", _
		"pet_02.jpg", _
		"family_04.jpg" _
	)
End Sub

Public Sub Start
	ShowPhoto(PhotoIndex, True)
	tmrSlideshow.Enabled = True
End Sub

Public Sub Stop
	tmrSlideshow.Enabled = False
End Sub

Private Sub tmrSlideshow_Tick
	PhotoIndex = (PhotoIndex + 1) Mod Photos.Length
	ShowPhoto(PhotoIndex, False)
End Sub

Private Sub ShowPhoto(Index As Int, IsFirstLoad As Boolean)
	If Photos.Length = 0 Then Return

	Dim FileName As String = Photos(Index)

	If IsFirstLoad Then
		' Nothing to fade yet - just paint the currently-visible view.
		CurrentView.Bitmap = xui.LoadBitmapResize(File.DirAssets & "/Photos", FileName, CurrentView.Width, CurrentView.Height, True)
		Return
	End If

	' Load the next photo into the hidden view, then cross-fade the two.
	HiddenView.Bitmap = xui.LoadBitmapResize(File.DirAssets & "/Photos", FileName, HiddenView.Width, HiddenView.Height, True)
	HiddenView.Alpha = 0
	HiddenView.SetAlphaAnimated(FadeMs, 1)
	CurrentView.SetAlphaAnimated(FadeMs, 0)

	' Swap roles for the next tick.
	Dim Swap As B4XView = CurrentView
	CurrentView = HiddenView
	HiddenView = Swap
End Sub
