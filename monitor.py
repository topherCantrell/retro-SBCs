import serial


ser = serial.Serial('COM3',115200)

while True:
    c = input(">")
    if c == 'H':
        ser.write(b'\x05')
        ans = ser.read()
        print(ord(ans))

    elif c.startswith('R'):
        addr = int(c[1:].strip(), 16)
        data = [1,addr//256, addr%256]
        ser.write(data)
        ans = ser.read()
        print(hex(ord(ans)))

    elif c.startswith('W'):
        parts = c[1:].strip().split()
        addr = int(parts[0], 16)
        value = int(parts[1], 16)
        data = [2, addr//256, addr%256, value]
        ser.write(data)
        ans = ser.read()
        print(hex(ord(ans)))

ser.close()


