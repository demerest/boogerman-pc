; s201 F-014 durable fix: at the upload enqueue $004C80 (move.w $52(a4),d3 ;
; move.l a0,d0 = 6B) -> JSR this stub (org $034140, coop2 stub gap). For obj2
; (ctx+$48 handler in cave copy range) with bank +3E==0 (zeroed by the generic
; ctx-clear), invoke the GUEST's own object-generic bank allocator $3208 (a4=ctx)
; which allocates the next free slot (private bank) and sets +4E/+3E/+52. Then
; d3 = +52 (private dest). P1 passes +52 through. Executes displaced move.l a0,d0.
; Preserves a0/a1/d0-d7 across the allocator via MOVEM.
entry:
    MOVE.L  D0,-(A7)            ; save scratch D0
    MOVE.L  (0x48,A4),D0        ; handler ptr
    CMPI.L  #$00030200,D0
    BLT.S   p1
    CMPI.L  #$00033452,D0
    BGE.S   p1
    TST.W   (0x3E,A4)           ; obj2 bank already assigned?
    BNE.S   havebank
    MOVEM.L D0-D7/A0-A3,-(A7)   ; save all (allocator clobbers)
    JSR     $3208.L             ; guest bank allocator (a4=ctx)
    MOVEM.L D0-D7/A0-A3,(A7)+
havebank:
    MOVE.W  (0x52,A4),D3        ; dest (private after alloc)
    BRA.S   out
p1:
    MOVE.W  (0x52,A4),D3        ; P1 passthrough
out:
    MOVE.L  A0,D0               ; displaced instruction
    ADDQ.L  #4,A7               ; drop saved D0
    RTS
