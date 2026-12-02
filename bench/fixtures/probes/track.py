# The track the CD routing probe plays: left 440 Hz at a quarter of full scale, right 880 Hz at
# three quarters, so a lost or swapped channel shows in the per-channel peak.
import math, struct, wave
rate = 44100
seconds = 4
w = wave.open('track.wav', 'wb')
w.setnchannels(2)
w.setsampwidth(2)
w.setframerate(rate)
frames = bytearray()
for n in range(rate * seconds):
    left = int(0.25 * 32767 * math.sin(2 * math.pi * 440 * n / rate))
    right = int(0.75 * 32767 * math.sin(2 * math.pi * 880 * n / rate))
    frames += struct.pack('<hh', left, right)
w.writeframes(bytes(frames))
w.close()
