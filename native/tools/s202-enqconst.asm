; s202 F-014 durable fix: enqueue trampoline with CMPI.L on D0 (CMPA.L #imm,An
; is unimplemented in FORCE_INTERP => s198/s202 crash). At $004C80 (move.w
; $52(a4),d3 ; move.l a0,d0 = 6B) -> JSR this stub (org $034140). For obj2
; (ctx+$48 in cave range) set private bank +3E=$1B1 and dest d3=$B620 (verified
; free VRAM $0B000-$0B800, s202 map); P1 passthrough. Displaced move.l a0,d0.
entry:
    MOVE.L  D0,-(A7)
    MOVE.L  (0x48,A4),D0
    CMPI.L  #$00030200,D0
    BLT.S   p1
    CMPI.L  #$00033452,D0
    BGE.S   p1
    MOVE.W  #$01B1,(0x3E,A4)    ; private bank (free VRAM region)
    MOVE.W  #$B620,D3           ; private upload dest
    BRA.S   out
p1:
    MOVE.W  (0x52,A4),D3
out:
    MOVE.L  A0,D0               ; displaced
    ADDQ.L  #4,A7               ; drop saved D0
    RTS
