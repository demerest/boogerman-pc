; s163 M7d d2 — co-op COMPANION cave (US, engine/interpreter build).
; Assembled by s163-asm68k.py at org $03003C (free ROM window past the 3MB dump;
; g_rom is a writable 4MB host shadow, bus maps a<0x400000). Installed ONLY when
; [coop] mode=1 and the dump is US; OFF => no patch => byte-identical guest.
;
; Patch site: $000776 (8 bytes = BSR $0031B2 ; BSR $002752) -> JSR $03003C ; NOP.
; The entry trampoline reproduces the two displaced calls and RTSes to the NOP
; at $00077C, falling through to the original $00077E (BSR $0039EC).
; Per-frame P2 -> impulse -> SAT logic lives HOST-side in boogerman_coop.c
; (instruction_hook at the same $000776, fires before the patched JSR).
;
; Companion = a real guest object: created via the guest create $002CDA with the
; player's data-driven type (FF0A5C), then re-pointed at the yield stub so the
; guest dispatcher $0031B2 runs it and the integration pass $002752 moves it.
; Priority 2 => integrated by $002752 but skipped by the row-mirror $0027FE.
; s164 d3 RE correction: the gate $3A2E ANDs victim.$2C against the attack mask
; and create leaves +0x2C (hit category) / +0x30 (health) UNSET — +0x2C is the
; real hittability switch, NOT the +0x2E "collision type" FFFF the d2 comment
; blamed (the gate/hit path never reads +0x2E). Spawn sets +0x2C=bit0 (the only
; known gate caller passes mask 1) and +0x30=5. Player hit entry FF225A[0x50]
; is restored after create.

entry:                          ; $03003C — called from patched $000776
    MOVE.W  $FF0244.L,D0        ; mode word
    ANDI.W  #$00FF,D0           ; low byte = game_mode
    CMPI.W  #$0010,D0           ; field gameplay?
    BEQ.S   do_spawn
    CMPI.W  #$0024,D0           ; sewers?
    BNE.S   run_dispatch
do_spawn:
    JSR     spawn
run_dispatch:
    JSR     $0031B2             ; object logic sweep (dispatches companion yield)
    JSR     $002752             ; chain integration (consumes companion impulses)
    RTS                         ; pop the JSR return -> NOP @ $00077C -> $00077E
                                ; (RTS, NOT JMP: the patch is a JSR, so the entry
                                ;  must pop its return address or the stack leaks)

spawn:                          ; create the companion once per level (lazy)
    LEA     $FF1A0E.L,A4        ; chain head
scan:
    TST.W   (0,A4)
    BMI.S   scan_next           ; bit15 set = free block, skip
    MOVE.L  (4,A4),D0           ; resume PC
    CMPI.L  #yield,D0           ; companion (first dispatch)?
    BEQ.S   spawn_done
    CMPI.L  #yield_cont,D0      ; companion (after first yield)?
    BEQ.S   spawn_done
scan_next:
    MOVE.W  (0,A4),D7
    ANDI.W  #$7FFF,D7
    ADDA.W  D7,A4
    CMPA.L  #$FF220E,A4         ; arena end
    BLT.S   scan
    ; not found -> create a player-typed object beside P1
    MOVE.W  $FF0A58.L,D0        ; config spawn X
    ADDI.W  #$0018,D0           ; +24px to the right of P1
    MOVE.W  $FF0A5A.L,D1        ; config spawn Y
    MOVE.W  $FF0A5C.L,D3        ; player type (data-driven, 0x14 in field)
    MOVEQ   #0,D4               ; flags2 = 0 (no level-current coupling, no flip)
    MOVEQ   #0,D5               ; load, not demo
    MOVE.W  #$FFFF,D7           ; no spawn-table slot
    JSR     $002CDA             ; guest create -> A4 = new ctx (0 on fail)
    CMPA.L  #0,A4
    BEQ.S   spawn_done
    ANDI.W  #$7FFF,(0,A4)       ; link active (bit15 clear)
    MOVE.W  #2,(2,A4)           ; priority 2
    ORI.W   #$0040,(8,A4)       ; s165 d3: ctx+0x8 pin/no-cull bit6. The camera-
                                ; cull sweep $305E reloads resume from the def
                                ; table ($30D2->$30DA: $3848[+$E*4]) for any
                                ; object with bit6 CLEAR that sits outside the
                                ; view box FF0222-FF0228. The companion's +$E is
                                ; create-flag garbage, so the reload returns the
                                ; string-table data word $007F72; the dispatcher
                                ; then JMPs into it, stray control reaches the
                                ; destroy tail $A486 (jsr $32D8 / jmp $3450), and
                                ; $32D8 with +$3E/+$4E=0 derives its count from
                                ; the wrapped [$FFFFFE] read => a ~2.6MB zero-fill
                                ; sweep wipes the arena => HALT PC=0. That is the
                                ; real s164 "contact destroy" chain (SUPERSEDES
                                ; the damage-pipeline reading). bit6 = the
                                ; guest's own skip-this-object switch.
    MOVE.L  #yield,(4,A4)       ; resume = our yield stub
    MOVE.W  #$0050,(20,A4)      ; ctx+0x14 dispatch idx -> A6 = player (ignored)
    MOVE.W  #$1A0E,$FF22AA.L    ; restore player hit entry FF225A[0x50]
    MOVE.W  #$0001,(44,A4)      ; s164 d3: ctx+0x2C hit-category bit0 — gate $3A2E
                                ; (victim.$2C & mask) must be nonzero or the scan
                                ; skips the companion; create leaves it unset.
    MOVE.W  #$0005,(48,A4)      ; s164 d3: ctx+0x30 health=5 — hit handler $3744
                                ; does SUB.W D0,$30(A0) clamp 0; observable via
                                ; RAM tap FF1B9E (death/respawn reaction = d3b).
spawn_done:
    RTS

yield:                          ; companion per-frame logic = just yield;
    JSR     $0031E0             ; host hook sets impulses + SAT before this runs
yield_cont:                     ; s168 d4: the dispatcher resumes us HERE with
                                ; a4 = companion ctx, so call the guest's own
                                ; ground clamp (F-009): $453E scans the 2 rows
                                ; under the feet (y1 = ctx+$26, poked fresh by
                                ; the host each hook), snaps y0/wy/y1/dy to the
                                ; tile surface and zeroes +$38 (vy) on landing
                                ; = the host's grounded signal. Its ride
                                ; pre-check $4744 sees dy=+$1E poked 0 by the
                                ; host and takes the beq -> $47EE return-0 path
                                ; (no ride coupling in v1). $453E preserves a4.
    JSR     $00453E
    BRA.S   yield               ; continuation saved into ctx+4 by $0031E0
