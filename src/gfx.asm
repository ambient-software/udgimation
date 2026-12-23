org 58972

;----------
; BEGIN: gfx_char
; inputs (order of parameters): row, column, width, height, paper, ink, address of first char, length of string
;----------
; load parameters for signature (row, column, width, height, string$)
gfx_load_txt_params:
            ; BEGIN - load parameters via BASIC DEF FN which populates parameters at DEFADD
            ld ix, (23563) ; DEFADD
            ld l, (ix+4) ; l = row
            ld h, (ix+12) ; h = column           
            ld (gfx_row_column), hl ; store for attribute method

            ld h, (ix+20) ; h = width
            ld l, (ix+28) ; l = height
            ld (gfx_width_height), hl ; store for attribute method 

            ld l, (ix+36)
            ld h, (ix+37)
            ld (gfx_string_start), hl ; store so we can reset string            
            ld l, (ix+38)
            ld h, (ix+39)
            ld (gfx_string_length), hl ; store so we can reset length           
            ; END - load parameters
gfx_char:
            push iy ; preserve iy for BASIC
            ld ix, (gfx_string_start) ; ix = location of string
            ld iy, (gfx_string_length) ; iy = length of string
            ld de, (gfx_row_column) ; e = row, d = column
            ld hl, (gfx_width_height) ; h = width, l = height
            ld b, l ; set counter 1 to height
            ld c, d ; store initial column in c
gfx_char_loop1:
            ld d, c ; retrieve initial column
            push hl ; store width/height
            push bc ; store counter 1
            ld b, h ; set counter 2 to width
            ;----------
            ; BEGIN - get_char_address (inline) - adapted from a routine by Dean Belfield
            ; inputs: d = column, e = row
            ; outputs: hl = location of screen address
            ;----------
            ld a,e
            and $07
            rra
            rra
            rra
            rra
            or d
            ld l,a
            ld a,e
            and $18
            or $E7
            ld h,a
            ; END
gfx_char_loop2:                                    
            push hl ; store hl = screen address
            push bc ; store counter 2
            push de ; store column and row

            ; check if we're at the end of string
            ex de, hl ; store screen address
            push iy
            pop hl ; hl = remaining length of string
            ld a, h
            or l
            jr nz, .have_char
            ld ix, (gfx_string_start) ; reset string
            ld iy, (gfx_string_length) ; reset remaining length
.have_char:
            ex de, hl ; retrieve screen address
            ld a, (ix)
gfx_char_print_char:

            ; get glyph from char
            ld de, (23675) ; use UDG location
            push hl
            sub 32 ; adjust for font table, which starts at 32 (http://www.breakintoprogram.co.uk/hardware/computers/zx-spectrum/zx-spectrum-character-set)
            ld l, a
            ld h, 0
            add hl, hl
            add hl, hl
            add hl, hl
            add hl, de
            ex de, hl
            pop hl

            ld b, 8 ; loop counter
gfx_char_loop3:
            ld a, (de) ; get the byte
            ld (hl), a ; print to screen
            inc de ; goto next byte of character
            inc h ; goto next line of screen
            djnz gfx_char_loop3 ; loop 8 times
            pop de ; retrieve column and row
            pop bc ; retrieve counter 2
            pop hl ; retrieve hl = screen adresss
            inc hl ; goto next character
            inc d ; increase column
            inc ix ; increase char
            dec iy ; decrease remaining length
            djnz gfx_char_loop2                  
            pop bc ; retrieve counter 1
            pop hl ; retrieve width/height
            inc e ; increase row
            djnz gfx_char_loop1
;----------
; END: gfx_char
;----------    
            ; flush buffer to screen memory
            ld de, $4000 ; target is video memory
            ld hl, $E700 ; source is video buffer
            ld bc, $1800 ; length is size of video memory
            halt
            ldir ; copy

            pop iy ; preserve iy for BASIC
            ret

; parameters
gfx_row_column: dw $0000
gfx_width_height: dw $0000
gfx_string_start: dw $0000
gfx_string_length: dw $0000