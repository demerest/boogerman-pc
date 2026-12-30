; s221 F-017 sub-step B — SHARED HEALTH (P1 = health avatar) cave stubs.
; org 0x034368 (free cave after s218 S5 0x034320+72B). Installed ONLY when
; GENESIS_COOP2 armed (boogerman_coop2_install). OFF => byte-identical guest.
; Assembled by s163-asm68k.py; capstone-verify Bcc targets after assembling
; (the assembler's SUBQ/ADDQ size bug => use SUBI, never SUBQ, for abs EA).
;
; Design (paid RE worker s221, verified vs ROM disasm + read-only probe):
;  pool = P1 ctx+0x30 = FF1A3E. Damage to EITHER player drains it; P1 flinches
;  (FF0266=1) / dies / respawns via the existing single-player path; obj2 keeps
;  acting (never enters its own hurt/death). Bigger co-op start is a separate
;  install-time immediate patch (007FDA/007FEC + extra-cape 00368A/3696/36A2).
;
;  h1/h2/h3 replace the 6-byte `lea $FF225A,a0` at 0036BA/0036F4/003744 with a
;  6-byte JMP here. They RE-IMPLEMENT the whole hit routine (the original reloads
;  the target from the slot table right after the lea, so a stub that merely sets
;  a0 and returns to entry+6 would be overwritten). JMP (not JSR): the only return
;  address on the stack is the routine's CALLER's, so RTS returns to the caller and
;  the reload is dead code. Discriminator = target resume PC ctx+4 in
;  [030200,0334E0) (obj2 cave copy); robust to the dynamic first-fit hit slot.
;  Geometry (h2/h3) stays on the CONTACTED object's ctx+0x26 (the overlap query
;  already validated contact); only the damage/flags target flips to P1. The std
;  path is byte-faithful to the ROM (slot-0 gate in h1, #$1A0E gate in h2/h3,
;  clamp-to-0) so P1 single-player damage with co-op armed is unchanged.
;
;  hz_a024 / hzd_fatal are site-table CONT_OVERRIDE BRA.W targets for the in-cut
;  obj2 hurt/death entries 00A024/00A03A (-> hz_a024) and 00A0EA/00A156
;  (-> hzd_fatal). They drain the shared pool + set P1's flinch flag, then JMP the
;  obj2 coroutine head so obj2 resumes play (no independent hurt/freeze/death).

; ---- h1: replacement for 0036BA (no geometry; P1 gate = slot 0) ----
h1_36ba:                          ; 0x034368
    LEA     $FF225A.L,A0
    MOVE.W  (0x0a,A4),D2
    DC.W    $3070,$2000           ; movea.w (a0,d2.w),a0 (asm lacks indexed EA)
    ADDA.L  #$FF0000,A0
    MOVE.L  (4,A0),D2             ; target resume PC
    CMPI.L  #$030200,D2
    BLT.S   h1_std
    CMPI.L  #$0334E0,D2
    BGE.S   h1_std
    LEA     $FF1A0E.L,A0          ; obj2 struck -> P1 avatar
    BRA.S   h1_p1
h1_std:
    MOVE.W  (0x0a,A4),D2
    BNE.S   h1_sub                ; slot != 0 -> plain damage (original semantics)
h1_p1:
    TST.W   $FF0248.L             ; P1 invuln
    BNE.S   h1_done
    MOVE.W  #$0001,$FF0266.L      ; P1 flinch flag
h1_sub:
    SUB.W   D0,(0x30,A0)
    BPL.S   h1_done
    MOVE.W  #$0000,(0x30,A0)      ; clamp 0
h1_done:
    RTS

; ---- h2: replacement for 0036F4 (geometry wy+8; P1 gate = a0==$1A0E) ----
h2_36f4:                          ; 0x0343BC
    LEA     $FF225A.L,A0
    MOVE.W  (0x0a,A4),D2
    DC.W    $3070,$2000
    ADDA.L  #$FF0000,A0
    MOVE.W  (0x18,A4),D1
    ADDI.W  #8,D1
    CMP.W   (0x26,A0),D1          ; geometry vs contacted object's own box
    BGT.S   h2_done
    MOVE.L  (4,A0),D2
    CMPI.L  #$030200,D2
    BLT.S   h2_std
    CMPI.L  #$0334E0,D2
    BGE.S   h2_std
    LEA     $FF1A0E.L,A0
    BRA.S   h2_p1
h2_std:
    MOVE.W  A0,D1
    CMPI.W  #$1A0E,D1
    BNE.S   h2_sub
h2_p1:
    TST.W   $FF0248.L
    BNE.S   h2_done
    MOVE.W  #$0001,$FF0266.L
h2_sub:
    SUB.W   D0,(0x30,A0)
    BPL.S   h2_done
    MOVE.W  #$0000,(0x30,A0)
h2_done:
    RTS

; ---- h3: replacement for 003744 (geometry wy, no +8; P1 gate = a0==$1A0E) ----
h3_3744:                          ; 0x034420
    LEA     $FF225A.L,A0
    MOVE.W  (0x0a,A4),D2
    DC.W    $3070,$2000
    ADDA.L  #$FF0000,A0
    MOVE.W  (0x18,A4),D1
    CMP.W   (0x26,A0),D1
    BGT.S   h3_done
    MOVE.L  (4,A0),D2
    CMPI.L  #$030200,D2
    BLT.S   h3_std
    CMPI.L  #$0334E0,D2
    BGE.S   h3_std
    LEA     $FF1A0E.L,A0
    BRA.S   h3_p1
h3_std:
    MOVE.W  A0,D1
    CMPI.W  #$1A0E,D1
    BNE.S   h3_sub
h3_p1:
    TST.W   $FF0248.L
    BNE.S   h3_done
    MOVE.W  #$0001,$FF0266.L
h3_sub:
    SUB.W   D0,(0x30,A0)
    BPL.S   h3_done
    MOVE.W  #$0000,(0x30,A0)
h3_done:
    RTS

; ---- hz_a024: obj2 hazard self-damage / hurt-enter -> shared pool + P1 flinch ----
hz_a024:                          ; 0x034480
    TST.W   $FF0248.L             ; P1 blinking -> no damage (shared invuln)
    BNE.S   hz_out
    MOVE.W  #$0032,D0
    JSR     $0042F6.L             ; fatal-class query (SP runs this at 00A02A)
    TST.W   D0                    ; $42F6 returns d0=0 on no-match (004530)
    BNE.S   hz_fatal
    SUBI.W  #1,$FF1A3E.L          ; shared pool -= 1 (SUBI, not SUBQ: asm bug)
    BPL.S   hz_flinch
    MOVE.W  #$0000,$FF1A3E.L
    BRA.S   hz_flinch
hz_fatal:
    MOVE.W  #$0000,$FF1A3E.L      ; fatal class: empty pool -> P1 dies (00A156)
hz_flinch:
    MOVE.W  #$0001,$FF0266.L      ; P1 flinch flag (P1's own handlers -> hurt/death)
hz_out:
    JMP     $030200.L             ; obj2 coroutine head — resume play

; ---- hzd_fatal: obj2 instant/fall death -> shared pool empty + P1 flinch ----
hzd_fatal:                        ; 0x0344C0
    MOVE.W  #$0000,$FF1A3E.L      ; no invuln gate: SP fatal kills even while blinking
    MOVE.W  #$0001,$FF0266.L
    JMP     $030200.L