' VER: CyborgOS's version - the build number it was built as (docs/build-info.txt's entry), shown as
' YYYYMMDD.NNN: the date and that day's build number. The hypervisor puts the two values in every
' slot's page zero at Install (#0051 the date as a word, #0053 the number: Hyp.cls hi_p0), from
' src/bas/Version.cls, which the builder writes from build-info.txt - so every machine's hypervisor
' answers its own, and nothing is asked of the kernel. Build for cyborgos with CybSys.cls.
'   VER            CyborgOS 20261108.003 (CPC)
' (c) 2026 Cyborg Unicorn Pty Ltd - MIT License
Option ByRef
Option Explicit
Dim d As Integer, n As Integer, h As Integer, s As String Max 40
If CybSys.Ask(7, 0) = 255 Then Print "VER: not CyborgOS" : End      ' (op 7, the memory: every CyborgOS answers it; the
h = CybSys.ByteAt(1)                                              ' host is its byte 1 - as MEM reads it)
d = CybSys.VersionDate()
n = CybSys.VersionNum()
s = Trim$(Str$(2000 + d \ 512)) + Right$("0" + Trim$(Str$((d \ 32) Mod 16)), 2) + Right$("0" + Trim$(Str$(d Mod 32)), 2)
s = s + "." + Right$("00" + Trim$(Str$(n)), 3)
Print "CyborgOS "; s; " (";
Select Case h                                    ' (0 the CPC, 1 the Next, 2 the CPC's flat C0 build, 3 the MSX, 4 a vCPC)
  Case 0: Print "CPC";
  Case 1: Print "Next";
  Case 2: Print "CPC, flat C0";
  Case 3: Print "MSX";
  Case 4: Print "vCPC";
  Case Else: Print "host "; Trim$(Str$(h));
End Select
Print ")"
