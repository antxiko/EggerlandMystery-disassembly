# Vuelca la VRAM de openMSX en vueltas fijas del motor de sonido (0xB5AA): la 200 (el titulo) y la 1100 (el
# prologo de la demostracion), sin ventana. Lo coteja tools/coteja_omsx.py con nuestro emulador.
set renderer none
set throttle off
set ::n 0
proc vuelca {nombre} {
    set f [open [file normalize work/omsx_$nombre.vram] wb]; puts -nonewline $f [debug read_block VRAM 0 16384]; close $f
    set f [open [file normalize work/omsx_$nombre.regs] wb]; puts -nonewline $f [binary format c8 [list [vdpreg 0] [vdpreg 1] [vdpreg 2] [vdpreg 3] [vdpreg 4] [vdpreg 5] [vdpreg 6] [vdpreg 7]]]; close $f
}
proc vuelta {} {
    incr ::n
    if {$::n == 200} { vuelca titulo }
    if {$::n == 1100} { vuelca prologo; exit }
}
debug set_bp 0xB5AA {} vuelta
