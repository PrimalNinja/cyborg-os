' REVIVE: a dumped slot back from a file into a slot, where it was. (DUMP is its own command: DUMP.bas.)
' Build for cyborgos with CybSys.cls, CybVol.cls, SlotFrame.cls.
'   REVIVE slot FILE [-f]   FILE back into that slot (closed, or at its command line): the program at
'                       #0100, the rest of the TPA cleared, paused - UNPAUSE slot and it goes on from
'                       where it was dumped. Another slot number is fine
' REVIVE refuses a dump from another platform (the build's stamp: C0's bank image) unless -f forces it -
' but a vCPC takes any dump (its TPA is the largest, its model universal). The zero page (#0000-#00FF:
' C0's stubs) and everything above the TPA (C0 itself) are the receiving machine's, never the dump's.
' Its scrollback and store aren't kept. The file: 128 bytes (CYBDUMP1, the state - with the TPA top and
' the trimmed length -, its name, its drive's path), then the program (the trimmed length)
Option ByRef
Option Explicit
Dim a As String Max 72, fl As String Max 64, pt As String Max 64
Dim s As Integer, r As Integer, i As Integer, h As Integer, force As Integer
Dim tpa As Long, blen As Long, off As Long, n As Long
Dim hd(127) As Byte, buf(2047) As Byte, sb(11) As Byte, nb(15) As Byte, b0(1) As Byte

a = Trim$(System.CommandLine())
force = 0
If InStr(UCase$(a), " -F") > 0 Then force = -1 : a = Trim$(Left$(a, InStr(UCase$(a), " -F") - 1)) + " " + Trim$(Mid$(a, InStr(UCase$(a), " -F") + 3))
a = Trim$(a)
i = InStr(a, " ")
If i = 0 Then Print "REVIVE slot FILE [-f]" : End   ' <--- CHANGED  REVIVE-only usage (no name-check)
s = Val(Left$(a, i - 1))
fl = UCase$(Trim$(Mid$(a, i + 1)))
If CybSys.State(s) = 255 Then Print "no slot "; Num(s) : End
Revive                                           ' <--- CHANGED  was: If REVIVE Then Revive Else Dump
End

' ---- REVIVE slot FILE
Sub Revive()
  h = FileSystem.Open(fl, FileSystem.ForReadRaw)
  If h < 0 Then Print "no "; fl : End
  r = FileSystem.Read(h, VarPtr(hd), 128)
  a = ""
  For i = 0 To 7
    a = a + Chr$(hd(i))
  Next
  If r <> 128 Or a <> "CYBDUMP1" Then r = FileSystem.Close(h) : Print fl; " is no dump" : End
  r = CybSys.SlotState(s, VarPtr(sb))             ' (this build's stamp, this host)
  If sb(8) <> hd(8) Or sb(9) <> hd(9) Then      ' another platform: a vCPC (host 4) takes it, else -f
    If CybSys.Host() <> 4 And force = 0 Then r = FileSystem.Close(h) : Print fl; " is from "; Plat(hd(40)); " (REVIVE "; Num(s); " "; fl; " -f to force)" : End
  End If
  tpa = Peek(6) + Peek(7) * 256&                   ' this machine's TPA top
  blen = hd(48) + hd(49) * 256&
  If &H100 + blen > tpa Then r = FileSystem.Close(h) : Print fl; " is too big for this machine's memory" : End
  If CybSys.ReviveBegin(s) <> 0 Then r = FileSystem.Close(h) : Print "slot "; Num(s); " isn't closed (RESET "; Num(s); " first)" : End
  off = &H100                                      ' the program back at #0100 (the trimmed length)
  Do While off < &H100 + blen
    n = &H100 + blen - off
    If n > 2048 Then n = 2048
    If FileSystem.Read(h, VarPtr(buf), CInt(n)) <> n Then
      r = FileSystem.Close(h) : r = CybSys.Ask(2, s)   ' (half read: the slot reset)
      Print fl; " is short - not revived" : End
    End If
    CybSys.SetWord 2, s : CybSys.SetWord 4, W16(off) : CybSys.SetWord 6, VarPtr(buf) : CybSys.SetWord 8, CInt(n)
    r = CybSys.Ask(10, 4)
    off = off + n
  Loop
  r = FileSystem.Close(h)
  Clear s, &H100 + blen, tpa                        ' the rest of the TPA to NOP (#00)
  If hd(77) = 1 Then                                ' its console page and state (hd 77): the screen it had
    If FileSystem.Read(h, VarPtr(buf), 2048) = 2048 Then Put s, W16(&HF700&), VarPtr(buf), 2048
    If FileSystem.Read(h, VarPtr(buf), 11) = 11 Then Put s, W16(&HF682&), VarPtr(buf), 8 : Put s, W16(&HF6E5&), VarPtr(buf) + 8, 3
  End If
  If hd(52) <> 0 Then                               ' the registers' frame built this machine's way
    r = SlotFrame.Native(s, hd)                     ' (a CPC's dump on a vCPC, or the other way)
  Else                                              ' (an older dump: its stack pointer as it was)
    b0(0) = hd(50) : b0(1) = hd(51)
    CybSys.SetWord 2, s : CybSys.SetWord 4, W16(&HFFFE&) : CybSys.SetWord 6, VarPtr(b0) : CybSys.SetWord 8, 2
    r = CybSys.Ask(10, 4)
  End If
  For i = 0 To 11
    sb(i) = hd(10 + i)
  Next
  For i = 0 To 12
    nb(i) = hd(22 + i)
  Next
  CybSys.SetWord 2, s : CybSys.SetWord 4, W16(&HF6D8&) : CybSys.SetWord 6, VarPtr(nb) : CybSys.SetWord 8, 13
  r = CybSys.Ask(10, 4)                            ' the program's name back in its bank (#F6D8: PS, TOP, the kernel)
  r = CybSys.ReviveDone(s, VarPtr(sb))
  Print "slot "; Num(s); " ("; Named(); ") revived, paused - UNPAUSE "; Num(s); " and it goes on"
  pt = ""
  For i = 1 To hd(35)
    pt = pt + Chr$(hd(35 + i))
  Next
  If hd(14) >= 65 Then
    If CybVol.PathOf(Chr$(hd(14))) <> pt Then Print "(its drive "; Chr$(hd(14)); ": was "; pt; " where it was dumped)"
  End If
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

' a 0..65535 address as the matching signed Integer (for SetWord / the ops, which take Integer)
Function W16(ByVal v As Long) As Integer
  If v > 32767 Then W16 = CInt(v - 65536&) Else W16 = CInt(v)
End Function

' slot t's memory from address lo up to (not including) hi set to 0 (NOP) - 2K at a time
Sub Clear(ByVal t As Integer, ByVal lo As Long, ByVal hi As Long)
  Dim p As Long, c As Long
  For p = 0 To 2047
    buf(p) = 0
  Next
  p = lo
  Do While p < hi
    c = hi - p
    If c > 2048 Then c = 2048
    CybSys.SetWord 2, t : CybSys.SetWord 4, W16(p) : CybSys.SetWord 6, VarPtr(buf) : CybSys.SetWord 8, CInt(c)
    r = CybSys.Ask(10, 4)
    p = p + c
  Loop
End Sub

' the platform a host number names (DUMP's hd(40))
Function Plat(ByVal hh As Integer) As String Max 16
  If hh = 0 Then Plat = "an Amstrad CPC"
  If hh = 1 Then Plat = "a ZX Spectrum Next"
  If hh = 2 Then Plat = "a CPC (C0 build)"
  If hh = 3 Then Plat = "an MSX"
  If hh = 4 Then Plat = "a vCPC"
  If Plat = "" Then Plat = "another machine"
End Function

' Put: n bytes from p into slot s at address a (the hypervisor's op 10 kind 4)
Sub Put(ByVal s As Integer, ByVal a As Integer, ByVal p As Integer, ByVal n As Integer)
  CybSys.SetWord 2, s : CybSys.SetWord 4, a : CybSys.SetWord 6, p : CybSys.SetWord 8, n
  r = CybSys.Ask(10, 4)
End Sub
