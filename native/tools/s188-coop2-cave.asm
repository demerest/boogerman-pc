; s188 f2 — guest-native object 2 (coop2) cave stub. US, engine/interpreter build.
; Assembled by s163-asm68k.py at org $034000 (past the obj2 coroutine copy
; [030200,0334E0); legacy coop cave [03003C,~030108) unused when coop2 arms).
; Patch site $000776 (BSR $0031B2 ; BSR $002752) -> JSR $034000 ; NOP, ONLY when
; GENESIS_COOP2 armed + US + legacy coop OFF (f2 standalone; both-on chain = f5).
;
; The stub reproduces the two displaced calls and RTSes to the NOP at $00077C.
; Spawn (once per level, lazy): a real guest object via create $002CDA with the
; player's data-driven type (FF0A5C), resume = the cave copy entry $030200, so
; the guest dispatcher $0031B2 tail-JMPs into the COPIED player coroutine
; (RAM_MAP s188) against object 2's own ctx — no dispatcher patch, no host
; settle gate (the guest copy settles itself). Located by ctx+4 in
; [030200,0334E0) — unique to obj2 (P1 resumes live in the original cluster;
; the legacy companion's cave resumes are below 030200).
; Spawn X/Y = cave data words $034200/$034202, engine-poked at install
; (defaults: P1 config X+$18 / Y-$20 so obj2 drops onto the same ground row;
; env GENESIS_COOP2_SPAWN_X/Y override for the platform probe). No guest RAM
; words are consumed — FF0250 et al are guest-used (mode-init writes).
;
; f2 deviations from the s188 card, recorded for SESSIONS:
;  - ctx+0x2C (hit gate) = 0, NOT 1: the FF0266 hit-flag producer's
;    object-generality is unverified (card f3 item); a hittable obj2 beside P1
;    could corrupt P1's shared hit state through the damage pipeline. Hittable
;    returns with f6 once the producer is mapped.
;  - Zeroes the P2 pad words (FF0504 held / FF050E change) at spawn: P2 is
;    unassigned in f2, so the input layer never writes them and create-flag
;    garbage would drive random states. FF050C (P1 change) is NOT zeroed —
;    the copy's combo-quirk swap reads it legitimately (f3 revisit).
;  - s188p4 fixes: type 5 (not 2 — $4970's handler gate is >=4; type 2 left
;    obj2's jump state running handler-less, imp/vel cancelled to zero, no
;    lift) + copy P1's frame-table pointer FF1A5C -> ctx+0x4E ($4B8C in the
;    handler chain reads (4E,a4); 0 = garbage fetch).
entry:
    ; s230 F-030: the host publishes a field-mode flag at $034204 every frame
    ; (boogerman_coop2_frame, at the $000776 hook BEFORE this stub runs). It
    ; encodes the FULL field-gameplay mode set (password-table 005EC4 census +
    ; sewers $24), so obj2 spawns in Level 2+ ($11 etc.), not just $10/$24. The
    ; stub no longer hardcodes the mode set; the FF1A5C create gate below still
    ; guards premature creation during a transition wipe.
    TST.W   $034204.L           ; host field-mode flag (1 = field level)
    BEQ.W   run_dispatch        ; not a field level -> skip spawn
do_spawn:
    JSR     spawn
run_dispatch:
    JSR     $0031B2             ; object logic sweep (dispatches obj2's copy)
    JSR     $002752             ; chain integration (consumes obj2 impulses)
    RTS                         ; pop the JSR return -> NOP @ $00077C -> $00077E

spawn:                          ; create object 2 once per level (lazy)
    LEA     $FF1A0E.L,A4        ; chain head
scan:
    TST.W   (0,A4)
    BMI.W   scan_next           ; bit15 set = free block, skip
    MOVE.L  (4,A4),D0           ; resume PC
    CMPI.L  #$030200,D0
    BLT.S   scan_type           ; below the copy range -> s223 type+idx fallback
    CMPI.L  #$0334E0,D0         ; s212 F-015: copy end extended B300->B38E
    BGE.S   scan_type           ; at/above the copy end -> fallback
    RTS                         ; obj2 already exists -> back to run_dispatch
scan_type:                      ; s223 F-023: obj2 runs ORIGINAL ROM handlers
    MOVE.W  (2,A4),D0           ; (s216-restored rope/door handlers) or yields at
    CMPI.W  #5,D0               ; the rope trampoline $034266 (above COPY_END) —
    BNE.S   scan_next           ; the cave-only scan missed it and spawned an
    MOVE.W  (20,A4),D0          ; INVISIBLE DUPLICATE (f9025 in the nose replay).
    CMPI.W  #$50,D0             ; type 5 + dispatch idx $50 (ctx+0x14, decimal 20)
    BNE.S   scan_next           ; are stub-set at create and obj2-unique (guest
    RTS                         ; objects can be type 5, never idx $50) => found
scan_next:
    MOVE.W  (0,A4),D7
    ANDI.W  #$7FFF,D7
    ADDA.W  D7,A4
    CMPA.L  #$FF220E,A4         ; arena end
    BLT.W   scan
    ; not found -> create object 2 beside P1
    TST.L   $FF1A5C.L           ; s209: P1 frame-table ready? The mode-commit
    BEQ.W   done                ; arena reset $002F38 wipes obj2; re-creating
                                ; before P1's $003208 sets +4E copies 0 ->
                                ; $4B8C garbage count -> runaway producer
                                ; smashes arena -> V-int HALT (s210 worker).
    MOVE.W  $034200.L,D0        ; spawn X (engine-poked at install)
    MOVE.W  $034202.L,D1        ; spawn Y
    MOVE.W  $FF0A5C.L,D3        ; player type (data-driven, 0x14 in field)
    MOVEQ   #0,D4               ; flags2 = 0
    MOVEQ   #0,D5               ; load, not demo
    MOVE.W  #$FFFF,D7           ; no spawn-table slot
    JSR     $002CDA             ; guest create -> A4 = new ctx (0 on fail)
    CMPA.L  #0,A4
    BEQ.W   done
    ANDI.W  #$7FFF,(0,A4)       ; link active (bit15 clear)
    MOVE.W  #5,(2,A4)           ; type 5 = player (s188p4: type 2 silently
                                ; skipped $4970's handler gate (>=4), so the
                                ; jump state's self-set handler $AA9A/$A924
                                ; never ran — no lift, stuck jump loop;
                                ; $2752's integration gate is >=2, 5 passes)
    ORI.W   #$0040,(8,A4)       ; s165 d3: cull-pin bit6 — off-view resume
                                ; reload returns string-table garbage -> the
                                ; destroy-tail chain wipes the arena (HALT PC=0)
    MOVE.L  #$030200,(4,A4)     ; resume = cave copy entry (guest-native!)
    MOVE.L  $FF1A5C.L,(0x4E,A4) ; P1's frame-table pointer: $4B8C (handler
                                ; chain via $4970) reads (4E,a4); create
                                ; leaves 0 -> garbage fetches (s188p4 dump)
    TST.L   (0x4E,A4)           ; s209 belt-and-braces: 1-frame race can copy 0
    BNE.S   ft_ok
    MOVE.L  #$00112EC2,(0x4E,A4); static player animation table (level-indep)
ft_ok:
    ; s210 f4: reserve a PRIVATE art bank via the guest first-fit allocator so
    ; obj2's uploads never collide with P1/BG (the $FF02BC bitmap is the authority;
    ; hardcoded $1B1/$B620 collided with streamed object art). 45 slots = max
    ; single-pose footprint (P1 tiles $531-$55D). Pre-seed +3E = P1 live bank so an
    ; allocation failure degrades to sharing P1's bank (BG-safe) not +52=0.
    MOVE.W  $FF1A4C.L,D0        ; P1 live art bank (failure fallback)
    MOVE.W  D0,(0x3E,A4)
    MOVE.W  #$002D,D0           ; n = 45 slots
    JSR     $003274             ; guest first-fit; marks $FF02BC; sets +3E on success
    MOVE.W  (0x3E,A4),D0
    ADD.W   $FF05CE.L,D0        ; +$0400 pool base
    DC.W    $EB40               ; asl.w #5,d0 (*32 = VRAM dest); asm lacks imm-shift
    MOVE.W  D0,(0x52,A4)        ; private upload dest (level-1: $172/$AE40)
    MOVE.W  #$0050,(20,A4)      ; dispatch idx (legacy precedent; A6 unused)
    MOVE.W  #$1A0E,$FF22AA.L    ; FF225A[0x50]=FF22AA: dispatcher A6 source (obj2
                                ; ctx+0x14=0x50 -> A6=P1 ctx). NOT a hit slot (s221:
                                ; hit slots are first-fit 0..0x46; keep this write).
    MOVE.W  #1,(44,A4)          ; s221 F-017B: hit gate 1 (obj2 targetable; was f2 0).
                                ; Damage redirects to the shared P1 pool via the
                                ; 0036BA/F4/744 hit stubs; copy states maintain +2C.
    MOVE.W  #$0005,(48,A4)      ; obj2 own health 5 (inert: damage goes to P1 pool)
    CLR.W   $FF0504.L           ; P2 held pad = 0 (unassigned in f2)
    CLR.W   $FF050E.L           ; P2 change pad = 0
    CLR.W   $FF0270.L           ; obj2 hit flag    (FF0266 copy)
    CLR.W   $FF0271.L           ; obj2 invuln      (FF0248 copy)
    CLR.W   $FF0272.L           ; obj2 hurt sub    (FF024A copy)
    CLR.W   $FF0273.L           ; obj2 latch       (FF026C copy)
    CLR.W   $FF0274.L           ; obj2 latch       (FF026E copy)
    CLR.W   $FF0275.L           ; obj2 flick       (FF0240 copy)
    CLR.W   $FF0243.L           ; obj2 flick       (FF0241 copy)
    CLR.W   $FF024D.L           ; obj2 action ctr  (FF0268 copy)
done:
    RTS
