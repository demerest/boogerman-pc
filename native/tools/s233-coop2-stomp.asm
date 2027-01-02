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
; s235 FIX: use D1 as the scratch register (NOT D0). D0 carries the 009378 overlap-
; query result needed by 009394 bclr D0,(a4); using D1 preserves it naturally with
; no push/pop. CRITICAL: the CMPI.L #$CC72,D1 must be IMMEDIATELY followed by the
; BGT — the s233 first version restored D0 via move.l (a7)+,d0 BETWEEN the cmpi and
; the bgt, which disturbed the condition codes the branch reads, so the bgt was
; wrongly TAKEN (skip) even for normalized resumes < CC72 (measured: stub marker
; showed AB3C/AA2A < CC72 yet obj2 skipped; NOP-ing the bgt made obj2 stomp). D1 is
; scratch after the query (the continue/skip paths use D0), so clobbering it is safe.
; Tail-JMP (not JSR) to the copy continue ($0314E0 = 00938E+delta: sound + CCCA)
; or skip ($0314F6 = 0093A4+delta).
stomp_guard:
    MOVE.L  (0x48,A4),D1        ; current resume PC into scratch D1 (D0 preserved)
    CMPI.L  #$030200,D1
    BLT.S   sg_cmp              ; below cave copy -> original handler, compare direct
    CMPI.L  #$0334E0,D1
    BGE.S   sg_cmp              ; at/above copy end -> original/stub, compare direct
    SUBI.L  #$00028152,D1       ; cave copy -> original address
sg_cmp:
    CMPI.L  #$0000CC72,D1       ; P1's guard threshold (original space)
    BGT.S   sg_skip             ; IMMEDIATELY after cmpi: normalized resume > CC72 -> skip
    JMP     $0314E0             ; continue at 00938E copy (sound -> 009396 CCCA)
sg_skip:
    JMP     $0314F6             ; skip to 0093A4 copy
