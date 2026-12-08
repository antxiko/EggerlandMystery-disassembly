# Ritmo del bucle del juego en openMSX: cuantas interrupciones (vueltas del motor de sonido, 0xB5AA) hay entre
# dos pasos por el principio del bucle de cuadros (0x40AE), durante el prologo de la demostracion.
set renderer none
set throttle off
set ::n 0
set ::ultimo -1
set ::out [open [file normalize work/omsx_ritmo.txt] w]
proc vuelta {} { incr ::n; if {$::n > 1500} { close $::out; exit } }
proc bucle {} {
    if {$::n < 900} return
    if {$::ultimo >= 0} { puts $::out [expr {$::n - $::ultimo}] }
    set ::ultimo $::n
}
debug set_bp 0xB5AA {} vuelta
debug set_bp 0x40AE {} bucle
