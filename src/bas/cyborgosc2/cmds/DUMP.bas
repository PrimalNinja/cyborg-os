' DUMP: a slot's program to a file, whole and where it is. (REVIVE is its own command now: REVIVE.bas.)
' Build for cyborgos with CybSys.cls, CybVol.cls, SlotFrame.cls.
'   DUMP slot FILE      the program (#0100 to the top of the TPA, trailing zeros trimmed) and its
'                       state to FILE - a running one is paused for it and goes on after
' DUMP refuses a slot with a file open, a claim, a port or a socket (they can't go with it). The zero
' page (#0000-#00FF: C0's stubs) and everything above the TPA (C0 itself) are the machine's, never the
' dump's. Its scrollback and store aren't kept. The file: 128 bytes (CYBDUMP1, the state - with the TPA
' top and the trimmed length -, its name, its drive's path), then the program (the trimmed length)
Option ByRef
Option Explicit
Dim a As String Max 72, fl As String Max 64, why As String Max 40, pt As String Max 64
Dim s As Integer, r As Integer, i As Integer, j As Integer, h As Integer, k As Integer, ran As Integer
Dim tpa As Long, blen As Long, off As Long, n As Long
Dim hd(127) As Byte, buf(2047) As Byte, tb(159) As Byte, sb(11) As Byte, nb(15) As Byte, b0(1) As Byte

a = Trim$(System.CommandLine())                  ' <--- CHANGED  no name-check: this binary is always DUMP
i = InStr(a, " ")
If i = 0 Then Print "DUMP slot FILE" : End        ' <--- CHANGED  DUMP-only usage
s = Val(Left$(a, i - 1))
fl = UCase$(Trim$(Mid$(a, i + 1)))
If CybSys.State(s) = 255 Then Print "no slot "; Num(s) : End
Dump                                             ' <--- CHANGED  was: If REVIVE Then Revive Else Dump
End

' ---- DUMP slot FILE
Sub Dump()
  If CybSys.State(s) < 2 Then Print "slot "; Num(s); " runs no program" : End
  r = CybSys.SlotState(s, VarPtr(sb))
  why = ""
  If sb(5) Then why = "a file open"
  CybSys.SetWord 2, VarPtr(tb)                   ' its claims (the claims table: 16 of 10 bytes)
  If CybSys.Ask(15, 4) = 0 Then
    For i = 0 To 15
      If tb(i * 10) = s And why = "" Then
        why = "a claim ("
        For j = 2 To 9
          If tb(i * 10 + j) > 32 Then why = why + Chr$(tb(i * 10 + j))
        Next
        why = why + ")"
      End If
    Next
  End If
  For i = 0 To 7                                 ' its ports
    a = CybSys.PortName(i)
    If a <> "" And CybSys.PortSlot() = s And why = "" Then why = "a port (" + a + ")"
  Next
  CybSys.SetWord 2, VarPtr(tb)                   ' its sockets (NETSTAT's list: 8 of 8 bytes)
  If CybSys.Ask(20, 10) <> 255 Then
    For i = 0 To 7
      If tb(i * 8 + 1) <> 0 Or tb(i * 8) <> 0 Then
        If tb(i * 8) = s And why = "" Then why = "a socket open"
      End If
    Next
  End If
  If why <> "" Then Print "slot "; Num(s); " has "; why; " - not dumped" : End
  ran = 0
  If CybSys.State(s) = 2 Then r = CybSys.Pause(s, -1) : ran = -1
  r = CybSys.SlotState(s, VarPtr(sb))             ' (its state now it is paused)
  For i = 0 To 127
    hd(i) = 0
  Next
  a = "CYBDUMP1"
  For i = 1 To 8
    hd(i - 1) = Asc(Mid$(a, i, 1))
  Next
  For i = 0 To 11
    hd(10 + i) = sb(i)
  Next
  hd(8) = sb(8) : hd(9) = sb(9)
  hd(40) = CybSys.Host()                          ' the platform it came from (REVIVE's message)
  Mem s, 6, VarPtr(b0), 2                           ' the TPA top: the BDOS entry word at #0006
  tpa = b0(0) + b0(1) * 256&
  blen = tpa - &H100                               ' trim trailing zeros from the top down, 2K at a time
  Do While blen > 0
    off = &H100 + blen - 1
    k = CInt((off And &H7FF&) + 1)                  ' bytes back to the 2K boundary (at least 1)
    If k > blen Then k = CInt(blen)
    Mem s, W16(off - k + 1), VarPtr(buf), CInt(k)
    j = SlotFrame.LastNZ(VarPtr(buf), k)              ' (the last byte not 0: Z80, not a BASIC loop)
    If j >= 0 Then blen = blen - (k - 1 - j) : Exit Do
    blen = blen - k
  Loop
  hd(46) = CInt(tpa And 255) : hd(47) = CInt((tpa \ 256) And 255)
  hd(48) = CInt(blen And 255) : hd(49) = CInt((blen \ 256) And 255)
  hd(77) = 1                                        ' (the console page and state follow the program)
  Mem s, W16(&HFFFE&), VarPtr(b0), 2               ' the saved stack pointer (the hypervisor put it at #FFFE)
  hd(50) = b0(0) : hd(51) = b0(1)
  If SlotFrame.Canon(s, hd) = 0 Then Print "slot "; Num(s); " is waiting for a key just now - try again" : Again : End   ' (the registers, any machine's way: hd 52-76)
  Mem s, &HF6D8, VarPtr(nb), 13                  ' its program's name (in its bank)
  For i = 0 To 12
    hd(22 + i) = nb(i)
  Next
  pt = ""
  If sb(4) >= 65 Then pt = CybVol.PathOf(Chr$(sb(4)))
  hd(35) = Len(pt)
  For i = 1 To Len(pt)
    hd(35 + i) = Asc(Mid$(pt, i, 1))
  Next
  h = FileSystem.Open(fl, FileSystem.ForWrite)
  If h < 0 Then Print "can't make "; fl : Again : End
  If FileSystem.Write(h, VarPtr(hd), 128) <> 128 Then   ' (the header too: a full disc says so - 2026-11-01)
    r = FileSystem.Close(h) : r = FileSystem.Delete(fl)
    Print "the disc is full - not dumped" : Again : End
  End If
  off = &H100                                      ' the program: #0100 to #0100 + blen
  Do While off < &H100 + blen
    n = &H100 + blen - off
    If n > 2048 Then n = 2048
    Mem s, W16(off), VarPtr(buf), CInt(n)
    If FileSystem.Write(h, VarPtr(buf), n) <> n Then
      r = FileSystem.Close(h) : r = FileSystem.Delete(fl)
      Print "the disc is full - not dumped" : Again : End
    End If
    off = off + n
  Loop
  Mem s, W16(&HF700&), VarPtr(buf), 2048            ' its console: the text page, then the console's state
  r = FileSystem.Write(h, VarPtr(buf), 2048)        ' (8 bytes at #F682) and its colours (3 at #F6E5) - hd 77
  Mem s, W16(&HF682&), VarPtr(buf), 8               ' says they're there; the screen it had goes with it
  Mem s, W16(&HF6E5&), VarPtr(buf) + 8, 3
  r = FileSystem.Write(h, VarPtr(buf), 11)
  r = FileSystem.Close(h)
  Again
  Print "slot "; Num(s); " ("; Named(); ") dumped to "; fl; IIf(ran, " - it goes on", "")
End Sub

' a paused slot DUMP paused goes on
Sub Again()
  If ran Then r = CybSys.Pause(s, 0)
End Sub

' n bytes of slot t's memory from address ad to the address to (BDOS 131 op 10, kind 3: 2K at most)
Sub Mem(ByVal t As Integer, ByVal ad As Integer, ByVal dst As Integer, ByVal n As Integer)
  CybSys.SetWord 2, t : CybSys.SetWord 4, ad : CybSys.SetWord 6, dst : CybSys.SetWord 8, n
  r = CybSys.Ask(10, 3)
End Sub

' the program's name in nb (a length, then its letters)
Function Named() As String Max 12
  Dim q As Integer
  Named = ""
  For q = 1 To nb(0)
    If q > 12 Then Exit For
    Named = Named + Chr$(nb(q))
  Next
End Function

Function Num(ByVal v As Integer) As String Max 6
  Num = Trim$(Str$(v))
End Function

' a 0..65535 address as the matching signed Integer (for SetWord / Mem, which take Integer)
Function W16(ByVal v As Long) As Integer
  If v > 32767 Then W16 = CInt(v - 65536&) Else W16 = CInt(v)
End Function
