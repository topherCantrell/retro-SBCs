# Read the R00000009.bin and make a 64K from it

with open("R0000009.bin", "rb") as f:
    data = f.read()

with open("ROM64K.bin", "wb") as f:
    f.write(data[:0x4000])  # Write only the first 16K (0x4000 bytes)
    f.write(data[:0x4000])  # Write only the first 16K (0x4000 bytes)
    f.write(data[0xE000:0xE000+0x4000])  # Write only the last 16K (0x4000 bytes)
    
