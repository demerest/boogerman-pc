; s233 F-017 C2 + F-027 STOMP-BREAKABLE + F-028 STOMP-ENEMY — normalizing guard.
; Assembled by s163-asm68k.py at org $034500 (free cave gap after the s221 health
; block, which ends $0344D6). The site table BRA.Ws the obj2 copy of 009382 here
; (braCopy(009382, $034500)); P1 keeps the original cmpi.l #$CC72,$48 ; bgt 93A4.
;
; Why a stub and not a threshold shift: obj2's airborne resume is a CAVE copy
; (A97A+delta=$032ACC etc.), numerically > $CC72, so the kept-original guard always
; diverted obj2 to 0093A4 (no stomp/bounce/pad). Raising the immediate to $034DC4
; (CC72+delta) would be UNSAFE: restored-original handlers CD4E/CD7E/CEF8/CF70/D202
; (> CC72 but < 034DC4) would wrongly pass. This stub normalizes ONLY cave-copy
; resumes ([030200,0334E0) minus delta) back to original space, then compares
; > CC72 — EXACTLY P1's semantics for every resume value.
;
; D0 is preserved: 009394 bclr D0,(a4) needs the 009378 overlap-query result.
; MOVE.L (A7)+,D0 does not touch CCR, so the CMPI flags survive into the BGT.
; Tail-JMP (not JSR) to the copy continue ($0314E0 = 00938E+delta: sound + CCCA)
; or skip ($0314F6 = 0093A4+delta). No stack imbalance (push/pop balanced).
stomp_guard:
    MOVE.L  D0,-(A7)            ; preserve query result D0
    MOVE.L  (0x48,A4),D0        ; current resume PC
    CMPI.L  #$030200,D0
    BLT.S   sg_cmp              ; below cave copy -> original handler, compare direct
    CMPI.L  #$0334E0,D0
    BGE.S   sg_cmp              ; at/above copy end -> original/stub, compare direct
    SUBI.L  #$00028152,D0       ; cave copy -> original address
sg_cmp:
    CMPI.L  #$0000CC72,D0       ; P1's guard threshold (original space)
    MOVE.L  (A7)+,D0            ; restore D0 (MOVE leaves CCR intact)
    BGT.S   sg_skip             ; normalized resume > CC72 -> skip the stomp
    JMP     $0314E0             ; continue at 00938E copy (sound -> 009396 CCCA)
sg_skip:
    JMP     $0314F6             ; skip to 0093A4 copy
