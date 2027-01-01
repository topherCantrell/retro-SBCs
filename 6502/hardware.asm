; The 64K address space is decoded (74LS139) as 4 segments of 16K each:
; Segment 0: 0000-3FFF RAM2 or IO 16K (configurable)
; Segment 1: 4000-7FFF RAM 16K
; Segment 2: 8000-BFFF IO or RAM2 (configurable)
; Segment 3: C000-FFFF ROM 16K

; A switch on the board controls the location of the IO and RAM2 segments.
; Normally, the switch is set for RAM2 to occupy segment 0 and IO to occupy 
; segment 2. If you want an Atari 2600 style environment, where the RIOT chip
; RAM is mapped to segment 0, flip the switch accordingly.

; The addresses below are defined with the IO segment starting at 0x8000.
; If the IO segment is mapped to 0x0000, subtract 0x8000 from the addresses.

; The IO segment is decoded (74LS139)into four segments of 4K each.
; Sub-segment 0: 8000-8FFF RIOT (GPIO) and ACIA (serial)
; Sub-segment 1: 9000-9FFF unused
; Sub-segment 2: A000-AFFF unused
; Sub-segment 3: B000-BFFF ROM bank select

; The 32K ROM chip is divided into two 16K banks. The active bank is configured
; with a jumper on the board. There are three possible positions:
;   - Position 0: Bank 0 active
;   - Position 1: Program selectable (powers up with Bank 0 active)
;   - Position 2: Bank 1 active

; Sub-segment 0 with the RIOT chip and the ACIA is decode exactly like the Atari 2600.
; But I am using the ACIA serial chip instead of the Atari's TIA chip.
; The active low select for the RIOT and ACIA is connected to the sub-segment 0 select.
; Following the Atari 2600, if A7 is high, the RIOT chip is selected. If A7 is low, the
; ACIA is selected. Following the Atari 2600, the RAM select is tied to A9. This maps
; the RIOT ram to 0x0080-0x00FF and mirrors it to 0x0180-0x01FF for the 6502 stack.

0x8000:
USART_CTL:             ; Write to 8000
USART_STATUS: .res 1   ; Read from 8000
USART_WRITE:           ; Write to 8001
USART_READ:   .res 1   ; Read from 8001

0x8280:
RIOT_A_DATA:   .res 1  ; 8280
RIOT_A_DDR:    .res 1  ; 8281
RIOT_B_DATA:   .res 1  ; 8282
RIOT_B_DDR:    .res 1  ; 8283
RIOT_RO_TIMER:         ; 8294 (for reading)
RIOT_WO_T1:    .res 1  ; 8294 (for writing)
RIOT_WO_T8:    .res 1  ; 8295 (write only)
RIOT_WO_T64:   .res 1  ; 8296 (write only)
RIOT_WO_T1024: .res 1  ; 8297 (write only)
; TODO more defines needed for RIOT chip registers

0xFFFA:
VECTOR_NMI:   .res 2   ; FFFA
VECTOR_RESET: .res 2   ; FFFC
VECTOR_IRQ:   .res 2   ; FFFE
