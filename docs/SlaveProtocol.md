# SlaveProtocol

STATUS: PROPOSAL - NOT YET IMPLEMENTED. Nothing in this document exists in CyborgOS or anywhere else yet. It is a design to be reviewed.

Draft 1 - 2026-11-26 - (c) 2026 Cyborg Unicorn Pty Ltd

A protocol that lets any piece of hardware offer its resources (a disc drive, a sound chip, a speech synth, a screen, a keypad) to a pool, and lets a controller somewhere else use them.

It is a protocol, not an operating system. A slave can be:

- a program running under CyborgOS
- a small standalone program on an 8-bit (C64, CPC, others)
- a web page open on a phone or tablet
- a program on a PC or Pi

A controller can be CyborgOS at a terminal, a program in vCPC, a web app, or anything that can post to and read from a queue.

Sections marked DECIDED are as agreed in discussion. Sections marked PROPOSED are filled in to make the spec complete and are open to change.


## 1. What it is for

- A C64 with a real 1541 lets a CPC or a PC read and write real 1541 discs. No Catweasel, no sneakernet.
- A C64 in the room is a SID playback device. A CPC with an SSA-1 or DK'Tronics synth is a voice.
- A C64 or CPC can be the voice of an LLM, driven from a web app through an API.
- A phone is a numeric keypad for targeted 2FA.
- A spare machine with a screen is a teletext-style display or billboard.


## 2. Ground rules (DECIDED)

- Not intended to be public on the net. A pool is private.
- Whether a device is shared at all is a boot-time choice for that instance. Every sharable device is a boot-time choice.
- Storage is offered read-only or read-write, chosen at boot. That floppy might be the machine's only storage or its boot media.
- Everything is packets of a useful size. No streaming. Audio, speech, file I/O and track I/O are all packets.
- Every packet carries a sequence number and a "use by".
- A slave holds no logic for the controller. It does what a packet says. It may store or cache data (e.g. a sound clip for repeated playback), but that is storage, not logic.
- Playing a file type (SID file, YM file) is a service. A slave only does it if it offers that service.
- The real security is in the web app or controller that sits on top, as with any web app. ZOSCII may be added later.


## 3. Queues (DECIDED)

All communication is posts to queues. A queue is named by an identifier (a GUID or any identifier). This will be wired to ZOSCII MQ. A queue flows one way only: in and out are always two separate queues.

Reading a queue:

- Normal read: nothing is removed. Each reader keeps its own position in the queue.
- One-time read (to be added to ZOSCII MQ): the message is eaten. The owner of a queue uses this; other readers do not.

There are three levels of queue.

### 3.1 Pool broadcast queue

- One per pool. Its identifier is the one thing every member of the pool is given.
- Every slave posts its availability here.
- Nobody eats. Readers track position. Old posts expire.

### 3.2 Allocation queues

- One pair per slave: allocation in, allocation out. Both identifiers are in the slave's availability post.
- Controllers post requests to allocation in. The slave eats them.
- The slave posts answers to allocation out. Nobody eats. Each controller picks out its own answer by tag. Old answers expire.

### 3.3 Resource queues

- One pair per claim: resource in, resource out. Made up fresh by the slave when it grants a claim, and handed to the controller in the grant.
- Only the slave and that one controller know the identifiers.
- The controller posts commands to resource in. The slave eats them.
- The slave posts replies to resource out. The controller eats them.
- The pair is dead once the claim is released or times out.

Because each claim has its own pair, one controller can be using the SID while a totally separate one uses the 1541, and neither can touch the other's.


## 4. Availability (DECIDED)

Each slave posts to the pool broadcast queue: "I'm here, I offer this, here are my allocation queues, good for N seconds."

- Suggested timeout: 15 minutes. Suggested re-post: every 5 minutes.
- If no fresh post arrives before the timeout, controllers treat the slave as gone.
- The latest post from a slave replaces its earlier ones.
- A slave that is not online right now (e.g. a phone with the page bookmarked) can still have data waiting in its queues. The service stays usable for the period of its timeout even while the slave is away.

A controller that has just joined reads the broadcast queue from the oldest post still kept. With the queue's expiry set a little longer than the re-post time, that gives every live slave and nothing stale.

### 4.1 What an availability post holds (PROPOSED)

- slave name (free text, e.g. "C64 lounge room")
- platform (e.g. C64, CPC6128, PHONE, PC)
- timeout in seconds
- allocation in identifier
- allocation out identifier
- one line per resource offered:
  - resource name, unique on that slave (e.g. DISK8, SID, SPEECH, SCREEN, KEYPAD)
  - type (see section 7)
  - device (e.g. 1541, SID6581, AY38912, SP0256, DAC8)
  - mode: read-only or read-write (storage)
  - services offered (e.g. FILE, SECTOR, FORMAT, RAW, CLIP, SIDFILE, YMFILE, TEXT)
  - largest packet it accepts, in bytes
  - any limits the controller needs (columns and rows of a display, tracks and sectors of a drive)


## 5. Claiming a resource (DECIDED, details PROPOSED)

### 5.1 Request

The controller posts to the slave's allocation in:

- a tag it made up (so it can find its answer)
- the resource name
- what it wants to do (services, read-only or read-write)
- how long it wants the claim to last without activity

### 5.2 Answer

The slave posts to allocation out, repeating the tag. One of:

- GRANTED - with the resource in and resource out identifiers, the claim timeout, and the largest packet size.
- BUSY - someone else holds it. Includes when their claim runs out if not renewed. The controller can wait or go elsewhere.
- CONFLICT - the resource is free but cannot run alongside something already claimed. Names what it conflicts with. Only the slave knows this, so the slave decides. Example: on a C64 the KERNAL turns interrupts off during serial bus transfers, so 1541 access makes an interrupt-driven SID tune stutter. If two resources can run together the slave allows both.
- UNAVAILABLE - not offered this boot, no media in the drive, hardware not fitted, or the service asked for is not offered. Waiting will not help.

- ANSWER - the request was a question that needs no claim, and the answer is given there and then (see 5.3). No resource queues are made.

### 5.3 Questions answered on the spot (DECIDED)

Some things are one question and one answer. Making a queue pair for them is waste. The slave answers them directly in its reply on allocation out:

- current time (from a slave with a real time clock - see 7.6)
- uptime
- current availability: which of its resources are free, busy (and until when), or unavailable right now

Nothing is held, so these never answer BUSY or CONFLICT.

### 5.4 Life of a claim

- Any command on the resource queue renews the claim.
- No activity for the claim timeout: the slave frees the resource and drops the queue pair.
- The controller can release it early with a RELEASE command.
- The slave's owner can take it back at the machine (e.g. a key press). The slave posts TAKENBACK to resource out and drops the claim.


## 6. Packets (DECIDED in outline, format PROPOSED)

Every packet has:

- sequence number - counts up from 1 on each resource queue
- use by - after this the packet must not be acted on
- command - a short letter code, in the style of 8BML commands
- length and payload

Every reply has:

- the sequence number of the command it answers
- result: OK, or an error code
- length and payload

### 6.1 Sequence numbers

- If a controller gets no reply for a sequence number, it sends that packet again with the same number.
- A slave that has already done that number does not do it again. It sends its saved reply again. So a resent "write sector" cannot write twice.
- A slave only has to remember the last number and last reply per claim.

### 6.2 Use by

- A packet past its use by is thrown away and answered with EXPIRED.
- This is what stops a slave that was off for an hour from suddenly speaking a stale sentence or writing a stale sector.
- Many 8-bits have no clock. Use by is therefore given as seconds of life from when the packet was posted, and the queue (or the bridge) does the sum.

### 6.3 Wire format

Plain text header, then the payload, so the smallest machine can parse it:

    S1 <seq> <useby> <command> <length>
    <payload bytes>

Reply:

    S1 <seq> <result> <length>
    <payload bytes>

- "S1" is the protocol version.
- Numbers are decimal text.
- Binary payloads are sent as they are where the transport allows, or as hex where it does not (see the bridge, section 8).

### 6.4 Commands every resource has

- PING - are you there. Reply holds the claim's remaining time.
- INFO - limits and state of this resource.
- STOP - stop whatever is in progress (playback, speech, a long format).
- RELEASE - give the resource back.


## 7. Resource types

### 7.1 Storage (DECIDED: file read/write, track/sector read/write, prepare/format)

Mode is fixed at boot: read-only or read-write. Write commands on a read-only resource answer READONLY.

- DIR - list files. Reply may take several packets.
- FREAD name, offset, length - read a block of a file.
- FWRITE name, offset, data - write a block of a file. Offset 0 creates or replaces.
- FDELETE name
- FRENAME old, new
- SREAD track, sector - read one sector.
- SWRITE track, sector, data - write one sector.
- FORMAT name, id - prepare the media.
- MEDIA - is there a disc, is it write protected, geometry.

Track and sector access is what lets a PC or CPC image a real disc or write an image back to one.

### 7.2 Audio out (DECIDED: raw to device types, cached clips, offered file types)

Raw:

- RAW - a packet of register writes for the named chip (AY-3-8xxx, SID) or samples for a DAC, in frames. The packet states the frame rate (e.g. 50 per second). The slave plays the frames out at that rate. A packet is a useful size: a second or a few of sound, not one write.
- Packets queue up on the slave and play back to back in sequence order.

Clips:

- STORE id - keep the raw data that follows on the slave under an id.
- PLAY id, repeats - play a stored clip.
- FORGET id
- A clip is data, not logic.

File types, only where the slave offers the service:

- LOAD type - send a file (SID file, YM file) in as many packets as it takes.
- START subtune - play it.
- A CPC slave can offer SID file playback with a 6502 emulator and a real SID chip. Later.

### 7.3 Speech out (DECIDED: text or raw, in packets)

- SAY - text. A packet might be a sentence. Offered only where the slave can turn text into speech.
- UNITS - raw units for the fitted hardware (e.g. SP0256-AL2 allophones on the SSA-1, DK'Tronics, Currah).
- Packets queue and are spoken in sequence order.
- A slave with a display may show something while it speaks (e.g. a minimal or semi-faked oscilloscope). That is the slave's own business.

### 7.4 Display out (DECIDED: teletext-like with some bells and whistles)

Not a full RVDU. A character screen.

- CLS
- AT column, row
- PRINT text
- INK n / PAPER n
- BELL
- INFO gives columns, rows and colours.

### 7.5 Input (DECIDED: phone keypad for targeted 2FA)

- ASK prompt, digits - show the prompt, collect that many digits.
- The reply on resource out holds what was entered, or CANCELLED, or EXPIRED.
- On a phone the page must be open to answer. A request can wait in the queue for the period of the timeout and be there when the page is opened.

### 7.6 Real time clock (DECIDED)

A slave with a real time clock is a time server for the pool.

- TIME - asked on the allocation queue and answered on the spot (5.3). No claim.
- The answer holds the date and time at the moment the slave posted it. It has been through a queue, so it is good to within a few seconds, not to the tick.
- A slave or bridge with no clock of its own can ask one that has. That gives it what it needs to judge use by (6.2).

### 7.7 Others, later

Slow compute, slow memory, printers, plotters, joysticks, real cartridge ports. Each is another type with its own short command list. The rest of the protocol does not change.


## 8. The bridge (DECIDED)

If posting to a queue is hard for an 8-bit (binary data, long identifiers, anything secure), a bridge does it.

- The bridge is a Pi, an ESP32 or a PC on the same LAN or cable.
- It holds the queue identifiers and talks to the queue server.
- It talks to the old machine in the simplest way that machine has: a serial line, or short GETs with data in hex.
- The slave program is the same either way. Only its "fetch next packet" and "post reply" routines differ.
- When ZOSCII is added, the bridge is where it is done, so the 8-bit never has to.
- A bridge with a clock also handles use by for a slave that has none.


## 9. What a slave has to do

1. At boot, ask (or read from its settings) what is shared and how: each device on or off, storage read-only or read-write.
2. Post availability. Post it again before it times out.
3. Fetch from allocation in. Answer GRANTED, BUSY, CONFLICT or UNAVAILABLE.
4. For each live claim, fetch from its resource in, do what the packet says, post the result to its resource out.
5. Free claims that have gone quiet.

That is the whole slave. On an 8-bit it is a small loop.


## 10. What a controller has to do

1. Read the pool broadcast queue. Keep a list of live slaves and what they offer.
2. To use something, post a request to that slave's allocation in and wait for the answer with its tag.
3. On GRANTED, post commands to resource in and read replies from resource out.
4. Resend a packet that gets no reply. Release when finished.

A controller library in JS covers the browser, node and vCPC. Under CyborgOS a claimed resource can be presented as a handle like any other.


## 11. Notes for later

Not needed for a private pool. Recorded so they are not lost.

- The allocation queues are known to the whole pool, so any pool member can read a grant and see the new resource queue identifiers. When ZOSCII goes in, the grant is the part to encode.
- If eating from a queue only needs its identifier, any pool member could eat from a slave's allocation in. Either the one-time read is tied to the queue's owner, or the controller names its own reply queue in its request.
- Use by depends on the queue or bridge knowing when a packet was posted.
