# Las pantallas fijas de la web en openMSX, sin ventana, para cotejarlas con tools/imagenes.py
# (tools/coteja_pantallas.py). Teclas ancladas a los bucles de espera del programa, no a segundos.
#   PANTALLAS=juego  titulo (0xB30C), menu (0xB328), clave (0xACA7), elige_ronda (0xADAB) y, en la ronda 1
#                    con 0xC811 = 1 y 0xD210 = 1, game_over (0xAF35)
#   PANTALLAS=editor el menu dos veces abajo y CONSTRUCTION (0x988E); luego SELECT tres veces (CAST, POWER, FILER)
set renderer none
set throttle off
set mute on
set ::modo $::env(PANTALLAS)
set ::fase 0
set ::ocupado 0
proc vuelca {nombre} {
    set f [open [file normalize work/omsx/p_$nombre.vram] wb]; puts -nonewline $f [debug read_block VRAM 0 16384]; close $f
    set f [open [file normalize work/omsx/p_$nombre.regs] wb]; puts -nonewline $f [binary format c8 [list [vdpreg 0] [vdpreg 1] [vdpreg 2] [vdpreg 3] [vdpreg 4] [vdpreg 5] [vdpreg 6] [vdpreg 7]]]; close $f
}
proc select {} {
    keymatrixdown 7 0x40
    after time 0.1 { keymatrixup 7 0x40 }
}
proc tecla {bit} {
    keymatrixdown 8 $bit
    after time 0.1 "keymatrixup 8 $bit"
}
# en la fase `fase`, en el punto `pc`: vuelca (si nombre) y pulsa `bit` (0x01 espacio, 0x40 abajo)
proc en {fase nombre bit} {
    if {$::fase != $fase || $::ocupado} return
    set ::ocupado 1
    after time 1 { set ::ocupado 0 }
    incr ::fase
    if {$nombre ne ""} { vuelca $nombre }
    after time 0.3 "tecla $bit"
}
if {$::modo eq "juego"} {
    debug set_bp 0xB30C {} {en 0 titulo 0x01}
    debug set_bp 0xB328 {} {en 1 menu 0x01}
    debug set_bp 0xACA7 {} {
        if {$::fase == 2} { en 2 clave 0x01 } elseif {$::fase >= 3 && $::fase <= 6} { en $::fase "" 0x01 }
    }
    debug set_bp 0xADAB {} {en 7 elige_ronda 0x01}
    debug set_bp 0x4277 {} {
        if {$::fase == 8} { incr ::fase; debug write memory 0xC811 1; debug write memory 0xD210 1 }
    }
    debug set_bp 0xAF35 {} {
        if {$::fase == 9} { incr ::fase; after time 0.5 { vuelca game_over; exit } }
    }
} else {
    debug set_bp 0xB30C {} {en 0 "" 0x01}
    debug set_bp 0xB328 {} {
        if {$::fase == 1 || $::fase == 2} { en $::fase "" 0x40 } elseif {$::fase == 3} { en 3 "" 0x01 }
    }
    debug set_bp 0x988E {} {
        if {$::fase == 4} {
            incr ::fase
            after time 0.2 { vuelca editor; select }
            after time 1.2 { vuelca editor_cast; select }
            after time 2.2 { vuelca editor_power; select }
            after time 3.2 { vuelca editor_filer; exit }
        }
    }
}
after time 120 { puts stderr "TIEMPO AGOTADO en la fase $::fase"; exit }
