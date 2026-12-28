; s214 F-018 — coop2 rope-exit trampoline (obj2). Assembled at org $034260.
; Replicates $80A8 (jsr $3a14 yield + fall into the coroutine head) for obj2:
; the yield stores the return address (the jmp) as ctx+4 resume; next frame obj2
; resumes at the jmp and re-enters its OWN head copy ($030200). The site table
; redirects both below-cut rope-exit branches (009BFC/009EA4, bne $80A8) here
; because a 16-bit branch from the copy cannot reach $80A8 (wraps to $0380A8 HALT).
    JSR     $3A14               ; yield; ctx+4 := return addr (the jmp)
    JMP     $030200             ; obj2 coroutine head copy