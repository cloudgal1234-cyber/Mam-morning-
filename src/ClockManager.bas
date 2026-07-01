' =============================================================================
' ClockManager.bas  (Class module)
' -----------------------------------------------------------------------------
' Owns the "Information Hub" text: the live clock, the date, and the dynamic
' Hebrew greeting banner. Pure logic/formatting - no layout code, so it can be
' reused unchanged even if MainPage's layout is redesigned.
' =============================================================================
Sub Class_Globals
	Private lblGreeting As B4XView
	Private lblClock As B4XView
	Private lblDate As B4XView
End Sub

' Wire this up once, passing in the three labels built by MainPage.BuildLayout.
Public Sub Initialize(GreetingLabel As B4XView, ClockLabel As B4XView, DateLabel As B4XView)
	lblGreeting = GreetingLabel
	lblClock = ClockLabel
	lblDate = DateLabel

	DateTime.TimeFormat = "HH:mm"
	DateTime.DateFormat = "EEEE, d MMMM"

	Tick 'paint immediately instead of waiting for the first timer tick
End Sub

' Call this once a second (or once a minute is enough) from MainPage's timer.
Public Sub Tick
	Dim n As Long = DateTime.Now
	lblClock.Text = DateTime.Time(n)
	lblDate.Text = DateTime.Date(n)
	lblGreeting.Text = GreetingForHour(DateTime.GetHour(n))
End Sub

' >>> CUSTOMIZE: change the Hebrew strings below to Mom's preferred wording <<<
Private Sub GreetingForHour(H As Int) As String
	If H >= 5 And H < 12 Then
		Return "בוקר טוב, אמא! ☀"        ' Good Morning, Mom!
	Else If H >= 12 And H < 17 Then
		Return "צהריים טובים, אמא!"       ' Good Afternoon, Mom!
	Else If H >= 17 And H < 21 Then
		Return "ערב טוב, אמא! 🌇"        ' Good Evening, Mom!
	Else
		Return "לילה טוב, אמא 🌙"         ' Good Night, Mom!
	End If
End Sub
