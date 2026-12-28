; s203 F-014 durable fix: hook the generic ctx-clear RETURN $002EA2
; (MOVEM.L (A7)+,D0-D7/A0-A3 ; RTS = 6B) -> JSR this stub (org $03FBB4).
; At return a4 = cleared BLOCK START (not ctx). Recover ctx via the RESUME PC
; (ctx+4, ALWAYS in cave range for obj2 — s207: the +48 handler ptr self-chains
; and sometimes points at original ROM, so the s203 handler discriminator missed
; some clears and +52 stayed 0 => plane-B DMA => BG grid). If block start =
; ctx+$3E then ctx+4 = (a4-$3A); if block start = ctx then ctx+4 = (a4+4).
; On match, assign the private bank (+3E=$1B1) + upload dest (+52=$B620) in the
; verified-free VRAM region $0B000-$0B800 (s202), right after the clear, before
; the handler uploads. P1 / other objects untouched (their resume is original
; ROM, outside the cave). Displaced MOVEM reproduced; ADDQ #4,A7 drops the JSR
; return addr so RTS goes to the original caller.
entry:
    ADDQ.L  #4,A7               ; s206: drop the JSR return addr BEFORE the movem.
                                ; The patch JSR pushed it ON TOP of the saved regs;
                                ; restoring first loads shifted garbage into
                                ; d0-d7/a0-a3 (clobbered a1 -> create template 0 ->
                                ; obj2 link 0 freeze + garbage-PC HALT, s203-s205).
    MOVEM.L D0-D7/A0-A3,(A7)+   ; displaced movem (correct offset now)
    MOVE.L  D0,-(A7)
    MOVE.L  (-0x3A,A4),D0       ; candidate: a4 = ctx+3E -> ctx+4 = a4-3A
    CMPI.L  #$00030200,D0
    BLT.S   c2
    CMPI.L  #$00033452,D0
    BGE.S   c2
    MOVE.W  #$01B1,(A4)         ; +3E at block start
    MOVE.W  #$B620,(0x14,A4)    ; +52 = +3E+0x14
    BRA.S   out
c2:
    MOVE.L  (0x04,A4),D0        ; candidate: a4 = ctx -> ctx+4 = a4+4
    CMPI.L  #$00030200,D0
    BLT.S   out
    CMPI.L  #$00033452,D0
    BGE.S   out
    MOVE.W  #$01B1,(0x3E,A4)
    MOVE.W  #$B620,(0x52,A4)
out:
    MOVE.L  (A7)+,D0
    RTS                         ; a7 -> clear's caller return addr (JSR ra already
                                ; dropped at entry) -> returns to original caller
