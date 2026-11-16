' PAUSE: a slot's program stopped where it is - the scheduler passes it over, everything it had kept is
' kept (its screen, its files, its claims and ports, a key typed meanwhile). (UNPAUSE is its own command
' now: UNPAUSE.bas.) Build for cyborgos with CybSys.cls.
'   PAUSE slot        that slot's program paused
'   PAUSE             the slots paused now
Option ByRef
Option Explicit
Dim a As String Max 20, s As Integer, r As Integer, n As Integer, i As Integer
a = Trim$(System.CommandLine())                  ' <--- CHANGED  no name-check: this binary is always PAUSE
If a = "" Then
  n = 0
  s = 1
  Do
    r = CybSys.State(s)
    If r = 255 Then Exit Do
    If r = 3 Then
      If CybSys.Ask(0, s) = 0 Then Print "slot "; Num(s); " paused: "; CybSys.TextAt(4)
      n = n + 1
    End If
    s = s + 1
  Loop
  If s = 1 Then Print "PAUSE needs CyborgOS" : End
  If n = 0 Then Print "No slot is paused"
  End
End If
s = Val(a)
r = CybSys.Pause(s, -1)                           ' <--- CHANGED  was gated behind: If Not UNPAUSE
If r = 0 Then
  Print "slot "; Num(s); " paused (UNPAUSE "; Num(s); " to go on)"
ElseIf r = 1 Then
  If CybSys.State(s) = 3 Then
    Print "slot "; Num(s); " is paused already"
  Else
    Print "slot "; Num(s); " runs no program (or is this one)"
  End If
Else
  Print "no slot "; a
End If

Function Num(v As Integer) As String Max 6
  Num = Trim$(Str$(v))
End Function
