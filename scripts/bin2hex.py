#!/usr/bin/env python3
"""Convert a flat binary into $readmemh format: one little-endian 32-bit word per line."""
import sys

def main(src: str, dst: str) -> None:
    data = open(src, "rb").read()
    data += b"\0" * (-len(data) % 4)
    with open(dst, "w") as f:
        for i in range(0, len(data), 4):
            f.write(f"{int.from_bytes(data[i:i+4], 'little'):08x}\n")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit("usage: bin2hex.py <in.bin> <out.hex>")
    main(sys.argv[1], sys.argv[2])
