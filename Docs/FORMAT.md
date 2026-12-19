# Template format of the Novation ReMOTE SL / ZeRO SL (MkI)

## Source of the data

We found this format with REA from the original *ReMOTE ZeRO SL Editor* 1.1 (2006, i386 slice). We examined these functions:

- Template writer: `0x1c64e`
- Control-record writer: `0xa602a`
- Repair routine: `0x1c0b0`
- Control-state accessors: vtable `0x2cb7e0`

We compared each statement in this document with real templates:

- The 40 templates in the `FactorySettings.blk` file of the editor.
- The 33 dumps in `NovationSLMKIIDefaults/`.
- The 188 messages in the Novation collection `ReMOTE_SL_Templates_090408`.

The reference codec (`Tools/slcodec.py`) encodes all of these templates again. The result is the same as the original, byte for byte.

## Confidence levels

This document uses these confidence levels:

| Level | Meaning |
|---|---|
| **confirmed** | We read the field in the original code. All data agrees with it. |
| **data** | All 73 templates agree with the field. We do not know its full meaning. |
| **raw** | The editor keeps the value and does not change it. |

## Message

One template is one SysEx message. The message has exactly **4112 bytes**. Each byte between `F0` and `F7` is a 7-bit value. If a byte is 0x80 or more, the original writer sets it to 0.

| Offset | Size | Field | Confidence |
|---|---|---|---|
| 0 | 13 | Header `F0 00 20 29 02 03 7F mm 00 vv vv 00 ss` | confirmed |
| 7 | 1 | Transfer mode. `00` = one template for the temporary memory of the keyboard. The .syx files from Novation and the default header of the original editor use `00`. `01` = a template for slot `ss`. Keyboard dumps and banks use `01`. | confirmed |
| 9–10 | 2 | Format or OS version. Editor files use `21 07`. Keyboard dumps use `09 06`. The editor keeps this value. | data |
| 12 | 1 | Template slot, 0–39 | confirmed |
| 13 | 35 | Template name. ASCII, with spaces at the end. | confirmed |
| 48 | 13 | Manufacturer name. ASCII, with spaces at the end. | confirmed |
| 61 | 7 | Template locals (keyboard and template flags) | raw |
| 68 | 1 | NUMCMN = 0x5A (90 controls). If the value is different, the original editor repairs it. | confirmed |
| 69 | 1 | PGCNSIZE = 0x29 (41 bytes for each control) | confirmed |
| 70 | 11 | Template locals (continued) | raw |
| 81 | 16 | Row-select defaults. Eight 14-bit values (`00 19 00 01 00 21 00 09 00 39 00 11 00 29 00 31`). | data |
| 97 | 14 | Keyboard settings (channel, ports, octave, transpose, velocity and other settings) | raw |
| 111 | 40 | Four keyboard zones. Each zone has 10 bytes. Refer to the subsequent table. | data |
| 151 | 4 | Not known | raw |
| 155 | 16 | Drum-pad auto-off times. Eight 14-bit values (for example, `03 74` = 500). | data |
| 171 | 8 | Drum-pad velocity curves | data |
| 179 | 240 | Other template and pad settings | raw |
| 419 | 90 × 41 | Control records | confirmed |
| 4109 | 3 | Trailer `12 34 F7` | confirmed |

### Keyboard zone (10 bytes, at offset 111 + 10·n)

| Byte | Meaning |
|---|---|
| +0 | (MIDI channel − 1), with group bits |
| +1 | Port bits, with group bits. The encoding is the same as for the controls. |
| +2 | Velocity or curve (raw) |
| +3 | Lowest note |
| +4 | Highest note |
| +5 | Transpose + 64 |
| +6 | Flags: 0x01 = aftertouch, 0x02 = pitch bend, 0x04 = mod wheel |
| +7..+9 | Padding |

## Control sequence (index to physical control)

| Index | Control |
|---|---|
| 0–7 | Encoders 1–8 (left, endless) |
| 8–15 | Pots 1–8 (left section, below the left lower buttons) |
| 16–23 | Sliders 1–8 (right section, above the right upper buttons) |
| 24–31 | Left upper buttons |
| 32–39 | Left lower buttons |
| 40–47 | Right upper buttons |
| 48–55 | Right lower buttons |
| 56–63 | Drum pads 1–8 |
| 64 | Expression pedal |
| 65 | Sustain pedal |
| 66 | Mod wheel |
| 67 | Pitch bend |
| 68–71 | Touchpad X1, Y1, X2, Y2 |
| 72–77 | Transport: Rewind, Forward, Stop, Play, Record, Loop |
| 78–89 | Auxiliary and Automap slots. Usual templates do not use these slots. |

## Control record (41 bytes)

| Byte | Field |
|---|---|
| 0–7 | LCD name. 8 ASCII characters, with spaces at the end. |
| 8 | Type: 0 Disabled, 1 CC, 2 NRPN, 3 RPN, 4 SysEx, 5 MMC, 6 Note On/Off (note in byte 10, velocity in byte 12), 7 Note On/Off (alternative), 8 Bank Select, 9 Program Change, 10 Pitch Bend, 11 Drum Note, 12 Aftertouch |
| 9–10 | Low value or press value, 14-bit (MSB, LSB). For MMC, the LSB is the MMC command. For drum notes, the LSB is the note number. |
| 11–12 | High value or release value, 14-bit (MSB, LSB) |
| 13 | Flags A. Bit 0 = send 14-bit. Bit 1 = pot pickup. Bits 2, 3 and 4 = button action Momentary, Toggle and Step. If no bit is set, the action is Normal. |
| 14 | Flags B. Bits 5–6 = pot catch-up (0 Jump, 1 Pickup, 2 Template, 3 Global). Bits 0–4 = other flags (raw). |
| 15 | Display format: 0 `0–127`, 1 `-64–63`, 3 On/Off, 6 REL1, 7 REL2, 17 APOT. MMC uses 2. The editor keeps other values. |
| 16 | Controller number MSB (NRPN or RPN MSB) |
| 17 | Controller number LSB (CC number, NRPN or RPN LSB, note) |
| 18 | Ports: 0x01 MIDI 1, 0x02 MIDI 2, 0x04 USB, 0x08 USB B, 0x10 USB C. Groups: 0x40 = Common, 0x20 = Keyboard. If no group bit is set, the control uses its own ports. |
| 19 | (MIDI channel − 1), with the channel group (0x40 Common, 0x20 Keyboard) and the 0x10 flag. For MMC, this byte is the device ID. |
| 20–21 | Snapshot value, 14-bit |
| 22 | Step size − 1 (for the button Step mode) |
| 23–25 | Other state bytes (raw) |
| 26 | Start of the SysEx checksum. A usual message uses 1. Roland templates use 4: the checksum starts at the address after the command byte. The value is 0 if the message has no DV. |
| 27 | Length of the SysEx message. This is the number of bytes between F0 and F7, with the DV and the checksum. The maximum is 12. |
| 28 | Position of the DV, from 1. The value 0 = no DV. |
| 29–40 | The bytes of the message. A placeholder byte is at the DV position. Zeros fill the unused bytes. |

The SysEx data agrees with known manufacturer messages. Examples:

- Access Virus: `00 20 33 01 10 71 40 29 DV`
- Roland MKS-50: `41 36 00 23 20 01 0E DV`
- Yamaha TX81Z: `43 10 12 34 DV`
- Roland JV-1080: `41 10 6A 12 03 00 10 6E DV 00` (checksum start 4)

## Transfer

### Receive a template

1. On the keyboard, push **Global**.
2. Go up the pages to **Template xx**.
3. Push the button below **Template xx**.

The keyboard sends one message of 4112 bytes.

### Send one template

1. Send the template with transfer mode `00`.
2. Make sure that the keyboard shows "Template Dump Received".
3. Push **Write** on the keyboard.

The keyboard keeps the template in temporary memory until you push **Write**. **Write** puts the template into flash memory.

### Send a bank

Send each template with transfer mode `01`. The original editor waits approximately 100 ms between two templates (`usleep(100000)`).

### Memory Protect

You must set the global setting **Memory Protect** to off before you write to flash memory.

### Test result

We tested these functions on a ReMOTE SL in October 2026. All of them operate correctly with this editor:

- Send one template (mode `00`).
- Send All and Dump All (mode `01`).
- Receive a template from the keyboard (Global > Template xx).
