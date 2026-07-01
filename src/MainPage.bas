' =============================================================================
' MainPage.bas  (B4XPage class module)
' -----------------------------------------------------------------------------
' The dashboard itself. Builds the 3-panel landscape layout entirely in code
' (no Designer .bal file needed, so this drops into a blank B4XPages project),
' and wires up the three modular helpers:
'   - ClockManager    -> greeting banner / clock / date
'   - SlideshowManager-> center "digital memories" cross-fade frame
'   - Starter.MediaEngine -> the 4 DJ buttons + play/pause + volume
' UI layout is deliberately kept separate from player/timer logic: this file
' only ever calls public methods on those helpers, never touches audio or
' bitmap APIs directly.
' =============================================================================
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI

	' Layout panels
	Private pnlLeftInfo, pnlCenterFrame, pnlRightControls As B4XView
	Private lblGreeting, lblClock, lblDate As B4XView
	Private pnlWeather, lblWeather As B4XView
	Private imgSlideA, imgSlideB As B4XView

	' DJ controls
	Private btnCoffee, btnCooking, btnNostalgia, btnRelax As B4XView
	Private btnPlayPause As B4XView
	' NOTE: native XUI has no built-in cross-platform slider. This project
	' uses the free, widely-used "B4XSeekBar" community class (search the
	' B4X forum for "B4XSeekBar" by Erel) - add B4XSeekBar.bas to the project
	' for sldVolume below to compile.
	Private sldVolume As B4XSeekBar

	' Helpers
	Private Clock As ClockManager
	Private Slideshow As SlideshowManager

	Private tmrClock As Timer
End Sub

Public Sub Initialize
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1

	BuildLayout

	Clock.Initialize(lblGreeting, lblClock, lblDate)
	Slideshow.Initialize(imgSlideA, imgSlideB, 30) ' 30-second cross-fade cycle

	tmrClock.Initialize(Me, "tmrClock", 1000)
	tmrClock.Enabled = True

	KeepAlive.PreventSleep   ' "Always-On" requirement

	Slideshow.Start
End Sub

Private Sub tmrClock_Tick
	Clock.Tick
End Sub

' =============================================================================
' LAYOUT
' Percentage-based positioning off Root's size, so it scales cleanly across
' different tablet resolutions. Panel widths: Left 25% / Center 50% / Right 25%.
' =============================================================================
Private Sub BuildLayout
	' >>> CUSTOMIZE: swap this for xui.Color_RGB(45, 50, 58) for a premium
	' slate-grey theme instead of warm cream. <<<
	Root.Color = xui.Color_RGB(245, 240, 232) ' warm cream

	Dim W As Int = Root.Width
	Dim H As Int = Root.Height

	' ---------- Top greeting banner ----------
	lblGreeting = xui.CreateLabel("")
	Root.AddView(lblGreeting, 0, 0, W, H * 0.12)
	lblGreeting.TextColor = xui.Color_RGB(60, 60, 60)
	lblGreeting.Font = xui.CreateDefaultBoldFont(28)
	lblGreeting.TextAlignment = "CENTER"
	' Actual text is set live by ClockManager.Tick - this is just the initial paint.
	lblGreeting.Text = "..."

	Dim ContentTop As Int = H * 0.12
	Dim ContentH As Int = H - ContentTop

	BuildLeftInfoPanel(W, ContentTop, ContentH)
	BuildCenterFramePanel(W, ContentTop, ContentH)
	BuildRightControlsPanel(W, ContentTop, ContentH)
End Sub

' ---------- LEFT PANEL: Information Hub (25% width) ----------
Private Sub BuildLeftInfoPanel(W As Int, ContentTop As Int, ContentH As Int)
	pnlLeftInfo = xui.CreatePanel("")
	Root.AddView(pnlLeftInfo, 0, ContentTop, W * 0.25, ContentH)
	pnlLeftInfo.SetColorAndBorder(xui.Color_RGB(255, 255, 255), 0, xui.Color_ARGB(0, 0, 0, 0), 20dip)

	Dim PadX As Int = 16dip

	lblClock = xui.CreateLabel("")
	pnlLeftInfo.AddView(lblClock, PadX, ContentH * 0.10, pnlLeftInfo.Width - PadX * 2, 90dip)
	lblClock.Font = xui.CreateDefaultBoldFont(56)
	lblClock.TextAlignment = "CENTER"
	lblClock.TextColor = xui.Color_RGB(50, 50, 50)

	lblDate = xui.CreateLabel("")
	pnlLeftInfo.AddView(lblDate, PadX, lblClock.Top + lblClock.Height + 8dip, pnlLeftInfo.Width - PadX * 2, 40dip)
	lblDate.Font = xui.CreateDefaultFont(20)
	lblDate.TextAlignment = "CENTER"
	lblDate.TextColor = xui.Color_RGB(90, 90, 90)

	' Weather widget placeholder.
	' >>> TODO: replace the static text below with a real call to a weather
	' API (e.g. OpenWeatherMap) on a periodic timer, and update lblWeather.Text. <<<
	pnlWeather = xui.CreatePanel("")
	pnlLeftInfo.AddView(pnlWeather, PadX, lblDate.Top + lblDate.Height + 24dip, pnlLeftInfo.Width - PadX * 2, 160dip)
	pnlWeather.SetColorAndBorder(xui.Color_RGB(235, 245, 255), 0, xui.Color_ARGB(0, 0, 0, 0), 16dip)

	lblWeather = xui.CreateLabel("")
	pnlWeather.AddView(lblWeather, 0, 0, pnlWeather.Width, pnlWeather.Height)
	lblWeather.TextAlignment = "CENTER"
	lblWeather.Font = xui.CreateDefaultFont(22)
	lblWeather.TextColor = xui.Color_RGB(60, 60, 60)
	lblWeather.Text = "☀ 24°C" & Chr(10) & "תל אביב" ' placeholder text - wire up real data
End Sub

' ---------- CENTER PANEL: Digital Memories Frame (50% width) ----------
Private Sub BuildCenterFramePanel(W As Int, ContentTop As Int, ContentH As Int)
	pnlCenterFrame = xui.CreatePanel("")
	Root.AddView(pnlCenterFrame, W * 0.25, ContentTop, W * 0.5, ContentH)
	pnlCenterFrame.Color = xui.Color_Black

	Dim Inset As Int = 8dip
	imgSlideA = xui.CreateImageView("")
	imgSlideB = xui.CreateImageView("")
	pnlCenterFrame.AddView(imgSlideA, Inset, Inset, pnlCenterFrame.Width - Inset * 2, pnlCenterFrame.Height - Inset * 2)
	pnlCenterFrame.AddView(imgSlideB, Inset, Inset, pnlCenterFrame.Width - Inset * 2, pnlCenterFrame.Height - Inset * 2)
	imgSlideA.Alpha = 1
	imgSlideB.Alpha = 0
End Sub

' ---------- RIGHT PANEL: The DJ Media Controller (25% width) ----------
Private Sub BuildRightControlsPanel(W As Int, ContentTop As Int, ContentH As Int)
	pnlRightControls = xui.CreatePanel("")
	Root.AddView(pnlRightControls, W * 0.75, ContentTop, W * 0.25, ContentH)

	Dim PadX As Int = 20dip
	Dim BtnW As Int = pnlRightControls.Width - PadX * 2
	Dim BtnH As Int = 90dip
	Dim Gap As Int = 18dip
	Dim CurTop As Int = 20dip

	' >>> CUSTOMIZE: playlist labels and colors here <<<
	btnCoffee    = CreateDjButton("btnCoffee_Click",    "☕ קפה של בוקר",       xui.Color_RGB(196, 148, 102))
	btnCooking   = CreateDjButton("btnCooking_Click",   "🍳 מוזיקה לבישולים",  xui.Color_RGB(230, 126, 86))
	btnNostalgia = CreateDjButton("btnNostalgia_Click", "📻 נוסטלגיה",         xui.Color_RGB(120, 144, 180))
	btnRelax     = CreateDjButton("btnRelax_Click",     "🌿 רוגע",             xui.Color_RGB(129, 170, 140))

	Dim Buttons() As B4XView = Array As B4XView(btnCoffee, btnCooking, btnNostalgia, btnRelax)
	For Each b As B4XView In Buttons
		pnlRightControls.AddView(b, PadX, CurTop, BtnW, BtnH)
		CurTop = CurTop + BtnH + Gap
	Next

	' Global Play/Pause
	btnPlayPause = xui.CreateButton("btnPlayPause_Click")
	pnlRightControls.AddView(btnPlayPause, PadX, CurTop, BtnW, 64dip)
	btnPlayPause.Text = "❚❚  /  ▶"
	btnPlayPause.Font = xui.CreateDefaultBoldFont(20)
	btnPlayPause.SetColorAndBorder(xui.Color_RGB(70, 70, 70), 0, xui.Color_ARGB(0, 0, 0, 0), 16dip)
	btnPlayPause.TextColor = xui.Color_White
	CurTop = CurTop + 64dip + Gap

	' Volume slider (see B4XSeekBar note in Class_Globals)
	sldVolume.Initialize(Me, "sldVolume")
	pnlRightControls.AddView(sldVolume, PadX, CurTop, BtnW, 50dip)
	sldVolume.Max = 100
	sldVolume.Value = 80
End Sub

Private Sub CreateDjButton(EventName As String, Caption As String, BgColor As Int) As B4XView
	Dim b As B4XView = xui.CreateButton(EventName)
	b.Text = Caption
	b.Font = xui.CreateDefaultBoldFont(18)
	b.TextColor = xui.Color_White
	b.SetColorAndBorder(BgColor, 0, xui.Color_ARGB(0, 0, 0, 0), 22dip) ' rounded "pill" button
	Return b
End Sub

' =============================================================================
' DJ CONTROLLER EVENTS
' =============================================================================
Private Sub btnCoffee_Click
	Starter.MediaEngine.PlayPlaylist("coffee")
End Sub

Private Sub btnCooking_Click
	Starter.MediaEngine.PlayPlaylist("cooking")
End Sub

Private Sub btnNostalgia_Click
	Starter.MediaEngine.PlayPlaylist("nostalgia")
End Sub

Private Sub btnRelax_Click
	Starter.MediaEngine.PlayPlaylist("relax")
End Sub

Private Sub btnPlayPause_Click
	Starter.MediaEngine.TogglePlayPause
End Sub

Private Sub sldVolume_ValueChanged (Value As Int, UserChanged As Boolean)
	If UserChanged Then
		Starter.MediaEngine.SetVolume(Value / 100)
	End If
End Sub
