# CyborgOS - design

(History: this is the design as it was planned and revised. The current design is cyborgos-design.md; the user requirements cyborgos-requirements.md.)

CyborgOS is a hypervisor for the Amstrad CPC, written in NTC BASIC (with `#asm` where speed or
the bank switch needs it), running up to 20 CP/M programs, each in its own 64K bank. It is a
separate project from NTC BASIC (see [README.md](../README.md): the two
versions and what each is for); the hypervisor is an ordinary NTC program for cpcfw, and the
programs are cpm builds.

Status (2026-10-26): the 320K version - `bas/cyborgosc2/` (Main.bas, Hyp.cls, Hot.cls,
Ent.cls: C0; test programs in `tasks/`, disc commands in `cmds/`) with the kernel,
`bas/cyborgoskernel/KERNEL.bas` - is where work goes; 320K is the least it runs on, 576K the
realistic machine, more is better. The 128K version (a 6128) is dropped: no more development
(`bas/cyborgos128kb/`, as it was frozen). Checked in the harness (2 slots with 320K, 4 with
576K, 20 with 4MB; refused with 128K). What it does now, and where it differs from the design
below:

## 0. The kernel split (2026-10-26)

CyborgOS is two programs, on the CPC and on the Next alike:

| | Where | What |
|---|---|---|
| C0 | main RAM: CYBORGOS.BIN (cpcfw, `bas/cyborgosc2/Main.bas`), CYBORGOS.NEX (zxn, `bas/cyborgos/Main.bas`), CYBORGOS.COM (msxdos, `bas/cyborgosmsx/Main.bas`: docs/cyborgos-msx-port.md) | the memory manager (the banks, the pages, the slots' memory - the Memory class, Far), the hardware (the screen and its console - Hyp.Con, Say, Scr, the inks -, the keys - Hot -, the discs and the card - Hyp.FileCall -, the firmware, the network), running the slots (Hyp.Run), the BDOS calls that are its own (the files, the DMA, the drive, BDOS 131's memory, store, claims, network and ports, RAMDISC) |
| the kernel | KERNEL.CYB (`bas/cyborgoskernel/KERNEL.bas`, NTC's cyborgos platform: one file for both machines), in a 64K bank of its own | the scheduler (RunNext), the command line, TOP, the slots' states, the BDOS calls that are its (the end, a key wait, PS / KILL / RESET / FG / WAIT / MODE / TOP / MEM) |

Boot is C0's, as before: COSLOAD (the CPC) or the NEX loader starts CYBORGOS.BIN / .NEX, which
sets up the memory and the pages, takes the kernel's bank before the slots' (the CPC's C2 of the
next free 64K; the Next's #0000-#BFFF swapped in with the tilemap's bank 5 above), puts the bank
image in it (#0000-#00FF: the restarts, the BDOS at #0005, the interrupt at #0038, the switch at
#0044; the stubs at #EF00) and reads KERNEL.CYB into it at #0100 - from the boot drive on the CPC,
the boot archive (A:) on the Next - then runs it as it runs a slot's program. From then on C0
only serves: the kernel's BDOS 132 with DE = its block at #EE00 (C0 reads it through the window
with the kernel's page 3 in: #6E00) - the op and up to 4 words, the answers back with C0's clock,
up to 216 bytes of data either way. `KERNEL.bas`'s header lists the ops: a slot's bytes and
words, strings to and from a slot, the console, the screen, RUN (a slot's slices, its BDOS calls
answered in C0 as they come - only the ones that are the kernel's come back), the files, the
drives, the store, the memory's totals and map, the system keys, a frame's wait, the slots'
states and the slot in front (C0 keeps those for the services), BOOT and QUIT.

**The CPC since the afternoon of 26 Oct: the kernel runs the slots.** The kernel switches into a
slot itself (KRun) and the slot's interrupts come back to it (each bank's #0038 goes to the
kernel's RAM setting, kept at #003B of its page zero by Install). It counts them - a slice is 6, a
turn 3 slices - and at each frame (the sync, or 6 interrupts) visits C0, which runs the firmware's
interrupt handler once (the keys, the frame's events, the system keys' class) and makes the
clock up for the interrupts it didn't see (KL TIME SET), then goes straight back. The kernel's own
interrupts (while its code runs) are counted the same way (KInit puts its handler at its #0038).
A slot's far call takes the route at #0008 of its page zero (RST 1-5's bytes, which CP/M leaves
unused): 0, #81 (a key wait) and 131's ops 0-9 to the kernel; the rest - the files, the console's
#80, RAMDISC, 131's memory / claims / network / ports - to C0, which answers the slot directly (Go:
C0 now only waits to be called) and the slot carries on without the kernel. TOP's counts of those
come from C0 once a second (STATS). Against the 05:02 build: CRUNCH 5% faster, DIR 4% faster,
LINES 5% slower, PS 9%, TYPE 20% (their start and end are kernel work) - in the harness, whose
firmware is a stand-in; on the real ROMs the firmware's interrupt work, which the slots no longer
pay at 300 a second, was a third of the CPU. The Next is still as below (C0 runs the slots for the
kernel: RUN).

Main RAM keeps C0 only: on the CPC the program, then its arrays (the disc ROM's two 2K buffers
among them, out of the hypervisor's page now) up to #9738 with a 512K expansion's page tables (#94CB before the kernel ran the slots), 3.8K free under AMSDOS's #A5F0 (it was 1.2K, with the buffers elsewhere);
on the Next #981D (it was #AFEB), the limit #BE00. The kernel has #0100-#EDFF of its own bank:
16K used (#0100-#4130). The cost is the bank (one 64K the slots and RAM discs don't get) and the calls: each
is a switch both ways and a dispatch; CRUNCH (pure computing) runs 14% slower than before the
split, LINES 7%, DIR 8%, PS and TYPE (short: their start and end are kernel work) 17-19%
(`tools/regress/cosperf.js`, the harness, against the 26 Oct 05:02 build). It is CP/M Plus's
memory model turned round: CP/M Plus runs the programs in C2 and the system in main RAM.


- The switch at #0040 is in every cpc / cpcmin / cpcfw program's start code (`jr` over
  #0042-#004C: #0042 main RAM's SP, #0044 `out (c), c`, #0046 `jp` the landing
  `ld sp, (#0042) : ret`). A bank has `out (c), c` at #0044 and its own `jp` at #0046.
- The task entry is a CP/M BDOS at #0005, with a CP/M 2.2 BIOS jump table at (#0001) (decided:
  programs built for the cpm platform run unchanged, other CP/M 2.2 programs as far as they keep
  to the BDOS and BIOS). The whole list is in the user guide (section 5). On discs the file
  calls are Hyp.FileCall, Z80 on the disc ROM's cassette calls (delete and rename through its
  |ERA and |REN; random records by reading on; search through UniDOS's listing); on RAM discs they are
  the driver's, with real random access.
- Programs are `.CYB` files: a cpm build with an AMSDOS header. `RUN name` loads name.CYB at
  #0100 of the slot's bank, else name.COM - a plain `.COM` (no header), read with
  `FileSystem.ForReadRaw` to its real end (UniDOS knows it; a RAM disc its records). (Earlier
  versions needed a FILES.DIR / NAME.HDR entry for one: AMSDOS can't give the length; gone with
  FILES.DIR - the commands read the real directories now: UniDOS's listing, a RAM disc's.) CD runs the disc system's |letter (KL FIND COMMAND, KL
  FAR PCALL) per slot. UniDOS is found by its hidden command Ctrl J (#8A), looked for by Hyp's
  fl_fcj through ROMs 0-15 - not KL FIND COMMAND: the M4's ROM has a Ctrl J of its own (a
  restart) and in slot 6 comes first; the ROM named "M4 BOARD" is passed over. (Its folder cache
  starts at #6040 for that code's room: 111 entries.) Until the disc's own
  directory is read (record counts, random access), then for long names and virtual
  directories.
- Scheduling is from the hypervisor's main loop: a program runs for a time slice of 6
  interrupts (1/50 s; the interrupts inside a slice are handled in Hyp.Run's code, with no trip
  through BASIC) or until a BDOS call that needs the hypervisor; a turn is up to 3 slices (the
  main loop's BASIC between slices took a fifth of the CPU). NTC's safe points let
  interrupts in, so a program with no BDOS calls still gives the CPU back. The front slot gets
  every other turn (half the time). The system keys (Control + 1-8, Control + ESC) are an
  interrupt class (Hot.cls, 50 a second); with more than 8 slots (16 on 2MB or more) a number
  pressed twice quickly is slots 9-16. Each slot's command line is kept in its bank (#F68F).
- Keys: the hypervisor puts the slot's next key in its bank (#F681); the BDOS stub answers 1,
  6 (#FF / #FE) and 11 from it, with no switch.
- Characters out are collected by the BDOS stub in the bank (128) and handed over when full,
  at a far call or at the end of a slice (IX = how many). The console is Z80 (Hyp.Con): with
  the slot's page 3 in the window once, it reads them from the bank, writes the slot's page (a
  ring of 25 rows: no copy to scroll; the column, row, ring and escape state in the bank at
  #F682) and, for the front slot, screen memory directly (the firmware's matrices, its own
  addresses from SCR GET LOCATION; SCR HW ROLL to scroll). Main.bas keeps the BASIC it
  replaced, commented out, for comparison.
  TOP (Control + ESC) shows the last whole second's turns, BDOS calls and characters per slot,
  drawn once (Hyp.Say, straight into screen memory); the TOP command prints it into the console.
- Every register is kept for a program over a BDOS call and an interrupt (IX, IY, the
  alternate set); the hypervisor keeps its own (the firmware's BC') round each run, runs the
  firmware's interrupt handler (`rst #38`) for an interrupt that stopped a program, and turns
  the upper ROM off while a program runs (Library: ROM has the keyword ROM on).
- The command line is one copy in the hypervisor, with each slot's line in its bank (RUN, FG,
  PS, TOP, KILL, RESET, WAIT, CLS, MEM, DIR, CD, QUIT; `B:` alone is CD B). Any other name runs
  that program from the slot's drive (then A), the rest of the line its command tail. HELP,
  COPY, ERA, TYPE, PREP and RENAME are programs on the disc (`cmds/`). Control + 1-8 brings a
  slot to the front (more than 8 slots: the number twice for 9-16).
- MODE per slot (Hyp.Scr's table: 2 80 x 25, S 84 x 24 - the console 80 x 24 and a status strip
  of 4 columns on the right, the default -, W 88 x 23, UW 96 x 21, P 64 x 32): columns x rows <=
  2048 so each pixel line of the text stays in its 2K block and the hardware scroll still works.
  CyborgOS sets the CRTC itself (R1, R2, R6, R7: widths, heights, sync positions centred on the
  standard; R12 / R13: the start, kept within 2K - MA10 / MA11 clear) and draws and scrolls by
  its own columns (Hyp.Con: scc, sco), not through the firmware's screen pack (it knows only
  80 x 25). The slot's columns, rows and mode are in its bank (#F687): the console wraps and
  scrolls by them, the bank's BDOS answers 49 (CP/M 3's SCB: #1A width - 1, #1C rows) from them.
  The screen follows the slot in front (ToFront: Hyp.Scr(mode, 2), then its page drawn); TOP is
  drawn in MODE 2; QUIT puts 80 x 25 back before the firmware's Mode.
- Each slot's text page (2K at most: a ring of its rows) is at #F700 of its bank; the BDOS, the CP/M BIOS jump table
  and the stubs at #EF00 (the top of the TPA), the font at #F300 (the console draws from the
  bank's own copy), the characters out at #F600, the saved SP at #FFFE: 59.5K for a program.
- The system drive Z: at start RAMDISC.CYB copies the files the boot drive's CYBORGOS.Z names to a
  RAM disc Z; names typed are looked for on Z, the slot's drive, the boot drive. Built in only
  RUN, CLS, QUIT - the other commands are programs that ask the hypervisor through BDOS 131.
- RAM discs (RAMDISC.CYB): drives A-P made of free 16K pages, with real CP/M random access. The
  driver (Z80, ~3K, carried by RAMDISC.CYB) goes into a page of its own and runs there at
  #4000; Hyp.FileCall offers it every file call first (it answers its drives', the rest go on
  to the disc ROM); its copies go through a 30-byte routine in the hypervisor (it can't switch
  the window it runs in). Files are 2K-block chains; an open file is its FCB (d0, d1 its entry),
  so any number are open. Main RAM cost: about 600 bytes.
- BDOS 1, 2, 3-11 and 27-31 are answered in the bank; the default FCBs are filled from the
  command tail before #0100 runs; search (17, 18) reads UniDOS's listing, size (35) counts records.
- Speed: 200 lines of 62 characters scroll at about 16 lines a second on the real ROMs (was 3,
  then 8 with the BASIC console; and the screen didn't scroll). Profiled on the real ROMs
  (realcpc PROF): the firmware (its interrupts, 300 a second) about 33%, Hyp.Con 27%, the
  program 18%, the hypervisor's BASIC the rest. A BDOS call that reaches the hypervisor is
  still a round trip through BASIC.
- Memory (the RAM build): `Option Reserve` builds round the window - the hypervisor fills
  #0040-#3FFF and goes on at #8000 to about #999C with its arrays (strings and variables are
  laid out one by one, filling what is left below the window); the Memory class's tables follow
  it, 3 bytes a page (its RAT, 1 byte, and each page's port, 2: PRIMAL's layout), up to the top
  of free RAM (#A5F0 with AMSDOS alone; lower when the ROMs started take more). Option Memory
  Heap Pages 257: all 64 banks of 4MB; about 2.3K is left over with 4MB (3K on 576K), less
  with ROMs like UniDOS - MEM's "free" line shows it. The
  hypervisor's own page (the first expansion bank's page 0, C4, taken before any slot's bank):
  #4000-#4FFF free (the disc ROM's two 2K file buffers were there: in main RAM since the kernel
  split), #5000-#52FF the font, from #5300 the bank
  image (page zero, the stubs: Install copies them into each bank) and FileCall's page code -
  window data (NTC's `; @window`): in CYBORGOS.BIN at #5300 of the window hole, copied into the
  page by FileCall 99 at the start, never in main RAM. FileCall's main RAM part keeps only the
  entry, the RAM disc driver's turn, the copies that switch the window to a slot's page (the
  page code can't: it runs in the window) and the way back. Main RAM's own #4000-#7FFF is free
  once that copy is done. The service page (the first bank's page 1, C5): the services of BDOS
  131 ops 10, 11, 13, 14, 15 (memory reads, the pointer, the store's blocks, the tables - MON's,
  any program's), 16-19 (the claims: a table of 16) and 20-27 (the network: the M4's sockets,
  each a slot's - closed when its program ends), 28-33 (the ports: 8 named mailboxes of 128 bytes), Z80 from #6000 (Hyp.Svc: window data at #6000 of the hole, copied there by
  Svc(0) at the start); main RAM keeps its entry and the copy that switches the window (sv_dx).
  The rule: main RAM holds the core (the switch, interrupts, entries - since the kernel split
  the main loop is the kernel's, section 0); the rest goes in the hypervisor's pages. Every string parameter, function result and temp is the longest
  declared string (82: a screen line and CR LF; was 130). The Library: ROM build ends at about
  #8212 (with MODE), its tables to #8800.
- Room: the file work in Z80 (Hyp.FileCall, no FileSystem class or 2K buffer), the program
  names in each bank (#F6D8), HELP on the disc. Copies between main RAM and a slot are
  `Memory.Copy` through a 128 byte buffer (`Option Buffer &H3F80, 128`: PRIMAL's copy buffer size, at
  #3F80-#3FFF just under the window - it was `Option Buffer Size 128` until NTC 20261116-1).
  AMSDOS's own messages ("NAME.CYB not found" when RUN looks) are kept off
  the console with TXT VDU DISABLE (Hyp.Vdu 0; on again for the last Print). Firmware
  jumpblock calls only - nothing in a ROM's own RAM (every CPC model's ROMs differ): so a disc
  error's "Retry, Ignore or Cancel?" is asked unseen and waits for a key (R / I / C).

## 0a. The C0 build (the CPC, 26 Oct evening: to compare with the split)

The CPC's two builds are called **C0** and **C2** (Julian, 29 Oct): C0 is CyborgOS all in main RAM
(this section - its files still say flat: `bas/cyborgosc0/`, `build/dskc0`, CYBC0.BIN); C2 has
the kernel in a 64K bank of its own (RAM setting C2) with C0, the hypervisor, in main RAM - the one
the Next, the MSX and the vCPC share the kernel of. Double buffering is not CyborgOS's (29 Oct): a game
that needs it takes the machine over, or draws on a V9990.

CYBC0.BIN (`bas/cyborgosc0/`: the 05:02 C0 - no kernel bank, C0 runs everything as before the
split) with main RAM laid out again, on its own disc set `build/dskc0/cos-disk1..7.dsk` (disc 1:
CYBC0.BIN as CYBORGOS.BIN, COSLOADC0.BIN as COSLOAD.BIN, no KERNEL.CYB; discs 2-7 the same files
as `build/dsk`):

| | |
|---|---|
| #0040-#3FFF | the start code, NTC's library code, Hyp and Ent (Option Place: never in #C000-#FFFF), then as much of the rest as fits |
| #4000-#7FFF | the screen (main RAM's page 1); the window for the banks' pages as before (the gate array shows main RAM whatever the CPU has there) |
| #8000- | the variables, strings, the library's data, the arrays, the memory tables (build 20261116-7: `ntc_free` #93A6, about 4.6K free under #A5F0; it was #921E when this was written) |
| #C000-#FFFF | the rest of the code (the BASIC procedures, Main's and the Memory class's #asm) |

NTC's Option HighCode (cpcfw) puts the code for #C000 in the file at #4000-#7FFF, round the window
data at the same offsets; the start code copies #4000-#7FFF up and moves the screen there (SCR SET
BASE #40). Main.bas clears the screen (Mode 2) only after the window data was copied out. The
console now has the slot's page 3 at #C000 (RAM layout 1: `wp(i)` = the slot's setting Or 1)
instead of in the window, its addresses #F6xx-#FFxx, the screen's #4000-#7FFF; TOP's characters
come from a 768-byte copy of the font in main RAM (`hft`, FontInit); the services' pointer (Svc 11)
is drawn by `pt_xor` in main RAM (the service page is where the screen is). No double buffering:
the old "second screen" at main RAM's #4000 is the screen. MEM knows it by its host byte 2.

Time in the harness (cosperf.js), 05:02 / split (kernel runs the slots) / flat: LINES 5066 / 5295 /
5059 ms, CRUNCH 6294 / 5980 / 6295, DIR 1958 / 1877 / 1932, PS 378 / 411 / 370, TYPE 665 / 800 /
665. The C0 build is the 05:02 build's speed (the same code) with 16K more room.

## 1. The pieces

| Piece | Where | Built with |
|---|---|---|
| Hypervisor (C0) | main RAM | NTC, cpcfw target (the Next: zxn), full build or Library: ROM (firmware on for now) |
| The kernel | a 64K bank of its own (C2) | NTC, the cyborgos target (a slot's program): KERNEL.CYB, both machines |
| Tasks (programs, the CLI) | one 64K bank each (C2, CA, D2 ... #FA) | NTC, the cyb target (CP/M-like, org #0100) |
| Drivers, classes, sprites, data | RAM pages outside the task banks | NTC page / overlay classes, called by the hypervisor |

The hypervisor owns everything banked: allocating banks and pages, loading, the #4000
window, files, drivers, the screen. A task sees only its own 64K and the switch.

## 2. How many tasks

Instances = half the extra 64K banks, at most 20 (4 in the Library: ROM build); 320K at least.
The hypervisor's page (the first bank's page 0) is taken first, then the kernel's bank, then the
slots' banks (`AllocBank`): up to 7 from the first 512K block (port #7F), the rest from the next
ones. The rest of the banks are left for data, classes and drivers (RAM discs: one bank fewer than
before the kernel split).

| Extra RAM | Banks | Tasks | Left for data, classes, drivers |
|---|---|---|---|
| 64K (6128) | 1 | - (the 128K version, dropped: 1) | - |
| 256K | 4 | 2 | 1 bank: the hypervisor's pages (3 of them free) |
| 512K | 8 | 4 | 256K |
| 1024K | 16 | 8 | 512K |
| 2MB | 32 | 16 | 1MB |
| 3MB | 48 | 20 | 28 banks |
| 4MB | 64 | 20 | 44 banks |

The 320K version (`bas/cyborgosc2/`): 320K at least (a 256K expansion; a 6128 alone won't
do). The hypervisor takes the first expansion bank's pages for its own data (C4 first: the disc
buffers, the font, the bank image, FileCall's page code; C5 the services; C6, C7 as it grows),
never a slot; slots = half the
banks, at most 20 (Control + 1-9, 0; twice: 11-20); main RAM's own #4000-#7FFF is left free (a
second screen). Not yet moved there: the Memory class's tables (still after the program, in
main RAM).
- RAM discs survive a reset. Each driver page has "CYBD", a magic word and a checksum of D_POOL
  at #7F00 (kept up to date as discs and pages are made or dropped). A reset leaves the expansion
  RAM as it was, so at boot - after the hypervisor's pages and the slots' banks, before RAMDISC -
  the probe (Main's ProbeDiscs) scans the free pages for the signature, and on a valid one
  reclaims that page and every page its D_POOL lists (Hyp.ClaimPage). Z and any other RAM disc
  are then live with no loading; only a cold start (no signature found) builds Z from the disc.

## 3. Gate array settings

Value = `#C0 + bank * 8 + layout`, port high byte `#7F` (first 512K) down to `#78`.

| Layout | #0000 | #4000 | #8000 | #C000 | Used for |
|---|---|---|---|---|---|
| C0 | main 0 | main 1 | main 2 | main 3 | the hypervisor |
| C1 | main 0 | main 1 | main 2 | bank page 3 | a task drawing on the #4000 screen (main block 1) |
| C2 | page 0 | page 1 | page 2 | page 3 | a task running (its whole 64K) |
| C3 | main 0 | main 3 | main 2 | bank page 3 | a task drawing on the #C000 screen (main block 3), seen at #4000 |
| C4-C7 | main 0 | bank page n | main 2 | main 3 | the hypervisor reaching a task's or a class's page through the window |

Bank n's C2 is `#C2 + n * 8` (banks 0-7: #C2 #CA #D2 #DA #E2 #EA #F2 #FA); its C3 is that +1,
C1 that -1. The CRTC always shows main RAM, so a task in C2 can't see the screen; C1 / C3 let
a task's code in its own top 16K write the screen through #4000 (the same trick as Graphics
on CP/M Plus).

## 4. The switch

After `out (c), c` the next instruction is fetched from the other map. So each side keeps its
own bytes after the `out`, and only #0044-#0048 is reserved in both.

Main RAM (the hypervisor; NTC cpc / cpcmin / cpcfw programs start at #0040):
```
#0040  jr start                ; 18 xx   the program jumps over
#0042  dw 0                    ;         the hypervisor's saved SP (low: not in the screen)
#0044  out (c), c              ; ED 49   BC = the task's setting
#0046  jp hypervisorreceiver   ; C3 lo hi  runs when main RAM is switched in
#0049  start:
```

Each bank (in the BIOS scratch area CP/M gives #0040-#004F):
```
#0044  out (c), c              ; BC = #7FC0, or another bank's setting
#0046  jp cpmreceiver          ; runs when this bank is switched in
```

Handing over (either side): push what it wants kept (in its own memory - a bank's at the top
of its TPA), push its resume address, store SP in its own spot (main #0042, a bank e.g.
#FFFE), load BC with the target's setting, `jp #0044`. Jumps only, no calls.

Receiving: the receiver loads that side's SP from its own spot and `ret`s to the resume
address it pushed. Each side picks where it resumes: the interrupt route resumes with a full
restore, the far call route with almost none.

Bank to bank works the same: the arriving bank's own #0046 takes it to its own receiver.

## 5. Interrupts and scheduling (existing NTC interrupt classes)

- While a task runs, the interrupt is fetched from the bank's #0038: it saves the task (full
  register save on the task's stack, SP in its spot), switches to main RAM and returns into
  the hypervisor. On cpcfw the hypervisor then runs the firmware's handler (the clock, keys,
  sound and the fast ticker events that drive NTC's interrupt classes).
- **The scheduler is the interrupt classes.** Fixed-rate classes (music, network, drivers) are
  served first at their own rate; the 8 tasks are `Share` classes taking turns on the
  interrupts the fixed ones don't need (equal weights = round robin, a waiting task skips its
  turn). More or busier tasks only slow the tasks, never a fixed class.
- A task's Tick resumes that task. Keys and hotkeys (Ctrl+ESC task list, Ctrl+1..8 switch or
  start) are a Tick with the Keys class.
- Limits: 16 classes (8 tasks + 8 fixed); tasks run in normal mode only (cyb forces it: turbo
  keeps interrupts off).

## 6. Far calls (messages)

Through the same switch. Only SP changes and BC carries the setting, so A, DE, HL, IX, IY and
the alternate set reach the other side untouched:
- task to hypervisor: A = service, other registers = arguments; pointers are addresses in the
  task's own bank;
- the hypervisor knows the task (its current task), reads / writes the task's memory by
  putting the bank's page in the #4000 window (Memory class);
- reply: HL = result, carry = error, back through #0044 to the task's far call resume, which
  `ret`s to its caller without popping over HL.

Rules: one far call inside the hypervisor at a time (no task switch while a service runs; a
long one, such as a disc call, marks the caller waiting). Shared code in main RAM keeps
per-task state in arrays indexed by task number.

## 7. The bank (cyb target)

| Address | Use |
|---|---|
| #0000 | `jp` the exit (back to the CLI) |
| #0005 | the BDOS-style entry (decision: CP/M-compatible, see 10) |
| #0038 | the interrupt save, jump to the switch |
| #0044-#0048 | `out (c), c` / `jp cpmreceiver` |
| #005C-#00FF | CP/M page zero (FCB, command tail / DMA) |
| #0100 up | the program |
| top of the TPA | the receiver, save / restore, far call stub, stack, 2K text buffer, front flag |

59.5K for the program (#0100-#EEFF). A task that asks for graphics gets a 16K screen block (any RAM).

## 8. The screen

- Mode 2, text first. A background task writes its own 2K text buffer (or its 16K screen
  block); it doesn't know it isn't in front.
- The front task writes the real screen directly: C3 (screen at #C000) or C1 (screen at
  #4000), its drawing code in its own top 16K.
- On a switch the hypervisor copies the screen back to the old task's block and the new
  task's block in (or renders its text): about 0.2 s; a 2K text page about 0.08 s.

### 8a. The console on a V9990 (2026-10-27: the CPC and the MSX)

A V9990 (E-VDP-III) - the CPC's Powergraph or an MSX card through AMSDAP at &FF60-&FF6F, an
MSX's GFX9000 / Video9000 at #60-#6F (the MSX decodes the low byte only, so &FF6n is right for both)
- is CyborgOS's screen when Main finds one (`V9.Probe`: R#15 gives back what is written; `NOV9990`
on CyborgOS's command line - the CPC's at #BE80, `CYBORGOS NOV9990` on the MSX - leaves it
alone). `src/bas/cyborgosc2/V9.cls`, in both C0s:

- B3, 512 x 212 at 4 bits a pixel: palette 0 the paper, 1 the pen (CPC blue, bright yellow; a
  slot's own colours - Inks - are those two entries, nothing drawn again). 80 columns of 6 x 8 (84
  in MODE S: the strip), in the middle; MODE W / UW are 80 there, MODE P 64 x 26.
- The text is a ring of 32 rows in the image's lines 0-255, shown from SCAY (R#17 / R#18, rolled
  at 256 lines): a line feed is a register write and a cleared row - the CPC's CRTC scroll and
  the MSX's R#23 again. 26.5 rows on the screen: the rows under the console kept blank.
- The font is drawn once into lines 256-271 (the CPC: NTC's ntc_font6, 760 bytes of window data
  read from main RAM's own #4000 at the start - no main RAM; the MSX: the main ROM's own through
  RDSLT); a character is an LMMM from there, a row cleared an LMMV, the cursor an underline XORed
  (LMMV, LOP XOR). A command's 21 registers are written once the one before has ended.
- Con, Say, Scr, Inks and Vdu 1 go there instead of the machine's own screen (`v9_on`); the CPC's
  screen keeps what it had (GUI and the other graphics programs still draw on it). Scr leaves the
  CPC's CRTC alone then: its V9990 table has 0s for R1, R2 and R7, and written they stopped the
  CRTC's sync - no frame flyback, no interrupts (found in the 1984 emulator: tools/emu84).
- Checked on 1984's V9990 (its own emulation, not NTC's model): boot, DIR, PS, MODE P, TOP, HELP.
- Speed (the harness, the MSX: LINES): 2888 ticks, against TEXT 2's 1763 and the CPC screen's 5066
  - the Z80's share; the chip's own drawing on top of it isn't modelled.

## 9. Fast graphics

Compiled sprites in classes in RAM pages, called by the hypervisor:
- one screen at #C000: a page class in the #4000 window writes #C000 directly;
- double buffering: the sprite code in a bank's page 3 (#C000), run in C3 or C1, writes
  either screen through #4000 - one copy serves both.

## 10. Open decisions

- The task entry: a CP/M-compatible BDOS at #0005 (C = function; cpm programs run unchanged,
  extra services above 127) or a far call of its own.
- Service numbers: a fixed table, or lookup by name for drivers.
- The CLI: one per bank, or one shared CLI in the hypervisor with per-task arrays (more room
  for programs; commands then run one at a time).
- The first driver to prove the model.

## 11. What NTC already has

- Harness: every RAM setting C0-C7 with bank bits (`--ram=576`, `4160`).
- Interrupt classes: 16, fixed rate / Frame / `Share n`.
- Memory: `Banks`, `AllocBank`, `FreeBank`, `BankPage`, `CallBank` (its 16-byte switch still
  floats; to move to the fixed #0040 area).
- Keys class; sequential files on cpcfw / cpcmin (the loader's base).
- cpm platform (org #0100, BDOS) - the cyb target's starting point.

## 12. Tasks (in order)

1. The fixed #0040 switch in the cpc / cpcmin / cpcfw start code; `CallBank` on it.
2. Text buffer class (80 x 25, drawn in mode 2).
3. The bank image and far call.
4. Harness: the hypervisor with tasks in banks.
5. The bank context switch: interrupt save in the bank, resume task n; two banks counting.
6. Hypervisor Ticks in BASIC: the tasks as Share classes, keys and hotkeys, the front screen.
7. Far call dispatcher and services (console, keys, ticks, exit, driver lookup).
8. cyb platform: `ntc_plat_cyb.asm`, `lib/cyb`, compiler / GUI entries.
9. A "hello" program in a bank.
10. File service and bank loader (queued, firmware per call).
11. The CLI: cls, load, save, disc, tape, cd, run.
12. Driver registry and one proxy class / driver.
13. Tests (8 tasks in the harness; one on the real-ROM emulator) and docs.

## 13. Guru codes

CyborgOS's Guru Meditation: a short code in place of a long message, so every program carries a
few bytes, not a sentence. The code is printed and the program stops.

| Code | Meaning |
|---|---|
| GURU 001 | Not enough memory for the arrays (NTC's runtime: the program's arrays don't fit between its end and the top of its memory) |
