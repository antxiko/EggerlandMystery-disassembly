# Eggerland Mystery - desensamblado
#
# El orden de las cosas: trazar el flujo -> generar el listado -> comprobar que
# vuelve a dar la ROM byte a byte -> las comprobaciones que el reensamblado NO
# cubre.
#
# La ROM no se distribuye: hace falta en la raiz como eggerland.rom, y
# `make comprueba` verifica su sha256.

JUEGO    = eggerland
ROM      = $(JUEGO).rom
SHA      = 92a1f6bc6f1b4d9ef86a825a71bab1787a482f9c3f74abbfe79a1f9678fdca5a
SRC      = src
WORK     = work
ORG      = 0x4000
TITULO   = Eggerland Mystery - HAL Laboratory (1985) - MSX - ROM de 32 KB en 0x4000

all: listado verify sanity test

$(ROM):
	@echo "=================================================================="
	@echo " Falta $(ROM), y este repositorio NO lo distribuye."
	@echo ""
	@echo " Es Eggerland Mystery (HAL Laboratory, 1985) para MSX, 32768 bytes."
	@echo " Ponlo aqui con ese nombre. Para comprobar que es el mismo:"
	@echo "     shasum -a 256 $(ROM)"
	@echo "     $(SHA)"
	@echo "=================================================================="
	@false

comprueba: $(ROM)
	@echo "$(SHA)  $(ROM)" | shasum -a 256 -c -

# El trazado sigue el flujo desde los puntos de entrada. Los que no se pueden
# deducir estaticamente -destinos de saltos indirectos- estan declarados en el
# .entries, cada uno con su justificacion.
$(WORK)/$(JUEGO).trace.json: $(ROM) $(SRC)/$(JUEGO).entries $(SRC)/$(JUEGO).nocode
	python3 tools/z80trace.py $(ROM) $(ORG) $(SRC)/$(JUEGO).entries \
	        $(WORK)/$(JUEGO) $(SRC)/$(JUEGO).nocode

trace: $(WORK)/$(JUEGO).trace.json

listado: $(WORK)/$(JUEGO).trace.json $(SRC)/$(JUEGO).notes
	python3 tools/mkasm.py $(ROM) $(ORG) $(WORK)/$(JUEGO).trace.json \
	        $(SRC)/$(JUEGO).notes work/msx.sym $(SRC)/$(JUEGO).asm "$(TITULO)"

# Las notas: lo escrito a mano (src/eggerland.mano) mas lo que tools/anota.py anota solo
# (variables, campos de objeto, llamadas con nombre y parametros). Hace falta el listado de antes.
notas: $(WORK)/$(JUEGO).trace.json $(SRC)/$(JUEGO).mano
	cp $(SRC)/$(JUEGO).mano $(SRC)/$(JUEGO).notes
	python3 tools/mkasm.py $(ROM) $(ORG) $(WORK)/$(JUEGO).trace.json 	        $(SRC)/$(JUEGO).notes work/msx.sym $(SRC)/$(JUEGO).asm "$(TITULO)"
	python3 tools/anota.py --escribe
	python3 tools/mkasm.py $(ROM) $(ORG) $(WORK)/$(JUEGO).trace.json 	        $(SRC)/$(JUEGO).notes work/msx.sym $(SRC)/$(JUEGO).asm "$(TITULO)"

# La prueba que decide si el desensamblado es fiable: el listado da la ROM.
verify: $(SRC)/$(JUEGO).asm $(ROM)
	@sh tools/verify_build.sh $(SRC)/$(JUEGO).asm $(ROM) $(ORG)

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como
# codigo. El binario sale identico igual, porque los bytes no cambian; lo unico
# que cambia es lo que decimos de ellos.
sanity: $(WORK)/$(JUEGO).trace.json
	@echo "=================================================================="
	@echo " ningun byte declarado como datos puede salir como codigo"
	@echo "=================================================================="
	@python3 tools/check_trace.py $(WORK)/$(JUEGO).trace.json $(SRC)/$(JUEGO).nocode
	@python3 tools/check_datos_como_codigo.py $(WORK) $(SRC)
	@echo "=================================================================="
	@echo " ningun punto de entrada puede caer dentro de una zona de datos"
	@echo "=================================================================="
	@python3 tools/check_entradas.py $(SRC)/$(JUEGO).entries $(SRC)/$(JUEGO).notes \
	        $(SRC)/$(JUEGO).nocode
	@echo "=================================================================="
	@echo " ni un byte del cartucho sin asignar"
	@echo "=================================================================="
	@python3 tools/presupuesto.py $(WORK) $(SRC)

densidad:
	@python3 tools/densidad.py $(SRC)/$(JUEGO).asm

test:
	@echo "=================================================================="
	@echo " Tests"
	@echo "=================================================================="
	@python3 -m unittest discover -s tests -v

clean:
	rm -rf $(WORK)/$(JUEGO).trace.json $(WORK)/$(JUEGO).blocks

.PHONY: all comprueba notas trace listado verify sanity test densidad clean

# ---------------------------------------------------------------------------
# Lo que sale de ejecutar la ROM, y la web
# ---------------------------------------------------------------------------
# Necesitan PIL, numpy y lameenc: el python de Programs.
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
imagenes: $(ROM)
	$(PYIMG) tools/imagenes.py todo docs/imagenes

# Las rondas de la web salen de la ROM (tools/pinta_ronda.py); esto las coteja con el cartucho
# ejecutado, las 105 y las 10 salas BONUS: tabla de nombres y pixeles.
coteja-rondas: $(ROM)
	$(PYIMG) tools/coteja_rondas.py

# Igual con las once pantallas fijas (tools/pinta_pantallas.py).
coteja-pantallas-rom: $(ROM)
	$(PYIMG) tools/coteja_pantallas_rom.py

# La demostracion la juega tools/motor_demo.py (el motor del juego en Python); esto la coteja con el
# cartucho ejecutado: RAM, VRAM y VDP en cada espera, y la imagen de los 3867 cuadros.
coteja-demo-rom: $(ROM)
	$(PYIMG) tools/coteja_demo_rom.py

# Las musicas, tocadas por el motor del cartucho (MP3 con lameenc).
musica: $(ROM)
	$(PYIMG) tools/musica.py todas docs/audio

# La web: en el repositorio solo van las paginas en markdown; GitHub Pages las
# convierte con Jekyll (tools/jekyll.py escribe su configuracion y plantillas).
# La portada la monta make_web.py con lo de tools/contenido_web.py.
JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: imagenes coteja-rondas coteja-pantallas-rom coteja-demo-rom musica web
