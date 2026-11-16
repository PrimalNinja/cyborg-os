' RCOPY: a running slot (or a program file) copied to another machine; the source is paused, copied,
' then unpaused - it goes on here too (two copies from that moment). A program file is sent to run
' fresh there. The transfer is CybXfer.cls, shared with RMOVE. Build for cyborgos with CybXfer.cls,
' CybSys.cls, SlotFrame.cls.
'   RCOPY slot address[:port] [word] [-o target] [-f]   (or a program: NAME.CYB)
' address: a name or 192.168.1.20; the port SLOTD's (6464) unless given. word: the one SLOTD asks for.
' -o target: that slot there killed and taken over (only one SLOTD allows). -f: a running slot taken by
' another kind of machine (a vCPC takes any anyway; a CPC only with -f).
Option ByRef
Option Explicit
CybXfer.Run(0)                                   ' copy: pause, copy, unpause (the source goes on)
