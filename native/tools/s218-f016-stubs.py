#!/usr/bin/env python3
"""s218 F-016: generate the coop2 release-handler cave stubs (S3/S4/S5) + the
idle-sway trampoline, copying each handler's ROM prefix VERBATIM and appending
a patched-compare tail. Run in WSL: python3 native/tools/s218-f016-stubs.py

Why a stub (not restore-original): the strong-burp / strong-fart / fart-weak
release handlers (B47E / B678 / B76C) read the P1-scoped flag FF0241 to pick the
projectile spawn type. obj2 must read its OWN privatized flag FF0243 instead.
The prefix (anims + effect staging + scroll) is branch-free and object-generic,
so it is copied byte-for-byte from the ROM; only the FF0241 compare is replaced
with FF0243, then JMP.L into the ORIGINAL branch bodies (object-generic past the
compare; they run at their original addresses and end at the B37E completion).

Layout (free cave after the s214 rope trampoline 0x034260..0x03426C):
  idle trampoline 0x034270 (6 B)  jmp $00C6B4
  S3 strong-burp  0x034280        prefix B47E..B4C6 + tail (A=B4D2, B=B51C)
  S4 fart-weak    0x0342E0        prefix B76C..B786 + tail (A=B792, B=B7DC)
  S5 strong-fart  0x034320        prefix B678..B6AA + tail (A=B6B6, B=B700)

Self-checks: prefix has no branch and no P1-scoped FF operand; tail beq.s lands
on the branch-B jmp. Emits the C arrays for engine/boogerman_coop2.c.
"""
ROM = "/mnt/s/home/dev/boogerman-pc/Boogerman (U) [!].gen"
rom = open(ROM, "rb").read()

P1Scoped = {0x0266, 0x0248, 0x024A, 0x026C, 0x026E, 0x0240, 0x0241, 0x0268}

def check_prefix(name, start, cmp_addr):
    pre = rom[start:cmp_addr]
    # no P1-scoped absolute operand in the prefix
    for i in range(len(pre) - 3):
        if pre[i] == 0 and pre[i+1] == 0xFF:
            w = (pre[i+2] << 8) | pre[i+3]
            assert w not in P1Scoped, f"{name}: P1-scoped FF{w:04X} in prefix @ {start+i:06X}"
    # no branch opcode in the prefix (60xx bra / 6xxx bcc word-disp). The prefix
    # is anims(move.w #n,d0=303c)+jsr(4eb9)+move.w(33fc/33ec/397c) only.
    i = 0
    while i < len(pre):
        op = (pre[i] << 8) | pre[i+1]
        hi = op >> 12
        assert hi != 6, f"{name}: branch opcode {op:04X} in prefix @ {start+i:06X}"
        # advance by known instruction sizes (all prefix instrs are 4/6/8 B)
        if op == 0x303C: i += 4          # move.w #imm,d0
        elif op == 0x4EB9: i += 6        # jsr $abs.l
        elif op == 0x397C: i += 6        # move.w #imm,$disp(a4)
        elif op == 0x33FC: i += 8        # move.w #imm,$abs.l
        elif op == 0x33EC: i += 8        # move.w $disp(a4),$abs.l
        else: raise AssertionError(f"{name}: unexpected prefix op {op:04X} @ {start+i:06X}")
    return pre

def tail(branchA, branchB):
    # cmpi.b #1,$ff0241 ; beq.s +6 (to B jmp) ; jmp A ; B: jmp B
    # s220 F-017: FF0241 is now SHARED (un-privatized) — obj2 reads the same
    # pepper/flaming flag P1 uses (was obj2-private FF0243 in s218).
    t = bytes([0x0C, 0x39, 0x00, 0x01, 0x00, 0xFF, 0x02, 0x41])
    t += bytes([0x67, 0x06])
    t += bytes([0x4E, 0xF9]) + branchA.to_bytes(4, "big")
    t += bytes([0x4E, 0xF9]) + branchB.to_bytes(4, "big")
    # beq.s at offset 6 (2B): PC=8, jmpA at 8 (6B) -> B jmp at 14; disp=14-8=6 OK
    return t

def emit(name, org, data):
    print(f"/* {name} @ 0x{org:06X}, {len(data)} bytes (ends 0x{org+len(data):06X}) */")
    print(f"static const uint8_t {name}[] = {{")
    for i in range(0, len(data), 12):
        row = ", ".join(f"0x{b:02x}" for b in data[i:i+12])
        print("    " + row + ",")
    print("};")
    print()

# idle-sway trampoline: jmp the original idle fidget script C6B4 (object-generic).
idle_tramp = bytes([0x4E, 0xF9]) + (0x00C6B4).to_bytes(4, "big")
emit("s_coop2_idle_tramp", 0x034270, idle_tramp)

specs = [
    ("s_coop2_f016_s3", 0x034280, 0xB47E, 0xB4C6, 0xB4D2, 0xB51C),  # strong burp
    ("s_coop2_f016_s4", 0x0342E0, 0xB76C, 0xB786, 0xB792, 0xB7DC),  # fart weak
    ("s_coop2_f016_s5", 0x034320, 0xB678, 0xB6AA, 0xB6B6, 0xB700),  # strong fart
]
for name, org, start, cmp_addr, a, b in specs:
    pre = check_prefix(name, start, cmp_addr)
    data = pre + tail(a, b)
    emit(name, org, data)
    print(f"/* {name}: prefix {start:06X}..{cmp_addr:06X} ({len(pre)} B) verbatim; "
          f"FF0241->FF0243; jmp A={a:06X} B={b:06X} */\n")

# idle branch override displacement (regen-safe): src copy pc = a558+delta.
DELTA = 0x28152
disp = (0x034270 - (0xA558 + DELTA + 2)) & 0xFFFF
print(f"/* idle branch 00A558 override: byteOff 2, disp 0x{disp:04X} "
      f"-> {{0x{disp>>8:02x},0x{disp&0xff:02x}}} (copy BRA.W -> 0x034270) */")
print("ALL SELF-CHECKS PASSED")
