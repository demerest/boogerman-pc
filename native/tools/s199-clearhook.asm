; s199 F-014 durable fix (option b): hook the generic ctx-clear return.
; The clear loop $002E9C (clr.w -(a4); dbra) zeroes the art block (+3E bank /
; +52 upload dest) at every spawn/state-reset; P1 then gets a real bank from its
; tail init (outside cut), obj2 never => stays 0 => plane-B DMA (symptom 3).
; Patch $002EA2 (MOVEM.L (A7)+,D0-D7/A0-A3 ; RTS) -> JSR $03FBB4. This stub
; reproduces the displaced MOVEM, then ONLY for obj2 (ctx+$48 handler ptr inside
; the cave copy range) assigns a PRIVATE bank + upload dest right after the
; clear, before the handler uploads. P1 untouched. Assembled at org $03FBB4.
entry:
    MOVEM.L D0-D7/A0-A3,(A7)+   ; displaced movem (restore caller regs)
    MOVE.L  D0,-(A7)            ; save scratch D0 (already restored above)
    MOVE.L  (0x48,A4),D0        ; handler ptr (obj2 => cave copy range)
    CMPI.L  #$00030200,D0
    BLT.S   out
    CMPI.L  #$00033452,D0
    BGE.S   out
    MOVE.W  #$01B1,(0x3E,A4)    ; private bank accumulator
    MOVE.W  #$B620,(0x52,A4)    ; private upload dest (= ($1B1+$400)*32)
out:
    MOVE.L  (A7)+,D0
    ADDQ.L  #4,A7               ; discard JSR return addr (displaced the RTS)
    RTS                         ; -> original caller
