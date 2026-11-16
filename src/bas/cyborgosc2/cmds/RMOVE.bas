' RMOVE: a running slot moved to another machine - the source is paused, copied, then terminated once
' the other end has it (it goes on here if the send fails). The transfer is CybXfer.cls, shared with
' RCOPY. Build for cyborgos with CybXfer.cls, CybSys.cls, SlotFrame.cls.
'   RMOVE slot address[:port] [word] [-o target] [-f]
' address: a name or 192.168.1.20; the port SLOTD's (6464) unless given. word: the one SLOTD asks for.
' -o target: that slot there killed and taken over (only one SLOTD allows). -f: a running slot taken by
' another kind of machine (a vCPC takes any anyway; a CPC only with -f).
Option ByRef
Option Explicit
CybXfer.Run(-1)                                  ' move: pause, copy, terminate the source
