# Cotejo de las musicas sin ventana. Lleva el cartucho al editor (CONSTRUCTION: un bucle sin musica ni tiempo),
# pone 0xD1F2 = 1 (con corazones) y, en vueltas fijas del motor, pide cada pieza llamando de verdad a toca
# (0xB6A9) con A = la pieza, como el juego. Apunta los registros 0-13 del PSG despues de cada vuelta del motor
# (0x6C89, al volver de sonido_cuadro). Lo mismo hace tools/coteja_psg.py con nuestro emulador.
# Con PSG_CORAZONES=0 en el entorno, 0xD1F2 = 0 (la musica deprisa, 0xB799).
# work/omsx/psg_c<corazones>.txt: "vuelta r0 r1 ... r13" (vuelta 0 = la primera tras entrar en el editor).
set renderer none
set throttle off
set mute on
set ::fase 0
set ::ocupado 0
set ::n -1
set ::pend -1
set ::cor 1
if {[info exists ::env(PSG_CORAZONES)]} { set ::cor $::env(PSG_CORAZONES) }
set ::out [open [file normalize work/omsx/psg_c$::cor.txt] w]
set ::pide [dict create 10 1 2410 0 2420 8 2900 6 3100 7 3350 11 3750 18 4000 0]
proc tecla {fila bits} { keymatrixdown $fila $bits; after time 0.1 "keymatrixup $fila $bits" }
proc en {fase accion} {
    if {$::fase != $fase || $::ocupado} return
    set ::ocupado 1
    after time 1 { set ::ocupado 0 }
    incr ::fase
    after time 0.3 $accion
}
debug set_bp 0xB30C {} { en 0 {tecla 8 0x01} }
debug set_bp 0xB328 {} {
    en 1 {tecla 8 0x40}
    en 2 {tecla 8 0x40}
    en 3 {tecla 8 0x01}
}
debug set_bp 0x988B {} {
    if {$::fase == 4} { incr ::fase; set ::n 0; debug write memory 0xD1F2 $::cor }
    if {$::pend >= 0} {
        set sp [expr {[reg sp] - 2}]
        debug write memory $sp [expr {0x988B & 0xFF}]
        debug write memory [expr {$sp + 1}] [expr {0x988B >> 8}]
        reg sp $sp
        reg a $::pend
        reg pc 0xB6A9
        set ::pend -1
    }
}
debug set_bp 0x6C89 {} {
    if {$::n < 0} return
    set l $::n
    for {set r 0} {$r < 14} {incr r} { lappend l [debug read "PSG regs" $r] }
    puts $::out $l
    incr ::n
    if {[dict exists $::pide $::n]} { set ::pend [dict get $::pide $::n] }
    if {$::n >= 4100} { close $::out; exit }
}
after time 400 { close $::out; exit }
