' UNPAUSE: a paused slot's program going on again from where it stopped. (PAUSE is its own command:
' PAUSE.bas.) Build for cyborgos with CybSys.cls.
'   UNPAUSE slot      going on again
'   UNPAUSE           the slots paused now
Option ByRef
Option Explicit
Dim a As String Max 20, s As Integer, r As Integer, n As Integer, i As Integer
a = Trim$(System.CommandLine())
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
  If s = 1 Then Print "UNPAUSE needs CyborgOS" : End
  If n = 0 Then Print "No slot is paused"
  End
End If
s = Val(a)
r = CybSys.Pause(s, 0)
If r = 0 Then
  Print "slot "; Num(s); " goes on"
ElseIf r = 1 Then
  Print "slot "; Num(s); " is not paused"
Else
  Print "no slot "; a
End If

Function Num(v As Integer) As String Max 6
  Num = Trim$(Str$(v))
End Function
