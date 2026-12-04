#!/usr/bin/env python3
# s163 M7d d2: minimal 68000 assembler for the injected co-op companion cave.
# No m68k binutils on this host (objdump -i = i386 only), so the cave code is
# assembled here and embedded as bytes in engine/boogerman_coop.c. Bounded
# instruction subset; self-tested against encodings verified from the US
# emitted C / s160 disasm (see SELFTEST below). Run in WSL: python3 s163-asm68k.py
#
# Syntax: one instruction per line, ';' comments, labels 'name:'. Operands:
#   Dn An, #imm (hex 0x.. or decimal), $hexaddr, (An), (d16,An), -(An), (An)+,
#   (xxx).L / $xxxxxx.L abs long, (xxx).W abs short, label (branch target).
# Branches: BRA/BSR/Bcc with .S (8-bit) or .W (16-bit) suffix; default .W.
import re, sys

REG = {'D0':0,'D1':1,'D2':2,'D3':3,'D4':4,'D5':5,'D6':6,'D7':7,
       'A0':8,'A1':9,'A2':10,'A3':11,'A4':12,'A5':13,'A6':14,'A7':15,'SP':15}

def ea(tok):
    """Return (mode, reg, ext_words) for an effective-address operand."""
    tok = tok.strip()
    if tok in REG:
        r = REG[tok]
        return (0, r, []) if r < 8 else (1, r-8, [])
    if tok.startswith('#'):
        return (7, 4, tok[1:].strip())   # immediate; value resolved by emitter (label-aware)
    m = re.fullmatch(r'\(([^)]*)\)', tok)
    if m:
        inner = m.group(1).strip()
        if inner in REG and REG[inner] >= 8:
            return (2, REG[inner]-8, [])           # (An)
        m2 = re.fullmatch(r'(.+),\s*(A[0-7]|SP)', inner)
        if m2:
            d = imm(m2.group(1)); an = REG[m2.group(2)]-8
            return (5, an, [d & 0xFFFF])           # (d16,An)
        raise ValueError('bad EA '+tok)
    if tok.startswith('-(') and tok.endswith(')'):
        an = REG[tok[2:-1]]-8; return (4, an, [])  # -(An)
    if tok.endswith(')+') or re.fullmatch(r'\((A[0-7]|SP)\)\+', tok):
        an = REG[tok[1:-2]]-8; return (3, an, [])  # (An)+
    if tok.endswith('.L'):
        return (7, 1, [imm(tok[:-2])])             # (xxx).L  -> 32-bit ext
    if tok.endswith('.W'):
        return (7, 0, [imm(tok[:-2]) & 0xFFFF])    # (xxx).W
    if tok.startswith('$') or re.fullmatch(r'[0-9A-Fa-f]+', tok):
        return (7, 1, [imm(tok)])                  # bare addr = abs.L
    raise ValueError('bad EA '+tok)

def imm(s):
    s = s.strip()
    if s.startswith('$'): return int(s[1:], 16)
    if s.lower().startswith('0x'): return int(s, 16)
    return int(s, 0)

def ext32(v): return [(v >> 16) & 0xFFFF, v & 0xFFFF]

def split_ops(s):
    """Split operands on top-level commas only (respect parentheses)."""
    out, depth, cur = [], 0, ''
    for ch in s:
        if ch == '(': depth += 1
        elif ch == ')': depth -= 1
        if ch == ',' and depth == 0:
            out.append(cur.strip()); cur = ''
        else:
            cur += ch
    if cur.strip(): out.append(cur.strip())
    return out

class Asm:
    def __init__(self):
        self.lines = []      # (label_or_None, mnemonic, operands_str)
        self.labels = {}
        self.pc = 0
        self.out = []        # list of (addr, word) ; words are 16-bit
        self.fixups = []     # (index_in_out, kind, target, base_pc)

    def parse(self, text):
        for raw in text.splitlines():
            line = raw.split(';', 1)[0].strip()
            if not line: continue
            label = None
            if ':' in line:
                label, rest = line.split(':', 1)
                label = label.strip(); line = rest.strip()
                self.labels[label] = None  # addr filled in pass 1
            if not line:
                if label: self.lines.append((label, None, ''))
                continue
            parts = line.split(None, 1)
            mn = parts[0].upper(); ops = parts[1] if len(parts) > 1 else ''
            self.lines.append((label, mn, ops))

    def size_of(self, mn, ops):
        """Byte length of an instruction (for label resolution)."""
        base = mn.split('.')[0]
        sz = mn.split('.')[1] if '.' in mn else None
        if base in ('BRA','BSR','BCC','BCS','BEQ','BNE','BGE','BGT','BHI','BHS',
                    'BLE','BLO','BLS','BLT','BMI','BPL','BVC','BVS'):
            return 2 if sz == 'S' else 4
        if base in ('JSR','JMP','LEA','PEA'):
            return 6 if self._ea_is_absL(ops) else 4
        if base == 'MOVEM':
            return 4 + (2 if self._movem_absL(ops) else 0)
        if base in ('MOVE','MOVEA'):
            return self._move_len(mn, ops)
        if base in ('ADDI','SUBI','ANDI','ORI','EORI','CMPI'):
            return self._immop_len(mn, ops)
        if base in ('ADDQ','SUBQ'):
            return 2
        if base in ('MOVEQ',):
            return 2
        if base in ('ADD','SUB','AND','OR','EOR','CMP'):
            return self._binop_len(mn, ops)
        if base in ('ADDA','SUBA','CMPA'):
            m,r,e = ea(split_ops(ops)[0])
            if m==7 and r==4: return 2 + (4 if sz=='L' else 2)
            if m==7 and r==1: return 6
            if m==7 and r==0: return 4
            if m==5: return 4
            return 2
        if base in ('TST','CLR','NEG','NOT'):
            return 2 + self._ea_extlen(ops)
        if base in ('BTST','BSET','BCLR','BCHG'):
            return 2 + self._ea_extlen(ops.split(',')[-1])
        if base in ('RTS','RTE','NOP','TRAP'):
            return 2
        if base in ('ASL','ASR','LSL','LSR','ROL','ROR'):
            return 2
        if base == 'DC':
            return 2*len([x for x in ops.split(',') if x.strip()])
        raise ValueError('unknown mnemonic '+mn)

    def _ea_is_absL(self, ops):
        first = split_ops(ops)[0].strip()
        if first in self.labels: return True
        try:
            m,r,e = ea(first); return m==7 and r==1
        except Exception:
            return first.endswith('.L')

    def _movem_absL(self, ops):
        # reglist,-(An)  or  (xxx).L,...  ; detect abs.L EA side
        return '.L' in ops and ('$' in ops or re.search(r'\(\s*[0-9A-Fa-f$x]+\s*\)\.L', ops))

    def _ea_extlen(self, ops):
        try:
            m,r,e = ea(ops.strip())
        except Exception:
            return 0
        if m==7 and r==1: return 4
        if m==7 and r==0: return 2
        if m==7 and r==4: return 2  # imm word (caller adjusts for long)
        if m==5: return 2
        return 0

    def _move_len(self, mn, ops):
        size = mn.split('.')[1] if '.' in mn else 'W'
        src, dst = split_ops(ops)
        sm,sr,se = ea(src); dm,dr,de = ea(dst)
        n = 2
        if sm==7 and sr==4: n += 4 if size=='L' else 2   # immediate
        elif sm==7 and sr==1: n += 4                      # abs.L
        elif sm==7 and sr==0: n += 2                      # abs.W
        elif sm==5: n += 2                                # d16
        if dm==7 and dr==1: n += 4
        elif dm==7 and dr==0: n += 2
        elif dm==5: n += 2
        return n

    def _immop_len(self, mn, ops):
        # ANDI.W #imm,EA  / CMPI.L #imm,Dn
        sz = mn.split('.')[1] if '.' in mn else 'W'
        immv, dst = split_ops(ops)
        n = 2 + (4 if sz=='L' else 2)
        dm,dr,de = ea(dst)
        n += 4 if (dm==7 and dr==1) else (2 if (dm==7 and dr==0) else (2 if dm==5 else 0))
        return n

    def _binop_len(self, mn, ops):
        a, b = split_ops(ops)
        # reg<->EA ; assume EA side carries ext
        n = 2
        for tok in (a,b):
            try:
                m,r,e = ea(tok)
            except Exception:
                continue
            if m==7 and r==1: n += 4
            elif m==7 and r==0: n += 2
            elif m==5: n += 2
            elif m==7 and r==4: n += 2
        return n

    def assemble(self, org=0):
        # pass 1: sizes -> label addrs
        self.pc = org
        sizes = []
        for label, mn, ops in self.lines:
            if label is not None:
                self.labels[label] = self.pc
            if mn is None:
                sizes.append(0); continue
            n = self.size_of(mn, ops)
            sizes.append(n); self.pc += n
        # pass 2: emit
        self.pc = org
        for (label, mn, ops), n in zip(self.lines, sizes):
            if mn is None: continue
            self.emit(mn, ops, self.pc, n)
            self.pc += n
        return self.out

    def w(self, word):
        self.out.append(word & 0xFFFF)

    def resolve(self, tok):
        tok = tok.strip()
        if tok in self.labels: return self.labels[tok]
        return imm(tok)

    def val(self, tok):
        return self.resolve(tok)

    def emit(self, mn, ops, pc, n):
        base = mn.split('.')[0]
        sz = mn.split('.')[1] if '.' in mn else None
        if base == 'DC':
            for x in ops.split(','):
                x=x.strip()
                if x: self.w(self.resolve(x))
            return
        if base in ('RTS',): self.w(0x4E75); return
        if base in ('RTE',): self.w(0x4E73); return
        if base in ('NOP',): self.w(0x4E71); return
        if base in ('BRA','BSR','BCC','BCS','BEQ','BNE','BGE','BGT','BHI','BHS',
                    'BLE','BLO','BLS','BLT','BMI','BPL','BVC','BVS'):
            cond = {'BRA':0,'BSR':1,'BHI':2,'BLS':3,'BCC':4,'BCS':5,'BNE':6,'BEQ':7,
                    'BVC':8,'BVS':9,'BPL':10,'BMI':11,'BGE':12,'BLT':13,'BGT':14,'BLE':15,
                    'BHS':4,'BLO':5}[base]
            target = self.resolve(ops)
            if sz == 'S':
                disp = target - (pc+2)
                if not (-128 <= disp <= 127): raise ValueError(f'{base}.S out of range {disp} at {pc:X}')
                self.w(0x6000 | (cond<<8) | (disp & 0xFF))
            else:
                disp = target - (pc+2)
                self.w(0x6000 | (cond<<8)); self.w(disp & 0xFFFF)
            return
        if base in ('JSR','JMP'):
            t = ops.strip()
            if t in self.labels: m,r,e = 7,1,[self.labels[t]]
            else: m,r,e = ea(ops)
            op = 0x4E80 if base=='JSR' else 0x4EC0
            self.w(op | (m<<3) | r)
            self._emit_ea_ext(m,r,e)
            return
        if base == 'LEA':
            dst, src = split_ops(ops)
            # LEA src,An  -> operands written "LEA (xxx).L,A4"
            if dst in self.labels: m,r,e = 7,1,[self.labels[dst]]
            else: m,r,e = ea(dst)  # first operand is the EA
            an = REG[src]-8
            self.w(0x41C0 | (an<<9) | (m<<3) | r)
            self._emit_ea_ext(m,r,e)
            return
        if base == 'MOVEQ':
            immop, dst = split_ops(ops)
            v = imm(immop[1:]) if immop.startswith('#') else imm(immop)
            dn = REG[dst]
            self.w(0x7000 | (dn<<9) | (v & 0xFF))
            return
        if base in ('MOVE','MOVEA'):
            self._emit_move(mn, ops); return
        if base in ('ADDI','SUBI','ANDI','ORI','EORI','CMPI'):
            self._emit_immop(mn, ops); return
        if base in ('TST',):
            m,r,e = ea(ops)
            ss = {'B':0,'W':1,'L':2}[sz or 'W']
            self.w(0x4A00 | (ss<<6) | (m<<3) | r)
            self._emit_ea_ext(m,r,e); return
        if base in ('CLR',):
            m,r,e = ea(ops)
            ss = {'B':0,'W':1,'L':2}[sz or 'W']
            self.w(0x4200 | (ss<<6) | (m<<3) | r)
            self._emit_ea_ext(m,r,e); return
        if base in ('BTST',):
            a,b = split_ops(ops)
            m,r,e = ea(b)
            if a.startswith('#'):
                self.w(0x0800 | (m<<3) | r); self.w(imm(a[1:]) & 0xFFFF)
            else:
                dn = REG[a]; self.w(0x0100 | (dn<<9) | (m<<3) | r)
            self._emit_ea_ext(m,r,e); return
        if base in ('ADDA','SUBA','CMPA'):
            a,b = split_ops(ops)
            m,r,e = ea(a); an = REG[b]-8
            ss = 1 if (sz or 'W')=='W' else 2
            op = {'ADDA':0xD0C0,'SUBA':0x90C0,'CMPA':0xB0C0}[base] | ((0 if ss==1 else 1)<<8)
            self.w(op | (an<<9) | (m<<3) | r)
            if m==7 and r==4:
                v = self.val(e)
                if ss==2:
                    for x in ext32(v): self.w(x)
                else:
                    self.w(v & 0xFFFF)
            else:
                self._emit_ea_ext(m,r,e)
            return
        if base in ('ADD','SUB','AND','OR','EOR','CMP'):
            self._emit_binop(mn, ops); return
        if base in ('ADDQ','SUBQ'):
            a,b = split_ops(ops)
            v = imm(a[1:]) if a.startswith('#') else imm(a)
            m,r,e = ea(b)
            ss = {'B':0,'W':1,'L':2}[sz or 'W']
            op = 0x5000 if base=='ADDQ' else 0x5100
            self.w(op | ((v&7)<<9) | (ss<<6) | (m<<3) | r)
            self._emit_ea_ext(m,r,e); return
        if base == 'MOVEM':
            self._emit_movem(mn, ops); return
        raise ValueError('cannot emit '+mn)

    def _emit_ea_ext(self, m, r, e):
        if m==7 and r==1:
            for x in ext32(e[0] if isinstance(e,list) else e): self.w(x)
        elif m==7 and r==0:
            self.w((e[0] if isinstance(e,list) else e) & 0xFFFF)
        elif m==5:
            self.w((e[0] if isinstance(e,list) else e) & 0xFFFF)
        elif m==7 and r==4:
            self.w((e[0] if isinstance(e,list) else e) & 0xFFFF)

    def _emit_move(self, mn, ops):
        src, dst = split_ops(ops)
        sm,sr,se = ea(src); dm,dr,de = ea(dst)
        size = mn.split('.')[1] if '.' in mn else 'W'
        ss = {'B':1,'W':3,'L':2}[size]
        # MOVE: 00 ss dddddd ssssss ; dest field = dr<<3|dm at bits 11-6
        op = (ss<<12) | ((dr<<3|dm)<<6) | (sm<<3|sr)
        self.w(op)
        # source ext
        if sm==7 and sr==4:   # immediate
            v = self.val(se)
            if size=='L':
                for x in ext32(v): self.w(x)
            else:
                self.w(v & 0xFFFF)
        else:
            self._emit_ea_ext(sm,sr,se)
        # dest ext
        self._emit_ea_ext(dm,dr,de)

    def _emit_immop(self, mn, ops):
        base = mn.split('.')[0]; size = mn.split('.')[1] if '.' in mn else 'W'
        immv, dst = split_ops(ops)
        v = self.val(immv[1:] if immv.startswith('#') else immv)
        dm,dr,de = ea(dst)
        ss = {'B':0,'W':1,'L':2}[size]
        op = {'ADDI':0x0600,'SUBI':0x0400,'ANDI':0x0200,'ORI':0x0000,
              'EORI':0x0A00,'CMPI':0x0C00}[base]
        self.w(op | (ss<<6) | (dm<<3) | dr)
        if size=='L':
            for x in ext32(v): self.w(x)
        else:
            self.w(v & 0xFFFF)
        self._emit_ea_ext(dm,dr,de)

    def _emit_binop(self, mn, ops):
        base = mn.split('.')[0]; size = mn.split('.')[1] if '.' in mn else 'W'
        a,b = split_ops(ops)
        ss = {'B':0,'W':1,'L':2}[size]
        # determine direction: EA op Dn  vs  Dn op EA
        am = ea(a); bm = ea(b)
        a_is_reg = am[0] in (0,1); b_is_reg = bm[0] in (0,1)
        if a_is_reg and not b_is_reg:
            # Dn,EA  -> op direction 1 (EA = dest for ADD/SUB/etc? ) : <op> Dn,EA means EA<-EA op Dn (dir=1)
            dn = REG[a]; m,r,e = bm
            dirbit = 1
            opbase = {'ADD':0xD000,'SUB':0x9000,'AND':0xC000,'OR':0x8000,'EOR':0xB000,'CMP':0xB000}[base]
            if base=='CMP': dirbit=0  # CMP Dn,EA not valid; CMP EA,Dn
            self.w(opbase | (dn<<9) | (dirbit<<8) | (ss<<6) | (m<<3) | r)
            self._emit_ea_ext(m,r,e)
        else:
            # EA,Dn -> dir=0 (Dn = dest)
            m,r,e = am; dn = REG[b]
            opbase = {'ADD':0xD000,'SUB':0x9000,'AND':0xC000,'OR':0x8000,'EOR':0xB000,'CMP':0xB000}[base]
            self.w(opbase | (dn<<9) | (0<<8) | (ss<<6) | (m<<3) | r)
            self._emit_ea_ext(m,r,e)

    def _emit_movem(self, mn, ops):
        size = mn.split('.')[1] if '.' in mn else 'W'
        regs, eaop = split_ops(ops)
        m,r,e = ea(eaop)
        predec = m==4
        mask = self._regmask(regs, predec)
        op = 0x4880 if size=='W' else 0x48C0
        dirbit = 0 if predec or m in (2,5,7) else 1  # store=0 for predec/EA dest; load=1
        # MOVEM regs,-(An) => store (dir 0); MOVEM (An)+,regs => load (dir 1)
        if predec: dirbit=0
        elif m==3 or (m==2): dirbit=1
        else: dirbit=0
        self.w(op | (dirbit<<10) | (m<<3) | r)
        self.w(mask)
        self._emit_ea_ext(m,r,e)

    def _regmask(self, regs, predec):
        mask = 0
        for part in regs.split('/'):
            part=part.strip()
            if '-' in part:
                a,b = part.split('-')
                for i in range(REG[a], REG[b]+1):
                    bit = (15-i) if predec else i
                    mask |= 1<<bit
            else:
                i = REG[part]
                bit = (15-i) if predec else i
                mask |= 1<<bit
        return mask

def assemble(text, org=0):
    a = Asm(); a.parse(text); a.assemble(org)
    return a.out, a.labels

SELFTEST = [
    ("LEA $FF1A0E.L,A4", [0x49F9,0x00FF,0x1A0E]),
    ("MOVE.W $FF0504.L,D0", [0x3039,0x00FF,0x0504]),
    ("JSR $002CDA", [0x4EB9,0x0000,0x2CDA]),
    ("MOVE.W #0,D4", [0x383C,0x0000]),
    ("TST.W (0,A4)", [0x4A6C,0x0000]),
    ("RTS", [0x4E75]),
    ("MOVE.W #2,(2,A4)", [0x397C,0x0002,0x0002]),
    ("ANDI.W #$7FFF,(0,A4)", [0x026C,0x7FFF,0x0000]),
    ("MOVE.L #$030100,(4,A4)", [0x297C,0x0003,0x0100,0x0004]),
    ("CMPA.L #$FF220E,A4", [0xB9FC,0x00FF,0x220E]),
    ("ADDA.W D7,A4", [0xD8C7]),
    ("MOVE.W (0,A4),D7", [0x3E2C,0x0000]),
    ("MOVEQ #0,D4", [0x7800]),
    ("MOVE.W #$FFFF,D7", [0x3E3C,0xFFFF]),
]

def selftest():
    ok = True
    for src, want in SELFTEST:
        try:
            got,_ = assemble(src, 0)
        except Exception as ex:
            print(f'ERROR assembling {src!r}: {ex}'); ok = False; continue
        if got != want:
            print(f'FAIL: {src}\n  want {[hex(x) for x in want]}\n  got  {[hex(x) for x in got]}')
            ok = False
    print('SELFTEST', 'PASS' if ok else 'FAIL')
    return ok

if __name__ == '__main__':
    if not selftest(): sys.exit(1)
    if len(sys.argv) > 1:
        text = open(sys.argv[1]).read()
        org = int(sys.argv[2],16) if len(sys.argv)>2 else 0
        words, labels = assemble(text, org)
        print('LABELS:', {k:hex(v) for k,v in labels.items() if v is not None})
        print('WORDS:', len(words), 'BYTES:', len(words)*2)
        # emit C array
        print('static const uint16_t cave_words[] = {')
        for i in range(0,len(words),8):
            print('    ' + ', '.join(f'0x{w:04X}' for w in words[i:i+8]) + ',')
        print('};')
        # raw bytes big-endian
        b = bytearray()
        for w in words: b += bytes([w>>8, w&0xFF])
        print('BYTES_HEX:', b.hex())
