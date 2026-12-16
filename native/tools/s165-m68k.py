#!/usr/bin/env python3
"""s165 M7d d3 RE helper - capstone m68k disasm + caller scan, US ROM.

binutils objdump on this WSL image has NO m68k target (x86-only build), so
this script does the disassembly with capstone (same tool s164 used for
captures-us/s164d3-hit-handler-disasm.txt).

Usage (WSL):
  python3 s165-m68k.py dis <start_hex> <end_hex>     linear sweep (addr==offset)
  python3 s165-m68k.py callers <target_hex>          jsr/jmp abs.long + bsr.w sites
  python3 s165-m68k.py words <start_hex> <end_hex>   raw word dump (ROM tables)

ROM: headerless 3MB US dump, addr==offset. Default path below; override with
--rom <path> as the FIRST argument. ASCII output only.
"""
import sys

try:
    from capstone import Cs, CS_ARCH_M68K, CS_MODE_M68K_000, CS_MODE_BIG_ENDIAN
except ImportError:
    sys.exit("capstone missing: pip3 install capstone")

DEFAULT_ROM = "/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"


def load_rom(path):
    with open(path, "rb") as f:
        return f.read()


def cmd_dis(rom, start, end):
    md = Cs(CS_ARCH_M68K, CS_MODE_M68K_000 | CS_MODE_BIG_ENDIAN)
    md.detail = False
    addr = start
    while addr < end:
        chunk = rom[addr:end]
        if not chunk:
            break
        n = 0
        for ins in md.disasm(chunk, addr):
            raw = rom[ins.address:ins.address + ins.size]
            print("%06X: %-14s %s %s" % (
                ins.address,
                raw.hex(),
                ins.mnemonic,
                ins.op_str,
            ))
            n += ins.size
        if n == 0:  # undecodable byte: emit verbatim, advance 1
            print("%06X: %-14s .byte $%02X" % (
                addr, rom[addr:addr + 1].hex(), rom[addr]))
            n = 1
        addr += n


def cmd_callers(rom, target):
    hits = []
    n = len(rom)
    t32 = target.to_bytes(4, "big")
    for a in range(n - 6):
        b0 = rom[a]
        if b0 == 0x4E and rom[a + 1] in (0xB9, 0xF9):  # jsr/jmp abs.long
            if rom[a + 2:a + 6] == t32:
                hits.append((a, "jsr" if rom[a + 1] == 0xB9 else "jmp", "abs.long"))
        elif b0 == 0x61 and rom[a + 1] == 0x00:  # bsr.w
            disp = int.from_bytes(rom[a + 2:a + 4], "big", signed=True)
            if (a + 4 + disp) & 0xFFFFFF == target:
                hits.append((a, "bsr.w", "%+d" % disp))
    if not hits:
        print("no callers of $%06X found" % target)
    for a, kind, note in hits:
        ctx = rom[max(0, a - 8):a + 10].hex()
        print("$%06X: %s $%06X  (%s)  ctx=%s" % (a, kind, target, note, ctx))
    print("total: %d" % len(hits))


def cmd_scan(rom, hexbytes):
    pat = bytes.fromhex(hexbytes)
    i = rom.find(pat)
    hits = []
    while i != -1:
        hits.append(i)
        i = rom.find(pat, i + 1)
    print("pattern %s: %d hit(s): %s" % (
        hexbytes, len(hits), ", ".join("$%06X" % h for h in hits)))


def cmd_words(rom, start, end):
    for a in range(start, end, 2):
        w = int.from_bytes(rom[a:a + 2], "big")
        print("%06X: %04X" % (a, w))


def main():
    args = sys.argv[1:]
    rom_path = DEFAULT_ROM
    if args and args[0] == "--rom":
        rom_path = args[1]
        args = args[2:]
    if not args:
        sys.exit(__doc__)
    cmd = args[0]
    rom = load_rom(rom_path)
    if cmd == "dis":
        cmd_dis(rom, int(args[1], 16), int(args[2], 16))
    elif cmd == "callers":
        cmd_callers(rom, int(args[1], 16))
    elif cmd == "scan":
        cmd_scan(rom, args[1])
    elif cmd == "words":
        cmd_words(rom, int(args[1], 16), int(args[2], 16))
    else:
        sys.exit("unknown command: " + cmd)


if __name__ == "__main__":
    main()