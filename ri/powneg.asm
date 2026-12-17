* Negative base outside the signed word power path. Link after the fonts
* so that all existing ROM sections, including both MDV blocks, stay put.
        xdef    ri_negpw
        xref    ri_errov,ri_exp,ri_ln,ri_mult,ri_neg,ri_swap

        section ri_negpw

* Stack: power b, negative base a. Return a^b in place of a.
* b = signed mantissa * 2^(exponent-$81f). Only d0-d3 may be lost.
ri_negpw
        move.w  #$81f,d0
        sub.w   0(a6,a1.l),d0   number of fractional bits
        blt.s   evenpow         spacing is at least two
        cmp.w   #15,d0
        bhi.s   badpow          smaller integers took the word path
        move.l  2(a6,a1.l),d1
        move.l  d1,d2
        lsr.l   d0,d1
        move.l  d1,d3
        lsl.l   d0,d3
        cmp.l   d2,d3           did we discard a nonzero fraction?
        bne.s   badpow
        btst    #0,d1
        beq.s   evenpow
        bsr.s   evenpow         odd power, restore sign on success only
        bne.s   done
        jmp     ri_neg(pc)

evenpow
        jsr     ri_swap(pc)
        jsr     ri_neg(pc)      make base positive
        jsr     ri_ln(pc)
        jsr     ri_mult(pc)
        bne.s   done
        jmp     ri_exp(pc)
badpow
        addq.l  #6,a1           discard b
        jmp     ri_errov(pc)
done
        rts
        end
