# 6502 Single Board Computer

<img src="art/6502-top.jpg" width="400px"/>

<img src="art/6502-bottom.jpg" width="400px"/>

# Features
- 2MHz 6502
- 32K RAM
- 32K ROM as 2 banks of 16K
- 6850 ACIA serial communications at 115200
- 6532 RIOT chip for GPIO and timers
- Bank switching hardware allows programs to switch 16K ROM banks
- Map-type switch allows RIOT chip to be mapped to zero page (Atari 2600 style)

Address space:
```
0000-3FFF 16K RAM or 16K IO (configurable) <--+
4000-7FFF 16K RAM                             | Swappable with jumper
8000-BFFF 16K RAM or 16K IO (configurable) <--+
C000-FFFF 16K ROM (two banks)
```

See [hardware.asm](hardware.asm) for IO addresses (ACIA, RIOT, and bank switching)

# Software
- [hardware.asm](hardware.asm) include file for ACIA, RIOT, and bank switching
- [first.asm](first.asm) test code for GPIO
- [binmon.asm](binmon.asm) simple binary monitor program (requires host program for user input)
- TODO terminal monitor that supports SREC uploads

# System Layout

<img src="art/6502-config.jpg" width="500px"/>

# Schematic

## The CPU and Address Decoding

<img src="art/CPU.jpg"/>

## ROM and RAM

<img src="art/ROMRAM.jpg"/>

## Input/Output

Atari 2600 address map for comparison: [Atari 2600](art/Atari2600.jpg)

My Atari 2600 work: [https://computerarcheology.com/Atari2600/](https://computerarcheology.com/Atari2600/)

<img src="art/IO.jpg"/>
