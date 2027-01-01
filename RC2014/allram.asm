.cpu Z80

; In this directory:
;
; py -m opcodetools.asm allram.asm -l allram.lst
;
; py -m bin2hex --offset=0x8000 allram.bin

0x2000:
  LD  HL, ALLRAM       ; Start of routine to copy to RAM
  LD  DE, 0x8000       ; Start of RAM
  LD  B,  0x20         ; 32 bytes, more than enough
_copyAll:
  LD    A,(HL)         ; Get a byte from ROM
  LD    (DE),A         ; Copy it to RAM
  INC   HL             ; Next in ROM
  INC   DE             ; Next in RAM
  DJNZ  _copyAll       ; No, keep copying
  JP    0x8000         ; Jump to routine in RAM

; Relocatable
;
; 0x8000:              ; First of memory
ALLRAM:
  LD  HL,0x0000        ; Start of ROM/RAM
  LD  BC,0x4000        ; 16K of ROM to copy to RAM
_copy:
  OUT  (0x30),A        ; Activate ROM
  LD   A,(HL)          ; Get a byte from ROM
  OUT  (0x38),A        ; Activate RAM
  LD   (HL),A          ; Copy it to RAM
  INC  HL              ; Next byte
  DEC  BC              ; Decrease counter
  LD   A,B
  OR   C
  JR   NZ,_copy        ; More to copy?
  JP   0x0000          ; Restart, but now in RAM
