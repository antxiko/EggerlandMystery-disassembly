# Cotejo de la sala BONUS sin ventana: titulo -> TYPE A -> clave falsa -> ronda 1; en el bucle de juego se fuerza
# la ronda 5 superada (0xC81B = 5, 0xD25B = 1). Se vuelca la VRAM y la RAM en: la sala montada (0x4277 tras
# 0xC81C = 1, mas 1 s), la clave ensenada (0xAE35 mas 0.5 s) y la ronda 6 montada (0x4277 con 0xC81C = 0).
# Las teclas van ancladas a puntos del programa (los bucles de espera), no a segundos.
set renderer none
set throttle off
set mute on
set ::fase 0
set ::ocupado 0
proc apunta {t} { set f [open [file normalize work/omsx/sala.log] a]; puts $f "$t [machine_info time]"; close $f }
apunta inicio
proc vuelca {nombre} {
    apunta "vuelca $nombre"
    set f [open [file normalize work/omsx/$nombre.vram] wb]; puts -nonewline $f [debug read_block VRAM 0 16384]; close $f
    set f [open [file normalize work/omsx/$nombre.ram] wb]; puts -nonewline $f [debug read_block memory 0xC000 0x4000]; close $f
    set f [open [file normalize work/omsx/$nombre.regs] wb]; puts -nonewline $f [binary format c8 [list [vdpreg 0] [vdpreg 1] [vdpreg 2] [vdpreg 3] [vdpreg 4] [vdpreg 5] [vdpreg 6] [vdpreg 7]]]; close $f
}
proc pulsa {} {
    keymatrixdown 8 0x01
    after time 0.1 { keymatrixup 8 0x01 }
}
proc en {fase pc} {
    if {$::fase != $fase || $::ocupado} return
    set ::ocupado 1
    after time 1 { set ::ocupado 0 }
    incr ::fase
    apunta "fase $fase en $pc"
    after time 0.3 pulsa
}
debug set_bp 0xB30C {} {en 0 B30C}
debug set_bp 0xB328 {} {en 1 B328}
debug set_bp 0xACA7 {} {if {$::fase >= 2 && $::fase <= 6} {en $::fase ACA7}}
debug set_bp 0xADAB {} {en 7 ADAB}
debug set_bp 0x4277 {} {
    if {$::fase == 8} {
        incr ::fase
        debug write memory 0xC81B 5
        debug write memory 0xD25B 1
    } elseif {$::fase == 9 && [debug read memory 0xC81C] == 1} {
        incr ::fase
        after time 1 { vuelca sala1; debug write memory 0xD25B 1 }
    } elseif {$::fase == 12 && [debug read memory 0xC81C] == 0} {
        incr ::fase
        after time 1 { vuelca ronda6; exit }
    }
}
debug set_bp 0xAE35 {} {
    if {$::fase == 10} {
        incr ::fase
        after time 0.5 { vuelca clave6; incr ::fase; pulsa }
    }
}
after time 120 { apunta "TIEMPO AGOTADO en la fase $::fase"; exit }
