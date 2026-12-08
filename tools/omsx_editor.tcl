# Cotejo del editor sin ventana: CONSTRUCTION, SHIFT+derecha (la paleta a 0xE8), derecha, espacio (la pieza en la
# casilla 1 de la ronda 1), ESC; luego TYPE A con clave falsa y la ronda 1: se vuelca la RAM recien desempaquetada
# la ronda (0x671C) y 0xD5F8. Teclas ancladas a los bucles de espera del codigo.
set renderer none
set throttle off
set mute on
set ::fase 0
set ::ocupado 0
proc apunta {t} { set f [open [file normalize work/omsx/editor.log] a]; puts $f "$t [machine_info time]"; close $f }
apunta inicio
proc tecla {fila bits {t 0.1}} {
    keymatrixdown $fila $bits
    after time $t "keymatrixup $fila $bits"
}
proc en {fase pc accion} {
    if {$::fase != $fase || $::ocupado} return
    set ::ocupado 1
    after time 1 { set ::ocupado 0 }
    incr ::fase
    apunta "fase $fase en $pc"
    after time 0.3 $accion
}
debug set_bp 0xB30C {} {
    en 0 B30C {tecla 8 0x01}
    en 7 B30C {tecla 8 0x01}
}
debug set_bp 0xB328 {} {
    en 1 B328 {tecla 8 0x40}
    en 2 B328 {tecla 8 0x40}
    en 3 B328 {tecla 8 0x01}
    if {$::fase == 8 && !$::ocupado} {
        if {[debug read memory 0xC81A] == 0} { en 8 B328 {tecla 8 0x01} } else {
            set ::ocupado 1; after time 1 { set ::ocupado 0 }; after time 0.3 {tecla 8 0x40}
        }
    }
}
debug set_bp 0x988E {} {
    en 4 988E {keymatrixdown 6 0x01; tecla 8 0x80; after time 0.3 {keymatrixup 6 0x01}}
    en 5 988E {tecla 8 0x80}
    en 6 988E {tecla 8 0x01; after time 0.5 { set f [open [file normalize work/omsx/editor_c000.ram] wb]; puts -nonewline $f [debug read_block memory 0xC000 0x80]; close $f; tecla 7 0x04 }}
}
debug set_bp 0xACA7 {} {if {$::fase >= 9 && $::fase <= 13} {en $::fase ACA7 {tecla 8 0x01}}}
debug set_bp 0xADAB {} {en 14 ADAB {tecla 8 0x01}}
debug set_bp 0x671C {} {
    if {$::fase == 15} {
        set f [open [file normalize work/omsx/juego_c000.ram] wb]; puts -nonewline $f [debug read_block memory 0xC000 0x80]; close $f
        set f [open [file normalize work/omsx/juego_d5f8.ram] wb]; puts -nonewline $f [debug read_block memory 0xD5F8 0x25D]; close $f
        apunta "vuelca ronda 1"
        exit
    }
}
after time 150 { apunta "TIEMPO AGOTADO en la fase $::fase"; exit }
