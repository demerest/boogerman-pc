; s203 F-014 durable fix: hook the generic ctx-clear RETURN $002EA2
; (MOVEM.L (A7)+,D0-D7/A0-A3 ; RTS = 6B) -> JSR this stub (org $03FBB4).
; At return a4 = cleared BLOCK START (not ctx). Recover ctx via the handler ptr
; (ctx+$48, in cave range for obj2): if block start = ctx+$3E then ctx+$48 =
; (a4+$0A); if block start = ctx then ctx+$48 = (a4+$48). On match, assign the
; private bank (+3E=$1B1) + upload dest (+52=$B620) in the verified-free VRAM
; region $0B000-$0B800 (s202), right after the clear, before the handler uploads.
; P1 / other objects untouched. Displaced MOVEM reproduced; ADDQ #4,A7 drops the
; JSR return addr so RTS goes to the original caller.
entry:
    MOVEM.L D0-D7/A0-A3,(A7)+   ; displaced movem
    MOVE.L  D0,-(A7)
    MOVE.L  (0x0A,A4),D0        ; candidate: a4 = ctx+3E -> ctx+48 = a4+0A
    CMPI.L  #$00030200,D0
    BLT.S   c2
    CMPI.L  #$00033452,D0
    BGE.S   c2
    MOVE.W  #$01B1,(A4)         ; +3E at block start
    MOVE.W  #$B620,(0x14,A4)    ; +52 = +3E+0x14
    BRA.S   out
c2:
    MOVE.L  (0x48,A4),D0        ; candidate: a4 = ctx
    CMPI.L  #$00030200,D0
    BLT.S   out
    CMPI.L  #$00033452,D0
    BGE.S   out
    MOVE.W  #$01B1,(0x3E,A4)
    MOVE.W  #$B620,(0x52,A4)
out:
    MOVE.L  (A7)+,D0
    ADDQ.L  #4,A7
    RTS
