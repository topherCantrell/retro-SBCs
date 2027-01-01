; This is a very simple binary monitor program. It requires a user interface on the host computer.
; The functionality is crude: read, write, load, and execute

; Assemble with:
; py -m opcodetools.asm binmon.asm -l binmon.lst -binorg 0xC000 -binsize 0x4000 

.cpu 6502

.include hardware.asm

.POWER = 0xA4  ; Sent at power up
.HELLO = 0xA5  ; Response to "hello" request
.ERROR = 0x66  ; Invalid command
.OK    = 0x88  ; OK (write and load)

0x0080: ; This is RAM no matter how the map-switch is set
ATARI:  .res 1       ; 1 if USART is in lower memory or 0 if in upper memory
        .res 1       ; Unused ... I like my pointers below on even addresses
TMP1:   .res 2       ; Used to combine 2 nibbles into a byte
TMP2:   .res 2       ; Used to combine two bytes into a word
TMP3:   .res 2       ; Used to fill memory

; Start of ROM
0xC000:
top:

    LDX    #0xFF            ; Set stack to ...
    TXS                     ; ... 01FF (builds to lower memory)

    LDA    #0               ; Assume this is not a mirror ...
    STA    ATARI            ; ... and flag we are not in the Atari 2600 memory map
    LDA    #1               ; If we are a mirror then ...
    STA    ATARI+0x100      ; ... this changes ATARI to 1, in the Atari memory map    

start:
    JSR    InitUSART        ; Initialize the USART for communication

    LDA    #POWER           ; Initial "hello" ...
    JSR    WriteByte        ; ... value

main:
    JSR    ReadByte         ; Get the command byte
    TAX                     ; A to X so we can DEC

    DEX                     ; 1 = ...
    BEQ    DoRead           ; ... read byte
    DEX                     ; 2 = ...
    BEQ    DoWrite          ; ... do write
    DEX                     ; 3 = ...
    BEQ    DoLoad           ; ... multi-byte write (load code)
    DEX                     ; 4 = ...
    BEQ    DoExec           ; ... execute
    DEX                     ; 5 = ...
    BEQ    DoHello          ; ... send back the "hello" value

    LDA    #ERROR           ; Return ...
    JSR    WriteByte        ; ... error value

    JMP    main             ; Back to top of loop

DoHello:
    LDA    #HELLO           ; Send the ...
    JSR    WriteByte        ; ... hello value
    JMP    main             ; Back to the main loop

; 01 AA AA -> memory[AAAA]
DoRead:
    JSR    ReadWord         ; Get the address
    LDY    #0
    LDA    (TMP2),Y         ; Read desired memory address
    JSR    WriteByte        ; Output the value
    JMP    main             ; Back to main loop

; 02 AA AA VV -> OK
DoWrite:
    JSR    ReadWord         ; Read the address
    JSR    ReadByte         ; Value
    LDY    #0
    STA    (TMP2),Y         ; Write desired memory address
    LDA    #OK              ; Output ...
    JSR    WriteByte        ; ... OK
    JMP    main             ; Back to the main loop

; 03 AA AA LL LL vv vv ... -> OK
DoLoad:
    JSR    ReadWord         ; Read the address
    LDA    TMP2             ; Copy ...
    STA    TMP3             ; ... address ...
    LDA    TMP2+1           ; ... to ...
    STA    TMP3+1           ; ... TMP3
    JSR    ReadWord         ; Read the length to TMP2

load:
    JSR    ReadByte         ; Read the next byte
    LDY    #0
    STA    (TMP3),Y         ; Copy it to memory

    INC    TMP3             ; Bump ...
    BNE    load2            ; ... the pointer ...
    INC    TMP3+1           ; ... to memory

load2:
    DEC    TMP2             ; Decrement the count LSB
    BNE    load             ; More to load ... loop back for more
    LDA    TMP2+1           ; Anything to borrow?
    BEQ    load3            ; No? We are done
    DEC    TMP2+1           ; Borrow from MSB
    JMP    load             ; Do all bytes

load3:
    LDA    #OK              ; Output ...
    JSR    WriteByte        ; ... OK
    JMP    main             ; Back to the main loop

; 04 AA AA
DoExec:
    JSR    ReadWord         ; Get the destination
    JSR    IndirectJSR      ; Put return address on the stack in case the target returns
    JMP    main             ; Back to the main loop after executing
IndirectJSR:
    JMP    (TMP2)           ; Jump to the target address (return on the stack)

ReadWord:
    JSR    ReadByte         ; Get the ...
    STA    TMP2+1           ; ... MSB (6502 is little endian)
    JSR    ReadByte         ; Get the ...
    STA    TMP2             ; ... LSB
    RTS                     ; Done

; ---------------------------------------------------------
; Serial communications
; ---------------------------------------------------------

InitUSART:
    LDX    ATARI            ; Is the USART in low memory?    
    BNE    init_atari       ; Yes, go write to it there

    LDA    #0x03            ; Master ...
    STA    USART_CTL        ; ... reset
    LDA    #0x16            ; 8N1, div64
    STA    USART_CTL        ; Configure UART
    RTS                     ; Done

init_atari:
    LDA    #0x03            ; Master ...
    STA    USART_CTL-0x8000 ; ... reset
    LDA    #0x16            ; 8N1, div64
    STA    USART_CTL-0x8000 ; Configure UART
    RTS                     ; Done

ReadByte:
    LDX    ATARI            ; Is the USART in low memory?
    BNE    readu1_atari     ; Yes, go read from low memory

readu1:
    LDA    USART_STATUS     ; Wait ...
    LSR    A                ; ... for ...
    BCC    readu1           ; ... data
    LDA    USART_READ       ; Get the character
    RTS                     ; Done

readu1_atari:
    LDA    USART_STATUS-0x8000  ; Wait ...
    LSR    A                    ; ... for ...
    BCC    readu1_atari         ; ... data
    LDA    USART_READ-0x8000    ; Get the character
    RTS                     

WriteByte:
    LDX    ATARI            ; Is the USART in low memory?
    BNE    write_atari      ; Yes, go write to it there

    TAX                     ; Hold outgoing value
writeu1:
    LDA    USART_STATUS     ; Buffer ...
    LSR    A                ; ... is ...
    LSR    A                ; ... full?
    BCC    writeu1          ; Yes ... wait
    TXA                     ; Restore outgoing value
    STA    USART_WRITE      ; Send the data
    RTS                     ; Done

write_atari:
    TAX                       ; Hold outgoing value
writeu1_atari:
    LDA    USART_STATUS-0x8000   ; Buffer ...
    LSR    A                     ; ... is ...
    LSR    A                     ; ... full?
    BCC    writeu1_atari         ; Yes ... wait
    TXA                          ; Restore outgoing value
    STA    USART_WRITE-0x8000    ; Send the data
    RTS                          ; Done

; ---------------------------------------------------------
; Interrupt/reset vectors
; ---------------------------------------------------------

0xFFFA:
    .word top    ; NMI
    .word top    ; RESET
    .word top    ; IRQ
