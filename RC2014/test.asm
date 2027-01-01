.cpu Z80

; In this directory:
;
; py -m opcodetools.asm test.asm -l test.lst
;
; py -m bin2hex --offset=0x8000 test.bin

0x8000:                ; First of memory

  CALL InitSerial      ; Initialize the serial port

  LD   HL,HelloMsg     ; Hello message
More:
  LD   A,(HL)          ; Next character from message
  AND  A               ; Check for end of string (0)
  JP   Z,Done          ; All done, out
  CALL PrintChar       ; Print the character
  INC  HL              ; Next in message
  JP   More            ; Do all the characters
Done:
  RET                  ; Back to the monitor

ReadChar:
  ; TODO
  RET

PrintChar:
  LD   B,A             ; Hold the character to print in B
_wait:
  IN   A,(0x80)        ; Is the output ...
  AND  0x2             ; ... buffer empty?
  JP   Z,_wait         ; No, wait until it is
  LD   A,B             ; Restore the character to print
  OUT  (0x81),A        ; Output the character to the serial port
  RET

InitSerial:
  LD   A,0x03          ; 000_000_11 Reset ...
  OUT  (0x80),A        ; ... the 6850 chip
  LD   A,0x16          ; 000_101_10 Configure for ... 
  OUT  (0x80),A        ; ... 8N1 + div64 clock
  RET
    
HelloMsg:
.byte "Hello World", 13, 10, 0