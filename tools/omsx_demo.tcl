# La demostracion de fabrica en openMSX, sin ventana y sin tocar nada: en cada vuelta del bucle de juego
# (0x4277) apunta la ronda, el jugador (0xD018, 0xD019, 0xD01A) y los corazones que quedan (0xD1F2), hasta
# volver al titulo (0xB2DA). Lo coteja tools/coteja_demo.py con nuestro emulador.
set renderer none
set throttle off
set mute on
set ::f [open [file normalize work/omsx/demo.txt] w]
set ::dentro 0
debug set_bp 0x40DF {} { set ::dentro 1 }
debug set_bp 0x4277 {} {
    if {$::dentro} {
        puts $::f "[debug read memory 0xC81B] [debug read memory 0xD018] [debug read memory 0xD019] [debug read memory 0xD01A] [debug read memory 0xD1F2]"
    }
}
debug set_bp 0xB2DA {} { if {$::dentro} { close $::f; exit } }
after time 300 { puts $::f "TIEMPO AGOTADO"; close $::f; exit }
