; s212 F-015 — coop2 crouch pose / stand-up cave stubs (obj2). US, engine build.
; Assembled by s163-asm68k.py at org $034220. Written by boogerman_coop2_install
; into the free cave past the spawn words ($034200/02). The crouch pose handlers
; (B9EE/B848/BA04/B85E) and stand-up (BA12/D226) live above the coop2 copy cut,
; so the site table CONT_OVERRIDE sites point the crouch continuations here.
;   C0 @ $034220 replicates B9EE->BA04: frame $32, yield, frame $33, then the
;      in-cut A96A hold loop (copy $032ABC). Keeps obj2 crouched while DOWN held.
;   C1 @ $034250 replicates BA12 stand-up: frame $32, then the in-cut B37E
;      completion (copy $0334D0) which sets ctx+$56=-1 (action-done) so the
;      crouch state (008766) exits via 0087B2 (subi #$18,ctx+$24; idle).
; The 008778 release-compare is overridden to #C1 so the DOWN-released branch is
; reachable (the idle-hub handler $0325E4 > $BA12 always took bge pre-fix).
C0:
    MOVE.W  #$32,D0
    JSR     $4B8C               ; play frame $32 (crouch)
    MOVE.W  #0,(0x4C,A4)
    JSR     $49B0               ; yield: ctx+$48 := next step
    MOVE.W  #$33,D0
    JSR     $4B8C               ; play frame $33
    BRA.W   $032ABC             ; in-cut A96A crouch hold loop
    DC.W    0,0,0,0,0,0         ; pad $034244 -> $034250
C1:
    MOVE.W  #$32,D0
    JSR     $4B8C               ; play frame $32 (stand-up)
    BRA.W   $0334D0             ; in-cut B37E completion (ctx+$56 := -1)