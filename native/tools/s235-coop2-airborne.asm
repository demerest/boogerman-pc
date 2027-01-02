; s235 F-027/F-028/C2 — normalizing airborne handler-reassign guard (009310).
; Assembled by s163-asm68k.py at org $034540 (free cave gap after the s233 stomp
; guard stub which ends $03452E). The site table BRA.Ws the obj2 copy of 009310
; here (braCopy(009310, $034540)); P1 keeps the original cmpi.l #$A97A,$48 ; bgt 934C.
;
; WHY: 009310 cmpi.l #$A97A,$48 ; bgt 00934C skips the airborne handler re-assign
; (009326 #A97A rise / 00933E #AACE fall) when the resume is already a HIGH handler
; (e.g. the stomp/bounce handler CCCA). s218 CONT_SHIFT'd the threshold to $032ACC
; (A97A+delta) so it works for obj2's CAVE airborne resumes. But s233 restored the
; stomp continuation 009396 to ORIGINAL CCCA ($0000CCCA): the shifted compare sees
; $0000CCCA < $032ACC and wrongly falls through to the re-assign, OVERWRITING CCCA
; with A97A/AACE before the dispatcher can run it => obj2 never bounces (measured:
; pc=031478/031490 rewrite 032ACC/032C20 over CCCA every frame). This stub normalizes
; ONLY cave-copy resumes ([030200,0334E0) minus delta) to original space, then
; compares > A97A — exactly P1's semantics for cave AND original resumes.
;
; D1 scratch (D0 preserved; the re-assign/continue paths use D0). CMPI.L #$A97A,D1
; IMMEDIATELY followed by BGT (s235 lesson: no intervening instruction between the
; cmpi and the conditional branch, or the recomp lazy-CCR mis-branches). Tail-JMP to
; the copy fall-through ($03146E = 00931C+delta, do re-assign) or bgt target
; ($03149E = 00934C+delta, skip re-assign).
airborne_guard:
    MOVE.L  (0x48,A4),D1        ; current resume PC into scratch D1
    CMPI.L  #$030200,D1
    BLT.S   ag_cmp              ; below cave copy -> original handler, compare direct
    CMPI.L  #$0334E0,D1
    BGE.S   ag_cmp              ; at/above copy end -> original/stub, compare direct
    SUBI.L  #$00028152,D1       ; cave copy -> original address
ag_cmp:
    CMPI.L  #$0000A97A,D1       ; P1's threshold (original space)
    BGT.S   ag_skip             ; IMMEDIATELY after cmpi: resume > A97A -> skip re-assign
    JMP     $03146E             ; fall-through 00931C copy (do the A97A/AACE re-assign)
ag_skip:
    JMP     $03149E             ; bgt target 00934C copy (skip re-assign, keep handler)
