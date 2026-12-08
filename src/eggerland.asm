; ==========================================================================
; Eggerland Mystery - HAL Laboratory (1985) - MSX - ROM de 32 KB en 0x4000
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l9e7dh:	equ 0x09e7d

; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera del cartucho: AB e INIT 0x4010
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x41e6  (470 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
init:		; INIT de la cabecera: deja en H.STKE (0xFEDA) "rst 30h / ranura del cartucho / 0x4037" y vuelve al BASIC, que salta ahi al acabar de arrancar
	ld a,0f7h		;4010   ; 0xF7 = rst 30h: la llamada entre ranuras
	ld (0fedah),a		;4012
	call 00138h		;4015   ; BIOS RSLREG - Reads the primary slot register | RSLREG: la ranura de cada pagina; la de la pagina 1 (bits 2-3) es la del cartucho
	rrca			;4018   ; la ranura primaria de la pagina 1 (bits 2-3)
	rrca			;4019
	and 003h		;401a
	ld c,a			;401c   ; C = la ranura
	ld b,000h		;401d
	ld hl,0fcc1h		;401f   ; EXPTBL + ranura: si esta expandida, el bit 7
	add hl,bc			;4022
	or (hl)			;4023
	ld c,a			;4024   ; C = ranura y bit de expandida
	inc hl			;4025   ; +4 = SLTTBL: la subranura de esa ranura
	inc hl			;4026
	inc hl			;4027
	inc hl			;4028
	ld a,(hl)			;4029   ; la subranura de la pagina 1 (bits 2-3)
	and 00ch		;402a
	or c			;402c   ; mas el bit de expandida y la ranura: el byte de ENASLT
	ld (0fedbh),a		;402d   ; 0xFEDB: el byte de ranura del cartucho, que usan todos los ganchos
	ld hl,arranque		;4030   ; H.STKE (0xFEDA): rst 30h a este cartucho, 0x4037, al acabar de iniciar el MSX
	ld (0fedch),hl		;4033
	ret			;4036
arranque:		; Desde H.STKE: el cartucho tambien en la pagina 2, H.TIMI propio, graficos fijos y el titulo
	di			;4037
	ld sp,0de3fh		;4038   ; la pila bajo 0xDE3F
	ld a,(0fedbh)		;403b   ; el cartucho tambien en 0x8000-0xBFFF: los 32 KB a la vista
	ld hl,08000h		;403e
	call 00024h		;4041   ; BIOS ENASLT - Switches to specified slot and page definitively
	ld hl,0fd9fh		;4044   ; guarda los 5 bytes de H.TIMI que habia (0xC802): la interrupcion del juego acaba saltando a ellos
	ld de,0c802h		;4047   ; 0xC802: el H.TIMI que habia (5 bytes)
	ld bc,00005h		;404a
	ldir		;404d
	ld hl,06d88h		;404f   ; 0x6D88-0x6FE4 (605 bytes) a 0xD5F8: tablas que se tocan en RAM
	ld de,0d5f8h		;4052   ; 0xD5F8: las rondas 1-5 (copia en RAM) y el buffer del fichero
	ld bc,0025dh		;4055
	ldir		;4058
	call prepara_soporte		;405a   ; los ganchos de error y la disquetera para guardar y cargar
	ld a,001h		;405d   ; BDRCLR = 1: el borde negro
	ld (0f3ebh),a		;405f
	ld hl,0f3e0h		;4062   ; SCRMOD/OLDSCR: bit 1 de 0xF3E0 = sprites de 16x16
	set 1,(hl)		;4065
	call 00072h		;4067   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | INIGRP: SCREEN 2
	call 00041h		;406a   ; BIOS DISSCR - Inhibits the screen display
	call sprites_fuera		;406d   ; los dibujos del juego en la VRAM
	call carga_todo		;4070   ; Graficos, sprites y los caracteres 0xF0-0xFF
	call limpia_pantalla		;4073   ; La tabla de nombres a 0 y los dos mapas de RAM (0xC81E, 0x7E4 bytes) a 0
	call 00044h		;4076   ; BIOS ENASCR - Displays the screen
	call inicia_sonido		;4079   ; calla la musica
	ld a,0f7h		;407c   ; H.TIMI = rst 30h / ranura / 0x6C78: la interrupcion de cada cuadro
	ld (0fd9fh),a		;407e
	ld a,(0fedbh)		;4081   ; en el slot del cartucho
	ld (0fda0h),a		;4084
	ld hl,06c78h		;4087
	ld (0fda1h),hl		;408a
	ei			;408d   ; las interrupciones abiertas: desde aqui corre 0x6C78 cada cuadro
	ld b,006h		;408e   ; 0xC808-0xC80D a cero
	ld hl,0c808h		;4090   ; 0xC808: el record del TYPE A (BCD)
L_4093:
	ld (hl),000h		;4093   ; 0xC808-0xC80D a cero (los records)
	inc hl			;4095
	djnz L_4093		;4096
	xor a			;4098   ; menu en TYPE A, un jugador
	ld (0c81ah),a		;4099   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	ld (0c80eh),a		;409c   ; 0xC80E: dos jugadores
vuelve_al_titulo:		; Restaura la demostracion de fabrica (0x4206, ronda 0x56) y vuelve al titulo
	ld hl,04206h		;409f   ; los 68 bytes de la demostracion de fabrica a su buffer (0xD2D6)
	ld de,0d2d6h		;40a2   ; 0xD2D6: la demostracion: el mando grabado
	ld bc,00044h		;40a5
	ldir		;40a8
	ld a,056h		;40aa   ; y su ronda
	ld (0d2d4h),a		;40ac   ; 0xD2D4: la demostracion: la ronda
titulo:		; El titulo y el menu (0xB2DA); con boton, la partida del TYPE elegido; sin el, la demostracion
	call 00069h		;40af   ; BIOS CLRSPR - Initialises all sprites
	call muestra_titulo		;40b2   ; C = no se pulso: demostracion
	jr c,empieza_demo		;40b5   ; -> La demostracion: la ronda que se grabo (0xD2D4)
	ld a,(0d004h)		;40b7   ; el mando con el que se pulso
	ld (0d005h),a		;40ba   ; el mando del que pulso, para la partida
	ld a,(0c81ah)		;40bd   ; CONSTRUCTION: al editor
	cp 002h		;40c0
	jp z,editor		;40c2   ; -> CONSTRUCTION: el editor de rondas, con el teclado (CHGET) y la tabla de teclas 0x98B0
	xor a			;40c5   ; partida normal: sin demostracion, sin sala BONUS, sin peticion de disparo
	ld (0c819h),a		;40c6   ; 0xC819: la demostracion
	ld (0c81ch),a		;40c9   ; 0xC81C: la sala BONUS (0 = ronda normal)
	ld (0c807h),a		;40cc
	inc a			;40cf   ; ronda 1
	ld (0c81bh),a		;40d0   ; 0xC81B: la ronda
	ld a,(0c81ah)		;40d3   ; TYPE A y no demostracion: la pantalla de clave (0xAC67) elige la ronda
	ld hl,0c819h		;40d6   ; 0xC819: la demostracion
	or (hl)			;40d9
	call z,pantalla_clave		;40da   ; La pantalla de la clave: 0xD864 = 0 PASSWORD (5 iconos), 1 SPECIAL WORD (10)
	jr empieza_partida		;40dd   ; -> Vidas, pantalla del juego y la primera ronda
empieza_demo:		; La demostracion: la ronda que se grabo (0xD2D4)
	xor a			;40df
	ld (0c81ch),a		;40e0   ; 0xC81C: la sala BONUS (0 = ronda normal)
	inc a			;40e3
	ld (0c819h),a		;40e4   ; 0xC819: la demostracion
	ld a,(0d2d4h)		;40e7   ; 0xD2D4: la demostracion: la ronda
	ld (0c81bh),a		;40ea   ; 0xC81B: la ronda
empieza_partida:		; Vidas, pantalla del juego y la primera ronda
	ld a,001h		;40ed
	ld (0d003h),a		;40ef   ; 0xD003: la cuenta de cuadros
	ld a,(0c80eh)		;40f2   ; dos jugadores?
	and a			;40f5
	ld a,005h		;40f6   ; 5 vidas al jugador 1
	ld (0c811h),a		;40f8   ; 0xC811: las vidas del jugador 1
	jr nz,L_40FE		;40fb
	xor a			;40fd   ; sin segundo jugador: 0 vidas
L_40FE:
	ld (0c812h),a		;40fe   ; y 5 al 2 si juegan dos (0 si no)
	call 00041h		;4101   ; BIOS DISSCR - Inhibits the screen display
	call carga_todo		;4104   ; Graficos, sprites y los caracteres 0xF0-0xFF
	call limpia_pantalla		;4107   ; La tabla de nombres a 0 y los dos mapas de RAM (0xC81E, 0x7E4 bytes) a 0
	call 00044h		;410a   ; BIOS ENASCR - Displays the screen
	xor a			;410d
	ld (0d1ffh),a		;410e   ; 0xD1FF: pintar solo en el mapa
	call marco_y_marcador		;4111   ; el marcador
	xor a			;4114   ; empieza el jugador 1
	ld (0c80fh),a		;4115   ; 0xC80F: el jugador que juega
	ld b,006h		;4118   ; los puntos de los dos jugadores a cero (0xC813-0xC818)
	ld hl,0c813h		;411a   ; 0xC813: los puntos del jugador 1 (BCD)
L_411D:
	ld (hl),000h		;411d
	inc hl			;411f
	djnz L_411D		;4120
	xor a			;4122
	ld a,r		;4123   ; la semilla del azar sale del registro R
	ld h,a			;4125
	neg		;4126   ; L = -H: la semilla de dos bytes
	ld l,a			;4128
	ld (0d5f6h),hl		;4129   ; 0xD5F6: la semilla del azar
empieza_ronda:		; Monta la ronda: limpia su RAM (0xD025-0xD2D1) y pone los valores de partida
	call sprites_fuera		;412c   ; Todos los sprites fuera: 256 bytes de 0xD1 desde 0x1B00 (las dos tablas)
	ld a,(0d005h)		;412f   ; si se pulso en el mando 2 y juegan dos, cada jugador con su mando
	cp 002h		;4132
	jr nz,L_413D		;4134   ; si no, el mando que se pulso
	ld a,(0c80fh)		;4136   ; 0xC80F: el jugador que juega
	inc a			;4139
	ld (0d004h),a		;413a   ; 0xD004: el mando (0 teclado, 1-2 palancas)
L_413D:
	ld hl,0d025h		;413d   ; toda la RAM de la ronda a cero, de 0xD025 a 0xD2D1
L_4140:
	ld de,0d2d2h		;4140   ; 0xD2D2: la demostracion: puntero
	ld (hl),000h		;4143   ; la RAM de trabajo a 0 hasta 0xD2D2
	inc hl			;4145   ; la siguiente
	ex de,hl			;4146   ; hasta llegar a 0xD2D2
	and a			;4147
	sbc hl,de		;4148
	ld a,h			;414a
	or l			;414b
	ex de,hl			;414c
	jr nz,L_4140		;414d
	xor a			;414f   ; la grabacion del mando a cero
	ld (0d2cfh),a		;4150   ; 0xD2CF: la demostracion: la entrada en curso
	ld (0d2d1h),a		;4153   ; 0xD2D1: grabando
	ld (0d013h),a		;4156   ; 0xD013: el sentido de trabajo
	ld (0d008h),a		;4159   ; 0xD008: la direccion del mando
	ld (0d007h),a		;415c   ; 0xD007: el boton pulsado
	inc a			;415f   ; los 4 colores que rota el agua (0xD21C-0xD21F): 1, 8, 0x0C, 4
	ld (0d21ch),a		;4160
	ld a,004h		;4163   ; 4: el color del sprite 0xD01D y del agua 0xD21F
	ld (0d01eh),a		;4165   ; 0xD01E: el 2o sprite del jugador (color)
	ld (0d21fh),a		;4168
	inc a			;416b   ; 5 en 0xD25F
	ld (0d25fh),a		;416c   ; 0xD25F: la cuenta de 5 para el tiempo
	inc a			;416f   ; 6: la cuenta para despertar a las calaveras
	ld (0d1f9h),a		;4170   ; 0xD1F9: la cuenta para despertar
	ld a,008h		;4173
	ld (0d21dh),a		;4175   ; y el cuarto color del agua: 8
	ld hl,0d0a6h		;4178   ; 8 en 0xD0A6 + 8n, 5 veces
	ld bc,00508h		;417b
	call llena_salto		;417e   ; B bytes de A desde HL, de C en C
	ld hl,0d0dbh		;4181   ; y en 0xD0DB + 6n, 10 veces
	ld bc,00a06h		;4184
	call llena_salto		;4187   ; B bytes de A desde HL, de C en C
	ld a,00bh		;418a   ; 0x0B en 0xD024 y 0xD22C, 0x0C en 0xD022 y 0xD21E
	ld (0d024h),a		;418c   ; el color del huevo empujado: 0x0B
	ld (0d22ch),a		;418f
	inc a			;4192
	ld (0d022h),a		;4193   ; y el del 2o sprite del bloque: 0x0C
	ld (0d21eh),a		;4196
	ld a,00fh		;4199   ; 0x0F: 15 en 0xD268 y blanco en los colores de sprite 0xD01C, 0xD020, 0xD0D5, 0xD0CE
	ld (0d268h),a		;419b   ; 0xD268: los enemigos que quedan
	ld (0d01ch),a		;419e   ; el color del jugador, del bloque, de los fuegos y del rayo: blanco (15)
	ld (0d020h),a		;41a1
	ld (0d0d5h),a		;41a4
	ld (0d0ceh),a		;41a7
	ld hl,0d0a8h		;41aa   ; 0x0F en 0xD0A8 + 8n, 5 veces
	ld bc,00508h		;41ad
	call llena_salto		;41b0   ; B bytes de A desde HL, de C en C
	ld a,030h		;41b3   ; 0x30 en 0xD0CA y 0xD0CB
	ld (0d0cah),a		;41b5   ; 0xD0CA: el rayo de la medusa: posicion
	ld (0d0cbh),a		;41b8   ; (la posicion del rayo, fuera de la pantalla)
	ld a,078h		;41bb   ; los dibujos de sprite de partida: 0x78, 0x7C y 0x80
	ld (0d01fh),a		;41bd   ; los dos dibujos del bloque empujado: 0x78 y 0x7C
	ld a,07ch		;41c0
	ld (0d021h),a		;41c2
	ld a,080h		;41c5   ; el 2o sprite del jugador: 0x80
	ld (0d01dh),a		;41c7   ; 0xD01D: el 2o sprite del jugador (dibujo)
	ld a,096h		;41ca   ; 150: el tiempo del TYPE B
	ld (0c81dh),a		;41cc   ; 0xC81D: el tiempo (TYPE B)
	ld a,098h		;41cf   ; 0x98: el dibujo del jugador
	ld (0d01bh),a		;41d1   ; 0xD01B: el sprite del jugador (dibujo y color)
	ld a,0bch		;41d4   ; 0xBC: la calavera dormida
	ld (0d1fbh),a		;41d6   ; 0xD1FB: el dibujo de las calaveras
	ld hl,041e6h		;41d9   ; los 32 colores del rotulo (0x41E6) a 0xD23B
	ld de,0d23bh		;41dc   ; 0xD23B: los colores del rotulo de abajo
	ld bc,00020h		;41df   ; 32 bytes
	ldir		;41e2
	jr $+102		;41e4   ; salta los datos

; ----------------------------------------------------------------------
; DATOS colores_rotulo: 32 colores de la fila de abajo de la pantalla: se
;   copian a 0xD23B y se alternan (bit 7) para que parpadee (0x4863)
;   0x41e6..0x4206  (32 bytes)
DATA_colores_rotulo:
	defb 0b1h,0b1h,0b1h,0b6h,0b6h,0b6h,0b6h,0b6h,0b1h,0b1h,0b1h,0bdh,0bdh,0bdh,0bdh,0bdh	; 41e6  ................
	defb 0bdh,0bdh,0bdh,0bdh,0bdh,0b1h,0b1h,0b1h,0b6h,0b6h,0b6h,0b6h,0b6h,0b1h,0b1h,0b1h	; 41f6  ................

; ----------------------------------------------------------------------
; DATOS demo_de_fabrica: La demostracion de fabrica: 68 bytes de mando grabado
;   (alto: direccion y boton; bajo: cuadros que dura), 0x40 al final; se juega
;   en la ronda 0x56
;   0x4206..0x424a  (68 bytes)
DATA_demo_de_fabrica:
	defb 012h,07fh,073h,05ch,038h,054h,078h,055h,033h,014h,03fh,031h,07ah,014h,072h,004h	; 4206  ..s\8TxU3.?1z.r.
	defb 053h,03ah,013h,053h,072h,013h,052h,072h,016h,001h,052h,032h,012h,052h,033h,012h	; 4216  S:.Sr.Rr..R2.R3.
	defb 001h,051h,001h,075h,053h,016h,031h,052h,036h,004h,014h,058h,034h,01ah,05fh,014h	; 4226  .Q.uS.1R6..X4._.
	defb 07ch,014h,072h,012h,001h,052h,001h,052h,00ah,052h,014h,076h,01dh,038h,054h,002h	; 4236  |.r..R.R.R.v.8T.
	defb 013h,036h,052h,040h	; 4246

; ======================================================================
; CODIGO 0x424a..0x47fa  (1456 bytes)
; ======================================================================


monta_ronda:		; Pinta la ronda, prepara a los personajes y empieza a grabar el mando para la demostracion
	call sprites_fuera		;424a   ; Todos los sprites fuera: 256 bytes de 0xD1 desde 0x1B00 (las dos tablas)
	call monta_sala		;424d   ; Desempaqueta la ronda (0xA824), coloca al jugador, el cofre, los 121 sitios de las dos...
	call carga_sprites		;4250   ; Los dibujos de sprites (0x9287) a 0x3800 y 16 caracteres (0x9687 y colores 0x97D8) a...
	call pinta_marcas		;4253   ; Pinta las marcas de 0xD235 con su numero (1-3)
	call siembra_huevos		;4256   ; TYPE B: 4 sitios al azar con la pieza 0x2C, y la quita del mapa (0xCB1E)
	ld a,(0c81bh)		;4259   ; graba la ronda y el TYPE para la proxima demostracion
	ld (0d2d4h),a		;425c   ; 0xD2D4: la demostracion: la ronda
	ld a,(0c81ah)		;425f   ; y el TYPE
	ld (0d2d5h),a		;4262
	ld hl,0d2d6h		;4265   ; el puntero de la grabacion al principio del buffer
	ld (0d2d2h),hl		;4268   ; 0xD2D2: la demostracion: puntero
	ld a,(0c819h)		;426b   ; 0xC819: la demostracion
	and a			;426e
	jr nz,L_4273		;426f   ; en la demostracion no se graba
	ld (hl),001h		;4271   ; jugando de verdad: la primera entrada empieza con 1 cuadro
L_4273:
	xor a			;4273
	ld (0d219h),a		;4274   ; 0xD219: el reloj de cuadros
bucle_de_juego:		; El bucle de la ronda: dos medias vueltas, cada una espera a 6 interrupciones (0x43C5)
	ld a,(0c819h)		;4277   ; en la demostracion, el boton vuelve al titulo
	ld hl,0d007h		;427a   ; 0xD007: el boton pulsado
	and (hl)			;427d
	jr z,L_4289		;427e   ; sin boton: sigue
	call 00090h		;4280   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | boton en la demostracion: callar y al titulo
	call inicia_sonido		;4283   ; Los dos canales de sonido parados
	jp titulo		;4286   ; -> El titulo y el menu (0xB2DA); con boton, la partida del TYPE elegido; sin el, la...
L_4289:
	xor a			;4289   ; 0xD22A a cero cada vuelta
	ld (0d22ah),a		;428a   ; 0xD22A: la media vuelta (0 o 1)
	call lee_demo		;428d   ; el mando de la demostracion
	call pinta_ronda		;4290   ; El numero de ronda (0xC81B) abajo a la derecha (0x1ADA)
	call tecla_stop		;4293   ; STOP (fila 7, bit 4) mata al jugador: rendirse en una sala sin salida
	call choques		;4296   ; El jugador contra enemigos, medusas, dragones, el rayo, los fuegos y los premios
	call pinta_premio		;4299   ; Pinta el premio de la ronda (0xD25E) en el hueco de la VRAM y en el mapa
	call reloj_tipo_b		;429c   ; TYPE B y salas BONUS: el tiempo que queda; a cero, fin
	ld a,(0d210h)		;429f   ; murio
	and a			;42a2
	jp nz,muere		;42a3   ; -> El jugador muere: musica 7, parpadea, da vueltas (0x6120) y pierde una vida; luego el...
	ld a,(0d211h)		;42a6   ; una medusa le ve
	and a			;42a9
	jp nz,mirada_medusa		;42aa   ; -> El jugador queda en la linea de una medusa: musica 4 y el rayo vuela hacia el (0xD0CA)...
	call coge_premio		;42ad   ; Si el jugador esta en el premio: puntos, y si era el ultimo cofre, ronda superada
	ld a,(0d25bh)		;42b0   ; ronda superada
	and a			;42b3
	jp nz,ronda_superada		;42b4   ; -> Musica, el jugador parpadea al salir, y la ronda siguiente (o la sala BONUS)
	ld a,(0d262h)		;42b7   ; fin de la demostracion
	and a			;42ba
	jp nz,muere		;42bb   ; -> El jugador muere: musica 7, parpadea, da vueltas (0x6120) y pierde una vida; luego el...
	call parpadea_jugador		;42be   ; Con dos jugadores, el rotulo 1UP o 2UP del que juega parpadea
	call parpadeo_marcas		;42c1   ; Las tres marcas de 0xD238 parpadean en la fila de abajo
	call pinta_disparos		;42c4   ; Pinta el numero de disparos (0xD0D0) junto al huevo del marcador
	call despiertan_dragones		;42c7   ; Al coger el ultimo corazon, los dragones despiertan: su pieza cambia (0xB0, 0xB4, 0xB2...
	call rodadores_ven		;42ca   ; Los bichos rojos que ruedan (pieza 0x90, 0xD0A2, 8 bytes) que tienen al jugador en su...
	call relojes_enemigos		;42cd   ; Los relojes de los cinco grupos de enemigos (0xD025, 0xD044, 0xD063, 0xD0A1 y 0xD083)
	call boton_jugador		;42d0   ; Con el boton, el disparo (si el jugador no esta entre casillas)
	call usa_poder		;42d3   ; Con el boton y un poder guardado (0xD22E): puente sobre el agua (0xD231), girar la flecha...
	call mueve_disparo		;42d6   ; El disparo avanza y mira con que choca
	call mueve_jugador		;42d9   ; El jugador: segun el mando, anda, empuja o coge el corazon de la casilla
	call bloque_empujado		;42dc   ; El bloque verde empujado (0xD1EA, 2 pasos): va como sprite y al acabar se pinta (pieza...
	call huevo_empujado		;42df   ; El huevo empujado (0xD1EB, 2 pasos): busca de que enemigo es y lo mueve con el
	call mueve_huevo		;42e2   ; El huevo empujado o rodando (0xD220): avanza, choca o se para
	call serpientes_miran		;42e5   ; Las serpientes verdes (pieza 0x80, 0xD026) se pintan mirando a su sentido; a veces (R)...
	call calaveras_despiertan		;42e8   ; Tras coger los corazones, cuenta atras (0xD1F9) parpadeando y despiertan
	call calaveras_andan		;42eb   ; Cuando despiertan (0xD1F8), las calaveras (pieza 0xB8) de 0xD045 buscan hacia el jugador
	call rodadores_ruedan		;42ee   ; Los rodadores en marcha avanzan; si chocan, se paran
	call rodadores_andan		;42f1   ; Los rodadores quietos buscan hacia el jugador (0x5888) el primer sentido libre
	call dragones_miran		;42f4   ; Los dragones (0xD064) miran si el jugador esta en su fila o columna, y escupen fuego
	call mueve_fuegos		;42f7   ; Los fuegos de los dragones (0xD0D7, 6 bytes cada uno) avanzan; al chocar se apagan
	call ojos_vigilan		;42fa   ; Las medusas ponen la cara 0xC8 cuando el jugador esta en su fila o su columna (a menos de...
	call parpadea_rotulo		;42fd   ; Copia los colores del rotulo (0xD23B) a la fila de abajo de los tres tercios y los alterna
	ld a,001h		;4300   ; segunda media vuelta
	ld (0d22ah),a		;4302   ; 0xD22A: la media vuelta (0 o 1)
	call espera_media_vuelta		;4305   ; Sprites, mando, grabacion y espera hasta 6 interrupciones (0xD219)
	xor a			;4308
	ld (0d008h),a		;4309   ; 0xD008: la direccion del mando
	call choques_fuegos		;430c   ; Los fuegos tocan al jugador
	ld a,(0d210h)		;430f   ; murio en la segunda media vuelta
	and a			;4312
	jp nz,muere		;4313   ; -> El jugador muere: musica 7, parpadea, da vueltas (0x6120) y pierde una vida; luego el...
	call mueve_disparo		;4316   ; El disparo avanza y mira con que choca
	call bloque_empujado		;4319   ; El bloque verde empujado (0xD1EA, 2 pasos): va como sprite y al acabar se pinta (pieza...
	call huevo_empujado		;431c   ; El huevo empujado (0xD1EB, 2 pasos): busca de que enemigo es y lo mueve con el
	call mueve_huevo		;431f   ; El huevo empujado o rodando (0xD220): avanza, choca o se para
	call jugador_entre_casillas		;4322   ; Si el jugador quedo a mitad de casilla, sigue andando (0xD25D)
	call serpientes_miran		;4325   ; Las serpientes verdes (pieza 0x80, 0xD026) se pintan mirando a su sentido; a veces (R)...
	call calaveras_despiertan		;4328   ; Tras coger los corazones, cuenta atras (0xD1F9) parpadeando y despiertan
	call calaveras_pintan		;432b   ; Sprites 2-10 libres y las piezas de las calaveras con su dibujo (0xD1FB)
	call rodadores_ruedan		;432e   ; Los rodadores en marcha avanzan; si chocan, se paran
	call rodadores_sprites		;4331   ; Los sprites de los rodadores que estan a mitad de casilla
	call mueve_fuegos		;4334   ; Los fuegos de los dragones (0xD0D7, 6 bytes cada uno) avanzan; al chocar se apagan
	call ojos_vigilan		;4337   ; Las medusas ponen la cara 0xC8 cuando el jugador esta en su fila o su columna (a menos de...
	call parpadea_rotulo		;433a   ; Copia los colores del rotulo (0xD23B) a la fila de abajo de los tres tercios y los alterna
	call calaveras_piezas		;433d   ; Las calaveras quietas en el mapa con su dibujo; alterna 0xB8/0xBE
	ld a,(0d25ch)		;4340   ; la primera vez que el jugador anda empieza la musica (sonido 1)
	and a			;4343
	jr nz,L_4356		;4344
	ld a,(0d25dh)		;4346   ; 0xD25D: sigue andando
	and a			;4349
	jr z,L_4356		;434a
	ld a,001h		;434c
	ld (0d25ch),a		;434e   ; 0xD25C: el jugador ya se movio (suena la musica, corre el tiempo)
	ld a,001h		;4351   ; la musica de la ronda
	call toca		;4353   ; Toca el sonido A guardando los registros
L_4356:
	call espera_media_vuelta		;4356   ; Sprites, mando, grabacion y espera hasta 6 interrupciones (0xD219)
	jp bucle_de_juego		;4359   ; -> El bucle de la ronda: dos medias vueltas, cada una espera a 6 interrupciones (0x43C5)
lee_iy_hl:		; HL = la palabra de (IY)
	ld l,(iy+000h)		;435c
	ld h,(iy+001h)		;435f
	ret			;4362
lee_iy_pos:		; 0xD011 = la palabra de (IY): la posicion de trabajo
	call lee_iy_hl		;4363   ; HL = la palabra de (IY)
	ld (0d011h),hl		;4366   ; 0xD011: la posicion de trabajo (fila)
	ret			;4369
pon_pos_iy:		; (IY) = 0xD011
	ld hl,(0d011h)		;436a   ; 0xD011: la posicion de trabajo (fila)
pon_iy_hl:		; (IY) = HL
	ld (iy+000h),l		;436d
	ld (iy+001h),h		;4370
	ret			;4373
lee_iy_de:		; DE = la palabra de (IY)
	ld e,(iy+000h)		;4374
	ld d,(iy+001h)		;4377
	ret			;437a
pon_iy_de:		; (IY) = DE
	ld (iy+000h),e		;437b
	ld (iy+001h),d		;437e
	ret			;4381
iy_mas_8:		; IY += 8
	call iy_mas_2		;4382   ; IY += 2
iy_mas_6:		; IY += 6
	call iy_mas_2		;4385   ; IY += 2
iy_mas_4:		; IY += 4
	inc iy		;4388
iy_mas_3:		; IY += 3
	inc iy		;438a
iy_mas_2:		; IY += 2
	inc iy		;438c
	inc iy		;438e
	ret			;4390
sentido_iy:		; 0xD013 = (IY+2): el sentido del personaje
	ld a,(iy+002h)		;4391
	ld (0d013h),a		;4394   ; 0xD013: el sentido de trabajo
	ret			;4397
pos_jugador:		; 0xD011 = la posicion del jugador (0xD018) y 0xD013 = su sentido (0xD01A)
	ld a,(0d01ah)		;4398   ; 0xD01A: el jugador: sentido
	ld (0d013h),a		;439b   ; 0xD013: el sentido de trabajo
jugador_a_trabajo:		; 0xD011 = la posicion del jugador (0xD018)
	ld hl,(0d018h)		;439e   ; 0xD018: el jugador: fila
	ld (0d011h),hl		;43a1   ; 0xD011: la posicion de trabajo (fila)
	ret			;43a4
tablas_enemigos:		; IY = 0xD137, IX = 0xD113
	ld iy,0d137h		;43a5
	ld ix,0d113h		;43a9   ; 0xD113: estados de las serpientes
	ret			;43ad
casillas_alrededor:		; DE y HL = las 4 casillas de 0xD200 (lo que hay alrededor)
	ld de,(0d200h)		;43ae   ; 0xD200: las 4 piezas de la casilla
	ld hl,(0d202h)		;43b2
	ret			;43b5
punteros_actor:		; IX e IY del actor que se mueve (0xD221, 0xD223)
	ld ix,(0d221h)		;43b6   ; 0xD221: el actor: IX
	ld iy,(0d223h)		;43ba   ; 0xD223: el actor: IY
	ret			;43be
descomprime_c000:		; Descomprime los datos de HL en 0xC000
	ld de,0c000h		;43bf   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	jp descomprime_patrones		;43c2   ; -> Descompresor de patrones: (C mascara, B marca); repeticiones y copias de un caracter ya...
espera_media_vuelta:		; Sprites, mando, grabacion y espera hasta 6 interrupciones (0xD219)
	call colores_agua		;43c5   ; El color de las piezas de agua (0x2008, 0x2808, 0x3008) rota con 0xD21C-0xD21F
	call sale_del_huevo		;43c8   ; Cada 4 cuadros, el enemigo encerrado en el huevo (estado 4) se escapa si puede
	call lee_palanca		;43cb   ; La direccion, leida dos veces; solo las cuatro rectas (impares) a 0xD008
	call lee_boton		;43ce   ; El boton, leido dos veces; al pulsarlo (flanco) 0xD007 = 1 si no hay disparo en vuelo
	call anima_jugador		;43d1   ; Cada media vuelta, el dibujo del jugador
	ld a,(0d002h)		;43d4   ; hubo interrupcion: alterna la tabla de sprites
	and a			;43d7
	jr z,L_43E1		;43d8
	call alterna_sprites		;43da   ; En juego, alterna la tabla de atributos de sprites (R#5: 0x1B00 / 0x1B80) cada cuadro...
	xor a			;43dd
	ld (0d002h),a		;43de   ; 0xD002: el cuadro marcado por la interrupcion
L_43E1:
	ld hl,0d219h		;43e1   ; 0xD219: el reloj de cuadros
	ld a,(hl)			;43e4
	cp 006h		;43e5
	jr c,espera_media_vuelta		;43e7   ; -> Sprites, mando, grabacion y espera hasta 6 interrupciones (0xD219)
	ld (hl),000h		;43e9
	call pinta_marcador		;43eb   ; El record, los puntos de los dos jugadores y las vidas
	ld a,(0d007h)		;43ee   ; 0xD007: el boton pulsado
	ld (0d2d0h),a		;43f1   ; 0xD2D0: el boton para grabar
	ret			;43f4
dibuja_jugador:		; Prepara y dibuja al jugador
	call xy_jugador		;43f5   ; 0xD009 = la posicion de pantalla del jugador
sprite_jugador:		; El sprite 0x1B en 0xD01B
	ld hl,0d01bh		;43f8   ; 0xD01B: el sprite del jugador (dibujo y color)
	ld a,01bh		;43fb
	jp sprite_doble		;43fd   ; -> Un personaje de 2 sprites (dibujo y dibujo+4) con los datos de HL en el sprite A y A+1
sprite_de_iy:		; El sprite 0x1D para la posicion de (IY)
	push iy		;4400
	pop hl			;4402
sprite_1d_en_hl:		; El sprite 0x1D en la posicion de (HL); su Y queda en 0xD22B
	call xy_de_hl		;4403   ; A = Y, guardada en 0xD22B
	ld hl,0d22bh		;4406
	ld (hl),a			;4409
	ld a,01dh		;440a
	jp pon_sprite		;440c   ; -> El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
xy_de_iy:		; HL = la posicion de pantalla de (IY), apuntando a la X
	push iy		;440f
	pop hl			;4411
xy_y_salta_3:		; 0xD009 = la posicion de pantalla de (HL), y HL + 3
	call xy_de_hl		;4412   ; 0xD009-0xD00A = la Y y la X del sprite para la posicion de (HL): Y = fila*4-1, X =...
	inc hl			;4415
	inc hl			;4416
	inc hl			;4417
	ret			;4418
aleatorio:		; Un numero al azar en A (0xD5F6, con rld)
	push hl			;4419
	ld hl,0d5f6h		;441a   ; 0xD5F6: la semilla del azar
	ld a,(hl)			;441d
	inc hl			;441e
	rrca			;441f   ; mezcla los dos bytes de la semilla con rotaciones y XOR
	xor (hl)			;4420
	rrca			;4421
	xor (hl)			;4422
	rrca			;4423
	inc a			;4424
	rld		;4425   ; RLD: el nibble bajo de A entra en (HL) y sale el alto
	ld (0d5f6h),a		;4427   ; 0xD5F6: la semilla del azar
	pop hl			;442a
	ret			;442b
lee_demo:		; En la demostracion, saca del buffer grabado la direccion (0xD008) y el boton (0xD007)
	ld a,(0c819h)		;442c   ; 0xC819: la demostracion
	and a			;442f
	ret z			;4430
	ld hl,(0d2d2h)		;4431   ; 0xD2D2: la demostracion: puntero
	ld a,(0d2cfh)		;4434   ; 0xD2CF: la demostracion: la entrada en curso
	and a			;4437
	jr nz,L_4442		;4438   ; la entrada a medias: sigue con ella
	ld a,(hl)			;443a   ; la entrada siguiente del buffer
	ld (0d2cfh),a		;443b   ; 0xD2CF: la demostracion: la entrada en curso
	inc hl			;443e
	ld (0d2d2h),hl		;443f   ; 0xD2D2: la demostracion: puntero
L_4442:
	xor a			;4442
	ld (0d008h),a		;4443   ; 0xD008: la direccion del mando
	ld (0d007h),a		;4446   ; 0xD007: el boton pulsado
	ld a,(0d2cfh)		;4449   ; 0x40: fin de la demostracion
	ld c,a			;444c
	cp 040h		;444d
	jr nz,L_4457		;444f
	ld a,001h		;4451
	ld (0d262h),a		;4453   ; 0xD262: fin de la demostracion
	ret			;4456
L_4457:
	and 080h		;4457   ; bit 7: boton
	jr z,L_4460		;4459
	ld a,001h		;445b
	ld (0d007h),a		;445d   ; 0xD007: el boton pulsado
L_4460:
	ld a,c			;4460   ; bits 4-6: la direccion
	and 070h		;4461
	rrca			;4463
	rrca			;4464
	rrca			;4465
	rrca			;4466
	ld (0d008h),a		;4467   ; 0xD008: la direccion del mando
	ld a,c			;446a   ; bits 0-3: cuadros que quedan
	and 00fh		;446b
	dec a			;446d
	jr nz,L_4474		;446e
	ld (0d2cfh),a		;4470   ; acabada: 0 para leer otra
	ret			;4473
L_4474:
	ld b,a			;4474   ; una vuelta menos en la entrada
	ld a,c			;4475
	and 070h		;4476
	or b			;4478
	ld (0d2cfh),a		;4479   ; 0xD2CF: la demostracion: la entrada en curso
	ret			;447c
graba_demo:		; Jugando, apunta en el buffer la direccion y el boton; si no cambian, suma cuadros (hasta 15)
	ld a,(0c819h)		;447d   ; en la demostracion o con el tiempo agotado no se graba
	and a			;4480
	ret nz			;4481
	ld a,(0d260h)		;4482   ; 0xD260: el tiempo agotado
	and a			;4485
	ret nz			;4486
	ld hl,(0d2d2h)		;4487   ; 0xD2D2: la demostracion: puntero
	ld de,00000h		;448a
	ld a,(0d2d0h)		;448d   ; el boton en el bit 7
	and a			;4490
	jr z,L_4495		;4491
	ld e,080h		;4493
L_4495:
	ld a,(0d008h)		;4495   ; la direccion en los bits 4-6
	add a,a			;4498
	add a,a			;4499
	add a,a			;449a
	add a,a			;449b
	ld d,a			;449c
	ld a,(0d2d1h)		;449d   ; 0xD2D1: grabando
	and a			;44a0
	jr nz,L_44AE		;44a1   ; grabando ya: seguir la entrada
	or d			;44a3   ; la primera: solo si hay algo pulsado
	or e			;44a4
	ret z			;44a5
	inc a			;44a6
	ld (hl),a			;44a7
	ld a,001h		;44a8
	ld (0d2d1h),a		;44aa   ; 0xD2D1: grabando
	ret			;44ad
L_44AE:
	ld a,e			;44ae   ; con boton: una entrada nueva
	and a			;44af
	jr z,L_44BA		;44b0
	inc hl			;44b2
	or d			;44b3
	inc a			;44b4
	ld (hl),a			;44b5
	ld (0d2d2h),hl		;44b6   ; 0xD2D2: la demostracion: puntero
	ret			;44b9
L_44BA:
	ld a,(hl)			;44ba   ; la misma direccion: una vuelta mas en la cuenta
	and 070h		;44bb
	cp d			;44bd
	jr z,L_44C7		;44be
L_44C0:
	inc hl			;44c0   ; otra direccion: entrada nueva con cuenta 1
	inc d			;44c1
	ld (hl),d			;44c2
	ld (0d2d2h),hl		;44c3   ; 0xD2D2: la demostracion: puntero
	ret			;44c6
L_44C7:
	ld a,(hl)			;44c7   ; la cuenta llena (15): entrada nueva
	ld c,a			;44c8   ; la cuenta (bits 0-3) de la entrada
	and 00fh		;44c9
	cp 00fh		;44cb
	jr z,L_44C0		;44cd
	inc a			;44cf   ; una vuelta mas, con la direccion (bits 4-6) igual
	ld b,a			;44d0
	ld a,c			;44d1
	and 0f0h		;44d2
	or b			;44d4
	ld (hl),a			;44d5   ; en la entrada
	ret			;44d6
llena_salto:		; B bytes de A desde HL, de C en C
	ld d,000h		;44d7   ; B veces A, cada C bytes
	ld e,c			;44d9
L_44DA:
	ld (hl),a			;44da
	add hl,de			;44db
	djnz L_44DA		;44dc
	ret			;44de
vida_extra:		; Una vida mas al jugador que juega (BCD, hasta 20); no en la demostracion
	ld a,(0c819h)		;44df   ; 0xC819: la demostracion
	and a			;44e2
	ret nz			;44e3
	call vidas_jugador		;44e4   ; HL = las vidas del jugador que juega (0xC811 o 0xC812)
	ld a,(hl)			;44e7
	add a,001h		;44e8   ; una vida mas en BCD, hasta 20
	daa			;44ea
	cp 021h		;44eb
	ret z			;44ed
	ld (hl),a			;44ee
	ret			;44ef
reloj_tipo_b:		; TYPE B y salas BONUS: el tiempo que queda; a cero, fin
	ld a,(0c81ch)		;44f0   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;44f3
	jr nz,L_44FC		;44f4   ; sala BONUS: el reloj corre siempre que el jugador se haya movido
	ld a,(0c81ah)		;44f6   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;44f9
	jr z,cuenta_tiempo		;44fa   ; -> Resta un paso del tiempo cada 5 vueltas; a cero, se acaba (0xD260)
L_44FC:
	ld a,(0d25ch)		;44fc   ; sin moverse, nada
	and a			;44ff
	ret z			;4500
	ld hl,01ab9h		;4501   ; "TIME" junto al reloj
	ld de,06a62h		;4504
	call escribe_texto		;4507   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	call cuenta_tiempo		;450a   ; Resta un paso del tiempo cada 5 vueltas; a cero, se acaba (0xD260)
	jr nz,L_4526		;450d   ; quedan pasos de tiempo
	ld a,(0c81ch)		;450f   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;4512
	jr z,L_4521		;4513   ; tiempo acabado en una ronda: muere
	ld a,(0d1f6h)		;4515   ; en la sala BONUS espera a que no vuele nada
	and a			;4518
	jr nz,L_4526		;4519
	ld a,(0d0cfh)		;451b   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
	and a			;451e
	jr nz,L_4526		;451f
L_4521:
	ld a,001h		;4521
	ld (0d210h),a		;4523   ; 0xD210: el jugador muere
L_4526:
	ld hl,01adah		;4526   ; 0x1ADA: pantalla, fila 22 columna 26
	ld a,(0c81dh)		;4529   ; 0xC81D: el tiempo (TYPE B)
	jp pinta_numero		;452c   ; -> A en decimal de tres cifras en la VRAM HL, sin ceros delante
cuenta_tiempo:		; Resta un paso del tiempo cada 5 vueltas; a cero, se acaba (0xD260)
	ld a,(0d25ch)		;452f   ; 0xD25C: el jugador ya se movio (suena la musica, corre el tiempo)
	and a			;4532
	ld a,001h		;4533   ; sin moverse: no corre
	jr z,L_453A		;4535
	ld a,(0d260h)		;4537   ; 0xD260: el tiempo agotado
L_453A:
	and a			;453a
	jr nz,L_454F		;453b
	ld hl,0d25fh		;453d   ; un paso de tiempo cada 5 llamadas
	dec (hl)			;4540
	ret nz			;4541
	ld (hl),005h		;4542
	ld hl,0c81dh		;4544   ; 0xC81D: el tiempo (TYPE B)
	dec (hl)			;4547
	ret nz			;4548
	ld a,001h		;4549
	ld (0d260h),a		;454b   ; 0xD260: el tiempo agotado
	ret			;454e
L_454F:
	xor a			;454f   ; NC/Z: no se acabo
	ret			;4550
pinta_premio:		; Pinta el premio de la ronda (0xD25E) en el hueco de la VRAM y en el mapa
	ld a,(0c81ch)		;4551   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;4554
	ret nz			;4555
	ld a,(0c81ah)		;4556   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;4559
	ret z			;455a   ; solo en el TYPE B
	ld a,(0d25eh)		;455b   ; 0xD25E: el premio de la ronda
	and a			;455e
	ret z			;455f
	dec a			;4560   ; el premio n-1: 32 bytes de patrones en 0xC000 + 32n
	ld h,000h		;4561
	ld l,a			;4563
	add hl,hl			;4564
	add hl,hl			;4565
	add hl,hl			;4566
	add hl,hl			;4567
	add hl,hl			;4568
	ld de,0c000h		;4569   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	add hl,de			;456c
	ld de,006c0h		;456d   ; a los caracteres 0xD8-0xDB de los tres tercios
	ld bc,00020h		;4570   ; 32 bytes en cada tercio
	call ldirvm_tercio		;4573   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm_tercio		;4576   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm		;4579   ; LDIRVM guardando los registros
	ld de,00400h		;457c   ; sus colores, 0x400 despues
	add hl,de			;457f
	ld de,026c0h		;4580   ; a los colores de los caracteres 0xD8-0xDB
	ld bc,00020h		;4583
	call ldirvm_tercio		;4586   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm_tercio		;4589   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm		;458c   ; LDIRVM guardando los registros
	ld c,0d8h		;458f   ; los caracteres del premio: 0xD8, o 0xDC si es el 10 y el cofre esta abierto
	ld a,(0d25eh)		;4591   ; 0xD25E: el premio de la ronda
	cp 00ah		;4594   ; el premio 10 con el cofre abierto usa los caracteres 0xDC-0xDF
	jr nz,L_45A0		;4596
	ld a,(0d1f3h)		;4598   ; 0xD1F3: el cofre abierto
	and a			;459b
	jr z,L_45A0		;459c
	ld c,0dch		;459e
L_45A0:
	ld hl,(0d1c7h)		;45a0   ; 0xD1C7: el sitio del cofre
	call piezas_casilla		;45a3   ; Las 4 piezas de la casilla HL en 0xD200 (capa de 0xC81E)
	call quita_premio_viejo		;45a6   ; Quita del rededor (0xD200) las piezas 0xD8-0xDF del premio
	ld h,c			;45a9   ; las 4 piezas: C, C+1, C+2, C+3
	inc c			;45aa
	ld l,c			;45ab
	inc c			;45ac
	ld d,c			;45ad
	inc c			;45ae
	ld e,c			;45af
	ld (0d204h),hl		;45b0   ; 0xD204: las 4 piezas de fondo de la casilla
	ld (0d206h),de		;45b3
	ld hl,(0d1c7h)		;45b7   ; 0xD1C7: el sitio del cofre
	jp pinta_casilla_mezcla		;45ba   ; -> Pinta la casilla con las piezas de 0xD200 y, donde esten a 0, las del fondo (0xD204)
quita_premio_viejo:		; Quita del rededor (0xD200) las piezas 0xD8-0xDF del premio
	ld hl,0d200h		;45bd   ; 0xD200: las 4 piezas de la casilla
	ld b,004h		;45c0
L_45C2:
	ld a,(hl)			;45c2
	and 0fch		;45c3   ; las piezas 0xD8-0xDB y 0xDC fuera
	cp 0d8h		;45c5
	jr z,L_45CE		;45c7
	ld a,(hl)			;45c9
	cp 0dch		;45ca
	jr nz,L_45D0		;45cc
L_45CE:
	xor a			;45ce
	ld (hl),a			;45cf
L_45D0:
	inc hl			;45d0
	djnz L_45C2		;45d1
	ret			;45d3
siembra_huevos:		; TYPE B: 4 sitios al azar con la pieza 0x2C, y la quita del mapa (0xCB1E)
	ld a,(0c81ah)		;45d4   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;45d7
	ret z			;45d8
	ld ix,0d1deh		;45d9   ; 0xD1DE: los 4 huevos del TYPE B
	ld a,001h		;45dd
	ld (0d1ffh),a		;45df   ; 0xD1FF: pintar solo en el mapa
	ld b,004h		;45e2   ; 4 huevos
L_45E4:
	push bc			;45e4
	push ix		;45e5
	call sitio_libre		;45e7   ; Un sitio al azar con las 4 casillas libres, que no sea el jugador ni el premio
	ld (ix+000h),l		;45ea
	ld (ix+001h),h		;45ed
	ld a,02ch		;45f0   ; la pieza 0x2C: el huevo del premio
	call pinta_casilla		;45f2   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	pop ix		;45f5
	pop bc			;45f7
	inc ix		;45f8
	inc ix		;45fa
	djnz L_45E4		;45fc
	xor a			;45fe
	ld (0d1ffh),a		;45ff   ; 0xD1FF: pintar solo en el mapa
	ld hl,0cb1eh		;4602   ; y quitar los 0x2C de la capa de fondo (solo quedan en el mapa)
	ld bc,00300h		;4605
L_4608:
	ld a,(hl)			;4608
	and 0fch		;4609
	cp 02ch		;460b
	jr nz,L_4611		;460d
	ld (hl),000h		;460f
L_4611:
	inc hl			;4611   ; los 768 bytes de la capa de fondo
	dec bc			;4612
	ld a,b			;4613
	or c			;4614
	jr nz,L_4608		;4615
	ret			;4617
sitio_libre:		; Un sitio al azar con las 4 casillas libres, que no sea el jugador ni el premio
	call sitio_al_azar		;4618   ; Una casilla al azar (fila y columna 0-10) en 0xD011
	call piezas_fondo		;461b   ; Las 4 piezas del fondo (capa de 0xCB1E) de la casilla HL en 0xD204
	ld de,(0d204h)		;461e   ; 0xD204: las 4 piezas de fondo de la casilla
	ld hl,(0d206h)		;4622
	ld a,d			;4625   ; alguna pieza de fondo: otro sitio
	or e			;4626
	or h			;4627
	or l			;4628
	jr nz,sitio_libre		;4629   ; -> Un sitio al azar con las 4 casillas libres, que no sea el jugador ni el premio
	ld hl,0d200h		;462b   ; 0xD200: las 4 piezas de la casilla
	ld b,004h		;462e
L_4630:
	ld a,(hl)			;4630   ; ni sobre un huevo (0x70/0x71)
	and 0feh		;4631
	cp 070h		;4633
	jr z,sitio_libre		;4635   ; -> Un sitio al azar con las 4 casillas libres, que no sea el jugador ni el premio
	inc hl			;4637
	djnz L_4630		;4638
	ld hl,(0d011h)		;463a   ; ni en el sitio del jugador
	ex de,hl			;463d
	ld hl,(0d018h)		;463e   ; 0xD018: el jugador: fila
	and a			;4641
	sbc hl,de		;4642
	jr z,sitio_libre		;4644   ; -> Un sitio al azar con las 4 casillas libres, que no sea el jugador ni el premio
	ld hl,(0d1c7h)		;4646   ; ni en el del cofre
	and a			;4649
	sbc hl,de		;464a
	jr z,sitio_libre		;464c   ; -> Un sitio al azar con las 4 casillas libres, que no sea el jugador ni el premio
	ex de,hl			;464e
	ret			;464f
azar_0_10:		; Al azar de 0 a 10
	call aleatorio		;4650   ; Un numero al azar en A (0xD5F6, con rld)
	and 00fh		;4653
	cp 00bh		;4655   ; de 0 a 15; si pasa de 10, otra vez
	jr nc,azar_0_10		;4657   ; -> Al azar de 0 a 10
	ret			;4659
sitio_al_azar:		; Una casilla al azar (fila y columna 0-10) en 0xD011
	call azar_0_10		;465a   ; Al azar de 0 a 10
	add a,a			;465d   ; la columna en el nibble alto
	add a,a			;465e
	add a,a			;465f
	add a,a			;4660
	ld c,a			;4661
	call azar_0_10		;4662   ; Al azar de 0 a 10
	or c			;4665   ; y la fila en el bajo
	call casilla_a_pos		;4666   ; De un byte de casilla (columna en el nibble alto, fila en el bajo) a la posicion: L =...
	ld (0d011h),hl		;4669   ; 0xD011: la posicion de trabajo (fila)
	ret			;466c
anima_jugador:		; Cada media vuelta, el dibujo del jugador
	ld a,(0d25ch)		;466d   ; antes de moverse, el jugador parpadea
	and a			;4670
	ret nz			;4671
	ld a,(0d219h)		;4672   ; 0xD219: el reloj de cuadros
	and 001h		;4675
	jr z,L_467C		;4677   ; cuadros impares: se ve; pares: fuera
	jp dibuja_jugador		;4679   ; -> Prepara y dibuja al jugador
L_467C:
	ld a,01bh		;467c
	jp quita_sprite_doble		;467e   ; -> Los sprites A y A+1 fuera
ronda_superada:		; Musica, el jugador parpadea al salir, y la ronda siguiente (o la sala BONUS)
	call inicia_sonido		;4681   ; Los dos canales de sonido parados
	ld a,006h		;4684   ; el sonido 6
	call toca		;4686   ; Toca el sonido A guardando los registros
L_4689:
	ld a,001h		;4689
	call quita_sprite		;468b   ; El sprite A fuera (Y = 0xD1)
	call rotulo_jugador_on		;468e   ; El rotulo del jugador que juega, encendido
	ld a,098h		;4691
	ld (0d01bh),a		;4693   ; 0xD01B: el sprite del jugador (dibujo y color)
	call xy_jugador		;4696   ; 0xD009 = la posicion de pantalla del jugador
	ld c,009h		;4699   ; 9 saltos
L_469B:
	push bc			;469b
	call sprite_jugador		;469c   ; El sprite 0x1B en 0xD01B
	pop bc			;469f
	dec c			;46a0
	jr z,L_46C0		;46a1
	ld a,(0d01bh)		;46a3   ; 0xD01B: el sprite del jugador (dibujo y color)
	xor 058h		;46a6   ; 0x98 <-> 0xC0: el dibujo alterna
	ld (0d01bh),a		;46a8   ; 0xD01B: el sprite del jugador (dibujo y color)
	cp 0c0h		;46ab   ; sube y baja 4 pixeles
	ld a,(0d009h)		;46ad   ; 0xD009: la Y del sprite
	jr nz,L_46B4		;46b0
	sub 008h		;46b2
L_46B4:
	add a,004h		;46b4
	ld (0d009h),a		;46b6   ; 0xD009: la Y del sprite
	ld b,010h		;46b9   ; 16 cuadros
	call espera_b		;46bb   ; Espera B cuadros
	jr L_469B		;46be
L_46C0:
	ld b,020h		;46c0   ; 32 cuadros
	call espera_b		;46c2   ; Espera B cuadros
	ld a,(0c81ch)		;46c5   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;46c8
	jr z,L_46F3		;46c9   ; ronda normal: la siguiente
	ld a,(0c81ah)		;46cb   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;46ce
	jr nz,L_46DC		;46cf   ; en el TYPE A, la clave (con los enemigos que quedan) y espera el boton
	ld a,(0d268h)		;46d1   ; 0xD268: los enemigos que quedan
	call muestra_clave		;46d4   ; Al pasar una sala BONUS: la clave de la ronda siguiente y un icono de la especial
L_46D7:
	call boton		;46d7   ; NZ si el boton del mando 0xD004 esta pulsado (GTTRIG)
	jr z,L_46D7		;46da
L_46DC:
	ld a,(0c80eh)		;46dc   ; 0xC80E: dos jugadores
	and a			;46df
	jr z,L_46ED		;46e0   ; un jugador: vuelve a la ronda
	ld hl,0c80fh		;46e2   ; 0xC80F: el jugador que juega
	ld a,(hl)			;46e5
	and a			;46e6
	jr z,L_4721		;46e7
	ld a,(0c810h)		;46e9   ; dos: el turno vuelve al que estaba
	ld (hl),a			;46ec
L_46ED:
	xor a			;46ed
	ld (0c81ch),a		;46ee   ; 0xC81C: la sala BONUS (0 = ronda normal)
	jr L_4721		;46f1
L_46F3:
	ld hl,0c81bh		;46f3   ; la ronda siguiente
	inc (hl)			;46f6
	ld a,(hl)			;46f7
	cp 06ah		;46f8   ; 0x6A: pasada la ultima, al titulo
	jp z,titulo		;46fa   ; -> El titulo y el menu (0xB2DA); con boton, la partida del TYPE elegido; sin el, la...
	ld a,(hl)			;46fd
	ld c,001h		;46fe   ; C = la sala BONUS que toca: 1 tras la 5, 2 tras la 10...
L_4700:
	and a			;4700
	jp m,L_4721		;4701   ; ronda que no es 5n+1: nada
	cp 006h		;4704
	jr z,L_470D		;4706
	inc c			;4708   ; C = (ronda - 1) / 5
	sub 005h		;4709
	jr L_4700		;470b
L_470D:
	ld a,c			;470d
	ld (0c81ch),a		;470e   ; 0xC81C: la sala BONUS (0 = ronda normal)
	ld hl,0c80fh		;4711   ; en la sala BONUS juega el jugador 0xC80E (el 2 si hay dos)
	ld a,(hl)			;4714
	ld (0c810h),a		;4715   ; 0xC810: el jugador de antes de la sala BONUS
	ld a,(0c80eh)		;4718   ; 0xC80E: dos jugadores
	ld (hl),a			;471b
	ld a,012h		;471c   ; la musica de la sala BONUS
	call toca		;471e   ; Toca el sonido A guardando los registros
L_4721:
	jp fin_de_vida		;4721   ; -> Tras morir: marcador, CTRL (fila 6 bit 1) corta la partida, cambia de jugador y monta la...
coge_premio:		; Si el jugador esta en el premio: puntos, y si era el ultimo cofre, ronda superada
	ld a,(0c81ch)		;4724   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;4727
	jp nz,L_47A7		;4728   ; sala BONUS: se pasa al acabar con los enemigos
	ld hl,(0d018h)		;472b   ; 0xD018: el jugador: fila
	ld de,(0d1c7h)		;472e   ; 0xD1C7: el sitio del cofre
	sbc hl,de		;4732   ; el jugador en el cofre?
	ret nz			;4734
	ld a,(0d25eh)		;4735   ; 0xD25E: el premio de la ronda
	and a			;4738
	jr z,L_4774		;4739   ; sin premio: mira si se abrio
	cp 00ah		;473b   ; el premio 10 con el cofre abierto: vida extra
	jr nz,L_4748		;473d
	ld a,(0d1f3h)		;473f   ; 0xD1F3: el cofre abierto
	and a			;4742
	jr z,L_4748		;4743
	call vida_extra		;4745   ; Una vida mas al jugador que juega (BCD, hasta 20); no en la demostracion
L_4748:
	ld a,(0d25eh)		;4748   ; 0xD25E: el premio de la ronda
	ld hl,(0d1c7h)		;474b   ; 0xD1C7: el sitio del cofre
	ld (0d011h),hl		;474e   ; 0xD011: la posicion de trabajo (fila)
	call borra_casilla		;4751   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	dec a			;4754   ; (premio - 1) * 16 puntos en BCD, mas 10
	add a,a			;4755
	add a,a			;4756
	add a,a			;4757
	add a,a			;4758
	ld h,000h		;4759
	ld l,a			;475b
	call suma_puntos		;475c   ; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
	ld hl,00010h		;475f
	call suma_puntos		;4762   ; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
	xor a			;4765
	ld (0d25eh),a		;4766   ; 0xD25E: el premio de la ronda
	ld a,(0d1f3h)		;4769   ; 0xD1F3: el cofre abierto
	and a			;476c
	jr nz,L_4774		;476d   ; cofre cerrado: el sonido del premio
	ld a,00dh		;476f   ; el sonido 13
	call toca		;4771   ; Toca el sonido A guardando los registros
L_4774:
	ld a,(0d1f3h)		;4774   ; con el cofre abierto en el cofre: ronda superada
	and a			;4777
	ret z			;4778
	ld a,001h		;4779
	ld (0d25bh),a		;477b   ; 0xD25B: la ronda superada
	ld a,(0c81ah)		;477e   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;4781
	jr nz,L_479E		;4782   ; TYPE B: 50 puntos
	call vidas_jugador		;4784   ; TYPE A: tantos puntos como vidas (x10) y una vida mas
	ld a,(hl)			;4787   ; las decenas de las vidas
	rrca			;4788
	rrca			;4789
	rrca			;478a
	rrca			;478b
	and 00fh		;478c
	ld d,a			;478e
	ld a,(hl)			;478f   ; y las unidades
	add a,a			;4790   ; x 16: las vidas en BCD como decenas de puntos
	add a,a			;4791
	add a,a			;4792
	add a,a			;4793
	ld e,a			;4794
	ex de,hl			;4795
	call suma_puntos		;4796   ; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
	call vida_extra		;4799   ; Una vida mas al jugador que juega (BCD, hasta 20); no en la demostracion
	jr L_47A4		;479c
L_479E:
	ld hl,00050h		;479e   ; TYPE B: 50 puntos
	call suma_puntos		;47a1   ; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
L_47A4:
	jp pinta_marcador		;47a4   ; -> El record, los puntos de los dos jugadores y las vidas
L_47A7:
	ld a,(0d268h)		;47a7   ; sin enemigos y sin disparo en vuelo: sala BONUS superada, 50 puntos y una vida
	and a			;47aa
	ret nz			;47ab
	ld a,(0d0cfh)		;47ac   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
	and a			;47af
	ret nz			;47b0
	ld hl,00050h		;47b1   ; sin enemigos: 50 puntos y una vida
	call suma_puntos		;47b4   ; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
	call pinta_marcador		;47b7   ; El record, los puntos de los dos jugadores y las vidas
	call vida_extra		;47ba   ; Una vida mas al jugador que juega (BCD, hasta 20); no en la demostracion
	ld a,001h		;47bd   ; y la ronda superada
	ld (0d25bh),a		;47bf   ; 0xD25B: la ronda superada
	ret			;47c2
parpadeo_marcas:		; Las tres marcas de 0xD238 parpadean en la fila de abajo
	ld hl,0d238h		;47c3   ; 0xD238: las marcas que parpadean
	ld iy,047fah		;47c6   ; la columna de cada marca
	ld b,003h		;47ca
L_47CC:
	push hl			;47cc
	push iy		;47cd
	ld c,02ch		;47cf   ; bit 1: la marca ya usada se ve fija
	ld a,(hl)			;47d1
	and 002h		;47d2
	jr nz,L_47E8		;47d4
	ld c,000h		;47d6   ; bit 0 apagado: no se ve
	ld a,(hl)			;47d8
	and 001h		;47d9
	jr z,L_47E8		;47db
	ld a,(hl)			;47dd   ; bit 3: la que toca se enciende y se apaga
	xor 008h		;47de
	ld (hl),a			;47e0
	ld a,(hl)			;47e1
	and 008h		;47e2
	jr z,L_47E8		;47e4
	ld c,02ch		;47e6   ; 0x2C: el dibujo de la marca
L_47E8:
	ld a,c			;47e8
	ld h,038h		;47e9   ; la marca en la fila 0x38, la columna de 0x47FA
	ld l,(iy+000h)		;47eb
	call pinta_casilla		;47ee   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	pop iy		;47f1
	pop hl			;47f3
	inc iy		;47f4   ; la marca siguiente
	inc hl			;47f6
	djnz L_47CC		;47f7
	ret			;47f9

; ----------------------------------------------------------------------
; DATOS columnas_marcas: La columna de cada marca en la fila 0x34
;   0x47fa..0x47fd  (3 bytes)
DATA_columnas_marcas:
	defb 01ah,01eh,022h	; 47fa

; ======================================================================
; CODIGO 0x47fd..0x4860  (99 bytes)
; ======================================================================


pinta_marcas:		; Pinta las marcas de 0xD235 con su numero (1-3)
	ld hl,0d235h		;47fd   ; 0xD235: las 3 marcas de la ronda
	ld de,0d238h		;4800   ; 0xD238: las marcas que parpadean
	ld b,003h		;4803
L_4805:
	ld a,(hl)			;4805   ; solo el tipo (bits 6-7) a la lista que parpadea
	and 0c0h		;4806
	ex de,hl			;4808   ; a la lista de 0xD238
	ld (hl),a			;4809
	ex de,hl			;480a
	inc hl			;480b   ; las 3 marcas
	inc de			;480c
	djnz L_4805		;480d
	ld hl,0d238h		;480f   ; 0xD238: las marcas que parpadean
	call tipo_marca		;4812   ; A = el dibujo de la marca (0x4860) segun los bits 6-7
	ret z			;4815
	ld hl,0341ah		;4816   ; la marca 1 en la casilla 0x341A y su numero
	call pinta_casilla		;4819   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ld hl,019d9h		;481c   ; 0x19D9: pantalla, fila 14 columna 25
	ld a,031h		;481f
	call pon_caracter		;4821   ; Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E)...
	ld hl,0d239h		;4824   ; la marca 2
	call tipo_marca		;4827   ; A = el dibujo de la marca (0x4860) segun los bits 6-7
	ret z			;482a
	ld hl,0341eh		;482b   ; la 2 en 0x341E
	call pinta_casilla		;482e   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ld hl,01a19h		;4831   ; 0x1A19: pantalla, fila 16 columna 25
	ld a,032h		;4834
	call pon_caracter		;4836   ; Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E)...
	ld hl,0d23ah		;4839   ; la marca 3
	call tipo_marca		;483c   ; A = el dibujo de la marca (0x4860) segun los bits 6-7
	ret z			;483f
	ld hl,03422h		;4840   ; la 3 en 0x3422
	call pinta_casilla		;4843   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ld hl,01a59h		;4846   ; 0x1A59: pantalla, fila 18 columna 25
	ld a,033h		;4849
	jp pon_caracter		;484b   ; -> Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E)...
tipo_marca:		; A = el dibujo de la marca (0x4860) segun los bits 6-7
	ld a,(hl)			;484e
	and a			;484f   ; 0: no hay marca
	ret z			;4850
	rlca			;4851   ; el tipo 1-3 en los bits 6-7
	rlca			;4852
	and 003h		;4853
	dec a			;4855
	ld hl,04860h		;4856   ; el dibujo de la tabla 0x4860
	ld d,000h		;4859
	ld e,a			;485b
	add hl,de			;485c
	ld a,(hl)			;485d
	and a			;485e
	ret			;485f

; ----------------------------------------------------------------------
; DATOS dibujos_marcas: El dibujo de cada marca: 0x04, 0x10, 0x74
;   0x4860..0x4863  (3 bytes)
DATA_dibujos_marcas:
	defb 004h,010h,074h	; 4860

; ======================================================================
; CODIGO 0x4863..0x506c  (2057 bytes)
; ======================================================================


parpadea_rotulo:		; Copia los colores del rotulo (0xD23B) a la fila de abajo de los tres tercios y los alterna
	ld de,0d23bh		;4863   ; 0xD23B: los colores del rotulo de abajo
	ld a,(0d234h)		;4866   ; sin marca que toque: los colores fijos de 0x41E6
	and a			;4869
	jr nz,L_486F		;486a
	ld de,041e6h		;486c
L_486F:
	ld hl,023c0h		;486f   ; las dos filas de abajo (0x23C0 y 0x23E0)
	call colores_tres_tercios		;4872   ; 32 colores de DE en la fila HL de los tres tercios
	ld hl,023e0h		;4875
	call colores_tres_tercios		;4878   ; 32 colores de DE en la fila HL de los tres tercios
	ld hl,0d23bh		;487b   ; el bit 7 de cada color cambia: parpadea
	ld b,020h		;487e
L_4880:
	ld a,(hl)			;4880   ; el bit 7 de los 32 colores
	xor 080h		;4881
	ld (hl),a			;4883
	inc hl			;4884
	djnz L_4880		;4885
	ret			;4887   ; la proxima vez, el otro color
colores_tres_tercios:		; 32 colores de DE en la fila HL de los tres tercios
	ld bc,00000h		;4888
	call colores_fila		;488b   ; 32 bytes de DE a la VRAM HL+BC
	ld bc,00800h		;488e
	call colores_fila		;4891   ; 32 bytes de DE a la VRAM HL+BC
	ld bc,01000h		;4894
colores_fila:		; 32 bytes de DE a la VRAM HL+BC
	push de			;4897
	push hl			;4898
	add hl,bc			;4899   ; HL + BC: el tercio
	ld b,020h		;489a
L_489C:
	ex de,hl			;489c
	ld a,(hl)			;489d
	ex de,hl			;489e
	call 0004dh		;489f   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;48a2
	inc de			;48a3
	djnz L_489C		;48a4
	pop hl			;48a6
	pop de			;48a7
	ret			;48a8
quita_marca:		; Quita la marca de tipo C de 0xD238 y su dibujo
	ld hl,0d238h		;48a9   ; 0xD238: las marcas que parpadean
	ld de,047fah		;48ac
	ld b,003h		;48af
L_48B1:
	ld a,(hl)			;48b1
	and 0c0h		;48b2   ; la marca del tipo C
	cp c			;48b4
	jr z,L_48BC		;48b5
	inc hl			;48b7
	inc de			;48b8
	djnz L_48B1		;48b9
	ret			;48bb
L_48BC:
	xor a			;48bc   ; fuera de la lista y su casilla en blanco (A = 0)
	ld (hl),a			;48bd
	ex de,hl			;48be
	ld e,(hl)			;48bf
	ld d,034h		;48c0
	ex de,hl			;48c2
	jp pinta_casilla		;48c3   ; -> Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
usa_poder:		; Con el boton y un poder guardado (0xD22E): puente sobre el agua (0xD231), girar la flecha (0xD232) o un bloque verde en el sitio libre (0xD233)
	ld a,(0d230h)		;48c6
	and a			;48c9   ; se esta girando una flecha
	jr z,L_48E3		;48ca
	ld a,(0d22fh)		;48cc
	and a			;48cf
	jr nz,L_48E3		;48d0   ; acabado el giro: se gasta el poder
	xor a			;48d2
	ld (0d230h),a		;48d3
	ld hl,0d22eh		;48d6   ; 0xD22E: los poderes guardados
	dec (hl)			;48d9
	ld hl,0d232h		;48da   ; 0xD232: los giros de flecha
	dec (hl)			;48dd
	ld c,080h		;48de
	call quita_marca		;48e0   ; Quita la marca de tipo C de 0xD238 y su dibujo
L_48E3:
	call boton_pulsado		;48e3   ; 0xD007 a 0xD25D y lo borra: NZ si se pulso
	ret z			;48e6
	ld hl,0d018h		;48e7   ; a mitad de casilla no
	call entre_casillas		;48ea   ; NC si la posicion de HL esta en una casilla entera; si no, A = el sentido guardado
	ret c			;48ed
	ld a,(0d22eh)		;48ee   ; 0xD22E: los poderes guardados
	and a			;48f1
	ret z			;48f2
	call pos_jugador		;48f3   ; la casilla de delante del jugador
	call avanza_dos		;48f6   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	ld hl,(0d011h)		;48f9   ; 0xD011: la posicion de trabajo (fila)
	call piezas_fondo		;48fc   ; Las 4 piezas del fondo (capa de 0xCB1E) de la casilla HL en 0xD204
	call casillas_alrededor		;48ff   ; DE y HL = las 4 casillas de 0xD200 (lo que hay alrededor)
	ld a,05ch		;4902   ; 4 piezas de agua (0x5C) delante: puente
	cp d			;4904
	jr nz,L_4910		;4905
	cp e			;4907
	jr nz,L_4910		;4908
	cp h			;490a
	jr nz,L_4910		;490b
	cp l			;490d
	jr z,L_4941		;490e
L_4910:
	ld de,(0d204h)		;4910   ; una flecha (0x10-0x1C) delante: girarla
	ld a,d			;4914
	and 0f3h		;4915
	cp 010h		;4917
	jr z,L_497B		;4919
	call casillas_alrededor		;491b   ; delante libre: un bloque; si no, dispara
	ld a,d			;491e   ; las 4 casillas de alrededor tienen que estar vacias
	or e			;491f
	or h			;4920
	or l			;4921
	jp nz,dispara		;4922   ; -> Si hay disparos (0xD0D0), sale el disparo desde el jugador
	ld a,(0d233h)		;4925   ; 0xD233: los bloques
	and a			;4928
	jp z,dispara		;4929   ; -> Si hay disparos (0xD0D0), sale el disparo desde el jugador
	ld hl,(0d011h)		;492c   ; un bloque verde (0x74) en la casilla de delante
	ld a,074h		;492f
	call pinta_casilla		;4931   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ld hl,0d22eh		;4934   ; un poder menos
	dec (hl)			;4937
	ld hl,0d233h		;4938   ; 0xD233: los bloques
	dec (hl)			;493b
	ld c,0c0h		;493c   ; y la marca del bloque (tipo 0xC0) se quita
	jp quita_marca		;493e   ; -> Quita la marca de tipo C de 0xD238 y su dibujo
L_4941:
	ld a,(0d231h)		;4941   ; 0xD231: los puentes
	and a			;4944
	jp z,dispara		;4945   ; -> Si hay disparos (0xD0D0), sale el disparo desde el jugador
	ld hl,(0d011h)		;4948   ; 0xD011: la posicion de trabajo (fila)
	ld c,004h		;494b   ; el puente 0x04 (o 0x06 de lado si el sentido es horizontal)
	ld a,(0d013h)		;494d   ; 0xD013: el sentido de trabajo
	and 002h		;4950
	jr z,L_4956		;4952
	ld c,006h		;4954
L_4956:
	xor a			;4956   ; el agua se borra
	call pinta_casilla_d011		;4957   ; Pinta la pieza A en la casilla de 0xD011
	ld a,c			;495a
	call pinta_casilla		;495b   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	call casilla_mapa		;495e   ; y la corriente de esa casilla a 0
	xor a			;4961
	ld (iy+000h),a		;4962
	ld (iy+001h),a		;4965
	ld (iy+016h),a		;4968
	ld (iy+017h),a		;496b
	ld hl,0d22eh		;496e   ; 0xD22E: los poderes guardados
	dec (hl)			;4971
	ld hl,0d231h		;4972   ; 0xD231: los puentes
	dec (hl)			;4975
	ld c,040h		;4976
	jp quita_marca		;4978   ; -> Quita la marca de tipo C de 0xD238 y su dibujo
L_497B:
	ld a,(0d232h)		;497b   ; 0xD232: los giros de flecha
	and a			;497e
	ret z			;497f
	ld a,(0d230h)		;4980   ; el primer giro marca 0xD230 y 0xD22F
	and a			;4983
	jr nz,L_498E		;4984
	ld a,001h		;4986
	ld (0d230h),a		;4988
	ld (0d22fh),a		;498b
L_498E:
	ld a,d			;498e   ; el sentido de la flecha (bits 2-3)
	and 00ch		;498f
	rrca			;4991
	rrca			;4992
	ld c,a			;4993
	and 002h		;4994   ; girado 90 grados
	ld a,c			;4996
	jr z,L_499B		;4997
	xor 001h		;4999
L_499B:
	xor 002h		;499b
	add a,a			;499d   ; la flecha nueva: 0x10 + sentido * 4
	add a,a			;499e
	or 010h		;499f
	ld c,a			;49a1
	ld a,001h		;49a2   ; en el mapa y luego se pinta con el fondo
	ld (0d1ffh),a		;49a4   ; 0xD1FF: pintar solo en el mapa
	ld a,c			;49a7
	call pinta_casilla_d011		;49a8   ; Pinta la pieza A en la casilla de 0xD011
	xor a			;49ab
	ld (0d1ffh),a		;49ac   ; 0xD1FF: pintar solo en el mapa
	call piezas_fondo		;49af   ; Las 4 piezas del fondo (capa de 0xCB1E) de la casilla HL en 0xD204
	jp pinta_casilla_mezcla		;49b2   ; -> Pinta la casilla con las piezas de 0xD200 y, donde esten a 0, las del fondo (0xD204)
mira_rededor:		; Si las 4 casillas del rededor estan libres; si no, 0xD22D = 1
	ld hl,0d225h		;49b5   ; 0xD225: los 4 sentidos de la casilla
	ld b,004h		;49b8
L_49BA:
	ld a,(hl)			;49ba   ; alguna libre (0): sigue por ahi
	and a			;49bb
	jr z,L_49EF		;49bc
	inc hl			;49be
	djnz L_49BA		;49bf
	call quita_opuestos		;49c1   ; En la lista de 4 sentidos de 0xD225, borra las parejas opuestas y los repetidos
	call ordena_sentidos		;49c4   ; Ordena de menor a mayor los 4 sentidos de 0xD225
	ld iy,(0d223h)		;49c7   ; 0xD223: el actor: IY
	ld de,(0d227h)		;49cb
	ld a,(0d220h)		;49cf   ; el huevo en estado 2
	cp 002h		;49d2
	jr nz,L_49E4		;49d4
	call sentido_preferido		;49d6   ; El sentido que manda, D o E
	ld a,(iy+002h)		;49d9
	call gira_sentido		;49dc   ; El sentido de A girado
	cp d			;49df
	jr z,L_49EF		;49e0
	jr L_49E7		;49e2
L_49E4:
	call sentido_secundario		;49e4   ; El sentido de E si cruza con el de (IY+2); si no, el de D
L_49E7:
	ld a,d			;49e7   ; un sentido libre: el actor lo toma
	and a			;49e8
	jr z,L_49EF		;49e9
	ld (iy+002h),d		;49eb
	ret			;49ee
L_49EF:
	ld a,001h		;49ef   ; ninguno: rededor ocupado
	ld (0d22dh),a		;49f1   ; 0xD22D: el rededor ocupado
	xor a			;49f4
	ret			;49f5
gira_sentido:		; El sentido de A girado
	srl a		;49f6   ; (A / 2 + 2) mod 4 * 2 + 1: el sentido contrario (1<->5, 3<->7)
	add a,002h		;49f8
	and 003h		;49fa
	add a,a			;49fc
	or 001h		;49fd
	ret			;49ff
sentido_preferido:		; El sentido que manda, D o E
	ld a,e			;4a00
	and a			;4a01
	ld a,d			;4a02
	ret z			;4a03
	xor (iy+002h)		;4a04   ; si D cruza con el sentido de ahora, se queda D; si no, E
	and 002h		;4a07
	ret nz			;4a09
	ld d,e			;4a0a
	ret			;4a0b
sentido_secundario:		; El sentido de E si cruza con el de (IY+2); si no, el de D
	ld a,e			;4a0c
	and a			;4a0d
	ld a,d			;4a0e
	ret z			;4a0f
	xor (iy+002h)		;4a10   ; al reves: el que no cruza
	and 002h		;4a13
	ret z			;4a15
	ld d,e			;4a16
	ret			;4a17
quita_opuestos:		; En la lista de 4 sentidos de 0xD225, borra las parejas opuestas y los repetidos
	push af			;4a18
	push bc			;4a19
	push hl			;4a1a
	push de			;4a1b
	ld c,003h		;4a1c
	ld de,0d225h		;4a1e   ; 0xD225: los 4 sentidos de la casilla
L_4A21:
	ld l,e			;4a21
	ld h,d			;4a22
	inc hl			;4a23
	ld b,c			;4a24
L_4A25:
	ld a,(de)			;4a25   ; cada par de sentidos contrarios se borra
	and a			;4a26
	jr z,L_4A35		;4a27
	call gira_sentido		;4a29   ; El sentido de A girado
	cp (hl)			;4a2c
	jr nz,L_4A32		;4a2d
	xor a			;4a2f
	ld (de),a			;4a30
	ld (hl),a			;4a31
L_4A32:
	inc hl			;4a32
	djnz L_4A25		;4a33
L_4A35:
	inc de			;4a35
	dec c			;4a36
	jr nz,L_4A21		;4a37
	ld c,003h		;4a39
	ld de,0d225h		;4a3b   ; 0xD225: los 4 sentidos de la casilla
L_4A3E:
	ld l,e			;4a3e
	ld h,d			;4a3f
	inc hl			;4a40
	ld b,c			;4a41
L_4A42:
	ld a,(de)			;4a42   ; y los repetidos
	and a			;4a43
	jr z,L_4A4E		;4a44
	cp (hl)			;4a46
	jr nz,L_4A4B		;4a47
	xor a			;4a49
	ld (de),a			;4a4a
L_4A4B:
	inc hl			;4a4b
	djnz L_4A42		;4a4c
L_4A4E:
	inc de			;4a4e   ; cada uno con los de detras
	dec c			;4a4f
	jr nz,L_4A3E		;4a50
	pop de			;4a52   ; los 4 sentidos sin repetidos (el repetido queda a 0)
	pop hl			;4a53
	pop bc			;4a54
	pop af			;4a55
	ret			;4a56
casilla_mapa:		; IY = 0xCE1E + la media casilla de la posicion HL (tabla de 22 x 22: 2 x 2 por casilla)
	push af			;4a57
	push bc			;4a58
	push de			;4a59
	push hl			;4a5a
	ld a,l			;4a5b   ; fila = (L - 2) / 2, en medias casillas
	sub 002h		;4a5c
	srl a		;4a5e
	ld l,a			;4a60
	ld a,h			;4a61   ; columna = (H - 4) / 2
	sub 004h		;4a62
	srl a		;4a64
	ld h,000h		;4a66   ; la fila de medias casillas * 22 (2 + 4 + 16)
	add hl,hl			;4a68   ; x 2 en BC
	push hl			;4a69
	pop bc			;4a6a
	add hl,hl			;4a6b   ; x 4 en DE
	push hl			;4a6c
	pop de			;4a6d
	add hl,hl			;4a6e   ; x 16, y + 2x + 4x = x 22
	add hl,hl			;4a6f
	add hl,bc			;4a70
	add hl,de			;4a71
	ld b,000h		;4a72
	ld c,a			;4a74
	add hl,bc			;4a75   ; + columna
	ex de,hl			;4a76
	ld iy,0ce1eh		;4a77   ; en la tabla de sentidos
	add iy,de		;4a7b
	pop hl			;4a7d
	pop de			;4a7e
	pop bc			;4a7f
	pop af			;4a80
	ret			;4a81
sentidos_casilla:		; Los 4 sentidos guardados para la casilla de HL (0xCE1E, +0x16) a 0xD225
	push af			;4a82
	push bc			;4a83
	push de			;4a84
	push hl			;4a85
	push iy		;4a86
	call casilla_mapa		;4a88   ; IY = 0xCE1E + la media casilla de la posicion HL (tabla de 22 x 22: 2 x 2 por casilla)
	call lee_iy_hl		;4a8b   ; HL = la palabra de (IY)
	ld (0d225h),hl		;4a8e   ; 0xD225: los 4 sentidos de la casilla
	ld l,(iy+016h)		;4a91   ; los 2 de la fila de abajo (+0x16)
	ld h,(iy+017h)		;4a94
	ld (0d227h),hl		;4a97
	pop iy		;4a9a
	pop hl			;4a9c
	pop de			;4a9d
	pop bc			;4a9e
	pop af			;4a9f
	ret			;4aa0
ordena_sentidos:		; Ordena de menor a mayor los 4 sentidos de 0xD225
	push af			;4aa1
	push bc			;4aa2
	push de			;4aa3
	push hl			;4aa4
	ld c,003h		;4aa5
	ld de,0d225h		;4aa7   ; 0xD225: los 4 sentidos de la casilla
L_4AAA:
	ld l,e			;4aaa
	ld h,d			;4aab
	inc hl			;4aac
	ld b,c			;4aad
L_4AAE:
	ld a,(de)			;4aae   ; intercambia si estan al reves
	cp (hl)			;4aaf
	jr c,L_4AB7		;4ab0
	ex af,af'			;4ab2
	ld a,(hl)			;4ab3
	ld (de),a			;4ab4
	ex af,af'			;4ab5
	ld (hl),a			;4ab6
L_4AB7:
	inc hl			;4ab7   ; cada pareja de los 4
	djnz L_4AAE		;4ab8
	inc de			;4aba   ; el siguiente con los que quedan detras
	dec c			;4abb
	jr nz,L_4AAA		;4abc
	pop hl			;4abe   ; de menor a mayor
	pop de			;4abf
	pop bc			;4ac0
	pop af			;4ac1
	ret			;4ac2
mueve_huevo:		; El huevo empujado o rodando (0xD220): avanza, choca o se para
	ld a,(0d22dh)		;4ac3   ; 0xD22D: el rededor ocupado
	and a			;4ac6
	ret nz			;4ac7
	ld a,(0d220h)		;4ac8   ; 0xD220: el huevo flotando
	and a			;4acb
	ret z			;4acc
	cp 003h		;4acd   ; 3 o mas: cuenta atras
	jp nc,huevo_cuenta		;4acf   ; -> La cuenta del huevo; a 5 busca el objeto en estado 8 y lo pone a rodar
	cp 002h		;4ad2   ; 2: empieza a moverse
	jr nz,L_4AF0		;4ad4
	ld iy,(0d223h)		;4ad6   ; 0xD223: el actor: IY
	call lee_iy_hl		;4ada   ; HL = la palabra de (IY)
	call sentidos_casilla		;4add   ; Los 4 sentidos guardados para la casilla de HL (0xCE1E, +0x16) a 0xD225
	call mira_rededor		;4ae0   ; Si las 4 casillas del rededor estan libres; si no, 0xD22D = 1
	ld a,(0d22dh)		;4ae3   ; 0xD22D: el rededor ocupado
	and a			;4ae6
	jp nz,L_4B6E		;4ae7
	ld a,001h		;4aea
	ld (0d220h),a		;4aec   ; 0xD220: el huevo flotando
	ret			;4aef
L_4AF0:
	ld a,(0d22ah)		;4af0   ; solo en la primera media vuelta
	and a			;4af3
	ret nz			;4af4
	ld iy,(0d223h)		;4af5   ; el huevo que se mueve
	ld a,(iy+002h)		;4af9   ; el sentido en que va
	and a			;4afc
	ret z			;4afd
	ld (0d013h),a		;4afe   ; como sentido de trabajo
	call avanza_iy_a		;4b01   ; (IY) un paso en el sentido A
	ld a,(hl)			;4b04   ; se sale de la sala por arriba o por abajo?
	sub 002h		;4b05
	cp 029h		;4b07
	jr nc,huevo_choca		;4b09   ; -> El huevo da la vuelta o se queda; vuelve a ser enemigo (estado 9)
	inc hl			;4b0b
	ld a,(hl)			;4b0c
	dec hl			;4b0d
	sub 004h		;4b0e   ; o por los lados?
	cp 029h		;4b10
	jr nc,huevo_choca		;4b12   ; -> El huevo da la vuelta o se queda; vuelve a ser enemigo (estado 9)
	call entre_casillas		;4b14   ; cabe en la casilla de delante?
	jr nc,L_4B3D		;4b17
	call lee_iy_hl		;4b19   ; en casilla entera: mira si puede seguir desde la de delante
	ld c,(iy+002h)		;4b1c
	push bc			;4b1f
	push hl			;4b20
	call avanza_iy_a		;4b21   ; (IY) un paso en el sentido A
	call lee_iy_hl		;4b24   ; HL = la palabra de (IY)
	call sentidos_casilla		;4b27   ; Los 4 sentidos guardados para la casilla de HL (0xCE1E, +0x16) a 0xD225
	call mira_rededor		;4b2a   ; Si las 4 casillas del rededor estan libres; si no, 0xD22D = 1
	pop hl			;4b2d
	pop bc			;4b2e
	call pon_iy_hl		;4b2f   ; (IY) = HL
	ld (iy+002h),c		;4b32
	ld a,(0d22dh)		;4b35   ; 0xD22D: el rededor ocupado
	and a			;4b38
	jr nz,huevo_choca		;4b39   ; -> El huevo da la vuelta o se queda; vuelve a ser enemigo (estado 9)
	jr L_4B46		;4b3b
L_4B3D:
	call lee_iy_hl		;4b3d   ; sigue: los sentidos de esta casilla
	call sentidos_casilla		;4b40   ; Los 4 sentidos guardados para la casilla de HL (0xCE1E, +0x16) a 0xD225
	call mira_rededor		;4b43   ; Si las 4 casillas del rededor estan libres; si no, 0xD22D = 1
L_4B46:
	ld a,070h		;4b46   ; el sprite 0x70 del huevo en su sitio
	call sprite_de_iy		;4b48   ; El sprite 0x1D para la posicion de (IY)
	ld a,(0d229h)		;4b4b   ; si el jugador va encima, con el
	and a			;4b4e
	ret z			;4b4f
	call lee_iy_hl		;4b50   ; HL = la palabra de (IY)
	ld (0d018h),hl		;4b53   ; 0xD018: el jugador: fila
	ret			;4b56
huevo_choca:		; El huevo da la vuelta o se queda; vuelve a ser enemigo (estado 9)
	ld iy,(0d223h)		;4b57   ; da la vuelta: un paso atras
	ld a,(iy+002h)		;4b5b
	call gira_sentido		;4b5e   ; El sentido de A girado
	ld c,a			;4b61
	call avanza_iy_a		;4b62   ; (IY) un paso en el sentido A
	call entre_casillas		;4b65   ; NC si la posicion de HL esta en una casilla entera; si no, A = el sentido guardado
	jr nc,L_4B6E		;4b68
	ld a,c			;4b6a   ; dos si quedo a mitad
	call avanza_iy_a		;4b6b   ; (IY) un paso en el sentido A
L_4B6E:
	ld a,001h		;4b6e
	ld (0d22dh),a		;4b70   ; 0xD22D: el rededor ocupado
	call punteros_actor		;4b73   ; IX e IY del actor que se mueve (0xD221, 0xD223)
	ld (ix+000h),009h		;4b76   ; el enemigo del huevo pasa a estado 9 con cuenta 4 (sale del huevo)
	ld (iy+003h),004h		;4b7a
	ld a,0b0h		;4b7e   ; con el dibujo 0xB0
	jp sprite_de_iy		;4b80   ; -> El sprite 0x1D para la posicion de (IY)
huevo_cuenta:		; La cuenta del huevo; a 5 busca el objeto en estado 8 y lo pone a rodar
	dec a			;4b83
	ld (0d220h),a		;4b84   ; 0xD220: el huevo flotando
	cp 005h		;4b87
	jr nz,huevo_quieto		;4b89   ; -> El sprite del huevo quieto (0x70)
	call tablas_enemigos		;4b8b   ; al llegar a 5 busca el enemigo encerrado en el huevo (estado 8)
	ld b,024h		;4b8e
	ld de,00004h		;4b90
L_4B93:
	ld a,(ix+000h)		;4b93
	cp 008h		;4b96
	jr z,L_4BA5		;4b98
	inc ix		;4b9a
	add iy,de		;4b9c
	djnz L_4B93		;4b9e
	xor a			;4ba0   ; ninguno: se acabo el huevo
	ld (0d220h),a		;4ba1   ; 0xD220: el huevo flotando
	ret			;4ba4
L_4BA5:
	push bc			;4ba5
	ld a,(0d01ah)		;4ba6   ; el huevo sale en el sentido del jugador
	ld (iy+002h),a		;4ba9
	call lee_iy_pos		;4bac   ; 0xD011 = la palabra de (IY): la posicion de trabajo
	push ix		;4baf
	call borra_casilla		;4bb1   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	pop ix		;4bb4
	call avanza_iy		;4bb6   ; (IY) un paso en el sentido (IY+2)
	ld a,070h		;4bb9
	call sprite_1d_en_hl		;4bbb   ; El sprite 0x1D en la posicion de (HL); su Y queda en 0xD22B
	pop bc			;4bbe
	call ficha_enemigo		;4bbf   ; su casilla de salida fuera de la sala (0x30, 0x30)
	ld a,030h		;4bc2
	ld (hl),a			;4bc4
	inc hl			;4bc5
	ld (hl),a			;4bc6
	ld (0d221h),ix		;4bc7   ; y queda como el actor que se mueve
	ld (0d223h),iy		;4bcb   ; 0xD223: el actor: IY
	ret			;4bcf
huevo_quieto:		; El sprite del huevo quieto (0x70)
	ld iy,(0d223h)		;4bd0   ; 0xD223: el actor: IY
	call avanza_iy		;4bd4   ; (IY) un paso en el sentido (IY+2)
	ld a,070h		;4bd7
	jp sprite_1d_en_hl		;4bd9   ; -> El sprite 0x1D en la posicion de (HL); su Y queda en 0xD22B
ojos_vigilan:		; Las medusas ponen la cara 0xC8 cuando el jugador esta en su fila o su columna (a menos de una casilla); si no, la 0xC4
	ld a,(0c81ch)		;4bdc   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;4bdf
	ret nz			;4be0
	ld a,(0d082h)		;4be1   ; 0xD082: cuantas medusas
	and a			;4be4
	ret z			;4be5
	ld b,a			;4be6
	ld iy,0d083h		;4be7   ; 0xD083: las medusas
	ld de,(0d018h)		;4beb   ; 0xD018: el jugador: fila
L_4BEF:
	call lee_iy_hl		;4bef   ; HL = la palabra de (IY)
	ld c,0c8h		;4bf2   ; 0xC8: le mira
	ld a,l			;4bf4   ; |fila - fila del jugador|
	sub e			;4bf5
	jr nc,L_4BFA		;4bf6
	neg		;4bf8
L_4BFA:
	cp 004h		;4bfa   ; menos de 4 (una casilla): alineado
	jr c,L_4C0A		;4bfc
	ld a,h			;4bfe   ; |columna - columna del jugador|
	sub d			;4bff
	jr nc,L_4C04		;4c00
	neg		;4c02
L_4C04:
	cp 004h		;4c04
	jr c,L_4C0A		;4c06
	ld c,0c4h		;4c08   ; 0xC4: no le mira
L_4C0A:
	ld a,c			;4c0a
	call pinta_casilla		;4c0b   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	call iy_mas_3		;4c0e   ; IY += 3
	djnz L_4BEF		;4c11
	ret			;4c13
colores_agua:		; El color de las piezas de agua (0x2008, 0x2808, 0x3008) rota con 0xD21C-0xD21F
	ld a,(0d21ch)		;4c14   ; el color de agua que toca en las filas 1-8 del caracter 1 de los tres tercios
	ld hl,02008h		;4c17
	ld b,008h		;4c1a
L_4C1C:
	push af			;4c1c
	call 0004dh		;4c1d   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4c20
	pop af			;4c21
	djnz L_4C1C		;4c22
	ld hl,02808h		;4c24
	ld b,008h		;4c27
L_4C29:
	push af			;4c29
	call 0004dh		;4c2a   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4c2d
	pop af			;4c2e
	djnz L_4C29		;4c2f
	ld hl,03008h		;4c31
	ld b,008h		;4c34
L_4C36:
	push af			;4c36
	call 0004dh		;4c37   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;4c3a
	pop af			;4c3b
	djnz L_4C36		;4c3c
	ld hl,0d21dh		;4c3e   ; los 4 colores rotan: 0xD21D-0xD21F bajan uno y el primero pasa al final
	ld de,0d21ch		;4c41
	ld bc,00003h		;4c44
	ldir		;4c47
	ld (0d21fh),a		;4c49
	ret			;4c4c
sale_del_huevo:		; Cada 4 cuadros, el enemigo encerrado en el huevo (estado 4) se escapa si puede
	ld a,(0d21ah)		;4c4d   ; cada 4 vueltas del reloj lento
	and 003h		;4c50
	ret nz			;4c52
	ld a,(0d0cfh)		;4c53   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
	and a			;4c56
	ret nz			;4c57
	ld a,(0d1f6h)		;4c58
	and a			;4c5b
	ret z			;4c5c
	call tablas_enemigos		;4c5d   ; IY = 0xD137, IX = 0xD113
	ld b,024h		;4c60
L_4C62:
	ld a,(ix+000h)		;4c62   ; el enemigo en estado 4
	cp 004h		;4c65
	jr z,L_4C70		;4c67
	inc ix		;4c69
	call iy_mas_4		;4c6b   ; IY += 4
	djnz L_4C62		;4c6e
L_4C70:
	push bc			;4c70   ; un paso en el sentido 0xD1F7
	ld a,(0d013h)		;4c71   ; 0xD013: el sentido de trabajo
	push af			;4c74
	ld a,(0d1f7h)		;4c75
	ld (0d013h),a		;4c78   ; 0xD013: el sentido de trabajo
	call avanza_iy_a		;4c7b   ; (IY) un paso en el sentido A
	pop af			;4c7e   ; el sentido de trabajo de antes
	ld (0d013h),a		;4c7f   ; 0xD013: el sentido de trabajo
	call lee_iy_de		;4c82   ; la posicion nueva del huevo
	ld a,d			;4c85   ; dentro de la sala?
	sub 002h		;4c86
	cp 02dh		;4c88
	pop bc			;4c8a
	jr nc,L_4CA7		;4c8b
	ld a,e			;4c8d   ; la columna tambien
	cp 02dh		;4c8e
	jr nc,L_4CA7		;4c90
	ld de,(0d009h)		;4c92   ; la posicion del sprite de antes se guarda
	push de			;4c96
	call xy_de_hl		;4c97   ; 0xD009-0xD00A = la Y y la X del sprite para la posicion de (HL): Y = fila*4-1, X =...
	ld hl,052aah		;4c9a   ; el sprite 0 con el dibujo de 0x52AA: el huevo que vuela
	xor a			;4c9d
	call pon_sprite		;4c9e   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	pop de			;4ca1
	ld (0d009h),de		;4ca2   ; 0xD009: la Y del sprite
	ret			;4ca6
L_4CA7:
	push bc			;4ca7   ; salio de la sala: el enemigo vuelve a su sitio de salida (estado 5, cuenta 40)
	call vuelve_a_su_sitio		;4ca8   ; Copia la posicion de salida del enemigo B (de su tabla de partida) a IY
	xor a			;4cab
	call quita_sprite		;4cac   ; El sprite A fuera (Y = 0xD1)
	pop bc			;4caf
	ld (ix+000h),005h		;4cb0
	ld (iy+003h),028h		;4cb4
	xor a			;4cb8
	ld (0d1f6h),a		;4cb9
	ld a,(0c81ch)		;4cbc   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;4cbf
	ret z			;4cc0
cuenta_hundido:		; Puntos y contador por grupo de enemigo hundido (0xD263-0xD267) y uno menos en 0xD268
	ld (ix+000h),007h		;4cc1   ; estado 7: fuera de juego
	ld a,b			;4cc5   ; los puntos (BCD) segun el grupo del numero de enemigo B, y uno mas en su contador
	dec b			;4cc6
	ld hl,0d263h		;4cc7   ; la cuenta del grupo: B 33-36 la primera (0x20 en B - 1), 17-32 la segunda (0x10)
	ld e,002h		;4cca   ; E = los puntos del grupo
	and 020h		;4ccc
	jr nz,L_4CEB		;4cce
	ld a,b			;4cd0
	inc hl			;4cd1   ; la cuenta siguiente
	ld e,010h		;4cd2
	and 010h		;4cd4
	jr nz,L_4CEB		;4cd6
	ld a,b			;4cd8
	inc hl			;4cd9
	ld e,005h		;4cda
	and 008h		;4cdc
	jr nz,L_4CEB		;4cde
	ld a,b			;4ce0
	inc hl			;4ce1
	ld e,020h		;4ce2
	and 004h		;4ce4
	jr nz,L_4CEB		;4ce6
	inc hl			;4ce8
	ld e,050h		;4ce9
L_4CEB:
	inc (hl)			;4ceb
	ld d,000h		;4cec
	ex de,hl			;4cee
	call suma_puntos		;4cef   ; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
	ld hl,0d268h		;4cf2   ; 0xD268: los enemigos que quedan
	dec (hl)			;4cf5   ; un enemigo menos
	ret			;4cf6
vuelve_a_su_sitio:		; Copia la posicion de salida del enemigo B (de su tabla de partida) a IY
	ld hl,0d26bh		;4cf7   ; 0xD26B: los sitios de las serpientes
	ld a,b			;4cfa
	ld bc,00002h		;4cfb   ; B = 27-36: serpientes (2 bytes por sitio)
	cp 01bh		;4cfe
	jr nc,L_4D1E		;4d00
	ld hl,0d293h		;4d02   ; 17-26: calaveras
	cp 011h		;4d05
	jr nc,L_4D1E		;4d07
	ld hl,0d2b1h		;4d09   ; 7-16: dragones (3 bytes por sitio)
	cp 007h		;4d0c
	jr nc,L_4D31		;4d0e
	ld hl,0d2a7h		;4d10   ; 2-6: rodadores; 1: medusas
	add a,003h		;4d13
	cp 005h		;4d15
	jr nc,L_4D26		;4d17
	ld hl,0d27fh		;4d19   ; 0xD27F: los sitios de las medusas
	jr L_4D3F		;4d1c
L_4D1E:
	sub 011h		;4d1e
	cp 00ah		;4d20
	jr c,L_4D26		;4d22
	sub 00ah		;4d24
L_4D26:
	ld e,a			;4d26   ; el sitio 9 - n de la tabla
	ld a,009h		;4d27
	sub e			;4d29
	add a,a			;4d2a
	ld e,a			;4d2b
	ld d,000h		;4d2c
	add hl,de			;4d2e
	jr L_4D3F		;4d2f
L_4D31:
	sub 007h		;4d31   ; dragones: el sitio 9 - (B - 7), de 3 bytes
	ld e,a			;4d33
	ld a,009h		;4d34
	sub e			;4d36
	ld e,a			;4d37
	add a,a			;4d38
	add a,e			;4d39
	ld e,a			;4d3a
	ld d,000h		;4d3b
	add hl,de			;4d3d
	inc bc			;4d3e   ; 3 bytes: con el sentido
L_4D3F:
	push iy		;4d3f   ; a (IY)
	pop de			;4d41
	ldir		;4d42   ; BC bytes del sitio a la entrada del enemigo
	ret			;4d44
huevo_empujado:		; El huevo empujado (0xD1EB, 2 pasos): busca de que enemigo es y lo mueve con el
	ld a,(0d1ebh)		;4d45   ; 0xD1EB: el huevo empujado (pasos)
	and a			;4d48
	ret z			;4d49
	dec a			;4d4a
	ld (0d1ebh),a		;4d4b   ; 0xD1EB: el huevo empujado (pasos)
	jp z,huevo_empujado_fin		;4d4e   ; -> Acaba el empuje: el huevo queda como pieza en la casilla nueva (0xE0 huevo, 0xE4 roto)
	call pos_jugador		;4d51   ; la casilla del huevo, delante del jugador
	call avanza_uno		;4d54   ; 0xD011 avanza un paso en el sentido 0xD013
	call un_paso		;4d57   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
	call borra_casilla		;4d5a   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	call tablas_enemigos		;4d5d   ; IY = 0xD137, IX = 0xD113
	ld b,024h		;4d60
L_4D62:
	ld de,(0d011h)		;4d62   ; el enemigo que esta en esa casilla en estado 1 o 2 (huevo o huevo roto)
	call lee_iy_hl		;4d66   ; HL = la palabra de (IY)
	and a			;4d69
	sbc hl,de		;4d6a
	jr nz,L_4D76		;4d6c
	ld a,(ix+000h)		;4d6e
	dec a			;4d71
	cp 002h		;4d72
	jr c,L_4D82		;4d74
L_4D76:
	inc ix		;4d76
	call iy_mas_4		;4d78   ; IY += 4
	djnz L_4D62		;4d7b
	xor a			;4d7d   ; ninguno: no hay empuje
	ld (0d1ebh),a		;4d7e   ; 0xD1EB: el huevo empujado (pasos)
	ret			;4d81
L_4D82:
	push bc			;4d82
	ld c,070h		;4d83   ; el sprite 0x70 del huevo, o 0x74 si esta roto
	ld a,(ix+000h)		;4d85
	cp 001h		;4d88
	jr z,L_4D8E		;4d8a
	ld c,074h		;4d8c
L_4D8E:
	ld a,c			;4d8e   ; el dibujo del huevo
	ld (0d023h),a		;4d8f   ; 0xD023: el sprite del huevo empujado (dibujo y color)
	call avanza_d011		;4d92   ; medio paso: el sprite
	call xy_de_d011		;4d95   ; 0xD009 = la posicion de pantalla de 0xD011
	ld hl,0d023h		;4d98   ; 0xD023: el sprite del huevo empujado (dibujo y color)
	ld a,01fh		;4d9b   ; en el sprite 0x1F
	call pon_sprite		;4d9d   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	call avanza_d011		;4da0   ; el otro medio: la posicion nueva del enemigo
	call pon_pos_iy		;4da3   ; (IY) = 0xD011
	ld a,001h		;4da6   ; solo en el mapa, para que no se vea dos veces
	ld (0d1ffh),a		;4da8   ; 0xD1FF: pintar solo en el mapa
	ld a,0e0h		;4dab   ; la pieza 0xE0 solo en el mapa (aun no se ve)
	call pinta_casilla		;4dad   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	xor a			;4db0   ; se vuelve a pintar en la pantalla
	ld (0d1ffh),a		;4db1   ; 0xD1FF: pintar solo en el mapa
	pop bc			;4db4
	call ficha_enemigo		;4db5   ; y la posicion de salida pasa a ser la nueva
	ex de,hl			;4db8   ; la posicion nueva a la entrada del enemigo
	push iy		;4db9
	pop hl			;4dbb
	ld bc,00002h		;4dbc
	ldir		;4dbf
	ret			;4dc1
huevo_empujado_fin:		; Acaba el empuje: el huevo queda como pieza en la casilla nueva (0xE0 huevo, 0xE4 roto)
	ld a,01fh		;4dc2
	call quita_sprite		;4dc4   ; el sprite del huevo fuera
	call pos_jugador		;4dc7   ; 0xD011 = la posicion del jugador (0xD018) y 0xD013 = su sentido (0xD01A)
	call avanza_dos		;4dca   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	call un_paso		;4dcd   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
	ld a,(0d023h)		;4dd0   ; 0x70 + 0x70 = 0xE0 (huevo) o 0xE4 (roto) en su casilla
	add a,070h		;4dd3
	jp pinta_casilla_d011		;4dd5   ; -> Pinta la pieza A en la casilla de 0xD011
ficha_enemigo:		; HL = la entrada de la tabla de posiciones del enemigo B (por grupos de 0xD026, 0xD045, 0xD064, 0xD0A2)
	ld hl,0d026h		;4dd8   ; 0xD026: las serpientes verdes
	ld a,b			;4ddb
	cp 01bh		;4ddc   ; 27-36: las serpientes (2 bytes)
	jr nc,L_4DFD		;4dde
	ld hl,0d045h		;4de0   ; 0xD045: las calaveras
	cp 011h		;4de3   ; 17-26: las calaveras
	jr nc,L_4DFD		;4de5
	ld hl,0d064h		;4de7   ; 0xD064: los dragones
	sub 007h		;4dea   ; 7-16: los dragones (3 bytes)
	jr nc,L_4E05		;4dec
	ld hl,0d0a2h		;4dee   ; 2-6: los rodadores (8 bytes de separacion)
	cpl			;4df1
	add a,a			;4df2
	add a,a			;4df3
	add a,a			;4df4
	cp 021h		;4df5
	jr c,L_4E0C		;4df7
	ld hl,0d083h		;4df9   ; 1: las medusas
	ret			;4dfc
L_4DFD:
	sub 011h		;4dfd
	cp 00ah		;4dff
	jr c,L_4E05		;4e01
	sub 00ah		;4e03
L_4E05:
	ld e,a			;4e05   ; (9 - n) * 3
	ld a,009h		;4e06
	sub e			;4e08
	ld e,a			;4e09
	add a,a			;4e0a
	add a,e			;4e0b
L_4E0C:
	ld e,a			;4e0c
	ld d,000h		;4e0d
	add hl,de			;4e0f
	ret			;4e10
relojes_enemigos:		; Los relojes de los cinco grupos de enemigos (0xD025, 0xD044, 0xD063, 0xD0A1 y 0xD083)
	ld de,00003h		;4e11   ; serpientes, de 3 en 3 bytes (estados en IX, relojes en IY+3)
	ld c,000h		;4e14
	call tablas_enemigos		;4e16   ; IY = 0xD137, IX = 0xD113
	ld hl,0d026h		;4e19   ; 0xD026: las serpientes verdes
	ld a,(0d025h)		;4e1c   ; 0xD025: cuantas serpientes verdes
	call reloj_grupo		;4e1f   ; Para cada enemigo del grupo: baja su reloj y, a cero, pasa al estado siguiente
	ld c,001h		;4e22
	ld iy,0d15fh		;4e24
	ld ix,0d11dh		;4e28   ; 0xD11D: estados de las calaveras
	ld hl,0d045h		;4e2c   ; 0xD045: las calaveras
	ld a,(0d044h)		;4e2f   ; 0xD044: cuantas calaveras
	call reloj_grupo		;4e32   ; Para cada enemigo del grupo: baja su reloj y, a cero, pasa al estado siguiente
	ld c,002h		;4e35
	ld iy,0d187h		;4e37
	ld ix,0d127h		;4e3b   ; 0xD127: estados de los dragones
	ld hl,0d064h		;4e3f   ; 0xD064: los dragones
	ld a,(0d063h)		;4e42   ; 0xD063: cuantos dragones
	call reloj_grupo		;4e45   ; Para cada enemigo del grupo: baja su reloj y, a cero, pasa al estado siguiente
	ld de,00008h		;4e48   ; rodadores, de 8 en 8
	ld c,003h		;4e4b
	ld iy,0d1afh		;4e4d
	ld ix,0d131h		;4e51   ; 0xD131: estados de los rodadores
	ld hl,0d0a2h		;4e55   ; 0xD0A2: los rodadores (8 bytes cada uno)
	ld a,(0d0a1h)		;4e58   ; 0xD0A1: cuantos rodadores
	call reloj_grupo		;4e5b   ; Para cada enemigo del grupo: baja su reloj y, a cero, pasa al estado siguiente
	ld a,(0c81ch)		;4e5e   ; las medusas solo en la sala BONUS (alli se convierten en huevo)
	and a			;4e61
	ret z			;4e62
	ld c,004h		;4e63
	ld iy,0d1c3h		;4e65
	ld ix,0d136h		;4e69   ; 0xD136: estados de las medusas
	ld hl,0d083h		;4e6d   ; 0xD083: las medusas
	ld a,001h		;4e70
reloj_grupo:		; Para cada enemigo del grupo: baja su reloj y, a cero, pasa al estado siguiente
	and a			;4e72
	ret z			;4e73
	ld b,a			;4e74
L_4E75:
	push bc			;4e75
	push de			;4e76
	push hl			;4e77
	ld a,(iy+003h)		;4e78   ; sin reloj: nada
	and a			;4e7b
	jp z,L_4F2C		;4e7c
	ld a,(ix+000h)		;4e7f   ; 3, 4, 7 y 8 no tienen reloj
	cp 003h		;4e82
	jp z,L_4F2C		;4e84
	cp 004h		;4e87
	jp z,L_4F2C		;4e89
	cp 007h		;4e8c
	jp z,L_4F2C		;4e8e
	cp 008h		;4e91
	jp z,L_4F2C		;4e93
	dec (iy+003h)		;4e96   ; el reloj llega a 0: cambia de estado
	jp nz,L_4F2C		;4e99
	cp 002h		;4e9c   ; 2 (huevo roto): vuelve a ser enemigo
	jp z,L_4F1B		;4e9e
	cp 001h		;4ea1
	jp z,enemigo_aparece		;4ea3   ; -> Estado 1 -> 2, con la pieza 0xE4
	cp 005h		;4ea6
	jp z,huevo_rompe		;4ea8   ; -> Estado 5 -> 6: el huevo se rompe
	cp 009h		;4eab
	jp z,rueda_a_estado_a		;4ead   ; -> Estado 9 -> 0x0A
	cp 00ah		;4eb0
	jp z,se_hunde		;4eb2   ; -> El huevo cae al agua: puntos y fuera
	push hl			;4eb5   ; 6: si su casilla de salida esta libre, vuelve a ella
	call lee_iy_hl		;4eb6   ; HL = la palabra de (IY)
	call casilla_libre		;4eb9   ; Z si las 4 piezas de la casilla de HL estan libres (0 o 1)
	pop hl			;4ebc
	jr z,enemigo_vuelve		;4ebd   ; -> El enemigo vuelve a su sitio de salida (estado 0)
	call lee_iy_hl		;4ebf   ; si no, queda fuera (estado 7) y se pinta lo que habia; sonido 10
	call piezas_fondo		;4ec2   ; Las 4 piezas del fondo (capa de 0xCB1E) de la casilla HL en 0xD204
	ld de,(0d200h)		;4ec5   ; 0xD200: las 4 piezas de la casilla
	call pieza_1_es_0		;4ec9   ; Las piezas 1 cuentan como libres
	ld (0d200h),de		;4ecc   ; las piezas 1 de la casilla, como libres
	ld de,(0d202h)		;4ed0   ; las 2 de abajo igual
	call pieza_1_es_0		;4ed4   ; Las piezas 1 cuentan como libres
	ld (0d202h),de		;4ed7
	call pinta_casilla_mezcla		;4edb   ; Pinta la casilla con las piezas de 0xD200 y, donde esten a 0, las del fondo (0xD204)
	ld (ix+000h),007h		;4ede   ; estado 7: fuera de juego
	ld a,00ah		;4ee2   ; el sonido 10
	call toca		;4ee4   ; Toca el sonido A guardando los registros
	jr L_4F2C		;4ee7
enemigo_vuelve:		; El enemigo vuelve a su sitio de salida (estado 0)
	ld (ix+000h),000h		;4ee9   ; estado 0: el enemigo vuelve a estar en juego
	ex de,hl			;4eed   ; la posicion de salida a la entrada del enemigo
	push iy		;4eee
	pop hl			;4ef0
	ld a,c			;4ef1   ; 2 bytes
	ld bc,00002h		;4ef2
	ldir		;4ef5
	call pinta_enemigo		;4ef7   ; El dibujo del enemigo segun su clase (tabla 0x506C por sentido)
	jr L_4F2C		;4efa
huevo_rompe:		; Estado 5 -> 6: el huevo se rompe
	ld (ix+000h),006h		;4efc   ; estado 6 con cuenta 8
	ld (iy+003h),008h		;4f00
	call busca_salida		;4f04   ; Un sitio de salida libre para el enemigo; si no lo hay, se queda esperando
	jr L_4F2C		;4f07
enemigo_aparece:		; Estado 1 -> 2, con la pieza 0xE4
	ld (ix+000h),002h		;4f09   ; estado 2 con cuenta 8: el huevo se resquebraja (pieza 0xE4)
	ld (iy+003h),008h		;4f0d
	ld a,0e4h		;4f11   ; 0xE4: el huevo roto
	call lee_iy_hl		;4f13   ; HL = la palabra de (IY)
	call pinta_casilla		;4f16   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	jr L_4F2C		;4f19
L_4F1B:
	ld (ix+000h),000h		;4f1b   ; estado 0: el enemigo en su sitio
	ex de,hl			;4f1f   ; la posicion de salida a la entrada del enemigo
	push iy		;4f20
	pop hl			;4f22
	ld a,c			;4f23   ; 2 bytes
	ld bc,00002h		;4f24
	ldir		;4f27
	call pinta_enemigo		;4f29   ; El dibujo del enemigo segun su clase (tabla 0x506C por sentido)
L_4F2C:
	inc ix		;4f2c
	call iy_mas_4		;4f2e   ; IY += 4
	pop hl			;4f31
	pop de			;4f32
	add hl,de			;4f33
	pop bc			;4f34
	dec b			;4f35
	jp nz,L_4E75		;4f36
	ret			;4f39
rueda_a_estado_a:		; Estado 9 -> 0x0A
	push ix		;4f3a
	push iy		;4f3c
	call punteros_actor		;4f3e   ; IX e IY del actor que se mueve (0xD221, 0xD223)
	ld (ix+000h),00ah		;4f41   ; estado 0x0A con cuenta 4 y el sprite 0xB4
	ld (iy+003h),004h		;4f45
	ld a,0b4h		;4f49
	call sprite_de_iy		;4f4b   ; El sprite 0x1D para la posicion de (IY)
	pop iy		;4f4e
	pop ix		;4f50
	jr L_4F2C		;4f52
se_hunde:		; El huevo cae al agua: puntos y fuera
	push ix		;4f54
	push iy		;4f56
	ld a,01dh		;4f58
	call quita_sprite		;4f5a   ; El sprite A fuera (Y = 0xD1)
	xor a			;4f5d   ; el huevo se hundio: ya no hay actor
	ld (0d22dh),a		;4f5e   ; 0xD22D: el rededor ocupado
	ld (0d220h),a		;4f61   ; 0xD220: el huevo flotando
	ld hl,(0d221h)		;4f64   ; el indice del actor: su estado menos 0xD113
	ld de,0d113h		;4f67   ; 0xD113: estados de las serpientes
	and a			;4f6a
	sbc hl,de		;4f6b
	ld a,024h		;4f6d   ; B = 36 - el indice del actor
	sub l			;4f6f
	ld b,a			;4f70
	push bc			;4f71
	call punteros_actor		;4f72   ; IX e IY del actor que se mueve (0xD221, 0xD223)
	call vuelve_a_su_sitio		;4f75   ; Copia la posicion de salida del enemigo B (de su tabla de partida) a IY
	ld (ix+000h),005h		;4f78   ; estado 5 con cuenta 40: vuelve a salir
	ld (iy+003h),028h		;4f7c
	pop bc			;4f80
	ld a,(0c81ch)		;4f81   ; en una sala BONUS
	and a			;4f84
	call nz,cuenta_hundido		;4f85   ; en la sala BONUS cuenta como hundido
	pop iy		;4f88
	pop ix		;4f8a
	jr L_4F2C		;4f8c
baraja_salidas:		; Gira al azar la lista de sitios de salida (0xD1CA)
	push af			;4f8e
	push bc			;4f8f
	push de			;4f90
	push hl			;4f91
	dec a			;4f92   ; con un solo sitio, nada
	jr z,L_4FA5		;4f93
	add a,a			;4f95
	ld b,000h		;4f96
	ld c,a			;4f98
	call aleatorio		;4f99   ; rota 1 a 4 veces al azar
	and 003h		;4f9c
	inc a			;4f9e
L_4F9F:
	call rota_salidas		;4f9f   ; Pasa el primer sitio de salida al final
	dec a			;4fa2
	jr nz,L_4F9F		;4fa3
L_4FA5:
	pop hl			;4fa5
	pop de			;4fa6
	pop bc			;4fa7
	pop af			;4fa8
	ret			;4fa9
rota_salidas:		; Pasa el primer sitio de salida al final
	push bc			;4faa
	ld de,(0d1cah)		;4fab   ; el primero se guarda; el resto sube
	push de			;4faf
	ld hl,0d1cch		;4fb0   ; los sitios 2 a n, un puesto arriba
	ld de,0d1cah		;4fb3   ; 0xD1CA: los sitios de salida
	ldir		;4fb6
	pop de			;4fb8
	pop bc			;4fb9
	push bc			;4fba
	ld hl,0d1cah		;4fbb   ; y el primero pasa al final
	add hl,bc			;4fbe   ; BC = cuantos menos 1, x 2
	ld (hl),e			;4fbf
	inc hl			;4fc0
	ld (hl),d			;4fc1
	pop bc			;4fc2
	ret			;4fc3
busca_salida:		; Un sitio de salida libre para el enemigo; si no lo hay, se queda esperando
	push hl			;4fc4
	call lee_iy_hl		;4fc5   ; HL = la palabra de (IY)
	call casilla_libre		;4fc8   ; Z si las 4 piezas de la casilla de HL estan libres (0 o 1)
	pop hl			;4fcb
	jr nz,L_4FD6		;4fcc   ; su sitio libre: alli mismo, con la pieza 1 (hueco)
	ld a,001h		;4fce
	call lee_iy_hl		;4fd0   ; HL = la palabra de (IY)
	jp pinta_casilla		;4fd3   ; -> Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
L_4FD6:
	push hl			;4fd6
	ld a,(0d1c9h)		;4fd7   ; 0xD1C9: cuantos sitios de salida
	and a			;4fda
	jr z,L_4FF4		;4fdb   ; sin sitios de salida: fuera de juego
	call baraja_salidas		;4fdd   ; Gira al azar la lista de sitios de salida (0xD1CA)
	ld b,a			;4fe0
	ld hl,0d1cah		;4fe1   ; 0xD1CA: los sitios de salida
L_4FE4:
	ld e,(hl)			;4fe4   ; el primer sitio libre de la lista barajada
	inc hl			;4fe5
	ld d,(hl)			;4fe6
	inc hl			;4fe7
	ex de,hl			;4fe8
	push de			;4fe9
	push hl			;4fea
	call casilla_libre		;4feb   ; Z si las 4 piezas de la casilla de HL estan libres (0 o 1)
	pop de			;4fee
	pop hl			;4fef
	jr z,L_5002		;4ff0
	djnz L_4FE4		;4ff2
L_4FF4:
	ld (ix+000h),007h		;4ff4   ; ninguno libre: estado 7 (fuera) y sonido 10
	ld (iy+003h),000h		;4ff8
	pop hl			;4ffc
	ld a,00ah		;4ffd
	jp toca		;4fff   ; -> Toca el sonido A guardando los registros
L_5002:
	ex de,hl			;5002   ; el enemigo va a ese sitio, marcado con la pieza 1
	call pon_iy_hl		;5003   ; (IY) = HL
	ld a,001h		;5006
	call pinta_casilla		;5008   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	pop hl			;500b
	call lee_iy_de		;500c   ; y su sitio de salida pasa a ser ese
	ld (hl),e			;500f
	inc hl			;5010
	ld (hl),d			;5011
	ret			;5012
casilla_libre:		; Z si las 4 piezas de la casilla de HL estan libres (0 o 1)
	call piezas_casilla		;5013   ; Las 4 piezas de la casilla HL en 0xD200 (capa de 0xC81E)
	ld de,(0d200h)		;5016   ; 0xD200: las 4 piezas de la casilla
	call pieza_1_es_0		;501a   ; Las piezas 1 cuentan como libres
	ld a,d			;501d   ; Z: las dos de arriba libres
	or e			;501e
	ret nz			;501f
	ld de,(0d202h)		;5020
	call pieza_1_es_0		;5024   ; y las dos de abajo
	ld a,d			;5027
	or e			;5028
	ret			;5029
pieza_1_es_0:		; Las piezas 1 cuentan como libres
	ld a,001h		;502a
	cp d			;502c
	jr nz,L_5031		;502d
	ld d,000h		;502f
L_5031:
	cp e			;5031
	ret nz			;5032
	ld e,000h		;5033
	ret			;5035
pinta_enemigo:		; El dibujo del enemigo segun su clase (tabla 0x506C por sentido)
	and a			;5036
	ret z			;5037
	cp 002h		;5038   ; estado 2 (huevo roto)? el dibujo segun su sentido (tabla 0x506C)
	jr nz,L_5055		;503a
	ld hl,0506ch		;503c   ; la tabla 0x506C por el sentido / 2
	ld a,(iy+002h)		;503f
	srl a		;5042
	ld b,000h		;5044
	ld c,a			;5046
	add hl,bc			;5047
	ld a,(0d1fch)		;5048   ; con 0xD1FC, los 4 de despues
	and a			;504b
	jr z,L_5052		;504c
	ld bc,00004h		;504e   ; 4 dibujos mas alla
	add hl,bc			;5051   ; + 4
L_5052:
	ld a,(hl)			;5052   ; el dibujo del huevo roto
	jr L_5066		;5053
L_5055:
	cp 001h		;5055   ; estado 1: la calavera dormida (0xB8), si no estan despiertas
	jr nz,L_5061		;5057
	ld a,(0d1f8h)		;5059   ; 0xD1F8: las calaveras despiertas
	ret nz			;505c   ; despiertas: no se pinta
	ld a,0b8h		;505d
	jr L_5066		;505f
L_5061:
	cp 004h		;5061   ; estado 4: la medusa (0xC4)
	ret nz			;5063
	ld a,0c4h		;5064
L_5066:
	call lee_iy_hl		;5066   ; en su casilla
	jp pinta_casilla		;5069   ; -> Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)

; ----------------------------------------------------------------------
; DATOS dibujos_por_sentido: 4 + 4 dibujos de un enemigo segun su sentido (los
;   4 segundos con 0xD1FC)
;   0x506c..0x5074  (8 bytes)
DATA_dibujos_por_sentido:
	defb 0ach,0a0h,0a8h,0a4h,0ach,0b0h,0b4h,0b2h	; 506c  ........

; ======================================================================
; CODIGO 0x5074..0x52aa  (566 bytes)
; ======================================================================


boton_jugador:		; Con el boton, el disparo (si el jugador no esta entre casillas)
	ld a,(0d22eh)		;5074   ; con poderes guardados el boton es para el poder
	and a			;5077
	ret nz			;5078
	ld hl,0d018h		;5079   ; 0xD018: el jugador: fila
	call entre_casillas		;507c   ; NC si la posicion de HL esta en una casilla entera; si no, A = el sentido guardado
	jr nc,L_5090		;507f   ; en casilla entera: puede disparar
	ld a,(0d01ah)		;5081   ; a mitad: solo si la coordenada del eje en que va es par
	and 002h		;5084
	ld hl,0d018h		;5086   ; en vertical, la fila; en horizontal, la columna
	jr nz,L_508C		;5089
	inc hl			;508b
L_508C:
	ld a,(hl)			;508c   ; impar: no se dispara
	and 001h		;508d
	ret nz			;508f
L_5090:
	call boton_pulsado		;5090   ; 0xD007 a 0xD25D y lo borra: NZ si se pulso
	ret z			;5093
dispara:		; Si hay disparos (0xD0D0), sale el disparo desde el jugador
	ld a,(0d1f6h)		;5094   ; ni con un huevo volando, ni con un disparo en vuelo, ni sin disparos
	and a			;5097
	ret nz			;5098
	ld a,(0d0cfh)		;5099   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
	and a			;509c
	ret nz			;509d
	ld a,(0d0d0h)		;509e   ; 0xD0D0: los disparos que quedan
	and a			;50a1
	ret z			;50a2
	xor a			;50a3   ; la direccion del mando a 0: el jugador no anda mientras dispara
	ld (0d008h),a		;50a4   ; 0xD008: la direccion del mando
	ld hl,0d018h		;50a7   ; el disparo sale de la posicion y sentido del jugador
	ld de,0d0d1h		;50aa   ; 0xD0D1: el disparo: posicion
	ld bc,00003h		;50ad
	ldir		;50b0
	ld hl,(0d0d1h)		;50b2   ; la posicion y el sentido del disparo, de trabajo
	ld (0d011h),hl		;50b5   ; 0xD011: la posicion de trabajo (fila)
	ld a,(0d0d3h)		;50b8   ; 0xD0D3: el disparo: sentido
	ld (0d013h),a		;50bb   ; 0xD013: el sentido de trabajo
	call delante_libre		;50be   ; Lo que hay delante, con el cofre y las piezas 1 como libres (DE)
	ld a,d			;50c1   ; delante un huevo o enemigo (0x70-0x7F): no sale
	cp 070h		;50c2
	jr nc,L_50CB		;50c4
	ld a,e			;50c6
	cp 070h		;50c7
	jr c,L_50D8		;50c9
L_50CB:
	ld a,d			;50cb   ; delante 0x80 o mas en las dos: sale ya chocando
	cp 080h		;50cc
	ret c			;50ce
	ld a,e			;50cf   ; y la segunda
	cp 080h		;50d0
	ret c			;50d2
	ld a,002h		;50d3   ; dos piezas 0x80 o mas: el disparo nace chocando (2)
	ld (0d0cfh),a		;50d5   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
L_50D8:
	ld c,0b8h		;50d8   ; el dibujo: 0xB8 en horizontal, 0xBC en vertical
	ld a,(0d0d3h)		;50da   ; 0xD0D3: el disparo: sentido
	and 002h		;50dd
	jr nz,L_50E3		;50df
	ld c,0bch		;50e1
L_50E3:
	ld a,c			;50e3   ; el dibujo del disparo
	ld (0d0d4h),a		;50e4   ; 0xD0D4: el sprite del disparo (dibujo y color)
	ld a,(0c81ch)		;50e7   ; en la sala BONUS los disparos no se gastan
	and a			;50ea
	ld hl,0d0d0h		;50eb   ; 0xD0D0: los disparos que quedan
	call z,resta_bcd		;50ee   ; (HL) - 1 en BCD
	ld a,009h		;50f1   ; el sonido del disparo
	call toca		;50f3   ; Toca el sonido A guardando los registros
	ld hl,0d0cfh		;50f6   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
	ld a,(hl)			;50f9   ; si ya estaba chocando, se queda asi
	and a			;50fa
	ret nz			;50fb
	ld (hl),001h		;50fc   ; en vuelo
	ret			;50fe
mueve_disparo:		; El disparo avanza y mira con que choca
	ld a,001h		;50ff
	call quita_sprite		;5101   ; El sprite A fuera (Y = 0xD1)
	ld a,(0d0cfh)		;5104   ; sin disparo: nada
	and a			;5107
	ret z			;5108
	ld hl,0d0d1h		;5109   ; dos pasos en su sentido
	ld a,(0d0d3h)		;510c   ; 0xD0D3: el disparo: sentido
	ld (0d013h),a		;510f   ; 0xD013: el sentido de trabajo
	call avanza_hl		;5112   ; (HL) avanza dos pasos en el sentido 0xD013
	ld hl,0d0d1h		;5115   ; su sprite (el 1) en la posicion nueva
	call xy_de_hl		;5118   ; 0xD009-0xD00A = la Y y la X del sprite para la posicion de (HL): Y = fila*4-1, X =...
	ld hl,0d0d4h		;511b   ; 0xD0D4: el sprite del disparo (dibujo y color)
	ld a,001h		;511e
	call pon_sprite		;5120   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	call disparo_contra_enemigos		;5123   ; Mira si el disparo da a un enemigo de cada grupo (0xD026, 0xD045, 0xD064, 0xD0A2, 0xD083)
	ld a,(0d0cfh)		;5126   ; dio a algo: se acaba
	cp 002h		;5129
	jr z,disparo_acaba		;512b   ; -> El disparo desaparece (0xD0CF = 0)
	ld a,(0d21bh)		;512d   ; le dio a un enemigo: se para
	and a			;5130
	jr nz,disparo_choca		;5131   ; -> El disparo se para (0xD0CF = 2)
	ld hl,(0d0d1h)		;5133   ; 0xD0D1: el disparo: posicion
	ld (0d011h),hl		;5136   ; 0xD011: la posicion de trabajo (fila)
	call fuego_delante		;5139   ; contra un fuego: se para
	jr nz,disparo_choca		;513c   ; -> El disparo se para (0xD0CF = 2)
	ld hl,(0d0d1h)		;513e   ; 0xD0D1: el disparo: posicion
	ld (0d011h),hl		;5141   ; 0xD011: la posicion de trabajo (fila)
	call delante_libre		;5144   ; Lo que hay delante, con el cofre y las piezas 1 como libres (DE)
	ld a,d			;5147   ; delante una pieza 0x70 o mas: se para
	cp 070h		;5148
	jr nc,disparo_choca		;514a   ; -> El disparo se para (0xD0CF = 2)
	ld a,e			;514c   ; la segunda
	cp 070h		;514d
	jr nc,disparo_choca		;514f   ; -> El disparo se para (0xD0CF = 2)
	ret			;5151
disparo_choca:		; El disparo se para (0xD0CF = 2)
	ld a,002h		;5152   ; 2: chocando
	jr L_5157		;5154
disparo_acaba:		; El disparo desaparece (0xD0CF = 0)
	xor a			;5156   ; 0: se acabo
L_5157:
	ld (0d0cfh),a		;5157   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
	ret			;515a
disparo_contra_enemigos:		; Mira si el disparo da a un enemigo de cada grupo (0xD026, 0xD045, 0xD064, 0xD0A2, 0xD083)
	xor a			;515b   ; ningun enemigo tocado aun
	ld (0d21bh),a		;515c   ; 0xD21B: el disparo dio a un enemigo
	ld c,000h		;515f
	ld a,(0d025h)		;5161   ; las serpientes
	ld hl,0d026h		;5164   ; 0xD026: las serpientes verdes
	call tablas_enemigos		;5167   ; IY = 0xD137, IX = 0xD113
	call disparo_contra_grupo		;516a   ; Para los A enemigos de HL: si el disparo esta en su fila o columna a menos de 4, le da
	ld a,(0d044h)		;516d   ; las calaveras
	ld hl,0d045h		;5170   ; 0xD045: las calaveras
	ld ix,0d11dh		;5173   ; 0xD11D: estados de las calaveras
	ld iy,0d15fh		;5177
	call disparo_contra_grupo		;517b   ; Para los A enemigos de HL: si el disparo esta en su fila o columna a menos de 4, le da
	ld a,(0d063h)		;517e   ; los dragones
	ld hl,0d064h		;5181   ; 0xD064: los dragones
	ld ix,0d127h		;5184   ; 0xD127: estados de los dragones
	ld iy,0d187h		;5188
	call disparo_contra_grupo		;518c   ; Para los A enemigos de HL: si el disparo esta en su fila o columna a menos de 4, le da
	ld a,00ch		;518f   ; los rodadores llevan sprites desde el 0x0C
	ld (0d1feh),a		;5191   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	ld a,(0d0a1h)		;5194   ; 0xD0A1: cuantos rodadores
	ld hl,0d0a2h		;5197   ; 0xD0A2: los rodadores (8 bytes cada uno)
	ld ix,0d131h		;519a   ; 0xD131: estados de los rodadores
	ld iy,0d1afh		;519e
	ld c,001h		;51a2   ; C = 1: entradas de 8 bytes
	call disparo_contra_grupo		;51a4   ; Para los A enemigos de HL: si el disparo esta en su fila o columna a menos de 4, le da
	ld a,(0c81ch)		;51a7   ; y las medusas solo en la sala BONUS
	and a			;51aa
	ret z			;51ab
	ld a,001h		;51ac   ; una medusa, de 3 bytes
	ld hl,0d083h		;51ae   ; 0xD083: las medusas
	ld ix,0d136h		;51b1   ; 0xD136: estados de las medusas
	ld iy,0d1c3h		;51b5
	ld c,000h		;51b9
disparo_contra_grupo:		; Para los A enemigos de HL: si el disparo esta en su fila o columna a menos de 4, le da
	and a			;51bb   ; sin enemigos: nada
	ret z			;51bc
	ld b,a			;51bd
	ld de,(0d0d1h)		;51be   ; E = la fila del disparo, D = la columna
L_51C2:
	push bc			;51c2
	push de			;51c3
	push hl			;51c4
	ld a,(hl)			;51c5   ; misma fila que el disparo?
	inc hl			;51c6
	cp e			;51c7
	jr nz,L_51DE		;51c8
	ld a,(0d0d3h)		;51ca   ; yendo en horizontal: a menos de una casilla de columna
	and 002h		;51cd
	jr z,L_5217		;51cf
	ld a,(hl)			;51d1   ; la distancia en columnas
	dec hl			;51d2
	sub d			;51d3
	jr nc,L_51D8		;51d4
	neg		;51d6
L_51D8:
	cp 004h		;51d8   ; 4 = una casilla
	jr nc,L_5217		;51da
	jr L_51F4		;51dc
L_51DE:
	ld a,(hl)			;51de   ; misma columna y yendo en vertical: a menos de una casilla de fila
	dec hl			;51df
	cp d			;51e0
	jr nz,L_5217		;51e1
	ld a,(0d0d3h)		;51e3   ; 0xD0D3: el disparo: sentido
	and 002h		;51e6
	jr nz,L_5217		;51e8
	ld a,(hl)			;51ea   ; la distancia en filas
	sub e			;51eb
	jr nc,L_51F0		;51ec
	neg		;51ee
L_51F0:
	cp 004h		;51f0   ; menos de una casilla: le da
	jr nc,L_5217		;51f2
L_51F4:
	ld a,(ix+000h)		;51f4   ; estado 0 (andando): se vuelve huevo
	and a			;51f7
	jr nz,L_51FF		;51f8
	call a_huevo		;51fa   ; El enemigo se vuelve huevo: estado 1, reloj 0x18 y la pieza 0xE0 en su sitio
	jr L_520A		;51fd
L_51FF:
	cp 003h		;51ff   ; ya huevo (1 o 2): sale volando (estado 3)
	jr nc,L_5217		;5201
	ld (ix+000h),003h		;5203   ; estado 3: volando
	call huevo_vuela		;5207   ; El huevo golpeado otra vez sale volando en el sentido del disparo (0xD1F6) y la musica...
L_520A:
	ld a,001h		;520a   ; le dio: el disparo fuera de la sala
	ld (0d21bh),a		;520c   ; 0xD21B: el disparo dio a un enemigo
	ld a,030h		;520f   ; el disparo fuera de la sala (0x30, 0x30)
	ld (0d0d1h),a		;5211   ; 0xD0D1: el disparo: posicion
	ld (0d0d2h),a		;5214
L_5217:
	inc ix		;5217
	ld a,c			;5219   ; el siguiente: 3 bytes (o 8 en los rodadores) y 2 sprites mas
	ld bc,00004h		;521a
	add iy,bc		;521d
	dec bc			;521f   ; BC = 3 (u 8 con C = 1): la entrada siguiente
	and a			;5220
	jr z,L_5226		;5221
	ld bc,00008h		;5223
L_5226:
	pop hl			;5226   ; la entrada siguiente (BC bytes)
	add hl,bc			;5227
	push hl			;5228
	ld hl,0d1feh		;5229   ; y sus dos sprites
	inc (hl)			;522c
	inc (hl)			;522d
	pop hl			;522e
	pop de			;522f
	pop bc			;5230
	djnz L_51C2		;5231   ; todos los enemigos del grupo
	ret			;5233
a_huevo:		; El enemigo se vuelve huevo: estado 1, reloj 0x18 y la pieza 0xE0 en su sitio
	ld (ix+000h),001h		;5234   ; estado 1 con cuenta 24: huevo
	ld (iy+003h),018h		;5238
	ld a,c			;523c   ; los rodadores pierden su marcha y sus sprites
	and a			;523d
	jr z,L_5252		;523e
	push bc			;5240   ; rodador: se guardan los registros
	push de			;5241
	push hl			;5242
	ld bc,00007h		;5243   ; la marcha (byte 7 de la entrada) a 0
	add hl,bc			;5246
	ld (hl),000h		;5247
	ld a,(0d1feh)		;5249   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	call quita_sprite_doble		;524c   ; Los sprites A y A+1 fuera
	pop hl			;524f   ; los registros de antes
	pop de			;5250
	pop bc			;5251
L_5252:
	push hl			;5252   ; la posicion del enemigo
	call entre_casillas		;5253   ; a mitad de casilla: avanza hasta la casilla entera
	pop hl			;5256
	jr nc,L_5261		;5257
	inc hl			;5259   ; el sentido (tercer byte)
	inc hl			;525a
	ld a,(hl)			;525b
	dec hl			;525c
	dec hl			;525d
	call un_paso		;525e   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
L_5261:
	push iy		;5261   ; la posicion del huevo en la tabla de estados
	pop de			;5263
	push bc			;5264
	ld bc,00003h		;5265   ; posicion y sentido a la ficha del huevo
	ldir		;5268
	pop bc			;526a
	call lee_iy_hl		;526b   ; en su casilla
	ld a,0e0h		;526e   ; la pieza del huevo
	jp pinta_casilla		;5270   ; -> Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
huevo_vuela:		; El huevo golpeado otra vez sale volando en el sentido del disparo (0xD1F6) y la musica 0x13
	ld a,(0d1f6h)		;5273
	and a			;5276
	ret nz			;5277
	push bc			;5278
	push de			;5279
	push hl			;527a
	ld (ix+000h),004h		;527b   ; estado 4: volando
	push iy		;527f   ; el sprite en la posicion del huevo
	pop hl			;5281
	call xy_de_hl		;5282   ; 0xD009-0xD00A = la Y y la X del sprite para la posicion de (HL): Y = fila*4-1, X =...
	call lee_iy_pos		;5285   ; y la casilla queda vacia
	push ix		;5288
	call borra_casilla		;528a   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	pop ix		;528d
	ld a,(0d0d3h)		;528f   ; vuela en el sentido del disparo
	ld (0d1f7h),a		;5292
	ld hl,052aah		;5295   ; el sprite 0 con el dibujo de 0x52AA
	xor a			;5298   ; el sprite 0
	call pon_sprite		;5299   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	ld a,001h		;529c   ; 0xD1F6 = 1: hay un huevo volando
	ld (0d1f6h),a		;529e
	ld a,013h		;52a1   ; el sonido del huevo que vuela
	call toca		;52a3   ; Toca el sonido A guardando los registros
	pop hl			;52a6   ; los registros de antes
	pop de			;52a7
	pop bc			;52a8
	ret			;52a9

; ----------------------------------------------------------------------
; DATOS sprite_huevo_vuela: Dibujo y color del huevo que vuela: 0x00 0x00
;   0x52aa..0x52ac  (2 bytes)
DATA_sprite_huevo_vuela:
	defb 070h,00bh	; 52aa

; ======================================================================
; CODIGO 0x52ac..0x54d0  (548 bytes)
; ======================================================================


mueve_fuegos:		; Los fuegos de los dragones (0xD0D7, 6 bytes cada uno) avanzan; al chocar se apagan
	ld a,(0d1fch)		;52ac   ; solo con los dragones despiertos
	and a			;52af
	ret z			;52b0
	ld a,(0d063h)		;52b1   ; 0xD063: cuantos dragones
	and a			;52b4
	ret z			;52b5
	ld b,a			;52b6   ; B = cuantos dragones: un fuego cada uno
	ld iy,0d0d7h		;52b7   ; 0xD0D7: los fuegos de los dragones (6 bytes cada uno)
	ld a,017h		;52bb   ; los fuegos usan los sprites 0x17-0x1A
	ld (0d1feh),a		;52bd   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	call quita_sprite_doble		;52c0   ; Los sprites A y A+1 fuera
	ld a,019h		;52c3   ; y 0x19-0x1A
	call quita_sprite_doble		;52c5   ; Los sprites A y A+1 fuera
L_52C8:
	push bc			;52c8
	ld a,(iy+005h)		;52c9   ; bit 7: fuego encendido
	and 080h		;52cc
	jp z,L_534E		;52ce
	ld a,(iy+005h)		;52d1   ; bit 1: se apago este cuadro; queda en 2 y se libera despues
	and 002h		;52d4
	jr z,L_52E0		;52d6
	ld a,002h		;52d8   ; el bit 1 se queda solo
	ld (iy+005h),a		;52da
	jp L_534E		;52dd
L_52E0:
	push iy		;52e0   ; el fuego avanza dos pasos
	pop hl			;52e2
	call sentido_iy		;52e3   ; 0xD013 = (IY+2): el sentido del personaje
	call avanza_hl		;52e6   ; (HL) avanza dos pasos en el sentido 0xD013
	call xy_de_iy		;52e9   ; HL = la posicion de pantalla de (IY), apuntando a la X
	ld a,(0d1feh)		;52ec   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	call pon_sprite		;52ef   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	ld hl,0d1feh		;52f2   ; un sprite mas
	inc (hl)			;52f5
	ld a,(iy+003h)		;52f6   ; a 0x1C pasos, fuera
	cp 01ch		;52f9
	jr c,L_530B		;52fb
	ld a,(iy+005h)		;52fd   ; la cuenta pasada
	or 002h		;5300   ; el bit 1: apagado
	ld (iy+005h),a		;5302
	ld hl,0d0d6h		;5305   ; un fuego menos
	dec (hl)			;5308
	jr L_534E		;5309
L_530B:
	call lee_iy_de		;530b   ; el fuego como posicion y sentido de trabajo
	ld (0d011h),de		;530e   ; 0xD011: la posicion de trabajo (fila)
	call sentido_iy		;5312   ; 0xD013 = (IY+2): el sentido del personaje
	call delante_libre		;5315   ; delante libre (el agua cuenta como libre)?
	ld a,05ch		;5318   ; el agua delante cuenta como libre
	cp d			;531a
	jr nz,L_531F		;531b
	ld d,000h		;531d
L_531F:
	cp e			;531f
	jr nz,L_5324		;5320
	ld e,000h		;5322
L_5324:
	ld a,d			;5324   ; algo delante: choca
	or e			;5325
	jr nz,L_5346		;5326
	call avanza_uno		;5328   ; avanza; si toca al jugador (menos de una casilla en fila y columna) cuenta 16 mas
	ld hl,(0d011h)		;532b   ; la distancia en filas al jugador
	ld a,(0d018h)		;532e   ; 0xD018: el jugador: fila
	sub l			;5331
	jr nc,L_5336		;5332
	neg		;5334
L_5336:
	cp 004h		;5336   ; menos de una casilla
	jr nc,L_534E		;5338
	ld a,(0d019h)		;533a   ; y en columnas
	sub h			;533d
	jr nc,L_5342		;533e
	neg		;5340
L_5342:
	cp 004h		;5342
	jr nc,L_534E		;5344
L_5346:
	ld a,(iy+003h)		;5346   ; choca: la cuenta 16 mas
	add a,010h		;5349
	ld (iy+003h),a		;534b
L_534E:
	call iy_mas_6		;534e   ; el fuego siguiente (6 bytes)
	pop bc			;5351
	dec b			;5352
	jp nz,L_52C8		;5353
	ret			;5356
apaga_bit0:		; Borra el bit 0 de los B registros de IY (de 6 en 6)
	push bc			;5357   ; B fichas de 6 bytes desde IY
	push iy		;5358
L_535A:
	ld a,(iy+000h)		;535a   ; el bit 0 a 0
	and 0feh		;535d
	ld (iy+000h),a		;535f   ; en el primer byte de cada ficha
	call iy_mas_6		;5362   ; IY += 6
	djnz L_535A		;5365   ; las B fichas
	pop iy		;5367
	pop bc			;5369
	ret			;536a
dragones_miran:		; Los dragones (0xD064) miran si el jugador esta en su fila o columna, y escupen fuego
	ld a,(0c81ch)		;536b   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;536e
	ret nz			;536f
	ld a,(0d25ch)		;5370   ; solo despues de que el jugador se mueva y con los dragones despiertos
	and a			;5373
	ret z			;5374
	ld a,(0d1fch)		;5375   ; y con los dragones despiertos
	and a			;5378
	ret z			;5379
	ld a,(0d063h)		;537a   ; 0xD063: cuantos dragones
	and a			;537d
	ret z			;537e
	ld b,a			;537f   ; B = cuantos dragones
	ld hl,0d064h		;5380   ; 0xD064: los dragones
	ld iy,0d0dch		;5383   ; 0xD0DC: el byte 5 de cada fuego (bit 0: su dragon ve al jugador; bit 7: encendido)
	call apaga_bit0		;5387   ; los bits 0 (ve al jugador) a cero
L_538A:
	ld e,(hl)			;538a   ; posicion (fila, columna) y sentido del dragon
	inc hl			;538b
	ld d,(hl)			;538c
	inc hl			;538d
	ld c,(hl)			;538e   ; C = el sentido
	inc hl			;538f
	ld a,(0d019h)		;5390   ; misma columna (a menos de una casilla)?
	sub d			;5393
	jr nc,L_5398		;5394   ; la distancia en columnas
	neg		;5396
L_5398:
	and 0fch		;5398
	call z,mira_vertical		;539a   ; El jugador en la columna del dragon: si este mira arriba o abajo hacia el, bit 0...
	ld a,(0d018h)		;539d   ; misma fila?
	sub e			;53a0
	jr nc,L_53A5		;53a1   ; la distancia en filas
	neg		;53a3
L_53A5:
	and 0fch		;53a5
	call z,mira_horizontal		;53a7   ; El jugador en la fila del dragon: si este mira a izquierda o derecha hacia el, bit 0
	call iy_mas_6		;53aa   ; IY += 6
	djnz L_538A		;53ad   ; todos los dragones
	ld a,(0d063h)		;53af   ; 0xD063: cuantos dragones
	ld b,a			;53b2
	ld hl,0d0dch		;53b3   ; los bytes 5 de los fuegos otra vez
	ld ix,0d127h		;53b6   ; 0xD127: estados de los dragones
L_53BA:
	ld a,(0d0d6h)		;53ba   ; como mucho 4 fuegos a la vez
	cp 004h		;53bd
	ret nc			;53bf
	ld a,(ix+000h)		;53c0   ; el dragon en juego (estado 0), que ve al jugador, sin fuego encendido ni apagandose
	and a			;53c3
	jr nz,L_53D8		;53c4
	ld a,(hl)			;53c6   ; que ve al jugador
	and 001h		;53c7
	jr z,L_53D8		;53c9
	ld a,(hl)			;53cb   ; y que no tiene ya el fuego encendido
	and 080h		;53cc
	jr nz,L_53D8		;53ce
	ld a,(hl)			;53d0   ; ni uno que se esta apagando (bit 1)
	and 002h		;53d1
	jr nz,L_53D8		;53d3
	call escupe_fuego		;53d5   ; Sale un fuego desde el dragon en su sentido, la musica 5
L_53D8:
	inc ix		;53d8   ; el dragon siguiente
	ld de,00006h		;53da   ; y su fuego (6 bytes)
	add hl,de			;53dd
	djnz L_53BA		;53de
	ld a,(0d063h)		;53e0   ; B = cuantos dragones
	ld b,a			;53e3
	ld hl,0d0dch		;53e4
L_53E7:
	ld a,(hl)			;53e7   ; los fuegos apagados (bit 1 sin el 7) quedan libres
	and 080h		;53e8
	jr nz,L_53F3		;53ea
	ld a,(hl)			;53ec   ; con el bit 1
	and 002h		;53ed
	jr z,L_53F3		;53ef
	xor a			;53f1   ; la ficha libre (0)
	ld (hl),a			;53f2
L_53F3:
	ld de,00006h		;53f3   ; el fuego siguiente
	add hl,de			;53f6
	djnz L_53E7		;53f7
	ret			;53f9
mira_vertical:		; El jugador en la columna del dragon: si este mira arriba o abajo hacia el, bit 0 (escupira)
	ld a,c			;53fa   ; el dragon mirando en vertical (sentido 1 o 5)
	and 002h		;53fb
	ret nz			;53fd
	ld a,(0d018h)		;53fe   ; el jugador arriba (1) o abajo (5)
	sub e			;5401
	ld a,c			;5402   ; C = el sentido del dragon
	jr c,L_5409		;5403
	cp 005h		;5405   ; jugador mas abajo: tiene que mirar abajo
	jr L_541E		;5407
L_5409:
	cp 001h		;5409   ; mas arriba: tiene que mirar arriba
	jr L_541E		;540b
mira_horizontal:		; El jugador en la fila del dragon: si este mira a izquierda o derecha hacia el, bit 0
	ld a,c			;540d   ; mirando en horizontal (3 o 7)
	and 002h		;540e
	ret z			;5410
	ld a,(0d019h)		;5411   ; a la izquierda (7) o a la derecha (3)
	sub d			;5414
	ld a,c			;5415
	jr c,L_541C		;5416
	cp 003h		;5418   ; jugador a la derecha: mirando a la derecha
	jr L_541E		;541a
L_541C:
	cp 007h		;541c   ; a la izquierda: mirando a la izquierda
L_541E:
	ret nz			;541e   ; mira a otro lado: no le ve
	ld a,(iy+000h)		;541f   ; lo ve: bit 0
	or 001h		;5422
	ld (iy+000h),a		;5424
	ret			;5427
escupe_fuego:		; Sale un fuego desde el dragon en su sentido, la musica 5
	push bc			;5428
	push hl			;5429
	and a			;542a   ; IY = la ficha del fuego (6 bytes antes)
	ld de,00005h		;542b   ; la ficha del fuego: HL - 5
	sbc hl,de		;542e
	push hl			;5430
	pop iy		;5431
	ex de,hl			;5433
	ld hl,0d064h		;5434   ; copia posicion y sentido del dragon al fuego
	ld a,(0d063h)		;5437   ; 0xD063: cuantos dragones
	sub b			;543a   ; el dragon numero (cuantos - B)
	ld c,a			;543b
	add a,a			;543c   ; x 3 bytes
	add a,c			;543d
	ld b,000h		;543e
	ld c,a			;5440
	add hl,bc			;5441
	ld bc,00003h		;5442
	ldir		;5445   ; posicion (2 bytes) y sentido al fuego
	ex de,hl			;5447
	call lee_iy_pos		;5448   ; 0xD011 = la palabra de (IY): la posicion de trabajo
	ex de,hl			;544b
	call sentido_iy		;544c   ; 0xD013 = (IY+2): el sentido del personaje
	srl a		;544f   ; la cuenta de partida del fuego segun el sentido (tabla 0x54D0)
	ld hl,054d0h		;5451
	ld b,000h		;5454   ; la tabla 0x54D0 por el sentido / 2
	ld c,a			;5456
	add hl,bc			;5457
	ld a,(hl)			;5458
	ld (iy+003h),a		;5459
	call delante_libre		;545c   ; delante del dragon libre (el agua cuenta como libre)?
	ld a,05ch		;545f   ; agua (0x5C)
	cp d			;5461   ; el agua delante cuenta como libre
	jr nz,L_5466		;5462
	ld d,000h		;5464
L_5466:
	cp e			;5466
	jr nz,L_546B		;5467
	ld e,000h		;5469
L_546B:
	ld a,d			;546b   ; algo delante: no sale
	or e			;546c
	jr nz,L_54CD		;546d
	push iy		;546f   ; el fuego avanza medio paso
	pop hl			;5471
	call avanza_hl		;5472   ; (HL) avanza dos pasos en el sentido 0xD013
	ex de,hl			;5475
	call lee_iy_pos		;5476   ; 0xD011 = la palabra de (IY): la posicion de trabajo
	ex de,hl			;5479
	call delante_libre		;547a   ; Lo que hay delante, con el cofre y las piezas 1 como libres (DE)
	ld a,05ch		;547d   ; el agua otra vez libre
	cp d			;547f
	jr nz,L_5484		;5480
	ld d,000h		;5482
L_5484:
	cp e			;5484
	jr nz,L_5489		;5485
	ld e,000h		;5487
L_5489:
	ld a,d			;5489   ; algo delante: se queda donde esta
	or e			;548a
	jr nz,L_54B4		;548b
	push iy		;548d   ; y otro mas si cabe
	pop hl			;548f
	call lee_iy_de		;5490   ; DE = la palabra de (IY)
	call avanza_hl		;5493   ; (HL) avanza dos pasos en el sentido 0xD013
	call lee_iy_hl		;5496   ; HL = la palabra de (IY)
	call pon_iy_de		;5499   ; (IY) = DE
	ld a,(0d018h)		;549c   ; si da al jugador, la cuenta 16 mas
	sub l			;549f   ; la distancia en filas al jugador
	jr nc,L_54A4		;54a0
	neg		;54a2
L_54A4:
	cp 004h		;54a4   ; menos de una casilla
	jr nc,L_54BC		;54a6
	ld a,(0d019h)		;54a8   ; 0xD019: el jugador: columna
	sub h			;54ab   ; y en columnas
	jr nc,L_54B0		;54ac
	neg		;54ae
L_54B0:
	cp 004h		;54b0
	jr nc,L_54BC		;54b2
L_54B4:
	ld a,(iy+003h)		;54b4   ; la cuenta del fuego + 16
	add a,010h		;54b7
	ld (iy+003h),a		;54b9
L_54BC:
	ld hl,0d0d6h		;54bc   ; un fuego mas, encendido (bit 7)
	inc (hl)			;54bf
	ld a,(iy+005h)		;54c0   ; el bit 7 de la ficha: encendido
	or 080h		;54c3
	ld (iy+005h),a		;54c5
	ld a,005h		;54c8   ; el sonido del fuego
	call toca		;54ca   ; Toca el sonido A guardando los registros
L_54CD:
	pop hl			;54cd
	pop bc			;54ce
	ret			;54cf

; ----------------------------------------------------------------------
; DATOS velocidad_fuego: El reloj del fuego segun el sentido: 4 valores
;   0x54d0..0x54d4  (4 bytes)
DATA_velocidad_fuego:
	defb 014h,00ch,018h,010h	; 54d0

; ======================================================================
; CODIGO 0x54d4..0x5682  (430 bytes)
; ======================================================================


despiertan_dragones:		; Al coger el ultimo corazon, los dragones despiertan: su pieza cambia (0xB0, 0xB4, 0xB2 segun el sentido)
	ld a,(0c81ch)		;54d4   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;54d7
	jr nz,L_54DF		;54d8   ; en la sala BONUS despiertan ya; si no, al abrirse el cofre
	ld a,(0d1f3h)		;54da   ; 0xD1F3: el cofre abierto
	and a			;54dd
	ret z			;54de
L_54DF:
	ld a,(0d1fch)		;54df   ; una vez
	and a			;54e2
	ret nz			;54e3
	ld a,(0d063h)		;54e4   ; 0xD063: cuantos dragones
	and a			;54e7
	ret z			;54e8
	ld b,a			;54e9
	ld hl,0d064h		;54ea   ; 0xD064: los dragones
	ld ix,0d127h		;54ed   ; 0xD127: estados de los dragones
L_54F1:
	push ix		;54f1
	ld e,(hl)			;54f3   ; la posicion (2 bytes) y el sentido del dragon
	inc hl			;54f4
	ld d,(hl)			;54f5
	inc hl			;54f6
	ld c,(hl)			;54f7
	inc hl			;54f8
	ld a,(ix+000h)		;54f9   ; los dragones en juego que no miran arriba
	and a			;54fc
	jr nz,L_5518		;54fd
	ld a,c			;54ff
	cp 001h		;5500
	jr z,L_5518		;5502
	ld c,0b0h		;5504   ; 0xB0 a la derecha, 0xB4 abajo, 0xB2 a la izquierda
	cp 003h		;5506
	jr z,L_5512		;5508
	ld c,0b4h		;550a
	cp 005h		;550c
	jr z,L_5512		;550e
	ld c,0b2h		;5510
L_5512:
	ld a,c			;5512
	ex de,hl			;5513
	call pinta_casilla		;5514   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ex de,hl			;5517
L_5518:
	pop ix		;5518
	inc ix		;551a
	djnz L_54F1		;551c
	ld a,001h		;551e   ; despiertos
	ld (0d1fch),a		;5520
	ret			;5523
mirada_medusa:		; El jugador queda en la linea de una medusa: musica 4 y el rayo vuela hacia el (0xD0CA) hasta que muere
	ld a,(0d213h)		;5524   ; la primera vez, el rayo sale de la medusa
	and a			;5527
	call z,rayo_sale		;5528   ; Busca la medusa que le ve, la mas cercana, y lanza el rayo hacia el jugador
L_552B:
	call sprite_rayo		;552b   ; El sprite del rayo (0x16)
	call choques		;552e   ; El jugador contra enemigos, medusas, dragones, el rayo, los fuegos y los premios
	ld a,(0d210h)		;5531   ; 0xD210: el jugador muere
	and a			;5534
	jp nz,muere		;5535   ; -> El jugador muere: musica 7, parpadea, da vueltas (0x6120) y pierde una vida; luego el...
	ld a,(0d0cch)		;5538   ; el rayo avanza un paso por cuadro hasta tocar al jugador
	ld hl,0d0cah		;553b   ; 0xD0CA: el rayo de la medusa: posicion
	call un_paso		;553e   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
	ld b,001h		;5541   ; 1 cuadros
	call espera_b		;5543   ; Espera B cuadros
	jr L_552B		;5546
sprite_rayo:		; El sprite del rayo (0x16)
	ld hl,0d0cah		;5548   ; 0xD0CA: el rayo de la medusa: posicion
	call xy_de_hl		;554b   ; 0xD009-0xD00A = la Y y la X del sprite para la posicion de (HL): Y = fila*4-1, X =...
	ld hl,0d0cdh		;554e   ; 0xD0CD: el sprite del rayo (dibujo y color)
	ld a,016h		;5551
	jp pon_sprite		;5553   ; -> El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
rayo_sale:		; Busca la medusa que le ve, la mas cercana, y lanza el rayo hacia el jugador
	ld a,004h		;5556   ; el sonido 4
	call toca		;5558   ; Toca el sonido A guardando los registros
	ld a,001h		;555b   ; rayo lanzado
	ld (0d213h),a		;555d   ; 0xD213: el rayo ya lanzado
	ld ix,0d214h		;5560   ; las medusas que le ven (+2 a 1) a la lista 0xD214
	ld a,(0d082h)		;5564   ; 0xD082: cuantas medusas
	ld b,a			;5567
	ld c,000h		;5568
	ld hl,0d085h		;556a
L_556D:
	ld a,(hl)			;556d   ; solo las que le ven (el tercer byte de la entrada no es 0)
	and a			;556e
	jr z,L_5582		;556f
	push hl			;5571   ; cuenta una mas
	inc c			;5572
	dec hl			;5573   ; su posicion (los 2 bytes de antes) a la lista de 0xD214
	ld a,(hl)			;5574
	ld (ix+001h),a		;5575
	dec hl			;5578
	ld a,(hl)			;5579
	ld (ix+000h),a		;557a
	inc ix		;557d
	inc ix		;557f
	pop hl			;5581
L_5582:
	inc hl			;5582   ; la medusa siguiente (3 bytes)
	inc hl			;5583
	inc hl			;5584
	djnz L_556D		;5585
	ld a,c			;5587   ; si hay mas de una, la mas cercana en fila y en columna
	dec a			;5588
	jr z,L_559F		;5589
	ld ix,0d214h		;558b
	ld a,(0d018h)		;558f   ; 0xD018: el jugador: fila
	ld c,a			;5592
	call la_mas_cerca		;5593   ; Se queda con la medusa mas cercana en ese eje
	inc ix		;5596
	ld a,(0d019h)		;5598   ; 0xD019: el jugador: columna
	ld c,a			;559b
	call la_mas_cerca		;559c   ; Se queda con la medusa mas cercana en ese eje
L_559F:
	ld hl,(0d214h)		;559f
	ld (0d0cah),hl		;55a2   ; 0xD0CA: el rayo de la medusa: posicion
	ld a,02ch		;55a5   ; el dibujo del rayo: 0x2C en horizontal
	ld (0d0cdh),a		;55a7   ; 0xD0CD: el sprite del rayo (dibujo y color)
	ld a,(0d019h)		;55aa   ; misma columna? si no, en horizontal: 7 izquierda o 3 derecha
	cp h			;55ad
	jr z,L_55B8		;55ae
	ld a,007h		;55b0
	jr c,L_55C7		;55b2
	ld a,003h		;55b4
	jr L_55C7		;55b6
L_55B8:
	ld a,030h		;55b8   ; en vertical: el dibujo 0x30, 1 arriba o 5 abajo
	ld (0d0cdh),a		;55ba   ; 0xD0CD: el sprite del rayo (dibujo y color)
	ld a,(0d018h)		;55bd   ; 0xD018: el jugador: fila
	cp l			;55c0
	ld a,001h		;55c1
	jr c,L_55C7		;55c3
	ld a,005h		;55c5
L_55C7:
	ld (0d0cch),a		;55c7   ; 0xD0CC: el rayo de la medusa: sentido
	ld (0d013h),a		;55ca   ; 0xD013: el sentido de trabajo
	ld hl,0d0cah		;55cd   ; sale a medio paso de la medusa
	call avanza_hl		;55d0   ; (HL) avanza dos pasos en el sentido 0xD013
	ld hl,(0d0cah)		;55d3   ; 0xD0CA: el rayo de la medusa: posicion
	ret			;55d6
la_mas_cerca:		; Se queda con la medusa mas cercana en ese eje
	ld a,(ix+000h)		;55d7   ; las dos iguales: nada
	cp (ix+002h)		;55da
	ret z			;55dd
	ld a,c			;55de   ; la distancia de la primera y la de la segunda al jugador
	sub (ix+000h)		;55df
	jr nc,L_55E6		;55e2
	neg		;55e4
L_55E6:
	ld b,a			;55e6
	ld a,c			;55e7
	sub (ix+002h)		;55e8
	jr nc,L_55EF		;55eb
	neg		;55ed
L_55EF:
	sub b			;55ef   ; la segunda mas cerca: pasa a ser la elegida
	ret nc			;55f0
	ld hl,(0d216h)		;55f1
	ld (0d214h),hl		;55f4
	ret			;55f7
tecla_stop:		; STOP (fila 7, bit 4) mata al jugador: rendirse en una sala sin salida
	ld a,(0c819h)		;55f8   ; ni en la demostracion ni en la sala BONUS
	and a			;55fb
	ret nz			;55fc
	ld a,(0c81ch)		;55fd   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5600
	ret nz			;5601
	ld a,007h		;5602
	call lee_fila		;5604   ; SNSMAT de la fila A, leida dos veces hasta que coincide; A = teclas pulsadas a 1
	and 010h		;5607   ; STOP: el jugador muere (se repite la ronda)
	ret z			;5609
	ld a,001h		;560a
	ld (0d210h),a		;560c   ; 0xD210: el jugador muere
	ret			;560f
lee_fila:		; SNSMAT de la fila A, leida dos veces hasta que coincide; A = teclas pulsadas a 1
	ld c,a			;5610
L_5611:
	ld a,c			;5611   ; dos lecturas iguales seguidas
	push bc			;5612
	call 00141h		;5613   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	pop bc			;5616
	push af			;5617
	ld a,c			;5618
	push bc			;5619
	call 00141h		;561a   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	pop bc			;561d
	ld b,a			;561e
	pop af			;561f
	cp b			;5620
	jr nz,L_5611		;5621
	cpl			;5623   ; pulsada = 1
	ret			;5624
choques:		; El jugador contra enemigos, medusas, dragones, el rayo, los fuegos y los premios
	ld a,(0c81ch)		;5625   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5628
	ret nz			;5629
	call coge_corazones		;562a   ; Corazones y marcas: 0xD1F4 cuenta los corazones; las marcas que tocan dan su poder
	call coge_huevo_b		;562d   ; TYPE B: si el jugador o el disparo pasan por uno de los 4 huevos de 0xD1DE, se lo lleva...
	ld a,(0d025h)		;5630   ; 0xD025: cuantas serpientes verdes
	ld hl,0d026h		;5633   ; 0xD026: las serpientes verdes
	ld ix,0d113h		;5636   ; 0xD113: estados de las serpientes
	call toca_grupo		;563a   ; Si el jugador esta a menos de 4 de algun enemigo del grupo HL (en estado 0), muere
	ld a,(0d044h)		;563d   ; 0xD044: cuantas calaveras
	ld hl,0d045h		;5640   ; 0xD045: las calaveras
	ld ix,0d11dh		;5643   ; 0xD11D: estados de las calaveras
	call toca_grupo		;5647   ; Si el jugador esta a menos de 4 de algun enemigo del grupo HL (en estado 0), muere
	ld a,(0d082h)		;564a   ; 0xD082: cuantas medusas
	ld hl,0d083h		;564d   ; 0xD083: las medusas
	ld ix,05682h		;5650   ; las medusas con una tabla de estados fija a 0
	call toca_grupo		;5654   ; Si el jugador esta a menos de 4 de algun enemigo del grupo HL (en estado 0), muere
	ld a,(0d063h)		;5657   ; 0xD063: cuantos dragones
	ld hl,0d064h		;565a   ; 0xD064: los dragones
	ld ix,0d127h		;565d   ; 0xD127: estados de los dragones
	call toca_grupo		;5661   ; Si el jugador esta a menos de 4 de algun enemigo del grupo HL (en estado 0), muere
	ld a,(0d0a1h)		;5664   ; 0xD0A1: cuantos rodadores
	ld hl,0d0a2h		;5667   ; 0xD0A2: los rodadores (8 bytes cada uno)
	ld ix,0d131h		;566a   ; 0xD131: estados de los rodadores
	call toca_grupo8		;566e   ; Igual con entradas de 8 bytes (0xD0A2)
	ld a,001h		;5671   ; el rayo de la medusa, como un enemigo mas
	ld hl,0d0cah		;5673   ; 0xD0CA: el rayo de la medusa: posicion
	call toca_grupo		;5676   ; Si el jugador esta a menos de 4 de algun enemigo del grupo HL (en estado 0), muere
	call toca_fuego		;5679   ; Si un fuego encendido esta a menos de 4 del jugador, muere
	call medusa_alineada		;567c   ; Para cada medusa: si el jugador esta en su fila o su columna, sin nada por medio
	jp aplasta		;567f   ; -> Si el jugador va encima de un huevo que se mueve, muere

; ----------------------------------------------------------------------
; DATOS estados_medusas: Los estados de las medusas: siempre 0 (las medusas no
;   cambian)
;   0x5682..0x568c  (10 bytes)
DATA_estados_medusas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5682  ..........

; ======================================================================
; CODIGO 0x568c..0x5c7f  (1523 bytes)
; ======================================================================


choques_fuegos:		; Los fuegos tocan al jugador
	ld a,(0c81ch)		;568c   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;568f
	ret nz			;5690
	call toca_fuego		;5691   ; Si un fuego encendido esta a menos de 4 del jugador, muere
coge_huevo_b:		; TYPE B: si el jugador o el disparo pasan por uno de los 4 huevos de 0xD1DE, se lo lleva (el premio 0xD25E sube)
	ld a,(0c81ah)		;5694   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;5697
	ret z			;5698
	ld b,004h		;5699
	ld ix,0d1deh		;569b   ; 0xD1DE: los 4 huevos del TYPE B
L_569F:
	ld e,(ix+000h)		;569f   ; el jugador o el disparo en la casilla de un huevo?
	ld d,(ix+001h)		;56a2
	ld hl,(0d018h)		;56a5   ; 0xD018: el jugador: fila
	and a			;56a8
	sbc hl,de		;56a9
	jr z,L_56C1		;56ab
	ld a,(0d0cfh)		;56ad   ; 0xD0CF: el disparo en vuelo (0 no, 2 chocando)
	and a			;56b0
	jr z,L_56BA		;56b1
	ld hl,(0d0d1h)		;56b3   ; 0xD0D1: el disparo: posicion
	sbc hl,de		;56b6
	jr z,L_56C1		;56b8
L_56BA:
	inc ix		;56ba
	inc ix		;56bc
	djnz L_569F		;56be
	ret			;56c0
L_56C1:
	ld (ix+000h),000h		;56c1   ; el huevo se recoge: su casilla muestra la pieza 0xF0 + 4n
	ld (ix+001h),000h		;56c5
	ex de,hl			;56c9
	ld a,004h		;56ca
	sub b			;56cc
	add a,a			;56cd
	add a,a			;56ce
	add a,0f0h		;56cf
	call pinta_casilla		;56d1   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ld a,(0d25eh)		;56d4   ; el premio sube B
	add a,b			;56d7
	ld (0d25eh),a		;56d8   ; 0xD25E: el premio de la ronda
	ld a,00dh		;56db   ; el sonido del premio
	jp toca		;56dd   ; -> Toca el sonido A guardando los registros
coge_corazones:		; Corazones y marcas: 0xD1F4 cuenta los corazones; las marcas que tocan dan su poder
	ld a,(0d1f2h)		;56e0   ; 0xD1F2: los corazones que quedan
	and a			;56e3
	call z,abre_cofre		;56e4   ; Todos los corazones: 0xD1F3 = 1 y el cofre (0xD1C7) se pinta abierto (pieza 0x0C)
	xor a			;56e7   ; las 3 marcas, de una en una
	ld (0d234h),a		;56e8   ; 0xD234: la marca que toca
	ld hl,0d235h		;56eb   ; 0xD235: las 3 marcas de la ronda
	ld b,000h		;56ee
	call mira_marca		;56f0   ; Si la marca de HL toca ahora (su numero = corazones cogidos): suma su poder
	ld hl,0d236h		;56f3
	ld b,001h		;56f6
	call mira_marca		;56f8   ; Si la marca de HL toca ahora (su numero = corazones cogidos): suma su poder
	ld hl,0d237h		;56fb
	ld b,002h		;56fe
mira_marca:		; Si la marca de HL toca ahora (su numero = corazones cogidos): suma su poder
	ld a,(hl)			;5700   ; bits 6-7: el tipo (0 = no hay marca)
	ld c,a			;5701   ; la marca
	and 0c0h		;5702
	ret z			;5704
	ex de,hl			;5705
	ld hl,0d1f4h		;5706   ; 0xD1F4: los corazones cogidos
	ld a,c			;5709   ; bits 0-5: tras que corazon se da
	and 03fh		;570a   ; el numero de corazon de la marca
	cp (hl)			;570c
	jr nz,marca_proxima		;570d   ; -> La marca que toca en el proximo corazon parpadea (bit 0 en 0xD238)
	ld a,00fh		;570f   ; toca ahora: el sonido 15
	call toca		;5711   ; Toca el sonido A guardando los registros
	ld a,c			;5714   ; un poder mas del tipo (puente, flecha o bloque) y uno mas en total
	rlca			;5715
	rlca			;5716
	and 003h		;5717
	dec a			;5719   ; tipo 1, 2 o 3 -> 0xD231, 0xD232 o 0xD233
	ld hl,0d231h		;571a   ; 0xD231: los puentes
	push bc			;571d
	ld b,000h		;571e
	ld c,a			;5720
	add hl,bc			;5721
	pop bc			;5722
	inc (hl)			;5723   ; uno mas de ese poder
	ld hl,0d22eh		;5724   ; 0xD22E: los poderes guardados
	inc (hl)			;5727
	ex de,hl			;5728
	xor a			;5729   ; la marca se gasta y queda fija en la fila de abajo (bit 1)
	ld (hl),a			;572a
	ld hl,0d238h		;572b   ; y deja de parpadear: bits 0-1 a 2
	ld c,b			;572e   ; B = el numero de la marca
	ld b,000h		;572f
	add hl,bc			;5731
	ld a,(hl)			;5732
	and 0fch		;5733
	or 002h		;5735
	ld (hl),a			;5737
	ret			;5738
marca_proxima:		; La marca que toca en el proximo corazon parpadea (bit 0 en 0xD238)
	dec a			;5739   ; la del corazon siguiente parpadea (bit 0)
	cp (hl)			;573a
	ret nz			;573b
	ld a,001h		;573c   ; 0xD234 = 1: la marca que toca parpadea
	ld (0d234h),a		;573e   ; 0xD234: la marca que toca
	ld hl,0d238h		;5741   ; 0xD238: las marcas que parpadean
	ld c,b			;5744
	ld b,000h		;5745
	add hl,bc			;5747
	ld a,(hl)			;5748
	and 0fch		;5749
	or 001h		;574b
	ld (hl),a			;574d
	ret			;574e
aplasta:		; Si el jugador va encima de un huevo que se mueve, muere
	ld a,(0d229h)		;574f   ; 0xD229: el jugador montado en el huevo
	and a			;5752
	ret z			;5753
	ld a,(0d220h)		;5754   ; montado en un huevo que ya no flota: muere
	and a			;5757
	ret nz			;5758
	ld a,001h		;5759
	ld (0d210h),a		;575b   ; 0xD210: el jugador muere
	ret			;575e
toca_grupo:		; Si el jugador esta a menos de 4 de algun enemigo del grupo HL (en estado 0), muere
	and a			;575f
	ret z			;5760
	ld b,a			;5761
L_5762:
	ld e,(hl)			;5762
	inc hl			;5763
	ld d,(hl)			;5764
	inc hl			;5765
	inc hl			;5766
	ld a,(ix+000h)		;5767   ; solo los enemigos en juego (estado 0)
	and a			;576a
	jr nz,L_578B		;576b
	ld a,(0d018h)		;576d   ; misma fila (menos de una casilla)?
	sub e			;5770
	jr nc,L_5775		;5771
	neg		;5773
L_5775:
	and 0fch		;5775
	jr nz,L_578B		;5777
	ld a,(0d019h)		;5779   ; y misma columna: le toca, muere
	sub d			;577c
	jr nc,L_5781		;577d
	neg		;577f
L_5781:
	and 0fch		;5781
	jr nz,L_578B		;5783
	ld a,001h		;5785
	ld (0d210h),a		;5787   ; 0xD210: el jugador muere
	ret			;578a
L_578B:
	inc ix		;578b
	djnz L_5762		;578d
	ret			;578f
toca_grupo8:		; Igual con entradas de 8 bytes (0xD0A2)
	and a			;5790
	ret z			;5791
	ld b,a			;5792
L_5793:
	ld e,(hl)			;5793
	inc hl			;5794
	ld d,(hl)			;5795
	push bc			;5796
	ld bc,00007h		;5797   ; entradas de 8 bytes
	add hl,bc			;579a
	pop bc			;579b
	ld a,(ix+000h)		;579c
	and a			;579f
	jr nz,L_57C0		;57a0
	ld a,(0d018h)		;57a2   ; 0xD018: el jugador: fila
	sub e			;57a5
	jr nc,L_57AA		;57a6
	neg		;57a8
L_57AA:
	and 0fch		;57aa
	jr nz,L_57C0		;57ac
	ld a,(0d019h)		;57ae   ; 0xD019: el jugador: columna
	sub d			;57b1
	jr nc,L_57B6		;57b2
	neg		;57b4
L_57B6:
	and 0fch		;57b6
	jr nz,L_57C0		;57b8
	ld a,001h		;57ba
	ld (0d210h),a		;57bc   ; 0xD210: el jugador muere
	ret			;57bf
L_57C0:
	inc ix		;57c0
	djnz L_5793		;57c2
	ret			;57c4
toca_fuego:		; Si un fuego encendido esta a menos de 4 del jugador, muere
	ld a,(0d063h)		;57c5   ; 0xD063: cuantos dragones
	and a			;57c8
	ret z			;57c9
	ld b,a			;57ca
	ld c,000h		;57cb
	ld iy,0d0d7h		;57cd   ; 0xD0D7: los fuegos de los dragones (6 bytes cada uno)
L_57D1:
	ld a,(iy+005h)		;57d1   ; los fuegos encendidos
	and 080h		;57d4
	jr z,L_57F6		;57d6
	ld a,(0d018h)		;57d8   ; a menos de una casilla en fila y columna: le quema
	sub (iy+000h)		;57db
	jr nc,L_57E2		;57de
	neg		;57e0
L_57E2:
	cp 004h		;57e2
	jr nc,L_57F6		;57e4
	ld a,(0d019h)		;57e6   ; 0xD019: el jugador: columna
	sub (iy+001h)		;57e9
	jr nc,L_57F0		;57ec
	neg		;57ee
L_57F0:
	cp 004h		;57f0
	jr nc,L_57F6		;57f2
	ld c,001h		;57f4
L_57F6:
	call iy_mas_6		;57f6   ; IY += 6
	djnz L_57D1		;57f9
	ld a,c			;57fb
	and a			;57fc
	ret z			;57fd
	ld a,001h		;57fe
	ld (0d210h),a		;5800   ; 0xD210: el jugador muere
	ret			;5803
medusa_alineada:		; Para cada medusa: si el jugador esta en su fila o su columna, sin nada por medio
	ld a,(0d082h)		;5804   ; 0xD082: cuantas medusas
	and a			;5807
	ret z			;5808
	ld b,a			;5809
	ld hl,0d085h		;580a   ; las marcas de "le ve" a cero
L_580D:
	ld (hl),000h		;580d
	inc hl			;580f
	inc hl			;5810
	inc hl			;5811
	dec a			;5812
	jr nz,L_580D		;5813
	ld hl,0d083h		;5815   ; 0xD083: las medusas
L_5818:
	ld e,(hl)			;5818
	inc hl			;5819
	ld d,(hl)			;581a
	inc hl			;581b
	ld a,(0d018h)		;581c   ; misma fila que el jugador?
	cp e			;581f
	call z,medusa_misma_fila		;5820   ; El jugador en la fila de la medusa: recorre de uno a otro mirando si algo tapa
	ld a,(0d019h)		;5823   ; misma columna?
	cp d			;5826
	call z,medusa_misma_columna		;5827   ; El jugador en la columna de la medusa: igual por columnas
	inc hl			;582a
	djnz L_5818		;582b
	ret			;582d
medusa_misma_fila:		; El jugador en la fila de la medusa: recorre de uno a otro mirando si algo tapa
	push bc			;582e
	push hl			;582f
	ld hl,(0d018h)		;5830   ; 0xD018: el jugador: fila
	ld a,h			;5833   ; recorre de izquierda a derecha (3): de la columna menor a la mayor
	cp d			;5834
	jr c,L_5838		;5835
	ex de,hl			;5837
L_5838:
	ld a,003h		;5838
	ld iy,0d012h		;583a   ; 0xD012: la posicion de trabajo (columna)
	jr nada_en_medio		;583e   ; -> Avanza desde el de arriba (o izquierda) hasta el otro; si solo hay suelo (0 o 0x5C), le...
medusa_misma_columna:		; El jugador en la columna de la medusa: igual por columnas
	push bc			;5840
	push hl			;5841
	ld hl,(0d018h)		;5842   ; 0xD018: el jugador: fila
	ld a,l			;5845   ; de arriba abajo (5): de la fila menor a la mayor
	cp e			;5846
	jr c,L_584A		;5847
	ex de,hl			;5849
L_584A:
	ld d,e			;584a
	ld a,005h		;584b
	ld iy,0d011h		;584d   ; 0xD011: la posicion de trabajo (fila)
nada_en_medio:		; Avanza desde el de arriba (o izquierda) hasta el otro; si solo hay suelo (0 o 0x5C), le ve (0xD211)
	dec d			;5851   ; hasta una casilla antes del otro
	dec d			;5852
	dec d			;5853
	dec d			;5854
	ld (0d013h),a		;5855   ; 0xD013: el sentido de trabajo
	ld (0d011h),hl		;5858   ; 0xD011: la posicion de trabajo (fila)
L_585B:
	ld a,(iy+000h)		;585b   ; llegado: nada en medio
	cp d			;585e
	jr z,L_587D		;585f
	push de			;5861
	call delante_libre		;5862   ; las dos piezas de delante: solo suelo (0) o agua (0x5C) dejan ver
	push de			;5865
	pop bc			;5866
	pop de			;5867
	ld a,b			;5868
	and a			;5869
	jr z,L_5870		;586a
	cp 05ch		;586c
	jr nz,L_5885		;586e
L_5870:
	ld a,c			;5870
	and a			;5871
	jr z,L_5878		;5872
	cp 05ch		;5874
	jr nz,L_5885		;5876
L_5878:
	call avanza_uno		;5878   ; un paso mas
	jr L_585B		;587b
L_587D:
	pop hl			;587d   ; nada tapa: la medusa le ve
	push hl			;587e
	ld a,001h		;587f
	ld (hl),a			;5881
	ld (0d211h),a		;5882   ; 0xD211: la medusa le ve
L_5885:
	pop hl			;5885
	pop bc			;5886
	ret			;5887
sentidos_hacia_jugador:		; Ordena en 0xD20C los 4 sentidos para ir hacia el jugador (primero el eje mas largo, el de ahora al final)
	ld a,(0c81ch)		;5888   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;588b
	jp nz,sentidos_azar		;588c   ; -> En la sala BONUS: los sentidos de 0xD20C, el de ahora y su contrario, cruzados al azar
	push bc			;588f
	push de			;5890
	push hl			;5891
	ld ix,0d208h		;5892
	ld hl,(0d011h)		;5896   ; D = la distancia en columnas, E = en filas (con su signo en IX)
	ld de,(0d018h)		;5899   ; 0xD018: el jugador: fila
	ld a,d			;589d
	sub h			;589e
	ld d,a			;589f
	ld (ix+001h),000h		;58a0
	ld (ix+003h),002h		;58a4   ; jugador a la derecha: 3 antes que 7
	jr nc,L_58B5		;58a8
	neg		;58aa
	ld d,a			;58ac
	ld (ix+001h),002h		;58ad   ; a la izquierda: 7 antes que 3
	ld (ix+003h),000h		;58b1
L_58B5:
	ld a,e			;58b5
	sub l			;58b6
	ld e,a			;58b7
	ld (ix+000h),002h		;58b8   ; jugador abajo: 5 antes que 1
	ld (ix+002h),000h		;58bc
	jr nc,L_58CD		;58c0
	neg		;58c2
	ld e,a			;58c4
	ld (ix+000h),000h		;58c5   ; arriba: 1 antes que 5
	ld (ix+002h),002h		;58c9
L_58CD:
	ld a,d			;58cd   ; el eje con mas distancia va primero
	cp e			;58ce
	inc (ix+000h)		;58cf
	inc (ix+002h)		;58d2
	jr nc,L_58E3		;58d5
	dec (ix+000h)		;58d7
	dec (ix+002h)		;58da
	inc (ix+001h)		;58dd
	inc (ix+003h)		;58e0
L_58E3:
	ld hl,0d208h		;58e3   ; de los rangos (0-3) a la lista 0xD20C con los sentidos 1, 3, 5, 7
	ld c,001h		;58e6
	ld b,004h		;58e8
L_58EA:
	ld ix,0d20bh		;58ea
	ld a,(hl)			;58ee
	inc a			;58ef
L_58F0:
	inc ix		;58f0
	dec a			;58f2
	jr nz,L_58F0		;58f3
	ld (ix+000h),c		;58f5
	inc c			;58f8
	inc c			;58f9
	inc hl			;58fa
	djnz L_58EA		;58fb
	ld b,003h		;58fd
	ld a,(0d013h)		;58ff   ; el sentido contrario al de ahora pasa al final
	and a			;5902
	jr z,L_591D		;5903
	xor 004h		;5905
	ld hl,0d20ch		;5907   ; 0xD20C: los 4 sentidos hacia el jugador
L_590A:
	cp (hl)			;590a
	jr z,L_5912		;590b
	inc hl			;590d
	djnz L_590A		;590e
	jr L_591D		;5910
L_5912:
	push hl			;5912   ; quita ese sentido de la lista (los de detras avanzan uno)
	pop de			;5913
	inc hl			;5914
	ld c,b			;5915
	ld b,000h		;5916
	ldir		;5918
	ld (0d20fh),a		;591a   ; cuantos sentidos quedan
L_591D:
	pop hl			;591d   ; el sentido de vuelta, solo si no hay otro
	pop de			;591e
	pop bc			;591f
	ret			;5920
sentidos_azar:		; En la sala BONUS: los sentidos de 0xD20C, el de ahora y su contrario, cruzados al azar
	push bc			;5921
	push de			;5922
	push hl			;5923
	ld ix,0d20ch		;5924   ; 0xD20C: los 4 sentidos hacia el jugador
	ld a,(0d013h)		;5928   ; en la sala BONUS: el de ahora, su contrario y los otros dos en orden al azar
	ld c,a			;592b
	ld (ix+002h),a		;592c
	call gira_sentido		;592f   ; El sentido de A girado
	ld (ix+003h),a		;5932
	ld a,c			;5935
	and 002h		;5936   ; los otros dos: 7 y 3, o 1 y 5 si va en horizontal
	ld (ix+000h),007h		;5938
	ld (ix+001h),003h		;593c
	jr z,L_594A		;5940
	ld (ix+000h),001h		;5942
	ld (ix+001h),005h		;5946
L_594A:
	call aleatorio		;594a   ; la mitad de las veces se cruzan
	and 001h		;594d
	jr z,L_595D		;594f
	ld a,(ix+000h)		;5951
	ld c,(ix+001h)		;5954
	ld (ix+000h),c		;5957
	ld (ix+001h),a		;595a
L_595D:
	pop hl			;595d
	pop de			;595e
	pop bc			;595f
	ret			;5960
rodadores_ven:		; Los bichos rojos que ruedan (pieza 0x90, 0xD0A2, 8 bytes) que tienen al jugador en su fila se ponen en marcha hacia el, a derecha o izquierda (0xD0A9)
	ld a,(0c81ch)		;5961   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5964
	ret nz			;5965
	ld a,(0d25ch)		;5966   ; solo despues de que el jugador se mueva
	and a			;5969
	ret z			;596a
	ld a,(0d0a1h)		;596b   ; 0xD0A1: cuantos rodadores
	and a			;596e
	ret z			;596f
	ld b,a			;5970
	ld iy,0d0a2h		;5971   ; 0xD0A2: los rodadores (8 bytes cada uno)
	ld ix,0d131h		;5975   ; 0xD131: estados de los rodadores
L_5979:
	push bc			;5979
	ld a,(ix+000h)		;597a   ; el rodador en juego, en la fila del jugador y sin marcha
	and a			;597d
	jr nz,L_599D		;597e
	ld a,(0d018h)		;5980   ; 0xD018: el jugador: fila
	cp (iy+000h)		;5983
	jr nz,L_599D		;5986
	ld a,(iy+007h)		;5988
	and a			;598b
	jr nz,L_599D		;598c
	ld a,(0d019h)		;598e   ; rueda a la derecha (3) o a la izquierda (7)
	cp (iy+001h)		;5991
	ld a,003h		;5994
	jr nc,L_599A		;5996
	ld a,007h		;5998
L_599A:
	ld (iy+007h),a		;599a
L_599D:
	call iy_mas_8		;599d   ; IY += 8
	inc ix		;59a0
	pop bc			;59a2
	djnz L_5979		;59a3
	ret			;59a5
rodadores_ruedan:		; Los rodadores en marcha avanzan; si chocan, se paran
	ld a,(0d0a1h)		;59a6   ; 0xD0A1: cuantos rodadores
	and a			;59a9
	ret z			;59aa
	ld b,a			;59ab
	ld iy,0d0a2h		;59ac   ; 0xD0A2: los rodadores (8 bytes cada uno)
	ld a,00ch		;59b0   ; los rodadores usan los sprites desde el 0x0C
	ld (0d1feh),a		;59b2   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	ld ix,0d131h		;59b5   ; 0xD131: estados de los rodadores
L_59B9:
	push bc			;59b9
	push ix		;59ba
	ld a,(iy+002h)		;59bc   ; el sentido de ahora, guardado en 0xD218
	ld (0d218h),a		;59bf
	ld a,(ix+000h)		;59c2   ; solo los rodadores activos (estado 0)
	and a			;59c5
	jp nz,L_5A3C		;59c6
	ld a,(iy+007h)		;59c9   ; en marcha: rueda en su sentido
	and a			;59cc
	jp z,L_5A3C		;59cd
	ld (iy+002h),a		;59d0   ; rueda en el sentido de la marcha (IY+7)
	call lee_iy_pos		;59d3   ; su posicion y su sentido como posicion de trabajo
	call sentido_iy		;59d6   ; 0xD013 = (IY+2): el sentido del personaje
	ld a,001h		;59d9
	ld (0d212h),a		;59db   ; 0xD212: mueve un rodador (no mira flechas ni sube al huevo)
	ld a,0c4h		;59de   ; el color 0xC4
	ld (iy+005h),a		;59e0
	ld a,(iy+001h)		;59e3   ; a mitad de casilla: el sprite rodando
	and 001h		;59e6
	jp nz,rodador_entre_casillas		;59e8   ; -> El rodador a mitad de casilla: el sprite 0x6C
	call delante_libre		;59eb   ; Lo que hay delante, con el cofre y las piezas 1 como libres (DE)
	ld (0d1eeh),de		;59ee   ; 0xD1EE: las 2 piezas de delante (capa del mapa)
	push iy		;59f2
	call que_hay_delante		;59f4   ; Que hay en las 2 piezas de delante: 0 no se pasa, 1 enemigo, 2 bloque verde que se...
	pop iy		;59f7
	cp 004h		;59f9   ; 4: nada lo para, avanza
	jr z,L_5A09		;59fb
	xor a			;59fd   ; choca: se para y vuelve a su sentido de antes
	ld (iy+007h),a		;59fe
	ld a,(0d218h)		;5a01
	ld (iy+002h),a		;5a04
	jr L_5A3C		;5a07
L_5A09:
	ld a,068h		;5a09   ; el dibujo 0x68: rodando
	ld (iy+003h),a		;5a0b
	call borra_casilla		;5a0e   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	call avanza_iy		;5a11   ; medio paso: el sprite
	call lee_iy_de		;5a14   ; DE = la palabra de (IY)
	push de			;5a17
	ld a,(0d1feh)		;5a18   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	call quita_sprite_doble		;5a1b   ; Los sprites A y A+1 fuera
	call xy_y_salta_3		;5a1e   ; 0xD009 = la posicion de pantalla de (HL), y HL + 3
	call pon_sprite		;5a21   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	call avanza_iy		;5a24   ; el otro medio: su pieza 0x90 en el mapa (sin pintar)
	ld a,001h		;5a27
	ld (0d1ffh),a		;5a29   ; 0xD1FF: pintar solo en el mapa
	call lee_iy_hl		;5a2c   ; HL = la palabra de (IY)
	ld a,090h		;5a2f
	call pinta_casilla		;5a31   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	xor a			;5a34
	ld (0d1ffh),a		;5a35   ; 0xD1FF: pintar solo en el mapa
	pop de			;5a38
	call pon_iy_de		;5a39   ; (IY) = DE
L_5A3C:
	pop ix		;5a3c   ; el rodador siguiente: su estado, su entrada (IY + 8)
	inc ix		;5a3e
	call iy_mas_8		;5a40   ; IY += 8
	ld hl,0d1feh		;5a43   ; y sus dos sprites
	inc (hl)			;5a46
	inc (hl)			;5a47
	pop bc			;5a48
	dec b			;5a49
	jp nz,L_59B9		;5a4a
	xor a			;5a4d   ; se acabo: 0xD212 a 0
	ld (0d212h),a		;5a4e   ; 0xD212: mueve un rodador (no mira flechas ni sube al huevo)
	ret			;5a51
rodador_entre_casillas:		; El rodador a mitad de casilla: el sprite 0x6C
	ld a,06ch		;5a52   ; el dibujo 0x6C a mitad de casilla
	ld (iy+003h),a		;5a54
	call avanza_iy		;5a57   ; (IY) un paso en el sentido (IY+2)
	call xy_y_salta_3		;5a5a   ; 0xD009 = la posicion de pantalla de (HL), y HL + 3
	ld a,(0d1feh)		;5a5d   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	call pon_sprite		;5a60   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	jr L_5A3C		;5a63
rodadores_andan:		; Los rodadores quietos buscan hacia el jugador (0x5888) el primer sentido libre
	ld a,(0d0a1h)		;5a65   ; 0xD0A1: cuantos rodadores
	and a			;5a68
	ret z			;5a69
	ld b,a			;5a6a
	ld iy,0d0a2h		;5a6b   ; 0xD0A2: los rodadores (8 bytes cada uno)
	ld a,00ch		;5a6f
	ld (0d1feh),a		;5a71   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	ld a,001h		;5a74
	ld (0d212h),a		;5a76   ; 0xD212: mueve un rodador (no mira flechas ni sube al huevo)
	ld ix,0d131h		;5a79   ; 0xD131: estados de los rodadores
L_5A7D:
	push bc			;5a7d
	push ix		;5a7e
	ld a,(ix+000h)		;5a80   ; los que estan en juego y no ruedan
	and a			;5a83
	jp nz,L_5B12		;5a84
	push iy		;5a87
	pop hl			;5a89
	ld a,(iy+007h)		;5a8a
	and a			;5a8d
	jp nz,L_5B12		;5a8e
	call sentido_iy		;5a91   ; 0xD013 = (IY+2): el sentido del personaje
	call sprite_rodador		;5a94   ; El sprite del rodador con su animacion (0x650B)
	call lee_iy_pos		;5a97   ; 0xD011 = la palabra de (IY): la posicion de trabajo
	call sentido_iy		;5a9a   ; 0xD013 = (IY+2): el sentido del personaje
	call borra_casilla		;5a9d   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	ld a,(0d25ch)		;5aa0   ; sin moverse el jugador, quietos
	and a			;5aa3
	jr z,L_5AE4		;5aa4
	call sentidos_hacia_jugador		;5aa6   ; Ordena en 0xD20C los 4 sentidos para ir hacia el jugador (primero el eje mas largo, el de...
	ld ix,0d20ch		;5aa9   ; el primer sentido de la lista hacia el jugador que este libre
	ld b,004h		;5aad
L_5AAF:
	ld a,(ix+000h)		;5aaf
	ld (0d013h),a		;5ab2   ; 0xD013: el sentido de trabajo
	push bc			;5ab5
	call mira_delante		;5ab6   ; Las 2 piezas de delante en el sentido 0xD013, de las dos capas (0xD1EE y 0xD1F0)
	ld a,(0c81ch)		;5ab9   ; en la sala BONUS cuentan las piezas de 0xD1EC
	and a			;5abc
	jr z,L_5AC7		;5abd
	ld de,(0d1ech)		;5abf
	ld (0d1eeh),de		;5ac3   ; 0xD1EE: las 2 piezas de delante (capa del mapa)
L_5AC7:
	push iy		;5ac7
	ld de,(0d011h)		;5ac9   ; 0xD011: la posicion de trabajo (fila)
	push de			;5acd
	call que_hay_delante		;5ace   ; Que hay en las 2 piezas de delante: 0 no se pasa, 1 enemigo, 2 bloque verde que se...
	pop de			;5ad1
	ld (0d011h),de		;5ad2   ; 0xD011: la posicion de trabajo (fila)
	pop iy		;5ad6
	pop bc			;5ad8
	cp 004h		;5ad9
	ld a,(ix+000h)		;5adb
	jr z,L_5AEA		;5ade
	inc ix		;5ae0
	djnz L_5AAF		;5ae2
L_5AE4:
	xor a			;5ae4   ; ninguno libre: se queda (sentido 0)
	ld (0d013h),a		;5ae5   ; 0xD013: el sentido de trabajo
	jr L_5AED		;5ae8
L_5AEA:
	ld (iy+002h),a		;5aea
L_5AED:
	call avanza_iy_a		;5aed   ; medio paso con el sprite, y el otro medio con su pieza en el mapa
	call lee_iy_de		;5af0   ; DE = la palabra de (IY)
	push de			;5af3
	call sprite_rodador		;5af4   ; El sprite del rodador con su animacion (0x650B)
	ld a,(0d013h)		;5af7   ; 0xD013: el sentido de trabajo
	call avanza_iy_a		;5afa   ; (IY) un paso en el sentido A
	call lee_iy_hl		;5afd   ; HL = la palabra de (IY)
	ld a,001h		;5b00
	ld (0d1ffh),a		;5b02   ; 0xD1FF: pintar solo en el mapa
	ld a,090h		;5b05
	call pinta_casilla		;5b07   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	xor a			;5b0a
	ld (0d1ffh),a		;5b0b   ; 0xD1FF: pintar solo en el mapa
	pop de			;5b0e
	call pon_iy_de		;5b0f   ; (IY) = DE
L_5B12:
	pop ix		;5b12   ; el rodador siguiente: estado, entrada y sprites
	inc ix		;5b14
	call iy_mas_8		;5b16   ; IY += 8
	ld hl,0d1feh		;5b19   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	inc (hl)			;5b1c
	inc (hl)			;5b1d
	pop bc			;5b1e
	dec b			;5b1f
	jp nz,L_5A7D		;5b20
	xor a			;5b23   ; se acabo: 0xD212 a 0
	ld (0d212h),a		;5b24   ; 0xD212: mueve un rodador (no mira flechas ni sube al huevo)
	ret			;5b27
rodadores_sprites:		; Los sprites de los rodadores que estan a mitad de casilla
	ld a,(0d25ch)		;5b28   ; 0xD25C: el jugador ya se movio (suena la musica, corre el tiempo)
	and a			;5b2b
	ret z			;5b2c
	ld a,(0d0a1h)		;5b2d   ; 0xD0A1: cuantos rodadores
	and a			;5b30
	ret z			;5b31
	ld b,a			;5b32
	ld iy,0d0a2h		;5b33   ; 0xD0A2: los rodadores (8 bytes cada uno)
	ld a,00ch		;5b37
	ld (0d1feh),a		;5b39   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	ld ix,0d131h		;5b3c   ; 0xD131: estados de los rodadores
L_5B40:
	push bc			;5b40
	push ix		;5b41
	ld a,(ix+000h)		;5b43   ; en juego y a mitad de casilla: completa el paso con su sprite
	and a			;5b46
	jr nz,L_5B5A		;5b47
	push iy		;5b49
	pop hl			;5b4b
	call entre_casillas		;5b4c   ; NC si la posicion de HL esta en una casilla entera; si no, A = el sentido guardado
	jr nc,L_5B5A		;5b4f
	call sentido_iy		;5b51   ; 0xD013 = (IY+2): el sentido del personaje
	call avanza_iy_a		;5b54   ; (IY) un paso en el sentido A
	call sprite_rodador		;5b57   ; El sprite del rodador con su animacion (0x650B)
L_5B5A:
	pop ix		;5b5a
	inc ix		;5b5c
	call iy_mas_8		;5b5e   ; IY += 8
	ld hl,0d1feh		;5b61   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	inc (hl)			;5b64
	inc (hl)			;5b65
	pop bc			;5b66
	djnz L_5B40		;5b67
	ret			;5b69
sprite_rodador:		; El sprite del rodador con su animacion (0x650B)
	ld bc,0650bh		;5b6a   ; la tabla de dibujos del rodador (0x650B)
	call anima		;5b6d   ; El dibujo segun el sentido y el paso (tabla BC, 4 bytes por sentido) en 0xD014/0xD016
	call xy_de_iy		;5b70   ; HL = la posicion de pantalla de (IY), apuntando a la X
	ld a,(0d1feh)		;5b73   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	jp sprite_doble		;5b76   ; -> Un personaje de 2 sprites (dibujo y dibujo+4) con los datos de HL en el sprite A y A+1
calaveras_andan:		; Cuando despiertan (0xD1F8), las calaveras (pieza 0xB8) de 0xD045 buscan hacia el jugador
	ld a,(0d1f8h)		;5b79   ; 0xD1F8: las calaveras despiertas
	and a			;5b7c
	ret z			;5b7d
	ld a,(0d044h)		;5b7e   ; 0xD044: cuantas calaveras
	and a			;5b81
	ret z			;5b82
	ld a,002h		;5b83   ; las calaveras usan los sprites desde el 2
	ld (0d1feh),a		;5b85   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	call media_calaveras		;5b88   ; B = la mitad de las calaveras (pares o impares segun 0xD1FA): cada vuelta se mueven la...
	ret z			;5b8b
L_5B8C:
	push bc			;5b8c
	push hl			;5b8d
	push iy		;5b8e
	ld a,(iy+000h)		;5b90   ; solo las que estan en juego
	and a			;5b93
	jp nz,L_5C00		;5b94
	push hl			;5b97
	pop iy		;5b98
	ex de,hl			;5b9a
	call lee_iy_pos		;5b9b   ; 0xD011 = la palabra de (IY): la posicion de trabajo
	ex de,hl			;5b9e
	call sentido_iy		;5b9f   ; 0xD013 = (IY+2): el sentido del personaje
	call sentidos_hacia_jugador		;5ba2   ; Ordena en 0xD20C los 4 sentidos para ir hacia el jugador (primero el eje mas largo, el de...
	ld ix,0d20ch		;5ba5   ; 0xD20C: los 4 sentidos hacia el jugador
	ld b,004h		;5ba9
L_5BAB:
	ld a,(ix+000h)		;5bab   ; el primer sentido hacia el jugador que este libre (el cofre cuenta como libre)
	ld (0d013h),a		;5bae   ; 0xD013: el sentido de trabajo
	ld (iy+002h),a		;5bb1
	call mira_delante		;5bb4   ; Las 2 piezas de delante en el sentido 0xD013, de las dos capas (0xD1EE y 0xD1F0)
	ld a,(0c81ch)		;5bb7   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5bba
	jr z,L_5BC5		;5bbb
	ld de,(0d1ech)		;5bbd
	ld (0d1eeh),de		;5bc1   ; 0xD1EE: las 2 piezas de delante (capa del mapa)
L_5BC5:
	call cofre_libre		;5bc5   ; Las piezas del cofre (0xD8-0xDF) y las 1 cuentan como libres en 0xD1EE
	ld a,d			;5bc8
	or e			;5bc9
	jr z,L_5BD7		;5bca
	inc ix		;5bcc
	djnz L_5BAB		;5bce
	xor a			;5bd0   ; ninguno: se queda
	ld (0d013h),a		;5bd1   ; 0xD013: el sentido de trabajo
	ld (iy+002h),a		;5bd4
L_5BD7:
	call borra_casilla		;5bd7   ; medio paso con el sprite (0x5C7F)
	ld a,(iy+002h)		;5bda
	call avanza_d011_a		;5bdd   ; 0xD011 un paso en el sentido A
	call pon_pos_iy		;5be0   ; (IY) = 0xD011
	call xy_de_d011		;5be3   ; 0xD009 = la posicion de pantalla de 0xD011
	ld hl,05c7fh		;5be6
	ld a,(0d1feh)		;5be9   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	call sprite_doble		;5bec   ; Un personaje de 2 sprites (dibujo y dibujo+4) con los datos de HL en el sprite A y A+1
	call avanza_d011		;5bef   ; y el otro medio con su pieza 0xBC en el mapa
	ld a,001h		;5bf2
	ld (0d1ffh),a		;5bf4   ; 0xD1FF: pintar solo en el mapa
	ld a,0bch		;5bf7
	call pinta_casilla_d011		;5bf9   ; Pinta la pieza A en la casilla de 0xD011
	xor a			;5bfc
	ld (0d1ffh),a		;5bfd   ; 0xD1FF: pintar solo en el mapa
L_5C00:
	pop iy		;5c00
	call iy_mas_2		;5c02   ; IY += 2
	ld hl,0d1feh		;5c05   ; 0xD1FE: el primer sprite del enemigo que toca (2 por enemigo)
	inc (hl)			;5c08
	inc (hl)			;5c09
	pop hl			;5c0a
	ld bc,00006h		;5c0b   ; entradas de 3 bytes, IY de 1 en 1
	add hl,bc			;5c0e
	pop bc			;5c0f
	dec b			;5c10
	jp nz,L_5B8C		;5c11
	ret			;5c14
media_calaveras:		; B = la mitad de las calaveras (pares o impares segun 0xD1FA): cada vuelta se mueven la mitad
	ld a,(0d044h)		;5c15   ; 0xD044: cuantas calaveras
	ld b,a			;5c18
	ld hl,0d048h		;5c19
	ld iy,0d11eh		;5c1c
	ld a,(0d1fah)		;5c20   ; una vuelta las pares, otra las impares
	and 001h		;5c23
	jr nz,L_5C2D		;5c25
	dec iy		;5c27
	inc b			;5c29
	dec hl			;5c2a
	dec hl			;5c2b
	dec hl			;5c2c
L_5C2D:
	srl b		;5c2d
	ret			;5c2f
calaveras_pintan:		; Sprites 2-10 libres y las piezas de las calaveras con su dibujo (0xD1FB)
	ld a,(0d1f8h)		;5c30   ; 0xD1F8: las calaveras despiertas
	and a			;5c33
	ret z			;5c34
	ld a,(0d044h)		;5c35   ; 0xD044: cuantas calaveras
	and a			;5c38
	ret z			;5c39
	ld b,005h		;5c3a   ; los sprites 2-11 fuera
	ld a,002h		;5c3c
L_5C3E:
	call quita_sprite_doble		;5c3e   ; Los sprites A y A+1 fuera
	inc a			;5c41
	inc a			;5c42
	djnz L_5C3E		;5c43
	call media_calaveras		;5c45   ; B = la mitad de las calaveras (pares o impares segun 0xD1FA): cada vuelta se mueven la...
	push af			;5c48
	ld a,(0d1fah)		;5c49   ; la otra mitad la proxima vez
	inc a			;5c4c
	ld (0d1fah),a		;5c4d   ; 0xD1FA: que mitad de calaveras se mueve
	pop af			;5c50
	ret z			;5c51
L_5C52:
	push bc			;5c52
	push hl			;5c53
	push iy		;5c54
	ld a,(iy+000h)		;5c56
	and a			;5c59
	jr nz,L_5C71		;5c5a
	push hl			;5c5c
	pop iy		;5c5d
	call lee_iy_pos		;5c5f   ; completan el paso y se pintan como pieza
	call sentido_iy		;5c62   ; 0xD013 = (IY+2): el sentido del personaje
	call avanza_d011_a		;5c65   ; 0xD011 un paso en el sentido A
	call pon_pos_iy		;5c68   ; (IY) = 0xD011
	ld a,(0d1fbh)		;5c6b   ; 0xD1FB: el dibujo de las calaveras
	call pinta_casilla		;5c6e   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
L_5C71:
	pop iy		;5c71
	call iy_mas_2		;5c73   ; IY += 2
	pop hl			;5c76
	ld bc,00006h		;5c77
	add hl,bc			;5c7a
	pop bc			;5c7b
	djnz L_5C52		;5c7c
	ret			;5c7e

; ----------------------------------------------------------------------
; DATOS sprite_calavera: Dibujo y color de la calavera que se mueve
;   0x5c7f..0x5c83  (4 bytes)
DATA_sprite_calavera:
	defb 000h,00fh,008h,008h	; 5c7f

; ======================================================================
; CODIGO 0x5c83..0x6120  (1181 bytes)
; ======================================================================


calaveras_piezas:		; Las calaveras quietas en el mapa con su dibujo; alterna 0xB8/0xBE
	ld a,(0d1f8h)		;5c83   ; 0xD1F8: las calaveras despiertas
	and a			;5c86
	ret z			;5c87
	ld a,(0d044h)		;5c88   ; 0xD044: cuantas calaveras
	and a			;5c8b
	ret z			;5c8c
	call media_calaveras		;5c8d   ; B = la mitad de las calaveras (pares o impares segun 0xD1FA): cada vuelta se mueven la...
	jr z,L_5CB1		;5c90
L_5C92:
	push iy		;5c92
	ld e,(hl)			;5c94
	inc hl			;5c95
	ld d,(hl)			;5c96
	inc hl			;5c97
	inc hl			;5c98
	ld a,(iy+000h)		;5c99
	and a			;5c9c
	jr nz,L_5CA7		;5c9d
	ex de,hl			;5c9f
	ld a,(0d1fbh)		;5ca0   ; 0xD1FB: el dibujo de las calaveras
	call pinta_casilla		;5ca3   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ex de,hl			;5ca6
L_5CA7:
	pop iy		;5ca7
	call iy_mas_2		;5ca9   ; IY += 2
	inc hl			;5cac
	inc hl			;5cad
	inc hl			;5cae
	djnz L_5C92		;5caf
L_5CB1:
	ld a,(0d1fah)		;5cb1   ; cada dos vueltas el dibujo cambia (0xBC <-> 0xBA): andan
	and 001h		;5cb4
	ret z			;5cb6
	ld a,(0d1fbh)		;5cb7   ; 0xD1FB: el dibujo de las calaveras
	xor 006h		;5cba
	ld (0d1fbh),a		;5cbc   ; 0xD1FB: el dibujo de las calaveras
	ret			;5cbf
calaveras_despiertan:		; Tras coger los corazones, cuenta atras (0xD1F9) parpadeando y despiertan
	ld a,(0d25ch)		;5cc0   ; despiertan cuando el jugador se mueve con el cofre abierto (o en la sala BONUS)
	and a			;5cc3
	ret z			;5cc4
	ld a,(0c81ch)		;5cc5   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5cc8
	jr nz,L_5CD0		;5cc9
	ld a,(0d1f3h)		;5ccb   ; 0xD1F3: el cofre abierto
	and a			;5cce
	ret z			;5ccf
L_5CD0:
	ld a,(0d1f8h)		;5cd0   ; 0xD1F8: las calaveras despiertas
	and a			;5cd3
	ret nz			;5cd4
	ld a,(0d1f9h)		;5cd5   ; 0xD1F9: la cuenta para despertar
	and a			;5cd8
	jr nz,L_5CE6		;5cd9   ; la cuenta a 0: despiertas (y la cuenta otra vez a 6)
	ld a,006h		;5cdb
	ld (0d1f9h),a		;5cdd   ; 0xD1F9: la cuenta para despertar
	ld a,001h		;5ce0
	ld (0d1f8h),a		;5ce2   ; 0xD1F8: las calaveras despiertas
	ret			;5ce5
L_5CE6:
	dec a			;5ce6   ; mientras, parpadean entre 0xBC y 0xB8
	ld (0d1f9h),a		;5ce7   ; 0xD1F9: la cuenta para despertar
	and 001h		;5cea
	ld a,0bch		;5cec
	jr z,L_5CF2		;5cee
	ld a,0b8h		;5cf0
L_5CF2:
	ld c,a			;5cf2
	ld a,(0d044h)		;5cf3   ; 0xD044: cuantas calaveras
	and a			;5cf6
	ret z			;5cf7
	ld b,a			;5cf8
	ld a,c			;5cf9
	ld hl,0d045h		;5cfa   ; 0xD045: las calaveras
	ld ix,0d11dh		;5cfd   ; 0xD11D: estados de las calaveras
L_5D01:
	push ix		;5d01   ; una pieza en el sitio de cada enemigo
	ld e,(hl)			;5d03   ; la posicion (2 bytes) y salta el sentido
	inc hl			;5d04
	ld d,(hl)			;5d05
	inc hl			;5d06
	inc hl			;5d07
	ld c,a			;5d08
	ld a,(ix+000h)		;5d09   ; solo si su estado es 0 (activo)
	and a			;5d0c
	ld a,c			;5d0d
	jr nz,L_5D15		;5d0e
	ex de,hl			;5d10   ; pinta la pieza A en su casilla
	call pinta_casilla		;5d11   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ex de,hl			;5d14
L_5D15:
	pop ix		;5d15
	inc ix		;5d17   ; el estado siguiente
	djnz L_5D01		;5d19
	ret			;5d1b
serpientes_miran:		; Las serpientes verdes (pieza 0x80, 0xD026) se pintan mirando a su sentido; a veces (R) cambian de sentido
	ld a,r		;5d1c   ; una de cada 4 veces (segun R) algunas giran
	and 003h		;5d1e
	call z,serpientes_giran		;5d20   ; La mitad de las serpientes cambia de sentido al azar
	ld a,(0d025h)		;5d23   ; 0xD025: cuantas serpientes verdes
	and a			;5d26
	ret z			;5d27
	ld b,a			;5d28
	ld hl,0d026h		;5d29   ; 0xD026: las serpientes verdes
	ld ix,0d113h		;5d2c   ; 0xD113: estados de las serpientes
L_5D30:
	push ix		;5d30
	ld e,(hl)			;5d32   ; la posicion de la serpiente
	inc hl			;5d33
	ld d,(hl)			;5d34
	inc hl			;5d35
	ld a,(hl)			;5d36   ; su dibujo segun el sentido: 0x80 + (sentido / 2) * 4
	inc hl			;5d37
	srl a		;5d38   ; sentido 1, 3, 5, 7 -> 0x80, 0x84, 0x88, 0x8C
	add a,a			;5d3a
	add a,a			;5d3b
	add a,080h		;5d3c
	ld c,a			;5d3e
	ld a,(ix+000h)		;5d3f   ; solo si esta activa (estado 0)
	and a			;5d42
	jr nz,L_5D4B		;5d43
	ld a,c			;5d45
	ex de,hl			;5d46
	call pinta_casilla		;5d47   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ex de,hl			;5d4a
L_5D4B:
	pop ix		;5d4b
	inc ix		;5d4d
	djnz L_5D30		;5d4f
	ret			;5d51
serpientes_giran:		; La mitad de las serpientes cambia de sentido al azar
	ld a,(0d25ch)		;5d52   ; solo despues de que el jugador se mueva
	and a			;5d55
	ret z			;5d56
	ld a,(0d025h)		;5d57   ; 0xD025: cuantas serpientes verdes
	and a			;5d5a
	ret z			;5d5b
	ld b,a			;5d5c
	ld hl,0d02bh		;5d5d   ; la mitad: pares o impares segun 0xD1FD
	ld a,(0d1fdh)		;5d60
	and 001h		;5d63
	jr nz,L_5D6B		;5d65
	inc b			;5d67
	dec hl			;5d68
	dec hl			;5d69
	dec hl			;5d6a
L_5D6B:
	ld a,(0d1fdh)		;5d6b
	inc a			;5d6e
	ld (0d1fdh),a		;5d6f
	srl b		;5d72
	ret z			;5d74
	call aleatorio		;5d75   ; un sentido al azar (1, 3, 5 o 7) y los siguientes en rueda
	and 003h		;5d78
	rlca			;5d7a
	or 001h		;5d7b
	ld de,00006h		;5d7d
L_5D80:
	ld (hl),a			;5d80   ; el sentido de la serpiente (6 bytes cada una)
	add hl,de			;5d81
	inc a			;5d82   ; el de la siguiente gira: 1, 3, 5, 7 y vuelta a 1
	inc a			;5d83
	cp 008h		;5d84
	jr c,L_5D8A		;5d86
	ld a,001h		;5d88
L_5D8A:
	djnz L_5D80		;5d8a   ; las B serpientes
	ret			;5d8c
pinta_disparos:		; Pinta el numero de disparos (0xD0D0) junto al huevo del marcador
	ld a,(0c81ch)		;5d8d   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5d90
	ret nz			;5d91
	ld de,0d0d0h		;5d92   ; 0xD0D0: los disparos que quedan
	ld hl,0195ch		;5d95   ; junto al huevo del marcador, dos cifras
	ld c,000h		;5d98
	call cifra_alta		;5d9a   ; La cifra alta de (DE)
	inc c			;5d9d
	ld a,(de)			;5d9e
	jp pinta_cifra		;5d9f   ; -> Una cifra en la VRAM (espacio si es un cero delante)
pinta_ronda_clave:		; En la sala BONUS, el numero de ronda
	ld c,a			;5da2
	ld a,(0d25ch)		;5da3   ; en la sala BONUS, solo antes de moverse
	and a			;5da6
	ret nz			;5da7
	ld a,c			;5da8
	jr L_5DBF		;5da9
pinta_ronda:		; El numero de ronda (0xC81B) abajo a la derecha (0x1ADA)
	ld a,(0c81ch)		;5dab   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5dae
	jr nz,pinta_ronda_clave		;5daf   ; -> En la sala BONUS, el numero de ronda
	ld a,(0d25ch)		;5db1   ; en el TYPE B, la ronda solo antes de moverse (despues va el tiempo)
	and a			;5db4
	jr z,L_5DBC		;5db5
	ld a,(0c81ah)		;5db7   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;5dba
	ret nz			;5dbb
L_5DBC:
	ld a,(0c81bh)		;5dbc   ; 0xC81B: la ronda
L_5DBF:
	ld hl,01adah		;5dbf   ; 0x1ADA: pantalla, fila 22 columna 26
pinta_numero:		; A en decimal de tres cifras en la VRAM HL, sin ceros delante
	ld c,000h		;5dc2
	ld b,064h		;5dc4   ; centenas, decenas y unidades
	call cifra		;5dc6   ; Una cifra: cuantas veces cabe B en A
	ld b,00ah		;5dc9
	call cifra		;5dcb   ; Una cifra: cuantas veces cabe B en A
	ld b,001h		;5dce
	inc c			;5dd0
cifra:		; Una cifra: cuantas veces cabe B en A
	ld e,000h		;5dd1
L_5DD3:
	cp b			;5dd3   ; cuantas veces cabe B
	jr c,L_5DDA		;5dd4
	sub b			;5dd6
	inc e			;5dd7
	jr L_5DD3		;5dd8
L_5DDA:
	push af			;5dda   ; un cero delante sale en blanco
	ld a,e			;5ddb
	and a			;5ddc
	jr nz,L_5DE7		;5ddd
	inc c			;5ddf
	dec c			;5de0
	jr nz,L_5DE7		;5de1
	ld a,020h		;5de3
	jr L_5DEA		;5de5
L_5DE7:
	or 030h		;5de7   ; la cifra en ASCII
	inc c			;5de9
L_5DEA:
	call 0004dh		;5dea   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;5ded
	pop af			;5dee
	ret			;5def
bloque_empujado:		; El bloque verde empujado (0xD1EA, 2 pasos): va como sprite y al acabar se pinta (pieza 0x74) en su casilla nueva
	ld a,(0d1eah)		;5df0   ; 0xD1EA: el bloque empujado (pasos)
	and a			;5df3
	ret z			;5df4
	dec a			;5df5
	ld (0d1eah),a		;5df6   ; 0xD1EA: el bloque empujado (pasos)
	jr z,L_5E27		;5df9
	call pos_jugador		;5dfb   ; el bloque de delante del jugador
	call avanza_uno		;5dfe   ; 0xD011 avanza un paso en el sentido 0xD013
	call un_paso		;5e01   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
	call borra_casilla		;5e04   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	call avanza_d011		;5e07   ; medio paso con el sprite 0x1E
	call xy_de_d011		;5e0a   ; 0xD009 = la posicion de pantalla de 0xD011
	ld hl,0d01fh		;5e0d   ; 0xD01F: los 2 sprites del bloque empujado (dibujo, color, dibujo, color)
	ld a,01eh		;5e10
	call sprite_doble		;5e12   ; Un personaje de 2 sprites (dibujo y dibujo+4) con los datos de HL en el sprite A y A+1
	call avanza_d011		;5e15   ; el otro medio: su pieza 0x74 en el mapa
	ld a,001h		;5e18
	ld (0d1ffh),a		;5e1a   ; 0xD1FF: pintar solo en el mapa
	ld a,074h		;5e1d
	call pinta_casilla_d011		;5e1f   ; Pinta la pieza A en la casilla de 0xD011
	xor a			;5e22
	ld (0d1ffh),a		;5e23   ; 0xD1FF: pintar solo en el mapa
	ret			;5e26
L_5E27:
	ld a,01eh		;5e27   ; acabado: el sprite fuera y el bloque pintado en su casilla nueva
	call quita_sprite_doble		;5e29   ; Los sprites A y A+1 fuera
	call pos_jugador		;5e2c   ; 0xD011 = la posicion del jugador (0xD018) y 0xD013 = su sentido (0xD01A)
	call avanza_dos		;5e2f   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	call un_paso		;5e32   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
	ld a,074h		;5e35
	jp pinta_casilla_d011		;5e37   ; -> Pinta la pieza A en la casilla de 0xD011
borra_casilla:		; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	push af			;5e3a
	push bc			;5e3b
	push de			;5e3c
	push hl			;5e3d
	xor a			;5e3e   ; la casilla a 0 en el mapa
	call pinta_casilla_d011		;5e3f   ; Pinta la pieza A en la casilla de 0xD011
	call dir_nombres		;5e42   ; HL = la direccion en la tabla de nombres (0x1800) de la posicion HL: 0x1800 + L/2*32 +...
	ld bc,0001fh		;5e45   ; y sus 4 caracteres con lo que haya en la capa de fondo
	call repinta_pieza		;5e48   ; Repinta una pieza con lo del mapa de fondo (0x66FB)
	inc hl			;5e4b
	call repinta_pieza		;5e4c   ; Repinta una pieza con lo del mapa de fondo (0x66FB)
	add hl,bc			;5e4f
	call repinta_pieza		;5e50   ; Repinta una pieza con lo del mapa de fondo (0x66FB)
	inc hl			;5e53
	call repinta_pieza		;5e54   ; Repinta una pieza con lo del mapa de fondo (0x66FB)
	pop hl			;5e57
	pop de			;5e58
	pop bc			;5e59
	pop af			;5e5a
	ret			;5e5b
repinta_pieza:		; Repinta una pieza con lo del mapa de fondo (0x66FB)
	push hl			;5e5c
	call fondo_de_vram		;5e5d   ; HL = la direccion en la capa de fondo (0xCB1E)
	ld a,(hl)			;5e60
	pop hl			;5e61
	jp pon_caracter		;5e62   ; -> Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E)...
jugador_empujado:		; El jugador encima de un huevo que se mueve: va con el y no se controla
	call lee_mando		;5e65   ; montado en el huevo: solo puede bajarse
	jr z,L_5EA5		;5e68
	ld hl,0d018h		;5e6a   ; 0xD018: el jugador: fila
	ld (0d013h),a		;5e6d   ; 0xD013: el sentido de trabajo
	call entre_casillas		;5e70   ; a mitad de casilla no
	jr c,L_5E9C		;5e73
	ld hl,(0d018h)		;5e75   ; la casilla de al lado libre (los corazones cuentan como libres)?
	ld (0d011h),hl		;5e78   ; 0xD011: la posicion de trabajo (fila)
	call avanza_dos		;5e7b   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	ld hl,(0d011h)		;5e7e   ; 0xD011: la posicion de trabajo (fila)
	call piezas_casilla		;5e81   ; Las 4 piezas de la casilla HL en 0xD200 (capa de 0xC81E)
	ld de,(0d200h)		;5e84   ; 0xD200: las 4 piezas de la casilla
	ld bc,(0d202h)		;5e88
	call quita_corazones		;5e8c   ; Las piezas de corazon (0x78-0x7F) cuentan como libres; si es un corazon, 0xD1F5
	ld a,d			;5e8f
	or e			;5e90
	or b			;5e91
	or c			;5e92
	jr nz,L_5E9C		;5e93
	ld (0d018h),hl		;5e95   ; se baja del huevo
	xor a			;5e98
	ld (0d229h),a		;5e99   ; 0xD229: el jugador montado en el huevo
L_5E9C:
	ld hl,0d018h		;5e9c   ; 0xD018: el jugador: fila
	ld bc,064fbh		;5e9f
	call anima		;5ea2   ; El dibujo segun el sentido y el paso (tabla BC, 4 bytes por sentido) en 0xD014/0xD016
L_5EA5:
	call dibuja_jugador		;5ea5   ; Prepara y dibuja al jugador
	ld a,(0d1f5h)		;5ea8   ; si habia un corazon donde se bajo, lo coge
	and a			;5eab
	ret z			;5eac
	ld c,a			;5ead
	xor a			;5eae
	ld (0d1f5h),a		;5eaf   ; 0xD1F5: corazon en esta casilla
	jp coge_corazon		;5eb2   ; -> Corazon: uno mas (0xD1F4), punto y, si era corazon de disparos (no 0x78), dos disparos mas
quita_corazones:		; Las piezas de corazon (0x78-0x7F) cuentan como libres; si es un corazon, 0xD1F5
	push hl			;5eb5
	ld a,d			;5eb6   ; 0x78 o 0x7C: un corazon en esa casilla
	and 0fbh		;5eb7
	cp 078h		;5eb9
	jr nz,L_5EC1		;5ebb
	ld a,d			;5ebd
	ld (0d1f5h),a		;5ebe   ; 0xD1F5: corazon en esta casilla
L_5EC1:
	ld h,0f8h		;5ec1   ; las piezas 0x78-0x7F (corazones) como libres
	ld l,078h		;5ec3
	ld a,d			;5ec5
	and h			;5ec6
	cp l			;5ec7
	jr nz,L_5ECC		;5ec8
	ld d,000h		;5eca
L_5ECC:
	ld a,e			;5ecc
	and h			;5ecd
	cp l			;5ece
	jr nz,L_5ED3		;5ecf
	ld e,000h		;5ed1
L_5ED3:
	ld a,b			;5ed3
	and h			;5ed4
	cp l			;5ed5
	jr nz,L_5EDA		;5ed6
	ld b,000h		;5ed8
L_5EDA:
	ld a,c			;5eda
	and h			;5edb
	cp l			;5edc
	jr nz,L_5EE1		;5edd
	ld c,000h		;5edf
L_5EE1:
	pop hl			;5ee1
	ret			;5ee2
mueve_jugador:		; El jugador: segun el mando, anda, empuja o coge el corazon de la casilla
	ld a,(0d229h)		;5ee3   ; 0xD229: el jugador montado en el huevo
	and a			;5ee6
	jp nz,jugador_empujado		;5ee7   ; -> El jugador encima de un huevo que se mueve: va con el y no se controla
	call lee_mando		;5eea   ; Graba el mando para la demostracion y, si hay direccion, pasa a 0xD01A
	jr z,L_5F10		;5eed
	ld (0d013h),a		;5eef   ; 0xD013: el sentido de trabajo
	call jugador_a_trabajo		;5ef2   ; 0xD011 = la posicion del jugador (0xD018)
	call mira_delante		;5ef5   ; Las 2 piezas de delante en el sentido 0xD013, de las dos capas (0xD1EE y 0xD1F0)
	call que_hay_delante		;5ef8   ; Que hay en las 2 piezas de delante: 0 no se pasa, 1 enemigo, 2 bloque verde que se...
	ld c,a			;5efb   ; 0 o 1: no puede pasar
	cp 002h		;5efc
	ld a,000h		;5efe
	jr c,L_5F10		;5f00
	ld a,c			;5f02   ; 2: empuja un bloque
	jr z,empuja_bloque		;5f03   ; -> Empuja el bloque verde de delante (0xD1EA)
	cp 005h		;5f05   ; 5: empuja un huevo
	jr z,empuja_huevo		;5f07   ; -> Empuja el huevo de delante (0xD1EB); si tiene agua o hueco detras, lo mete (0x5FD0)
	xor a			;5f09   ; otra cosa: no anda
	ld (0d22fh),a		;5f0a
	ld a,(0d01ah)		;5f0d   ; 0xD01A: el jugador: sentido
L_5F10:
	ld hl,0d018h		;5f10   ; 0xD018: el jugador: fila
	call un_paso		;5f13   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
	ld bc,064fbh		;5f16
	call anima		;5f19   ; El dibujo segun el sentido y el paso (tabla BC, 4 bytes por sentido) en 0xD014/0xD016
	call dibuja_jugador		;5f1c   ; Prepara y dibuja al jugador
	ld hl,0d018h		;5f1f   ; en casilla entera (fila y columna de la misma paridad) mira si hay corazon
	ld a,(hl)			;5f22
	inc hl			;5f23
	xor (hl)			;5f24
	and 001h		;5f25
	ret nz			;5f27
	call jugador_a_trabajo		;5f28   ; 0xD011 = la posicion del jugador (0xD018)
	call dir_nombres		;5f2b   ; HL = la direccion en la tabla de nombres (0x1800) de la posicion HL: 0x1800 + L/2*32 +...
	call mapa_de_vram		;5f2e   ; HL = la direccion en el mapa (0xC81E) de la VRAM HL
	ld a,(hl)			;5f31   ; la pieza del mapa: 0x78 o 0x7C
	ld c,a			;5f32
	and 0fbh		;5f33
	cp 078h		;5f35
	ret nz			;5f37
coge_corazon:		; Corazon: uno mas (0xD1F4), punto y, si era corazon de disparos (no 0x78), dos disparos mas
	ld a,c			;5f38
	push af			;5f39
	call borra_casilla		;5f3a   ; Borra las 4 piezas de la casilla de 0xD011 en el mapa y repinta lo que hay debajo
	ld hl,0d1f4h		;5f3d   ; 0xD1F4: los corazones cogidos
	inc (hl)			;5f40
	ld hl,0d1f2h		;5f41   ; 0xD1F2: los corazones que quedan
	call resta_bcd		;5f44   ; (HL) - 1 en BCD
	ld hl,00001h		;5f47   ; un punto (salvo en la sala BONUS)
	ld a,(0c81ch)		;5f4a   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;5f4d
	call z,suma_puntos		;5f4e   ; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
	pop af			;5f51
	cp 078h		;5f52   ; 0x7C: el corazon con dos disparos mas y el sonido 3
	ret z			;5f54
	ld hl,0d0d0h		;5f55   ; 0xD0D0: los disparos que quedan
	call suma_bcd		;5f58   ; (HL) + 1 en BCD
	call suma_bcd		;5f5b   ; (HL) + 1 en BCD
	ld a,003h		;5f5e
	jp toca		;5f60   ; -> Toca el sonido A guardando los registros
empuja_bloque:		; Empuja el bloque verde de delante (0xD1EA)
	ld iy,0d1eah		;5f63   ; 0xD1EA: el bloque empujado (pasos)
	call puede_empujar		;5f67   ; Si la casilla de detras de lo empujado esta libre: NZ si no se puede
	jp L_5F10		;5f6a
empuja_huevo:		; Empuja el huevo de delante (0xD1EB); si tiene agua o hueco detras, lo mete (0x5FD0)
	ld iy,0d1ebh		;5f6d   ; 0xD1EB: el huevo empujado (pasos)
	call puede_empujar		;5f71   ; Si la casilla de detras de lo empujado esta libre: NZ si no se puede
	jp z,L_5F10		;5f74   ; el huevo no se puede empujar: no se mueve
	call huevo_al_agua		;5f77   ; Si delante del huevo hay agua (0x5C 0x5C): el enemigo del huevo pasa a estado 8 y el...
	jp L_5F10		;5f7a
puede_empujar:		; Si la casilla de detras de lo empujado esta libre: NZ si no se puede
	push iy		;5f7d
	call jugador_a_trabajo		;5f7f   ; 0xD011 = la posicion del jugador (0xD018)
	ld a,(0d013h)		;5f82   ; lo de detras de lo empujado
	call avanza_dos		;5f85   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	call fuego_delante		;5f88   ; NZ si hay un fuego encendido en la casilla de delante (en el sentido 0xD013)
	jr nz,L_5F92		;5f8b   ; un fuego o algo detras: no se puede
	call delante_libre		;5f8d   ; Lo que hay delante, con el cofre y las piezas 1 como libres (DE)
	ld a,d			;5f90
	or e			;5f91
L_5F92:
	pop iy		;5f92
	ld a,000h		;5f94
	ret nz			;5f96
	ld (0d22fh),a		;5f97
	ld (iy+000h),002h		;5f9a   ; se puede: 2 pasos de empuje
	ld a,(0d01ah)		;5f9e   ; 0xD01A: el jugador: sentido
	ret			;5fa1
cofre_libre:		; Las piezas del cofre (0xD8-0xDF) y las 1 cuentan como libres en 0xD1EE
	ld de,(0d1eeh)		;5fa2   ; 0xD1EE: las 2 piezas de delante (capa del mapa)
	ld a,d			;5fa6   ; 0xD8-0xDF (el cofre) cuenta como libre
	and 0fch		;5fa7
	cp 0dch		;5fa9
	jr nz,L_5FAF		;5fab
	ld d,000h		;5fad
L_5FAF:
	cp 0d8h		;5faf
	jr nz,L_5FB5		;5fb1
	ld d,000h		;5fb3
L_5FB5:
	ld a,e			;5fb5
	and 0fch		;5fb6
	cp 0dch		;5fb8
	jr nz,L_5FBE		;5fba
	ld e,000h		;5fbc
L_5FBE:
	cp 0d8h		;5fbe
	jr nz,L_5FC4		;5fc0
	ld e,000h		;5fc2
L_5FC4:
	ld a,001h		;5fc4   ; y la pieza 1 tambien
	cp d			;5fc6
	jr nz,L_5FCB		;5fc7
	ld d,000h		;5fc9
L_5FCB:
	cp e			;5fcb
	ret nz			;5fcc
	ld e,000h		;5fcd
	ret			;5fcf
huevo_al_agua:		; Si delante del huevo hay agua (0x5C 0x5C): el enemigo del huevo pasa a estado 8 y el huevo flota (0xD220 = 6)
	ld a,(0d220h)		;5fd0   ; 0xD220: el huevo flotando
	and a			;5fd3
	ld a,000h		;5fd4   ; ya hay un huevo flotando: nada
	ret nz			;5fd6
	call pos_jugador		;5fd7   ; la casilla de detras del huevo
	call avanza_dos		;5fda   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	call avanza_hl		;5fdd   ; (HL) avanza dos pasos en el sentido 0xD013
	call avanza_hl		;5fe0   ; (HL) avanza dos pasos en el sentido 0xD013
	ld hl,(0d011h)		;5fe3   ; 0xD011: la posicion de trabajo (fila)
	call piezas_casilla		;5fe6   ; Las 4 piezas de la casilla HL en 0xD200 (capa de 0xC81E)
	ld de,05c5ch		;5fe9   ; las 4 piezas de agua (0x5C)?
	ld hl,(0d200h)		;5fec   ; 0xD200: las 4 piezas de la casilla
	xor a			;5fef
	sbc hl,de		;5ff0
	ret nz			;5ff2
	ld hl,(0d200h)		;5ff3   ; 0xD200: las 4 piezas de la casilla
	xor a			;5ff6
	sbc hl,de		;5ff7
	ret nz			;5ff9
	call pos_jugador		;5ffa   ; el huevo empujado: el enemigo que lo es (estado 1 o 2)
	call avanza_dos		;5ffd   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	ld de,(0d011h)		;6000   ; 0xD011: la posicion de trabajo (fila)
	call tablas_enemigos		;6004   ; IY = 0xD137, IX = 0xD113
	ld b,023h		;6007
L_6009:
	call lee_iy_hl		;6009   ; HL = la palabra de (IY)
	ld a,(ix+000h)		;600c
	and a			;600f
	jr z,L_601B		;6010
	cp 003h		;6012
	jr nc,L_601B		;6014
	and a			;6016
	sbc hl,de		;6017
	jr z,L_6024		;6019
L_601B:
	inc ix		;601b
	call iy_mas_4		;601d   ; IY += 4
	djnz L_6009		;6020
	xor a			;6022
	ret			;6023
L_6024:
	ld (ix+000h),008h		;6024   ; estado 8: el huevo flota (0xD220 = 6)
	ld a,006h		;6028
	ld (0d220h),a		;602a   ; 0xD220: el huevo flotando
	xor a			;602d
	ld (0d22fh),a		;602e
	ld a,(0d01ah)		;6031   ; 0xD01A: el jugador: sentido
	ret			;6034
fuego_delante:		; NZ si hay un fuego encendido en la casilla de delante (en el sentido 0xD013)
	ld a,(0d1fch)		;6035
	and a			;6038
	ret z			;6039
	ld a,(0d063h)		;603a   ; 0xD063: cuantos dragones
	and a			;603d
	ret z			;603e
	ld b,a			;603f
	ld iy,0d0d7h		;6040   ; 0xD0D7: los fuegos de los dragones (6 bytes cada uno)
	ld hl,(0d011h)		;6044   ; la casilla de delante
	ex de,hl			;6047
	call avanza_uno		;6048   ; 0xD011 avanza un paso en el sentido 0xD013
	ld hl,(0d011h)		;604b   ; 0xD011: la posicion de trabajo (fila)
	ex de,hl			;604e
	ld (0d011h),hl		;604f   ; 0xD011: la posicion de trabajo (fila)
L_6052:
	push bc			;6052
	ld a,(iy+005h)		;6053   ; los fuegos encendidos
	and 080h		;6056
	jr z,L_6087		;6058
	ld a,(0d013h)		;605a   ; yendo en horizontal: fuego en la misma columna? a menos de una casilla de fila
	and 002h		;605d
	jr z,L_6075		;605f
	ld a,(iy+001h)		;6061
	cp d			;6064
	jr nz,L_6075		;6065
	ld a,(iy+000h)		;6067
	sub e			;606a
	jr nc,L_606F		;606b
	neg		;606d
L_606F:
	cp 004h		;606f
	jr c,L_608F		;6071
	jr L_6087		;6073
L_6075:
	ld a,(iy+000h)		;6075   ; en vertical: en la misma fila, a menos de una casilla de columna
	cp e			;6078
	jr nz,L_6087		;6079
	ld a,(iy+001h)		;607b
	sub d			;607e
	jr nc,L_6083		;607f
	neg		;6081
L_6083:
	cp 004h		;6083
	jr c,L_608F		;6085
L_6087:
	call iy_mas_6		;6087   ; IY += 6
	pop bc			;608a
	djnz L_6052		;608b
	xor a			;608d
	ret			;608e
L_608F:
	pop bc			;608f   ; hay fuego: NZ
	ld a,001h		;6090
	and a			;6092
	ret			;6093
muere:		; El jugador muere: musica 7, parpadea, da vueltas (0x6120) y pierde una vida; luego el siguiente o fin
	call espera_musica		;6094   ; Espera a que acabe el efecto que suena
	call inicia_sonido		;6097   ; Los dos canales de sonido parados
	ld a,007h		;609a   ; el sonido 7
	call toca		;609c   ; Toca el sonido A guardando los registros
	ld a,(0c81ch)		;609f   ; en la sala BONUS no se pierde vida: solo se repite
	and a			;60a2
	jp nz,L_4689		;60a3   ; en la sala BONUS morir es acabarla: va como si se superara
	call rotulo_jugador_on		;60a6   ; El rotulo del jugador que juega, encendido
	ld a,098h		;60a9   ; el jugador salta 3 veces (0x98 <-> 0xC4)
	ld (0d01bh),a		;60ab   ; 0xD01B: el sprite del jugador (dibujo y color)
	call xy_jugador		;60ae   ; 0xD009 = la posicion de pantalla del jugador
	ld c,003h		;60b1
L_60B3:
	push bc			;60b3
	call sprite_jugador		;60b4   ; El sprite 0x1B en 0xD01B
	pop bc			;60b7
	dec c			;60b8
	jr z,L_60D8		;60b9
	ld a,(0d01bh)		;60bb   ; 0xD01B: el sprite del jugador (dibujo y color)
	xor 05ch		;60be
	ld (0d01bh),a		;60c0   ; 0xD01B: el sprite del jugador (dibujo y color)
	cp 0c4h		;60c3
	ld a,(0d009h)		;60c5   ; 0xD009: la Y del sprite
	jr nz,L_60CC		;60c8
	sub 008h		;60ca
L_60CC:
	add a,004h		;60cc
	ld (0d009h),a		;60ce   ; 0xD009: la Y del sprite
	ld b,00ah		;60d1   ; 10 cuadros
	call espera_b		;60d3   ; Espera B cuadros
	jr L_60B3		;60d6
L_60D8:
	ld b,00ah		;60d8   ; 10 cuadros
	call espera_b		;60da   ; Espera B cuadros
	ld c,006h		;60dd   ; las vueltas de la tabla 0x6120 (dibujo, color)
	ld iy,06120h		;60df
L_60E3:
	ld a,(iy+000h)		;60e3
	ld (0d01bh),a		;60e6   ; 0xD01B: el sprite del jugador (dibujo y color)
	ld a,(iy+001h)		;60e9
	ld (0d01dh),a		;60ec   ; 0xD01D: el 2o sprite del jugador (dibujo)
	push bc			;60ef
	call sprite_jugador		;60f0   ; El sprite 0x1B en 0xD01B
	pop bc			;60f3
	dec c			;60f4
	jr z,L_610B		;60f5
	call iy_mas_2		;60f7   ; IY += 2
	ld a,(iy+000h)		;60fa
	and a			;60fd
	jr nz,L_6104		;60fe
	ld iy,06120h		;6100
L_6104:
	ld b,00ah		;6104   ; 10 cuadros
	call espera_b		;6106   ; Espera B cuadros
	jr L_60E3		;6109
L_610B:
	ld b,020h		;610b   ; 32 cuadros
	call espera_b		;610d   ; Espera B cuadros
	ld a,(0c819h)		;6110   ; una vida menos (en BCD), salvo en la demostracion
	and a			;6113
	jr nz,$+21		;6114
	call vidas_jugador		;6116   ; HL = las vidas del jugador que juega (0xC811 o 0xC812)
	ld a,(hl)			;6119
	sub 001h		;611a
	daa			;611c
	ld (hl),a			;611d
	jr $+11		;611e

; ----------------------------------------------------------------------
; DATOS vueltas_muerte: Los dibujos de la vuelta al morir (dibujo, color)
;   hasta un 0
;   0x6120..0x6129  (9 bytes)
DATA_vueltas_muerte:
	defb 0dch,0d8h,0cch,0c8h,0d4h,0d0h,0c4h,080h,000h	; 6120  .........

; ======================================================================
; CODIGO 0x6129..0x61be  (149 bytes)
; ======================================================================


fin_de_vida:		; Tras morir: marcador, CTRL (fila 6 bit 1) corta la partida, cambia de jugador y monta la ronda
	call pinta_marcador		;6129   ; El record, los puntos de los dos jugadores y las vidas
	call pinta_disparos		;612c   ; Pinta el numero de disparos (0xD0D0) junto al huevo del marcador
	ld a,006h		;612f   ; CTRL pulsado: se acaba como en la demostracion
	call lee_fila		;6131   ; SNSMAT de la fila A, leida dos veces hasta que coincide; A = teclas pulsadas a 1
	and 002h		;6134
	jr z,L_613D		;6136   ; CTRL pulsado: cuenta como demostracion y se acaba
	ld a,001h		;6138
	ld (0c819h),a		;613a   ; 0xC819: la demostracion
L_613D:
	ld hl,(0d2d2h)		;613d   ; cierra la grabacion del mando con 0x40
	inc hl			;6140
	ld (hl),040h		;6141
	ld a,(0c819h)		;6143   ; 0xC819: la demostracion
	and a			;6146
	jr nz,fin_partida		;6147   ; -> Fin de la partida: en la demostracion al titulo; si no, la pantalla de fin (0xAF03) y...
	ld hl,0c811h		;6149   ; sin vidas en ninguno de los dos: fin
	ld a,(hl)			;614c
	inc hl			;614d
	or (hl)			;614e
	jr z,fin_partida		;614f   ; -> Fin de la partida: en la demostracion al titulo; si no, la pantalla de fin (0xAF03) y...
	ld a,(0c80eh)		;6151   ; 0xC80E: dos jugadores
	and a			;6154
	jr z,L_6165		;6155
L_6157:
	ld hl,0c80fh		;6157   ; dos jugadores: el turno pasa al otro si le quedan vidas
	ld a,(hl)			;615a
	xor 001h		;615b
	ld (hl),a			;615d
	call vidas_jugador		;615e   ; HL = las vidas del jugador que juega (0xC811 o 0xC812)
	ld a,(hl)			;6161
	and a			;6162
	jr z,L_6157		;6163   ; el otro tambien sin vidas: vuelve al primero
L_6165:
	ld hl,0c81bh		;6165   ; ronda 0x65 (101): la ultima
	ld a,(hl)			;6168
	cp 065h		;6169
	jr nz,L_6193		;616b
	ld a,(0c81ch)		;616d   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;6170
	jr nz,L_6193		;6171
	ld a,(0c81ah)		;6173   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;6176
	jr z,L_617D		;6177   ; en el TYPE B la ronda 101 vuelve a la 1
	ld (hl),001h		;6179
	jr L_6193		;617b
L_617D:
	ld a,(0c807h)		;617d   ; la clave especial se pide una sola vez (0xC807)
	and a			;6180
	jr nz,L_6193		;6181
	ld a,001h		;6183   ; TYPE A: la clave especial de 10 iconos (0xAC67 con A = 1); mal metida, al titulo
	call pantalla_clave		;6185   ; La pantalla de la clave: 0xD864 = 0 PASSWORD (5 iconos), 1 SPECIAL WORD (10)
	jp c,vuelve_al_titulo		;6188   ; mal metida: al titulo
	ld a,065h		;618b   ; bien: se juega la ronda 101
	ld (0c81bh),a		;618d   ; 0xC81B: la ronda
	ld (0c807h),a		;6190
L_6193:
	call limpia_pantalla		;6193   ; La tabla de nombres a 0 y los dos mapas de RAM (0xC81E, 0x7E4 bytes) a 0
	call marco_y_marcador		;6196   ; El marco de ladrillo, la columna del marcador y sus textos (TOP, 1UP, 2UP, POWER, ROUND)
	call sprites_fuera		;6199   ; Todos los sprites fuera: 256 bytes de 0xD1 desde 0x1B00 (las dos tablas)
	jp empieza_ronda		;619c   ; -> Monta la ronda: limpia su RAM (0xD025-0xD2D1) y pone los valores de partida
sprites_fuera:		; Todos los sprites fuera: 256 bytes de 0xD1 desde 0x1B00 (las dos tablas)
	ld hl,01b00h		;619f   ; 0x1B00: atributos de sprites (tabla 1), el 0
	ld bc,00100h		;61a2   ; las dos tablas de atributos, Y = 0xD1 (fuera)
	ld a,0d1h		;61a5
	jp 00056h		;61a7   ; BIOS FILVRM - Fills VRAM with value
fin_partida:		; Fin de la partida: en la demostracion al titulo; si no, la pantalla de fin (0xAF03) y otra partida o el titulo
	xor a			;61aa
	ld (0c81ch),a		;61ab   ; 0xC81C: la sala BONUS (0 = ronda normal)
	ld a,(0c819h)		;61ae   ; 0xC819: la demostracion
	and a			;61b1
	jp nz,titulo		;61b2   ; -> El titulo y el menu (0xB2DA); con boton, la partida del TYPE elegido; sin el, la...
	call pantalla_fin		;61b5   ; GAME OVER con musica 11 y la cuenta de 10 a 1: con el boton, NC (seguir)
	jp c,titulo		;61b8   ; sin boton en la cuenta: al titulo; con boton, otra partida
	jp empieza_partida		;61bb   ; -> Vidas, pantalla del juego y la primera ronda

; ----------------------------------------------------------------------
; DATOS sin_uso_61be: 11 bytes que nada lee
;   0x61be..0x61c9  (11 bytes)
DATA_sin_uso_61be:
	defb 079h,0e6h,004h,0c2h,0f5h,043h,03eh,01bh,0c3h,02fh,065h	; 61be  y....C>../e

; ======================================================================
; CODIGO 0x61c9..0x6478  (687 bytes)
; ======================================================================


resta_bcd:		; (HL) - 1 en BCD
	push af			;61c9
	ld a,(hl)			;61ca
	sub 001h		;61cb
	jr L_61D3		;61cd
suma_bcd:		; (HL) + 1 en BCD
	push af			;61cf
	ld a,(hl)			;61d0
	add a,001h		;61d1
L_61D3:
	daa			;61d3
	ld (hl),a			;61d4
	pop af			;61d5
	ret			;61d6
abre_cofre:		; Todos los corazones: 0xD1F3 = 1 y el cofre (0xD1C7) se pinta abierto (pieza 0x0C)
	ld a,001h		;61d7
	ld (0d1ffh),a		;61d9   ; 0xD1FF: pintar solo en el mapa
	ld (0d1f3h),a		;61dc   ; 0xD1F3: el cofre abierto
	ld a,00ch		;61df   ; el cofre abierto (pieza 0x0C) en el mapa y pintado con el fondo
	ld hl,(0d1c7h)		;61e1   ; 0xD1C7: el sitio del cofre
	call pinta_casilla		;61e4   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	xor a			;61e7
	ld (0d1ffh),a		;61e8   ; 0xD1FF: pintar solo en el mapa
	ld hl,(0d1c7h)		;61eb   ; 0xD1C7: el sitio del cofre
	call piezas_fondo		;61ee   ; Las 4 piezas del fondo (capa de 0xCB1E) de la casilla HL en 0xD204
	jp pinta_casilla_mezcla		;61f1   ; -> Pinta la casilla con las piezas de 0xD200 y, donde esten a 0, las del fondo (0xD204)
piezas_fondo:		; Las 4 piezas del fondo (capa de 0xCB1E) de la casilla HL en 0xD204
	call piezas_casilla		;61f4   ; Las 4 piezas de la casilla HL en 0xD200 (capa de 0xC81E)
	push af			;61f7
	push iy		;61f8
	ld iy,0d204h		;61fa   ; 0xD204: las 4 piezas de fondo de la casilla
	ld a,001h		;61fe   ; A = 1: la capa de fondo
	jr L_620A		;6200
piezas_casilla:		; Las 4 piezas de la casilla HL en 0xD200 (capa de 0xC81E)
	push af			;6202
	push iy		;6203
	ld iy,0d200h		;6205   ; 0xD200: las 4 piezas de la casilla
	xor a			;6209   ; A = 0: el mapa
L_620A:
	call lee_cuatro_piezas		;620a   ; Las 4 piezas (arriba izquierda, arriba derecha, abajo...) de una de las dos capas en (IY)
	pop iy		;620d
	pop af			;620f
	ret			;6210
lee_cuatro_piezas:		; Las 4 piezas (arriba izquierda, arriba derecha, abajo...) de una de las dos capas en (IY)
	push bc			;6211
	push de			;6212
	push hl			;6213
	call dir_nombres		;6214   ; HL = la direccion en la tabla de nombres (0x1800) de la posicion HL: 0x1800 + L/2*32 +...
	and a			;6217
	jr nz,L_621F		;6218
	call mapa_de_vram		;621a   ; HL = la direccion en el mapa (0xC81E) de la VRAM HL
	jr L_6222		;621d
L_621F:
	call fondo_de_vram		;621f   ; HL = la direccion en la capa de fondo (0xCB1E)
L_6222:
	ld bc,0001fh		;6222   ; dos piezas de arriba y dos de abajo
	ld d,(hl)			;6225
	inc hl			;6226
	ld e,(hl)			;6227
	add hl,bc			;6228
	call pon_iy_de		;6229   ; (IY) = DE
	ld d,(hl)			;622c
	inc hl			;622d
	ld e,(hl)			;622e
	ld (iy+002h),e		;622f
	ld (iy+003h),d		;6232
	pop hl			;6235
	pop de			;6236
	pop bc			;6237
	ret			;6238
cerca_de_jugador:		; En la sala BONUS: si la casilla de delante es la del jugador, 0xD1EC = 0xD4D4
	ld de,(0d1eeh)		;6239   ; 0xD1EE: las 2 piezas de delante (capa del mapa)
	ld (0d1ech),de		;623d
	ld hl,(0d011h)		;6241   ; 0xD011: la posicion de trabajo (fila)
	push hl			;6244
	call avanza_dos		;6245   ; la casilla de delante del actor
	ld hl,(0d011h)		;6248   ; 0xD011: la posicion de trabajo (fila)
	ld de,(0d018h)		;624b   ; 0xD018: el jugador: fila
	ld a,(0d013h)		;624f   ; 0xD013: el sentido de trabajo
	and 002h		;6252   ; se compara a lo largo del eje en que va
	jr nz,L_625C		;6254
	ld a,h			;6256
	ld h,l			;6257
	ld l,a			;6258
	ld a,d			;6259
	ld d,e			;625a
	ld e,a			;625b
L_625C:
	ld a,h			;625c
	sub d			;625d
	jr nc,L_6262		;625e
	neg		;6260
L_6262:
	cp 002h		;6262   ; a menos de media casilla en un eje y de una en el otro: es el jugador
	jr nc,L_6277		;6264
	ld a,l			;6266
	sub e			;6267
	jr nc,L_626C		;6268
	neg		;626a
L_626C:
	cp 004h		;626c
	jr nc,L_6277		;626e
	ld de,0d4d4h		;6270
	ld (0d1ech),de		;6273
L_6277:
	pop hl			;6277
	ld (0d011h),hl		;6278   ; 0xD011: la posicion de trabajo (fila)
	ret			;627b
mira_delante:		; Las 2 piezas de delante en el sentido 0xD013, de las dos capas (0xD1EE y 0xD1F0)
	push af			;627c
	push bc			;627d
	push de			;627e
	push hl			;627f
	ld hl,(0d011h)		;6280   ; la posicion de trabajo se guarda
	push hl			;6283
	call avanza_si		;6284   ; delante (o donde toca segun el sentido)
	call dir_nombres		;6287   ; donde cae en la pantalla
	push hl			;628a
	call mapa_de_vram		;628b   ; las 2 piezas del borde en el mapa
	call dos_piezas		;628e   ; D y E: las 2 piezas del borde que toca segun el sentido
	ld (0d1eeh),de		;6291   ; 0xD1EE: las 2 piezas de delante (capa del mapa)
	pop hl			;6295   ; la misma direccion
	call fondo_de_vram		;6296   ; y en el fondo
	call dos_piezas		;6299   ; D y E: las 2 piezas del borde que toca segun el sentido
	ld (0d1f0h),de		;629c   ; 0xD1F0: las 2 piezas de delante (capa de fondo)
	pop hl			;62a0
	ld (0d011h),hl		;62a1   ; la posicion de trabajo de antes
	ld a,(0c81ch)		;62a4   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;62a7
	call nz,cerca_de_jugador		;62a8   ; En la sala BONUS: si la casilla de delante es la del jugador, 0xD1EC = 0xD4D4
	pop hl			;62ab
	pop de			;62ac
	pop bc			;62ad
	pop af			;62ae
	ret			;62af
dos_piezas:		; D y E: las 2 piezas del borde que toca segun el sentido
	ld d,(hl)			;62b0   ; D = la primera pieza
	inc hl			;62b1
	ld a,(0d013h)		;62b2   ; 0xD013: el sentido de trabajo
	and 002h		;62b5   ; en horizontal la segunda es la de abajo (+32); en vertical, la de al lado
	jr z,L_62BD		;62b7
	ld bc,0001fh		;62b9   ; en vertical, la de abajo (+32 - 1)
	add hl,bc			;62bc
L_62BD:
	ld e,(hl)			;62bd   ; E = la segunda
	ret			;62be
delante_libre:		; Lo que hay delante, con el cofre y las piezas 1 como libres (DE)
	push bc			;62bf
	push hl			;62c0
	call mira_delante		;62c1   ; Las 2 piezas de delante en el sentido 0xD013, de las dos capas (0xD1EE y 0xD1F0)
	call cofre_libre		;62c4   ; Las piezas del cofre (0xD8-0xDF) y las 1 cuentan como libres en 0xD1EE
	pop hl			;62c7
	pop bc			;62c8
	ret			;62c9
avanza_si:		; Avanza la posicion 0xD011 un paso si el sentido no es 1 ni 7, o dos
	push af			;62ca
	push bc			;62cb
	push de			;62cc
	call avanza_uno		;62cd   ; 0xD011 avanza un paso en el sentido 0xD013
	cp 001h		;62d0   ; arriba o izquierda: un paso; abajo o derecha: tres (el borde de enfrente)
	jr z,L_62D9		;62d2
	cp 007h		;62d4
	call nz,avanza_hl		;62d6   ; (HL) avanza dos pasos en el sentido 0xD013
L_62D9:
	ld hl,(0d011h)		;62d9   ; 0xD011: la posicion de trabajo (fila)
	pop de			;62dc
	pop bc			;62dd
	pop af			;62de
	ret			;62df
avanza_dos:		; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	call avanza_uno		;62e0   ; 0xD011 avanza un paso en el sentido 0xD013
	jr avanza_hl		;62e3   ; -> (HL) avanza dos pasos en el sentido 0xD013
avanza_uno:		; 0xD011 avanza un paso en el sentido 0xD013
	ld hl,0d011h		;62e5   ; 0xD011: la posicion de trabajo (fila)
avanza_hl:		; (HL) avanza dos pasos en el sentido 0xD013
	call un_paso_trabajo		;62e8   ; dos pasos: llama dos veces
un_paso_trabajo:		; (HL) un paso en el sentido de trabajo 0xD013
	ld a,(0d013h)		;62eb   ; 0xD013: el sentido de trabajo
	push af			;62ee
	call un_paso		;62ef   ; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
	pop af			;62f2
	ret			;62f3
que_hay_delante:		; Que hay en las 2 piezas de delante: 0 no se pasa, 1 enemigo, 2 bloque verde que se empuja, 3 corazon, 4 libre, 5 huevo que se empuja, 6 el jugador (sala BONUS)
	ld a,(0d212h)		;62f4   ; 0xD212: mueve un rodador (no mira flechas ni sube al huevo)
	and a			;62f7
	jr nz,L_6317		;62f8   ; 0xD212: los rodadores no miran flechas
	ld de,(0d1f0h)		;62fa   ; 0xD1F0: las 2 piezas de delante (capa de fondo)
	ld h,0ffh		;62fe
	ld a,(0d013h)		;6300   ; una flecha (0x10-0x1E) que solo deja pasar en su sentido
	cp 005h		;6303
	jp z,flecha_abajo		;6305   ; -> Sentido 5: las flechas 0x10/0x11 no dejan pasar
	cp 001h		;6308
	jp z,flecha_arriba		;630a   ; -> Sentido 1: las 0x16/0x17
	cp 007h		;630d
	jp z,flecha_izquierda		;630f   ; -> Sentido 7: las 0x19/0x1B
	cp 003h		;6312
	jp z,flecha_derecha		;6314   ; -> Sentido 3: las 0x1C/0x1E
L_6317:
	ld de,(0d1eeh)		;6317   ; 0x70-0x73 delante: no se pasa (0)
	ld h,0fch		;631b
	ld c,070h		;631d
	call compara_piezas		;631f   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_6362		;6322
	ld c,05ch		;6324   ; 0x5C: agua; solo se pasa subiendo al huevo que flota justo delante
	call compara_piezas		;6326   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_6380		;6329
	ld c,074h		;632b   ; 0x74-0x77: el bloque verde
	call compara_piezas		;632d   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_6364		;6330
	ld h,0c0h		;6332   ; 0x80-0xBF: enemigo (1)
	ld c,080h		;6334
	call compara_piezas		;6336   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_636F		;6339
	ld h,0f0h		;633b   ; 0xC0-0xCF: enemigo (1)
	ld c,0c0h		;633d
	call compara_piezas		;633f   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_636F		;6342
	ld h,0f8h		;6344   ; 0xE0-0xE7: huevo (5)
	ld c,0e0h		;6346
	call compara_piezas		;6348   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_6375		;634b
	ld h,0f8h		;634d   ; 0x78-0x7F: corazon (3)
	ld c,078h		;634f
	call compara_piezas		;6351   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_6372		;6354
	ld h,0ffh		;6356   ; 0xD4: el jugador (6)
	ld c,0d4h		;6358
	call compara_piezas		;635a   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_63AC		;635d
	ld a,004h		;635f   ; nada de eso: libre (4)
	ret			;6361
L_6362:
	xor a			;6362   ; 0: no se pasa
	ret			;6363
L_6364:
	cp 003h		;6364   ; bloque: se empuja si las dos son el mismo bloque bien alineado
	jr nz,L_6362		;6366
	ld a,d			;6368   ; y la de la izquierda (D) es la primera del bloque: 2
	cp e			;6369
	jr nc,L_6362		;636a
	ld a,002h		;636c
	ret			;636e
L_636F:
	ld a,001h		;636f   ; 1: enemigo
	ret			;6371
L_6372:
	ld a,003h		;6372   ; 3: corazon
	ret			;6374
L_6375:
	cp 003h		;6375   ; huevo: igual
	jr nz,L_6362		;6377
	ld a,d			;6379   ; 5: huevo empujable
	cp e			;637a
	jr nc,L_6362		;637b
	ld a,005h		;637d
	ret			;637f
L_6380:
	ld a,(0d220h)		;6380   ; agua: el jugador sube al huevo que flota si esta justo delante
	and a			;6383
	jr z,L_6362		;6384
	ld a,(0d212h)		;6386   ; 0xD212: mueve un rodador (no mira flechas ni sube al huevo)
	and a			;6389
	jr nz,L_6362		;638a
	ld iy,(0d223h)		;638c   ; 0xD223: el actor: IY
	call lee_iy_de		;6390   ; DE = la palabra de (IY)
	call pos_jugador		;6393   ; 0xD011 = la posicion del jugador (0xD018) y 0xD013 = su sentido (0xD01A)
	call avanza_dos		;6396   ; 0xD011 avanza dos pasos (media casilla) en el sentido 0xD013
	ld hl,(0d011h)		;6399   ; 0xD011: la posicion de trabajo (fila)
	and a			;639c
	sbc hl,de		;639d
	jr nz,L_6362		;639f
	ld (0d018h),de		;63a1   ; el jugador se pone sobre el huevo
	ld a,001h		;63a5
	ld (0d229h),a		;63a7   ; 0xD229: el jugador montado en el huevo
	xor a			;63aa
	ret			;63ab
L_63AC:
	ld a,006h		;63ac
	ret			;63ae
flecha_abajo:		; Sentido 5: las flechas 0x10/0x11 no dejan pasar
	ld c,010h		;63af
	call compara_piezas		;63b1   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_63BE		;63b4
	ld c,011h		;63b6
	call compara_piezas		;63b8   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jp z,L_6317		;63bb
L_63BE:
	xor a			;63be   ; la flecha contraria: no se pasa
	ret			;63bf
flecha_arriba:		; Sentido 1: las 0x16/0x17
	ld c,016h		;63c0
	call compara_piezas		;63c2   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_63CF		;63c5
	ld c,017h		;63c7
	call compara_piezas		;63c9   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jp z,L_6317		;63cc   ; ninguna flecha en contra: sigue mirando lo demas
L_63CF:
	xor a			;63cf
	ret			;63d0
flecha_izquierda:		; Sentido 7: las 0x19/0x1B
	ld c,019h		;63d1
	call compara_piezas		;63d3   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_63E0		;63d6
	ld c,01bh		;63d8
	call compara_piezas		;63da   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jp z,L_6317		;63dd
L_63E0:
	xor a			;63e0
	ret			;63e1
flecha_derecha:		; Sentido 3: las 0x1C/0x1E
	ld c,01ch		;63e2
	call compara_piezas		;63e4   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jr nz,L_63F1		;63e7
	ld c,01eh		;63e9
	call compara_piezas		;63eb   ; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	jp z,L_6317		;63ee
L_63F1:
	xor a			;63f1
	ret			;63f2
compara_piezas:		; Si D o E (con la mascara H) son la pieza C: bit 0 la de D, bit 1 la de E
	ld b,000h		;63f3
	ld a,d			;63f5   ; bit 0: D es la pieza C
	and h			;63f6
	cp c			;63f7
	jr nz,L_63FB		;63f8
	inc b			;63fa
L_63FB:
	ld a,e			;63fb   ; bit 1: E tambien
	and h			;63fc
	cp c			;63fd
	ld a,b			;63fe
	jr nz,L_6403		;63ff
	or 002h		;6401
L_6403:
	and a			;6403
	ret			;6404
jugador_entre_casillas:		; Si el jugador quedo a mitad de casilla, sigue andando (0xD25D)
	ld a,(0d229h)		;6405   ; 0xD229: el jugador montado en el huevo
	and a			;6408
	ret nz			;6409
	ld hl,0d018h		;640a   ; 0xD018: el jugador: fila
	call entre_casillas		;640d   ; en casilla entera: nada
	ret nc			;6410
	ld (0d013h),a		;6411   ; a mitad: sigue en el sentido guardado
	push af			;6414
	ld a,001h		;6415
	ld (0d25dh),a		;6417   ; 0xD25D: sigue andando
	pop af			;641a
	jp L_5F10		;641b
entre_casillas:		; NC si la posicion de HL esta en una casilla entera; si no, A = el sentido guardado
	ld a,(hl)			;641e   ; fila y columna de distinta paridad: a mitad de casilla (C)
	inc hl			;641f
	xor (hl)			;6420
	rrca			;6421
	ret nc			;6422
	inc hl			;6423   ; A = el sentido (byte 3)
	ld a,(hl)			;6424
	ret			;6425
sprite_doble:		; Un personaje de 2 sprites (dibujo y dibujo+4) con los datos de HL en el sprite A y A+1
	ld de,0d00dh		;6426   ; dibujo y color de los dos sprites a 0xD00D
	ld bc,00004h		;6429
	ldir		;642c
	push af			;642e
	ld hl,0d00dh		;642f
	call pon_sprite		;6432   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	pop af			;6435
	inc a			;6436
	ld hl,0d00fh		;6437
pon_sprite:		; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas (0x1B00 y la de 0x1B80 por 0x6478)
	push hl			;643a
	add a,a			;643b   ; la entrada del sprite A en la tabla 1 (0x1B00 + 4A)
	add a,a			;643c
	ld d,000h		;643d
	ld e,a			;643f
	ld hl,01b00h		;6440   ; 0x1B00: atributos de sprites (tabla 1), el 0
	add hl,de			;6443
	ex de,hl			;6444
	pop hl			;6445
	ld a,(hl)			;6446   ; dibujo y color tras la Y y la X de 0xD009
	ld (0d00bh),a		;6447
	inc hl			;644a
	ld a,(hl)			;644b   ; y el color
	ld (0d00ch),a		;644c
	ld hl,0d009h		;644f   ; 0xD009: la Y del sprite
	ld bc,00004h		;6452   ; Y, X, dibujo y color
	call ldirvm		;6455   ; LDIRVM guardando los registros
	push de			;6458   ; y la misma entrada en la tabla 2, en el sitio que da 0x6478
	ld a,e			;6459   ; el numero de sprite: (E / 4)
	rra			;645a
	rra			;645b
	and 01fh		;645c
	ld e,a			;645e
	ld d,000h		;645f
	ld hl,06478h		;6461   ; en la tabla 2 va en otro orden (la tabla de 0x6478)
	add hl,de			;6464
	ld a,(hl)			;6465
	add a,a			;6466   ; x 4 + 0x1B80
	add a,a			;6467
	add a,080h		;6468
	ld e,a			;646a
	ld d,01bh		;646b
	ld hl,0d009h		;646d   ; los mismos 4 bytes
	ld bc,00004h		;6470
	call ldirvm		;6473   ; LDIRVM guardando los registros
	pop de			;6476
	ret			;6477

; ----------------------------------------------------------------------
; DATOS orden_sprites: Para la segunda tabla de atributos (0x1B80): en que
;   sitio va cada sprite; al alternar las tablas, los que comparten linea se
;   turnan
;   0x6478..0x6498  (32 bytes)
DATA_orden_sprites:
	defb 01eh,01fh,01ch,01dh,01ah,01bh,018h,019h,016h,017h,014h,015h,012h,013h,010h,011h	; 6478  ................
	defb 00eh,00fh,00ch,00dh,00ah,00bh,009h,008h,007h,006h,005h,002h,003h,004h,000h,001h	; 6488  ................

; ======================================================================
; CODIGO 0x6498..0x64fb  (99 bytes)
; ======================================================================


anima:		; El dibujo segun el sentido y el paso (tabla BC, 4 bytes por sentido) en 0xD014/0xD016
	push af			;6498
	ld a,(0d013h)		;6499   ; 0xD013: el sentido de trabajo
	and a			;649c
	jr z,L_64F9		;649d
	push de			;649f
	push hl			;64a0
	push bc			;64a1
	ld de,0d011h		;64a2   ; guarda 0xD011-0xD017 y trabaja con los datos de HL
	ld bc,00007h		;64a5
	ldir		;64a8
	pop hl			;64aa
	ld de,00004h		;64ab   ; HL - 4
	and a			;64ae
	sbc hl,de		;64af
	ld a,(0d013h)		;64b1   ; la fila de 4 dibujos del sentido: (sentido / 2) * 4
	srl a		;64b4
	ld b,a			;64b6   ; B = sentido / 2 (0-3)
	inc a			;64b7
L_64B8:
	add hl,de			;64b8   ; 4 bytes por sentido
	dec a			;64b9
	jr nz,L_64B8		;64ba
	ld a,(hl)			;64bc   ; el primero: el dibujo quieto
	ld (0d016h),a		;64bd   ; 0xD016: el paso de la animacion
	inc hl			;64c0
	ld a,b			;64c1   ; en horizontal: el paso segun la paridad de la columna
	and 001h		;64c2
	jr z,L_64D0		;64c4
	ld a,(0d012h)		;64c6   ; 0xD012: la posicion de trabajo (columna)
	and 001h		;64c9
	jr z,L_64DF		;64cb
	inc hl			;64cd   ; columna impar: el tercer dibujo
	jr L_64DF		;64ce
L_64D0:
	ld a,(0d011h)		;64d0   ; en vertical: segun los bits 0-1 de la fila
	ld b,a			;64d3
	and 001h		;64d4
	jr z,L_64DF		;64d6
	inc hl			;64d8   ; fila impar: el tercero; con el bit 1, el cuarto
	ld a,b			;64d9
	and 002h		;64da
	jr z,L_64DF		;64dc
	inc hl			;64de
L_64DF:
	ld a,(hl)			;64df   ; el dibujo del paso
	ld (0d014h),a		;64e0   ; 0xD014: el dibujo de la animacion
	ld a,(0d016h)		;64e3   ; sin dibujo quieto: el del paso
	and a			;64e6
	jr nz,L_64EF		;64e7
	ld a,(0d014h)		;64e9   ; 0xD014: el dibujo de la animacion
	ld (0d016h),a		;64ec   ; 0xD016: el paso de la animacion
L_64EF:
	pop de			;64ef   ; devuelve los datos de trabajo a su sitio
	ld hl,0d011h		;64f0   ; 0xD011: la posicion de trabajo (fila)
	ld bc,00007h		;64f3
	ldir		;64f6
	pop de			;64f8   ; los registros de antes
L_64F9:
	pop af			;64f9
	ret			;64fa

; ----------------------------------------------------------------------
; DATOS anima_jugador: Los dibujos del jugador: 4 por sentido (quieto y pasos)
;   0x64fb..0x651b  (32 bytes)
DATA_anima_jugador:
	defb 08ch,0a4h,0ach,0a8h,08ch,090h,094h,000h,080h,098h,09ch,0a0h,080h,084h,088h,000h	; 64fb  ................
	defb 000h,064h,05ch,060h,048h,040h,044h,000h,058h,054h,050h,04ch,03ch,034h,038h,000h	; 650b  .d\`H@D.XTPL<48.

; ======================================================================
; CODIGO 0x651b..0x6543  (40 bytes)
; ======================================================================


quita_sprite:		; El sprite A fuera (Y = 0xD1)
	push af			;651b
	push bc			;651c
	push de			;651d
	push hl			;651e
	ld hl,0d009h		;651f   ; 0xD009: la Y del sprite
	ld (hl),0d1h		;6522   ; Y = 0xD1: oculto
	ld hl,06543h		;6524
	call pon_sprite		;6527   ; El sprite A con la posicion de 0xD009 y el dibujo y color de HL, en las dos tablas...
	pop hl			;652a
	pop de			;652b
	pop bc			;652c
	pop af			;652d
	ret			;652e
quita_sprite_doble:		; Los sprites A y A+1 fuera
	push af			;652f
	push bc			;6530
	push de			;6531
	push hl			;6532
	ld hl,0d009h		;6533   ; 0xD009: la Y del sprite
	ld (hl),0d1h		;6536
	ld hl,06543h		;6538
	call sprite_doble		;653b   ; Un personaje de 2 sprites (dibujo y dibujo+4) con los datos de HL en el sprite A y A+1
	pop hl			;653e
	pop de			;653f
	pop bc			;6540
	pop af			;6541
	ret			;6542

; ----------------------------------------------------------------------
; DATOS sprite_vacio: Dibujo y color de un sprite apagado
;   0x6543..0x6547  (4 bytes)
DATA_sprite_vacio:
	defb 000h,000h,000h,000h	; 6543

; ======================================================================
; CODIGO 0x6547..0x68f9  (946 bytes)
; ======================================================================


avanza_d011:		; 0xD011 un paso en el sentido 0xD013
	ld a,(0d013h)		;6547   ; 0xD013: el sentido de trabajo
avanza_d011_a:		; 0xD011 un paso en el sentido A
	ld hl,0d011h		;654a   ; 0xD011: la posicion de trabajo (fila)
	jr un_paso		;654d   ; -> (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la...
avanza_iy:		; (IY) un paso en el sentido (IY+2)
	ld a,(iy+002h)		;654f
avanza_iy_a:		; (IY) un paso en el sentido A
	push iy		;6552
	pop hl			;6554
un_paso:		; (HL) un paso en el sentido A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda (L la fila, H la columna)
	cp 001h		;6555   ; A = el sentido; HL = la posicion (fila, columna)
	jr z,L_656C		;6557
	cp 003h		;6559   ; 3: derecha
	jr z,L_6566		;655b
	cp 005h		;655d   ; 5: abajo
	jr z,L_656A		;655f
	cp 007h		;6561   ; 7: izquierda
	jr z,L_656E		;6563
	ret			;6565   ; otro (0): no se mueve
L_6566:
	inc hl			;6566   ; 3: columna + 1
	inc (hl)			;6567
	dec hl			;6568
	ret			;6569
L_656A:
	inc (hl)			;656a   ; 5: fila + 1
	ret			;656b
L_656C:
	dec (hl)			;656c   ; 1: fila - 1
	ret			;656d
L_656E:
	inc hl			;656e   ; 7: columna - 1
	dec (hl)			;656f
	dec hl			;6570
	ret			;6571
xy_de_d011:		; 0xD009 = la posicion de pantalla de 0xD011
	ld hl,0d011h		;6572   ; 0xD011: la posicion de trabajo (fila)
	jr xy_de_hl		;6575   ; -> 0xD009-0xD00A = la Y y la X del sprite para la posicion de (HL): Y = fila*4-1, X =...
xy_jugador:		; 0xD009 = la posicion de pantalla del jugador
	ld hl,0d018h		;6577   ; 0xD018: el jugador: fila
xy_de_hl:		; 0xD009-0xD00A = la Y y la X del sprite para la posicion de (HL): Y = fila*4-1, X = columna*4
	push af			;657a
	push de			;657b
	push hl			;657c
	ld a,(hl)			;657d   ; Y = fila * 4 - 1
	add a,a			;657e
	add a,a			;657f
	dec a			;6580
	ld e,a			;6581   ; E = Y
	inc hl			;6582
	ld a,(hl)			;6583   ; X = columna * 4
	add a,a			;6584
	add a,a			;6585
	ld d,a			;6586   ; D = X
	ex de,hl			;6587   ; a 0xD009 (Y) y 0xD00A (X)
	ld (0d009h),hl		;6588   ; 0xD009: la Y del sprite
	pop hl			;658b
	pop de			;658c
	pop af			;658d
	ret			;658e
dir_nombres:		; HL = la direccion en la tabla de nombres (0x1800) de la posicion HL: 0x1800 + L/2*32 + H/2 (L fila, H columna en medias casillas)
	push de			;658f
	ld d,000h		;6590
	ld e,h			;6592   ; E = columna / 2
	srl e		;6593
	ld h,000h		;6595
	add hl,hl			;6597   ; + fila / 2 * 32 (la fila va de 2 en 2: L * 16)
	add hl,hl			;6598
	add hl,hl			;6599
	add hl,hl			;659a
	add hl,de			;659b
	ld de,01800h		;659c   ; 0x1800: pantalla, fila 0 columna 0
	add hl,de			;659f
	pop de			;65a0
	ret			;65a1
pinta_casilla_mezcla:		; Pinta la casilla con las piezas de 0xD200 y, donde esten a 0, las del fondo (0xD204)
	push af			;65a2
	push bc			;65a3
	push de			;65a4
	push hl			;65a5
	push iy		;65a6
	ld ix,0d200h		;65a8   ; 0xD200: las 4 piezas de la casilla
	ld iy,0d204h		;65ac   ; 0xD204: las 4 piezas de fondo de la casilla
	ld b,004h		;65b0
L_65B2:
	ld a,(ix+000h)		;65b2   ; donde el mapa tiene 0, la pieza de fondo
	and a			;65b5
	jr nz,L_65BE		;65b6
	ld a,(iy+000h)		;65b8
	ld (ix+000h),a		;65bb
L_65BE:
	inc ix		;65be
	inc iy		;65c0
	djnz L_65B2		;65c2
	ld ix,0d1e6h		;65c4   ; las 4 a 0xD1E6 y a pintar
	call casillas_alrededor		;65c8   ; DE y HL = las 4 casillas de 0xD200 (lo que hay alrededor)
	ld (ix+000h),d		;65cb
	ld (ix+001h),e		;65ce
	ld (ix+002h),h		;65d1
	ld (ix+003h),l		;65d4
	pop iy		;65d7
	pop hl			;65d9
	push hl			;65da
	push ix		;65db
	ld ix,0d1e6h		;65dd
	jr L_662C		;65e1
pinta_casilla_d011:		; Pinta la pieza A en la casilla de 0xD011
	ld hl,(0d011h)		;65e3   ; 0xD011: la posicion de trabajo (fila)
pinta_casilla:		; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	push af			;65e6
	push bc			;65e7
	push de			;65e8
	push hl			;65e9
	push ix		;65ea
	ld ix,0d1e6h		;65ec   ; las 4 piezas en 0xD1E6 (arriba izquierda, arriba derecha, abajo izquierda, abajo derecha)
	ld c,a			;65f0   ; por omision, A, A+1, A+2 y A+3
	ld (ix+000h),c		;65f1
	inc c			;65f4
	ld (ix+001h),c		;65f5
	inc c			;65f8
	ld (ix+002h),c		;65f9
	inc c			;65fc
	ld (ix+003h),c		;65fd
	and a			;6600   ; 0: vacia
	call z,pieza_vacia		;6601   ; Las 4 a 0
	cp 001h		;6604   ; 1: lleno de 1
	call z,pieza_uno		;6606   ; Las 4 a 1
	cp 004h		;6609   ; 4 y 0x70: las dos de abajo cambian
	call z,pieza_abajo		;660b   ; Las dos de abajo, A y A+1
	cp 006h		;660e
	call z,pieza_6		;6610   ; A, A, A+1, A+1
	cp 070h		;6613
	call z,pieza_abajo		;6615   ; Las dos de abajo, A y A+1
	cp 0b0h		;6618   ; 0xB0, 0xB2, 0xBA: dragon con piezas fijas
	call z,pieza_b0		;661a   ; 0xA0, A, 0xA2, A+1
	cp 0b2h		;661d
	call z,pieza_b2		;661f   ; A, 0xA5, A+1, 0xA7
	cp 0bah		;6622
	call z,pieza_ba		;6624   ; A+2, A+3, A, A+1
	cp 05ch		;6627   ; 0x5C: agua
	call z,pieza_agua		;6629   ; Las 4 a 0x5C
L_662C:
	call dir_nombres		;662c   ; los 4 caracteres: dos arriba y dos debajo (+32)
	ld a,(ix+000h)		;662f   ; y se escriben
	call pon_caracter_avanza		;6632   ; Un caracter con pon_caracter y HL + 1
	ld a,(ix+001h)		;6635
	call pon_caracter		;6638   ; Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E)...
	ld bc,0001fh		;663b
	add hl,bc			;663e
	ld a,(ix+002h)		;663f
	call pon_caracter_avanza		;6642   ; Un caracter con pon_caracter y HL + 1
	ld a,(ix+003h)		;6645
	call pon_caracter		;6648   ; Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E)...
	pop ix		;664b
	pop hl			;664d
	pop de			;664e
	pop bc			;664f
	pop af			;6650
	ret			;6651
pieza_vacia:		; Las 4 a 0
	ld de,00000h		;6652
	ld (0d1e6h),de		;6655
	ld (0d1e8h),de		;6659
	ret			;665d
pieza_uno:		; Las 4 a 1
	ld de,00101h		;665e
	ld (0d1e6h),de		;6661
	ld (0d1e8h),de		;6665
	ret			;6669
pieza_6:		; A, A, A+1, A+1
	ld (ix+001h),a		;666a
	inc a			;666d
	ld (ix+002h),a		;666e
	ld (ix+003h),a		;6671
	ret			;6674
pieza_abajo:		; Las dos de abajo, A y A+1
	ld (ix+002h),a		;6675
	inc a			;6678
	ld (ix+003h),a		;6679
	ret			;667c
pieza_b0:		; 0xA0, A, 0xA2, A+1
	ld (ix+000h),0a0h		;667d   ; arriba a la izquierda 0xA0, abajo a la izquierda 0xA2
	ld (ix+001h),a		;6681   ; los de la derecha, A y A + 1
	ld (ix+002h),0a2h		;6684
	inc a			;6688
	ld (ix+003h),a		;6689
	ret			;668c
pieza_b2:		; A, 0xA5, A+1, 0xA7
	ld (ix+001h),0a5h		;668d
	inc a			;6691
	ld (ix+002h),a		;6692
	ld (ix+003h),0a7h		;6695
	ret			;6699
pieza_ba:		; A+2, A+3, A, A+1
	ld (ix+002h),a		;669a   ; los 4 caracteres seguidos, abajo primero
	inc a			;669d
	ld (ix+003h),a		;669e
	inc a			;66a1   ; y los de arriba
	ld (ix+000h),a		;66a2
	inc a			;66a5
	ld (ix+001h),a		;66a6
	ret			;66a9
pieza_agua:		; Las 4 a 0x5C
	ld de,05c5ch		;66aa
	ld (0d1e6h),de		;66ad
	ld (0d1e8h),de		;66b1
	ret			;66b5
escribe_texto:		; Caracteres de DE en la VRAM HL hasta un 0xFF
	ex de,hl			;66b6
	ld a,(hl)			;66b7   ; 0xFF acaba
	cp 0ffh		;66b8
	ex de,hl			;66ba
	ret z			;66bb
	call pon_caracter_avanza		;66bc   ; Un caracter con pon_caracter y HL + 1
	inc de			;66bf
	jr escribe_texto		;66c0   ; -> Caracteres de DE en la VRAM HL hasta un 0xFF
pon_caracter:		; Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E); con 0xD1FF solo en el mapa
	push bc			;66c2
	push de			;66c3
	push hl			;66c4
	ld de,00300h		;66c5   ; los caracteres de fondo van a la capa de fondo (+0x300): 0xE8-0xEB, 0-1, 0xF0-0xFF y 0x02-0x2F
	ld c,a			;66c8   ; los dos bits bajos son la parte de la pieza (0-3)
	and 0fch		;66c9
	cp 0e8h		;66cb   ; 0xE8 (salida de enemigos): de fondo
	ld a,c			;66cd
	jr z,L_66DC		;66ce
	cp 002h		;66d0   ; 0x00-0x01: en el mapa; 0xF0 o mas: de fondo; 0x02-0x2F: de fondo; 0x30-0xEF: en el mapa
	jr c,L_66DD		;66d2
	cp 0f0h		;66d4
	jr nc,L_66DC		;66d6
	cp 030h		;66d8
	jr nc,L_66DD		;66da
L_66DC:
	add hl,de			;66dc   ; HL + 0x300: la capa de fondo (0xCB1E)
L_66DD:
	call mapa_de_vram		;66dd   ; la copia en el mapa
	ld (hl),a			;66e0
	ld c,a			;66e1
	ld a,(0d1ffh)		;66e2   ; con 0xD1FF solo el mapa; si no, tambien la VRAM
	and a			;66e5
	ld a,c			;66e6
	pop hl			;66e7
	pop de			;66e8
	pop bc			;66e9
	ret nz			;66ea
	jp 0004dh		;66eb   ; BIOS WRTVRM - Writes data in VRAM
mapa_de_vram:		; HL = la direccion en el mapa (0xC81E) de la VRAM HL
	push de			;66ee
	ld de,01800h		;66ef   ; el mapa es la tabla de nombres en RAM: 0xC81E + (VRAM - 0x1800)
	and a			;66f2
	sbc hl,de		;66f3
	ld de,0c81eh		;66f5   ; 0xC81E: el mapa de la pantalla (copia de la tabla de nombres)
	add hl,de			;66f8
	pop de			;66f9
	ret			;66fa
fondo_de_vram:		; HL = la direccion en la capa de fondo (0xCB1E)
	push de			;66fb
	call mapa_de_vram		;66fc   ; HL = la direccion en el mapa (0xC81E) de la VRAM HL
	ld de,00300h		;66ff
	add hl,de			;6702
	pop de			;6703
	ret			;6704
casilla_a_pos:		; De un byte de casilla (columna en el nibble alto, fila en el bajo) a la posicion: L = fila*4+2, H = columna*4+4
	ld h,a			;6705
	and 00fh		;6706   ; nibble bajo: la fila
	add a,a			;6708
	add a,a			;6709
	add a,002h		;670a
	ld l,a			;670c
	ld a,h			;670d   ; nibble alto: la columna
	and 0f0h		;670e
	rrca			;6710
	rrca			;6711
	add a,004h		;6712
	ld h,a			;6714
	ret			;6715
monta_sala:		; Desempaqueta la ronda (0xA824), coloca al jugador, el cofre, los 121 sitios de las dos capas y las tablas de enemigos
	ld a,(0c81bh)		;6716   ; 0xC81B: la ronda
	call desempaqueta_ronda_juego		;6719   ; La ronda 0xC81B (o la sala BONUS 0xC81C) de las tablas 0x6D56 / 0x6D80, a 0xC000
	ld a,(0c81ch)		;671c   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;671f
	jr z,L_672C		;6720
	ld a,001h		;6722   ; sala BONUS: un disparo y 0x23 de tiempo
	ld (0d0d0h),a		;6724   ; 0xD0D0: los disparos que quedan
	ld a,023h		;6727
	ld (0c81dh),a		;6729   ; 0xC81D: el tiempo (TYPE B)
L_672C:
	ld a,(0c81ch)		;672c   ; en una ronda normal, sus 3 marcas
	and a			;672f
	jr nz,L_673D		;6730
	ld hl,0d87bh		;6732   ; las 3 marcas de la ronda
	ld de,0d235h		;6735   ; 0xD235: las 3 marcas de la ronda
	ld bc,00003h		;6738
	ldir		;673b
L_673D:
	ld a,(0d88ah)		;673d   ; el jugador en su casilla mirando abajo
	call casilla_a_pos		;6740   ; De un byte de casilla (columna en el nibble alto, fila en el bajo) a la posicion: L =...
	ld (0d018h),hl		;6743   ; 0xD018: el jugador: fila
	ld a,005h		;6746   ; mirando abajo (5)
	ld (0d01ah),a		;6748   ; 0xD01A: el jugador: sentido
	ld a,(0c81ch)		;674b   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;674e
	jr nz,L_675F		;674f
	ld a,(0d88bh)		;6751   ; el cofre
	call casilla_a_pos		;6754   ; De un byte de casilla (columna en el nibble alto, fila en el bajo) a la posicion: L =...
	ld (0d1c7h),hl		;6757   ; 0xD1C7: el sitio del cofre
	ld a,008h		;675a   ; el cofre cerrado (0x08)
	call pinta_casilla		;675c   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
L_675F:
	ld hl,00402h		;675f   ; desde la primera casilla (fila 2, columna 4)
	ld (0d269h),hl		;6762   ; 0xD269: la casilla de trabajo de la sala
	ld hl,0d97dh		;6765   ; la capa 1 (0xD97D): 121 casillas
	ld b,079h		;6768
L_676A:
	ld a,(hl)			;676a
	call casilla_capa1		;676b   ; Un sitio de la capa 1: pinta lo que haya; 0xE8 apunta un sitio de salida
	call siguiente_sitio		;676e   ; La casilla de trabajo avanza una columna (H + 4); pasada la 11, a la fila siguiente (las...
	djnz L_676A		;6771
	ld hl,00402h		;6773
	ld (0d269h),hl		;6776   ; 0xD269: la casilla de trabajo de la sala
	ld hl,0db61h		;6779   ; la capa 2 (0xDB61)
	ld iy,0ce1eh		;677c   ; 0xCE1E: los sentidos guardados por casilla
	ld b,079h		;6780
L_6782:
	ld a,(hl)			;6782
	call casilla_capa2		;6783   ; Un sitio de la capa 2: huevos, corazones (0xEC/0x78 cuentan en 0xD1F2), agua, enemigos...
	call siguiente_sitio		;6786   ; La casilla de trabajo avanza una columna (H + 4); pasada la 11, a la fila siguiente (las...
	djnz L_6782		;6789
	ld hl,0d2b1h		;678b   ; los sitios de los dragones (30 bytes) a su tabla
	ld de,0d064h		;678e   ; 0xD064: los dragones
	ld bc,0001eh		;6791
	ldir		;6794
	ld hl,0d26bh		;6796   ; 0xD26B: los sitios de las serpientes
	ld de,0d026h		;6799   ; 0xD026: las serpientes verdes
	call copia_salidas		;679c   ; 10 posiciones de HL a DE, 3 bytes cada una con el sentido 5
	ld hl,0d27fh		;679f   ; 0xD27F: los sitios de las medusas
	ld de,0d083h		;67a2   ; 0xD083: las medusas
	call copia_salidas		;67a5   ; 10 posiciones de HL a DE, 3 bytes cada una con el sentido 5
	ld hl,0d293h		;67a8   ; 0xD293: los sitios de las calaveras
	ld de,0d045h		;67ab   ; 0xD045: las calaveras
	call copia_salidas		;67ae   ; 10 posiciones de HL a DE, 3 bytes cada una con el sentido 5
	ld hl,0d2a7h		;67b1   ; 0xD2A7: los sitios de los rodadores
	ld de,0d0a2h		;67b4   ; 0xD0A2: los rodadores (8 bytes cada uno)
	jp copia_salidas_rodadores		;67b7   ; -> 5 posiciones a la tabla de rodadores, de 8 en 8, con sentido 5
copia_salidas:		; 10 posiciones de HL a DE, 3 bytes cada una con el sentido 5
	ld b,00ah		;67ba
	ld a,005h		;67bc   ; sentido 5 (abajo) para todos
L_67BE:
	push bc			;67be
	ld c,(hl)			;67bf   ; la posicion de la salida (2 bytes)
	inc hl			;67c0
	ld b,(hl)			;67c1
	inc hl			;67c2
	ex de,hl			;67c3   ; a la tabla del enemigo: posicion y sentido A
	ld (hl),c			;67c4
	inc hl			;67c5
	ld (hl),b			;67c6
	inc hl			;67c7
	ld (hl),a			;67c8
	inc hl			;67c9
	ex de,hl			;67ca   ; la entrada siguiente (3 bytes)
	pop bc			;67cb
	djnz L_67BE		;67cc
	ret			;67ce
copia_salidas_rodadores:		; 5 posiciones a la tabla de rodadores, de 8 en 8, con sentido 5
	ld a,005h		;67cf
	ld b,a			;67d1
L_67D2:
	push bc			;67d2
	ld c,(hl)			;67d3   ; la posicion de la salida
	inc hl			;67d4
	ld b,(hl)			;67d5
	inc hl			;67d6
	ex de,hl			;67d7   ; a la tabla de rodadores: posicion y sentido A
	ld (hl),c			;67d8
	inc hl			;67d9
	ld (hl),b			;67da
	inc hl			;67db
	ld (hl),a			;67dc
	push bc			;67dd
	ld bc,00006h		;67de   ; y salta lo demas de la entrada (8 bytes en total)
	add hl,bc			;67e1
	pop bc			;67e2
	ex de,hl			;67e3
	pop bc			;67e4
	djnz L_67D2		;67e5   ; los 5 rodadores
	ret			;67e7
casilla_capa1:		; Un sitio de la capa 1: pinta lo que haya; 0xE8 apunta un sitio de salida
	push bc			;67e8
	push de			;67e9
	push hl			;67ea
	ld c,a			;67eb   ; 0x04-0x07: puente
	and 0fch		;67ec
	cp 004h		;67ee
	call z,pinta_en_sitio		;67f0   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	ld a,c			;67f3   ; 0x10-0x1F: flecha
	and 0f0h		;67f4
	cp 010h		;67f6
	call z,pinta_en_sitio		;67f8   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	ld a,c			;67fb   ; 0xE8: un sitio de salida de enemigos
	cp 0e8h		;67fc
	jr nz,L_680B		;67fe
	ld hl,0d1c9h		;6800   ; 0xD1C9: cuantos sitios de salida
	inc (hl)			;6803
	ld a,(hl)			;6804
	ld hl,0d1cah		;6805   ; 0xD1CA: los sitios de salida
	call apunta_salida		;6808   ; Guarda la posicion de trabajo (0xD269) en la entrada A de la tabla HL (2 bytes)
L_680B:
	pop hl			;680b
	pop de			;680c
	pop bc			;680d
	ret			;680e
casilla_capa2:		; Un sitio de la capa 2: huevos, corazones (0xEC/0x78 cuentan en 0xD1F2), agua, enemigos (0x60-0x6F)
	push bc			;680f
	push de			;6810
	push hl			;6811
	ld c,a			;6812
	cp 0fch		;6813   ; 0xFC: el bloque verde (0x74)
	jr nz,L_6819		;6815
	ld c,074h		;6817
L_6819:
	ld a,c			;6819   ; 0x70-0x77
	and 0f8h		;681a
	cp 070h		;681c
	call z,pinta_en_sitio		;681e   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	ld a,c			;6821
	cp 0ech		;6822   ; 0xEC: el corazon de los disparos (pieza 0x7C), cuenta como corazon
	jr nz,L_6831		;6824
	ld c,07ch		;6826
	call pinta_en_sitio		;6828   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	ld hl,0d1f2h		;682b   ; 0xD1F2: los corazones que quedan
	call suma_bcd		;682e   ; (HL) + 1 en BCD
L_6831:
	ld a,c			;6831   ; 0x78: corazon
	cp 078h		;6832
	call z,pinta_en_sitio		;6834   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	jr nz,L_683F		;6837
	ld hl,0d1f2h		;6839   ; 0xD1F2: los corazones que quedan
	call suma_bcd		;683c   ; (HL) + 1 en BCD
L_683F:
	ld a,c			;683f   ; 0x5C: agua quieta
	cp 05ch		;6840
	call z,pinta_en_sitio		;6842   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	ld a,c			;6845   ; 0x60-0x6F: agua con corriente
	and 0f0h		;6846
	cp 060h		;6848
	call z,sitio_agua		;684a   ; Agua con el sentido de corriente (0x6967) guardado en las dos capas de 0xCE1E
	ld a,c			;684d   ; 0x80-0x8F: serpiente verde
	and 0f0h		;684e
	cp 080h		;6850
	call z,pinta_en_sitio		;6852   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	jr nz,L_6862		;6855
	ld hl,0d025h		;6857   ; 0xD025: cuantas serpientes verdes
	inc (hl)			;685a
	ld a,(hl)			;685b
	ld hl,0d26bh		;685c   ; 0xD26B: los sitios de las serpientes
	call apunta_salida		;685f   ; Guarda la posicion de trabajo (0xD269) en la entrada A de la tabla HL (2 bytes)
L_6862:
	ld a,c			;6862   ; 0x90-0x9F: rodador (solo en el mapa: va con sprites)
	and 0f0h		;6863
	cp 090h		;6865
	ld a,001h		;6867
	ld (0d1ffh),a		;6869   ; 0xD1FF: pintar solo en el mapa
	call z,pinta_en_sitio		;686c   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	jr nz,L_687C		;686f
	ld hl,0d0a1h		;6871   ; 0xD0A1: cuantos rodadores
	inc (hl)			;6874
	ld a,(hl)			;6875
	ld hl,0d2a7h		;6876   ; 0xD2A7: los sitios de los rodadores
	call apunta_salida		;6879   ; Guarda la posicion de trabajo (0xD269) en la entrada A de la tabla HL (2 bytes)
L_687C:
	xor a			;687c
	ld (0d1ffh),a		;687d   ; 0xD1FF: pintar solo en el mapa
	ld a,c			;6880   ; 0xB8: calavera
	cp 0b8h		;6881
	call z,pinta_en_sitio		;6883   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	jr nz,L_6893		;6886
	ld hl,0d044h		;6888   ; 0xD044: cuantas calaveras
	inc (hl)			;688b
	ld a,(hl)			;688c
	ld hl,0d293h		;688d   ; 0xD293: los sitios de las calaveras
	call apunta_salida		;6890   ; Guarda la posicion de trabajo (0xD269) en la entrada A de la tabla HL (2 bytes)
L_6893:
	ld a,c			;6893   ; 0xC4: medusa
	cp 0c4h		;6894
	call z,pinta_en_sitio		;6896   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	jr nz,L_68A6		;6899
	ld hl,0d082h		;689b   ; 0xD082: cuantas medusas
	inc (hl)			;689e
	ld a,(hl)			;689f
	ld hl,0d27fh		;68a0   ; 0xD27F: los sitios de las medusas
	call apunta_salida		;68a3   ; Guarda la posicion de trabajo (0xD269) en la entrada A de la tabla HL (2 bytes)
L_68A6:
	ld a,c			;68a6   ; 0xB2 y 0xB4 son dragones (0xA4 y 0xA8)
	cp 0b2h		;68a7
	jr nz,L_68AD		;68a9
	ld c,0a4h		;68ab
L_68AD:
	ld a,c			;68ad
	cp 0b4h		;68ae
	jr nz,L_68B4		;68b0
	ld c,0a8h		;68b2
L_68B4:
	ld a,c			;68b4   ; 0xA0-0xAF: dragon, con su sentido
	and 0f0h		;68b5
	cp 0a0h		;68b7
	call z,pinta_en_sitio		;68b9   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	jr nz,L_68C9		;68bc
	ld hl,0d063h		;68be   ; 0xD063: cuantos dragones
	inc (hl)			;68c1
	ld a,(hl)			;68c2
	ld hl,0d2b1h		;68c3   ; 0xD2B1: los sitios de los dragones
	call apunta_salida3		;68c6   ; Igual con entradas de 3 bytes, mas el sentido (0x68F9) segun la pieza
L_68C9:
	pop hl			;68c9
	pop de			;68ca
	pop bc			;68cb
	ret			;68cc
apunta_salida:		; Guarda la posicion de trabajo (0xD269) en la entrada A de la tabla HL (2 bytes)
	dec a			;68cd
	jr z,pon_casilla_trabajo		;68ce   ; -> (HL) = la casilla de trabajo 0xD269
	inc hl			;68d0
	inc hl			;68d1
	jr apunta_salida		;68d2   ; -> Guarda la posicion de trabajo (0xD269) en la entrada A de la tabla HL (2 bytes)
pon_casilla_trabajo:		; (HL) = la casilla de trabajo 0xD269
	ld de,(0d269h)		;68d4   ; la casilla de trabajo
	ld (hl),e			;68d8
	inc hl			;68d9
	ld (hl),d			;68da
	ret			;68db
apunta_salida3:		; Igual con entradas de 3 bytes, mas el sentido (0x68F9) segun la pieza
	dec a			;68dc
	jr z,L_68E4		;68dd
	inc hl			;68df
	inc hl			;68e0
	inc hl			;68e1
	jr apunta_salida3		;68e2   ; -> Igual con entradas de 3 bytes, mas el sentido (0x68F9) segun la pieza
L_68E4:
	call pon_casilla_trabajo		;68e4   ; la posicion en la entrada
	inc hl			;68e7   ; y el sentido detras
	push hl			;68e8
	ld a,c			;68e9   ; el sentido segun los bits 2-3 de la pieza
	rrca			;68ea
	rrca			;68eb
	and 003h		;68ec
	ld hl,068f9h		;68ee   ; la tabla de 4 sentidos
	ld d,000h		;68f1
	ld e,a			;68f3
	add hl,de			;68f4
	ld a,(hl)			;68f5
	pop hl			;68f6
	ld (hl),a			;68f7   ; al tercer byte de la entrada
	ret			;68f8

; ----------------------------------------------------------------------
; DATOS sentidos_dragon: El sentido de salida segun los bits 2-3 de la pieza:
;   3 (derecha), 7 (izquierda), 5 (abajo), 1 (arriba)
;   0x68f9..0x68fd  (4 bytes)
DATA_sentidos_dragon:
	defb 003h,007h,005h,001h	; 68f9

; ======================================================================
; CODIGO 0x68fd..0x6967  (106 bytes)
; ======================================================================


pinta_en_sitio:		; Pinta la pieza C en la casilla de trabajo (0xD269)
	push af			;68fd
	push bc			;68fe
	push hl			;68ff
	ld a,c			;6900
	ld hl,(0d269h)		;6901   ; 0xD269: la casilla de trabajo de la sala
	call pinta_casilla		;6904   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	xor a			;6907
	ld (0d1ffh),a		;6908   ; 0xD1FF: pintar solo en el mapa
	pop hl			;690b
	pop bc			;690c
	pop af			;690d
	ret			;690e
siguiente_sitio:		; La casilla de trabajo avanza una columna (H + 4); pasada la 11, a la fila siguiente (las rondas van por filas)
	push bc			;690f
	push de			;6910   ; la casilla siguiente de la capa
	inc hl			;6911   ; cada casilla son 2 bytes de la capa (22 x 22)
	inc hl			;6912
	push hl			;6913
	call iy_mas_2		;6914   ; y de la tabla de sentidos
	ld hl,(0d269h)		;6917   ; 0xD269: la casilla de trabajo de la sala
	ld a,h			;691a   ; la columna + 4 (una casilla)
	add a,004h		;691b
	ld h,a			;691d
	cp 030h		;691e   ; pasada la columna 0x2C: fila nueva
	jr c,L_6935		;6920
	ld bc,00016h		;6922   ; fila nueva: salta la segunda fila de la capa
	add iy,bc		;6925
	ld a,l			;6927   ; la fila + 4 y la columna 4 otra vez
	add a,004h		;6928
	ld l,a			;692a
	ld h,004h		;692b
	ex de,hl			;692d
	pop hl			;692e
	ld bc,00016h		;692f   ; la capa tambien salta su segunda fila
	add hl,bc			;6932
	push hl			;6933
	ex de,hl			;6934
L_6935:
	ld (0d269h),hl		;6935   ; 0xD269: la posicion de la casilla siguiente
	pop hl			;6938
	pop de			;6939
	pop bc			;693a
	ret			;693b
sitio_agua:		; Agua con el sentido de corriente (0x6967) guardado en las dos capas de 0xCE1E
	push af			;693c
	push bc			;693d
	push hl			;693e
	ld a,c			;693f   ; C = la pieza
	push bc			;6940
	and 00fh		;6941   ; la clase de corriente (bits 2-3) da el sentido del agua (0x6967)
	rrca			;6943
	rrca			;6944
	ld hl,06967h		;6945   ; la tabla 0x6967
	ld b,000h		;6948
	ld c,a			;694a
	add hl,bc			;694b
	ld a,(hl)			;694c
	ld (iy+000h),a		;694d   ; en las 4 medias casillas de la casilla
	ld (iy+001h),a		;6950
	ld (iy+016h),a		;6953
	ld (iy+017h),a		;6956
	pop bc			;6959
	ld c,05ch		;695a   ; y se pinta como agua (0x5C)
	call pinta_en_sitio		;695c   ; Pinta la pieza C en la casilla de trabajo (0xD269)
	xor a			;695f
	ld (0d1ffh),a		;6960   ; 0xD1FF: pintar solo en el mapa
	pop hl			;6963
	pop bc			;6964
	pop af			;6965
	ret			;6966

; ----------------------------------------------------------------------
; DATOS corrientes: El sentido de la corriente de cada clase de agua: 0, 1, 3,
;   5 ...
;   0x6967..0x696b  (4 bytes)
DATA_corrientes:
	defb 001h,005h,003h,007h	; 6967

; ======================================================================
; CODIGO 0x696b..0x6a3d  (210 bytes)
; ======================================================================


rotulo_jugador_on:		; El rotulo del jugador que juega, encendido
	ld a,001h		;696b
	ld (0d261h),a		;696d
parpadea_jugador:		; Con dos jugadores, el rotulo 1UP o 2UP del que juega parpadea
	ld a,(0c80eh)		;6970   ; 0xC80E: dos jugadores
	and a			;6973
	ret z			;6974
	ld hl,01879h		;6975   ; el rotulo 1UP o 2UP del que juega, o blancos (0x6A3D), uno si y otro no
	ld de,06a4eh		;6978
	ld a,(0c80fh)		;697b   ; 0xC80F: el jugador que juega
	and a			;697e
	jr z,L_6987		;697f
	ld hl,018b9h		;6981   ; 0x18B9: pantalla, fila 5 columna 25
	ld de,06a52h		;6984
L_6987:
	ld a,(0d261h)		;6987
	and a			;698a
	jr nz,L_6990		;698b
	ld de,06a3dh		;698d
L_6990:
	call escribe_texto		;6990   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	ld a,(0d261h)		;6993
	xor 001h		;6996
	ld (0d261h),a		;6998
	ret			;699b
marco_y_marcador:		; El marco de ladrillo, la columna del marcador y sus textos (TOP, 1UP, 2UP, POWER, ROUND)
	ld hl,01800h		;699c   ; 0x1800: pantalla, fila 0 columna 0
	call fila_de_ladrillo		;699f   ; 17 veces el ladrillo (0x6A41)
	ld hl,0183eh		;69a2   ; los lados: ladrillo en la columna 30 y 31 de 21 filas
	ld b,015h		;69a5
L_69A7:
	push bc			;69a7
	ld bc,0001ch		;69a8
	ld de,06a41h		;69ab
	call escribe_texto		;69ae   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	ld de,06a41h		;69b1
	call escribe_texto		;69b4   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	add hl,bc			;69b7
	pop bc			;69b8
	djnz L_69A7		;69b9
	call fila_de_ladrillo		;69bb   ; 17 veces el ladrillo (0x6A41)
	ld hl,01838h		;69be   ; la columna 24: el caracter 0x70 (borde del marcador)
	ld de,0001fh		;69c1
	ld b,016h		;69c4
L_69C6:
	ld a,070h		;69c6
	call pon_caracter_avanza		;69c8   ; Un caracter con pon_caracter y HL + 1
	add hl,de			;69cb
	djnz L_69C6		;69cc
	ld hl,01979h		;69ce   ; los huecos del marcador
	call hueco_marcador		;69d1   ; El hueco negro del marcador (0x6A44)
	ld hl,01a79h		;69d4   ; 0x1A79: pantalla, fila 19 columna 25
	call hueco_marcador		;69d7   ; El hueco negro del marcador (0x6A44)
	ld hl,01a99h		;69da   ; 0x1A99: pantalla, fila 20 columna 25
	call hueco_marcador		;69dd   ; El hueco negro del marcador (0x6A44)
	ld hl,01839h		;69e0   ; TOP y 1UP; 2UP solo si juegan dos
	ld de,06a4ah		;69e3
	call escribe_texto		;69e6   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	ld hl,01879h		;69e9   ; 0x1879: pantalla, fila 3 columna 25
	ld de,06a4eh		;69ec
	call escribe_texto		;69ef   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	ld hl,018b9h		;69f2   ; 0x18B9: pantalla, fila 5 columna 25
	ld a,(0c80eh)		;69f5   ; 0xC80E: dos jugadores
	and a			;69f8
	jr z,L_6A01		;69f9
	ld de,06a52h		;69fb
	call escribe_texto		;69fe   ; Caracteres de DE en la VRAM HL hasta un 0xFF
L_6A01:
	ld hl,01999h		;6a01   ; POWER y ROUND (o el texto de la sala BONUS)
	ld de,06a56h		;6a04
	call escribe_texto		;6a07   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	ld hl,01ab9h		;6a0a   ; 0x1AB9: pantalla, fila 21 columna 25
	ld de,06a5ch		;6a0d
	ld a,(0c81ch)		;6a10   ; 0xC81C: la sala BONUS (0 = ronda normal)
	and a			;6a13
	jr z,L_6A19		;6a14
	ld de,06a68h		;6a16
L_6A19:
	call escribe_texto		;6a19   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	ld a,0d4h		;6a1c   ; el jugador del marcador (0xD4) y el huevo de los disparos (0xCC)
	ld hl,0340eh		;6a1e
	call pinta_casilla		;6a21   ; Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
	ld a,0cch		;6a24
	ld hl,03412h		;6a26
	jp pinta_casilla		;6a29   ; -> Pinta en la casilla HL la pieza A (4 caracteres A..A+3, con formas especiales)
fila_de_ladrillo:		; 17 veces el ladrillo (0x6A41)
	ld b,011h		;6a2c
L_6A2E:
	ld de,06a41h		;6a2e
	call escribe_texto		;6a31   ; Caracteres de DE en la VRAM HL hasta un 0xFF
	djnz L_6A2E		;6a34
	ret			;6a36
hueco_marcador:		; El hueco negro del marcador (0x6A44)
	ld de,06a44h		;6a37
	jp escribe_texto		;6a3a   ; -> Caracteres de DE en la VRAM HL hasta un 0xFF

; ----------------------------------------------------------------------
; DATOS textos_marcador: Los textos del marcador terminados en 0xFF: espacios,
;   ladrillo, hueco, TOP, 1UP, 2UP, POWER, ROUND, TIME
;   0x6a3d..0x6a6e  (49 bytes)
DATA_textos_marcador:
	defb 000h,000h,000h,0ffh,070h,071h,0ffh,071h,070h,071h,070h,071h,0ffh,03ch,03dh,03fh	; 6a3d  ....pq.qpqpq.<=?
	defb 0ffh,002h,03eh,03fh,0ffh,003h,03eh,03fh,0ffh,050h,04fh,057h,045h,052h,0ffh,052h	; 6a4d  ..>?..>?.POWER.R
	defb 04fh,055h,04eh,044h,0ffh,054h,049h,04dh,045h,000h,0ffh,042h,04fh,04eh,055h,053h	; 6a5d  OUND.TIME..BONUS
	defb 0ffh	; 6a6d

; ======================================================================
; CODIGO 0x6a6e..0x6d56  (744 bytes)
; ======================================================================


suma_puntos:		; Suma HL (BCD) a los puntos del jugador que juega y, si pasa del record del TYPE, lo copia
	push af			;6a6e
	push bc			;6a6f
	push de			;6a70
	push hl			;6a71
	ld a,(0c819h)		;6a72   ; 0xC819: la demostracion
	and a			;6a75
	jp nz,L_6AB4		;6a76
	ld de,0c813h		;6a79   ; los puntos del que juega
	ld a,(0c80fh)		;6a7c   ; 0xC80F: el jugador que juega
	and a			;6a7f
	jr z,L_6A85		;6a80
	ld de,0c816h		;6a82   ; 0xC816: los puntos del jugador 2 (BCD)
L_6A85:
	ld a,(de)			;6a85   ; 3 bytes BCD: + HL con acarreo
	add a,l			;6a86
	daa			;6a87
	ld (de),a			;6a88
	inc de			;6a89   ; el byte de enmedio, con el acarreo
	ld a,(de)			;6a8a
	adc a,h			;6a8b
	daa			;6a8c
	ld (de),a			;6a8d
	inc de			;6a8e
	ld a,(de)			;6a8f   ; y el alto
	adc a,000h		;6a90
	daa			;6a92
	ld (de),a			;6a93
	ld hl,0c80ah		;6a94   ; y el record del TYPE (A o B)
	ld a,(0c81ah)		;6a97   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;6a9a
	jr z,L_6AA0		;6a9b   ; TYPE B: el record de 0xC80D
	ld hl,0c80dh		;6a9d   ; 0xC80D: el record del TYPE B (alto)
L_6AA0:
	ld b,003h		;6aa0
L_6AA2:
	ld a,(de)			;6aa2   ; se compara desde el byte alto
	cp (hl)			;6aa3
	jr c,L_6AB4		;6aa4
	jr nz,L_6AAE		;6aa6
	dec de			;6aa8
	dec hl			;6aa9
	djnz L_6AA2		;6aaa
	jr L_6AB4		;6aac
L_6AAE:
	ld a,(de)			;6aae   ; mayor: el record pasa a ser estos puntos
	ld (hl),a			;6aaf
	dec de			;6ab0
	dec hl			;6ab1
	djnz L_6AAE		;6ab2
L_6AB4:
	pop hl			;6ab4
	pop de			;6ab5
	pop bc			;6ab6
	pop af			;6ab7
	ret			;6ab8
pinta_marcador:		; El record, los puntos de los dos jugadores y las vidas
	push af			;6ab9
	push bc			;6aba
	push de			;6abb
	push hl			;6abc
	ld de,0c80ah		;6abd   ; 0xC80A: el record del TYPE A (alto)
	ld a,(0c81ah)		;6ac0   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	and a			;6ac3
	jr z,L_6AC9		;6ac4
	ld de,0c80dh		;6ac6   ; 0xC80D: el record del TYPE B (alto)
L_6AC9:
	ld hl,01859h		;6ac9   ; el record en la fila 2
	call pinta_bcd3		;6acc   ; Tres bytes BCD (6 cifras) en la VRAM HL, sin ceros delante
	ld de,0c815h		;6acf   ; los puntos del 1 en la fila 4 y del 2 en la 6
	ld hl,01899h		;6ad2   ; 0x1899: pantalla, fila 4 columna 25
	call pinta_bcd3		;6ad5   ; Tres bytes BCD (6 cifras) en la VRAM HL, sin ceros delante
	ld de,0c818h		;6ad8   ; 0xC818: los puntos del jugador 2 (alto)
	ld hl,018d9h		;6adb   ; 0x18D9: pantalla, fila 6 columna 25
	ld a,(0c80eh)		;6ade   ; 0xC80E: dos jugadores
	and a			;6ae1
	call nz,pinta_bcd3		;6ae2   ; Tres bytes BCD (6 cifras) en la VRAM HL, sin ceros delante
	call vidas_jugador		;6ae5   ; las vidas en la fila 8 (2 cifras)
	ex de,hl			;6ae8
	ld hl,0191ch		;6ae9   ; 0x191C: pantalla, fila 8 columna 28
	ld c,000h		;6aec
	call cifra_alta		;6aee   ; La cifra alta de (DE)
	inc c			;6af1
	ld a,(de)			;6af2
	call pinta_cifra		;6af3   ; Una cifra en la VRAM (espacio si es un cero delante)
	pop hl			;6af6
	pop de			;6af7
	pop bc			;6af8
	pop af			;6af9
	ret			;6afa
pinta_bcd3:		; Tres bytes BCD (6 cifras) en la VRAM HL, sin ceros delante
	ld c,000h		;6afb   ; C cuenta las cifras ya escritas (para no poner ceros delante)
	ld a,(de)			;6afd
	call pinta_cifra		;6afe   ; Una cifra en la VRAM (espacio si es un cero delante)
	call cifra_alta_anterior		;6b01   ; La cifra alta del byte de antes
	ld a,(de)			;6b04
	call pinta_cifra		;6b05   ; Una cifra en la VRAM (espacio si es un cero delante)
	call cifra_alta_anterior		;6b08   ; La cifra alta del byte de antes
	inc c			;6b0b
	ld a,(de)			;6b0c
	jr pinta_cifra		;6b0d   ; -> Una cifra en la VRAM (espacio si es un cero delante)
cifra_alta_anterior:		; La cifra alta del byte de antes
	dec de			;6b0f
cifra_alta:		; La cifra alta de (DE)
	ld a,(de)			;6b10
	rra			;6b11   ; la cifra alta: el nibble alto
	rra			;6b12
	rra			;6b13
	rra			;6b14
pinta_cifra:		; Una cifra en la VRAM (espacio si es un cero delante)
	and 00fh		;6b15
	jr nz,L_6B21		;6b17   ; un cero delante sale en blanco
	inc c			;6b19
	dec c			;6b1a
	jr nz,L_6B21		;6b1b
	ld a,020h		;6b1d
	jr L_6B24		;6b1f
L_6B21:
	or 030h		;6b21   ; la cifra en ASCII
	inc c			;6b23
L_6B24:
	call 0004dh		;6b24   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;6b27
	ret			;6b28
vidas_jugador:		; HL = las vidas del jugador que juega (0xC811 o 0xC812)
	ld hl,0c811h		;6b29   ; 0xC811: las vidas del jugador 1
	ld a,(0c80fh)		;6b2c   ; 0xC80F: el jugador que juega
	and a			;6b2f
	ret z			;6b30
	inc hl			;6b31
	ret			;6b32
pon_caracter_avanza:		; Un caracter con pon_caracter y HL + 1
	push af			;6b33
	call pon_caracter		;6b34   ; Un caracter en la casilla HL de la VRAM y en el mapa (los de fondo en la capa de 0xCB1E)...
	inc hl			;6b37
	pop af			;6b38
	ret			;6b39
ldirvm_tercio:		; LDIRVM y DE + 0x800: el siguiente tercio
	push hl			;6b3a
	call ldirvm		;6b3b   ; LDIRVM guardando los registros
	ex de,hl			;6b3e
	ld de,00800h		;6b3f
	add hl,de			;6b42
	ex de,hl			;6b43
	pop hl			;6b44
	ret			;6b45
ldirvm:		; LDIRVM guardando los registros
	push af			;6b46
	push bc			;6b47
	push de			;6b48
	push hl			;6b49
	call 0005ch		;6b4a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;6b4d
	pop de			;6b4e
	pop bc			;6b4f
	pop af			;6b50
	ret			;6b51
limpia_pantalla:		; La tabla de nombres a 0 y los dos mapas de RAM (0xC81E, 0x7E4 bytes) a 0
	xor a			;6b52
	ld bc,00300h		;6b53   ; la tabla de nombres a 0
	ld hl,01800h		;6b56   ; 0x1800: pantalla, fila 0 columna 0
	call 00056h		;6b59   ; BIOS FILVRM - Fills VRAM with value | FILVRM: 768 bytes de A desde 0x1800 (pantalla, fila 0 columna 0)
	ld hl,0c81eh		;6b5c   ; y el mapa y la capa de fondo (0xC81E, 0x7E4 bytes)
	ld de,0c81fh		;6b5f   ; 0xC81F: el mapa de la pantalla
	ld bc,007e3h		;6b62
	ld (hl),000h		;6b65
	ldir		;6b67
	ret			;6b69
carga_graficos:		; Los patrones (0x8B97, comprimidos con diccionario) y los colores (0x9097, RLE) en los tres tercios
	ld hl,08b97h		;6b6a
	call descomprime_c000		;6b6d   ; Descomprime los datos de HL en 0xC000
	ld hl,0c000h		;6b70   ; los patrones descomprimidos a los tres tercios
	ld de,00000h		;6b73
	ld bc,00800h		;6b76
	call ldirvm_tercio		;6b79   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm_tercio		;6b7c   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm		;6b7f   ; LDIRVM guardando los registros
	ld hl,09097h		;6b82   ; los colores (RLE)
	ld de,0c000h		;6b85   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call descomprime_rle		;6b88   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld hl,0c000h		;6b8b   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	ld de,02000h		;6b8e
	ld bc,00800h		;6b91
	call ldirvm_tercio		;6b94   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm_tercio		;6b97   ; LDIRVM y DE + 0x800: el siguiente tercio
	jp ldirvm		;6b9a   ; -> LDIRVM guardando los registros
carga_todo:		; Graficos, sprites y los caracteres 0xF0-0xFF
	call carga_graficos		;6b9d   ; Los patrones (0x8B97, comprimidos con diccionario) y los colores (0x9097, RLE) en los...
carga_sprites:		; Los dibujos de sprites (0x9287) a 0x3800 y 16 caracteres (0x9687 y colores 0x97D8) a 0xF0-0xFF de cada tercio
	ld hl,09287h		;6ba0
	call descomprime_c000		;6ba3   ; Descomprime los datos de HL en 0xC000
	ld hl,0c000h		;6ba6   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	ld de,03800h		;6ba9
	ld bc,00800h		;6bac
	call ldirvm		;6baf   ; LDIRVM guardando los registros
	ld hl,09687h		;6bb2
	call descomprime_c000		;6bb5   ; Descomprime los datos de HL en 0xC000
	ld hl,097d8h		;6bb8
	ld de,0c400h		;6bbb
	call descomprime_rle		;6bbe   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld hl,0c140h		;6bc1   ; de lo descomprimido, los caracteres 0xF0-0xFF (desde 0xC140) a cada tercio
	ld de,00780h		;6bc4
	ld bc,00080h		;6bc7
	call ldirvm_tercio		;6bca   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm_tercio		;6bcd   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm		;6bd0   ; LDIRVM guardando los registros
	ld hl,0c540h		;6bd3   ; y sus colores
	ld de,02780h		;6bd6
	ld bc,00080h		;6bd9
	call ldirvm_tercio		;6bdc   ; LDIRVM y DE + 0x800: el siguiente tercio
	call ldirvm_tercio		;6bdf   ; LDIRVM y DE + 0x800: el siguiente tercio
	jp ldirvm		;6be2   ; -> LDIRVM guardando los registros
boton:		; NZ si el boton del mando 0xD004 esta pulsado (GTTRIG)
	push bc			;6be5
	push de			;6be6
	push hl			;6be7
	ld a,(0d004h)		;6be8   ; 0xD004: el mando (0 teclado, 1-2 palancas)
	call 000d8h		;6beb   ; BIOS GTTRIG - Returns current trigger status
	and a			;6bee
	pop hl			;6bef
	pop de			;6bf0
	pop bc			;6bf1
	ret			;6bf2
lee_boton:		; El boton, leido dos veces; al pulsarlo (flanco) 0xD007 = 1 si no hay disparo en vuelo
	push af			;6bf3
	push bc			;6bf4
	push de			;6bf5
	push hl			;6bf6
L_6BF7:
	ld a,(0d004h)		;6bf7   ; dos lecturas iguales
	call 000d8h		;6bfa   ; BIOS GTTRIG - Returns current trigger status
	push af			;6bfd
	ld a,(0d004h)		;6bfe   ; 0xD004: el mando (0 teclado, 1-2 palancas)
	call 000d8h		;6c01   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;6c04
	cp b			;6c05
	jr nz,L_6BF7		;6c06
	and a			;6c08   ; solo al pulsarlo (no mantenido): 0xD006 guarda la lectura de antes
	jr z,L_6C11		;6c09
	ld a,(0d006h)		;6c0b
	cpl			;6c0e
	and a			;6c0f
	ld a,b			;6c10
L_6C11:
	ld (0d006h),a		;6c11
	jr z,L_6C21		;6c14
	ld a,(0d0cfh)		;6c16   ; y sin disparo en vuelo
	and a			;6c19
	jr nz,L_6C21		;6c1a
	ld a,001h		;6c1c
	ld (0d007h),a		;6c1e   ; 0xD007: el boton pulsado
L_6C21:
	pop hl			;6c21
	pop de			;6c22
	pop bc			;6c23
	pop af			;6c24
	ret			;6c25
lee_mando:		; Graba el mando para la demostracion y, si hay direccion, pasa a 0xD01A
	call graba_demo		;6c26   ; Jugando, apunta en el buffer la direccion y el boton; si no cambian, suma cuadros (hasta...
	ld a,(0d008h)		;6c29   ; 0xD008: la direccion del mando
	and a			;6c2c
	ret z			;6c2d
	ld a,(0d008h)		;6c2e   ; la direccion pasa a ser el sentido del jugador
	ld (0d01ah),a		;6c31   ; 0xD01A: el jugador: sentido
	ld hl,0d008h		;6c34   ; 0xD008: la direccion del mando
	ld (hl),000h		;6c37
	ret			;6c39
boton_pulsado:		; 0xD007 a 0xD25D y lo borra: NZ si se pulso
	ld a,(0d007h)		;6c3a   ; 0xD007: el boton pulsado
	and a			;6c3d
	ret z			;6c3e
	ld (0d25dh),a		;6c3f   ; el boton cuenta tambien como seguir andando
	ld a,000h		;6c42
	ld (0d007h),a		;6c44   ; 0xD007: el boton pulsado
	ret			;6c47
palanca:		; A = la direccion del mando 0xD004 (GTSTCK)
	push bc			;6c48
	push de			;6c49
	push hl			;6c4a
	ld a,(0d004h)		;6c4b   ; 0xD004: el mando (0 teclado, 1-2 palancas)
	call 000d5h		;6c4e   ; BIOS GTSTCK - Returns the joystick status
	and a			;6c51
	pop hl			;6c52
	pop de			;6c53
	pop bc			;6c54
	ret			;6c55
lee_palanca:		; La direccion, leida dos veces; solo las cuatro rectas (impares) a 0xD008
	push af			;6c56
	push bc			;6c57
	push de			;6c58
	push hl			;6c59
L_6C5A:
	ld a,(0d004h)		;6c5a   ; 0xD004: el mando (0 teclado, 1-2 palancas)
	call 000d5h		;6c5d   ; BIOS GTSTCK - Returns the joystick status
	push af			;6c60
	ld a,(0d004h)		;6c61   ; 0xD004: el mando (0 teclado, 1-2 palancas)
	call 000d5h		;6c64   ; BIOS GTSTCK - Returns the joystick status
	pop bc			;6c67
	cp b			;6c68
	jr nz,L_6C5A		;6c69
	and 001h		;6c6b   ; solo las direcciones rectas (impares) se guardan
	ld a,b			;6c6d
	jr z,L_6C73		;6c6e
	ld (0d008h),a		;6c70   ; 0xD008: la direccion del mando
L_6C73:
	pop hl			;6c73
	pop de			;6c74
	pop bc			;6c75
	pop af			;6c76
	ret			;6c77
interrupcion:		; H.TIMI: marca el cuadro, cuenta en 0xD219 y 0xD21A, la musica, y el H.TIMI que habia
	push af			;6c78
	ld hl,0d002h		;6c79   ; 0xD002: el cuadro marcado por la interrupcion
	ld (hl),001h		;6c7c
	ld hl,0d219h		;6c7e   ; los dos relojes de cuadros
	inc (hl)			;6c81
	ld hl,0d21ah		;6c82   ; 0xD21A: el reloj lento
	inc (hl)			;6c85
	call sonido_cuadro		;6c86   ; Cada cuadro: avanza el efecto (al PSG) y la musica (a la copia 0xDD7C); sin efecto, la...
	pop af			;6c89
	jp 0c802h		;6c8a   ; y el H.TIMI de antes (la BIOS)
espera_cuadro:		; Espera la interrupcion siguiente
	ld hl,0d002h		;6c8d   ; 0xD002: el cuadro marcado por la interrupcion
	ld (hl),000h		;6c90
L_6C92:
	ld a,(hl)			;6c92   ; hasta que la interrupcion lo marque
	and a			;6c93
	jr z,L_6C92		;6c94
alterna_sprites:		; En juego, alterna la tabla de atributos de sprites (R#5: 0x1B00 / 0x1B80) cada cuadro: los que comparten linea se ven por turnos
	push bc			;6c96
	ld a,(0d003h)		;6c97   ; fuera del juego (0xD003 = 0), la tabla 1 siempre
	and a			;6c9a
	ld hl,0f3e4h		;6c9b
	jr nz,L_6CA5		;6c9e
	ld a,(hl)			;6ca0
	and 0feh		;6ca1
	jr L_6CA8		;6ca3
L_6CA5:
	ld a,(hl)			;6ca5   ; en juego, R#5 bit 0 cambia cada cuadro: tabla 0x1B00 o 0x1B80
	xor 001h		;6ca6
L_6CA8:
	ld b,a			;6ca8
	ld c,005h		;6ca9
	call 00047h		;6cab   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;6cae
	ret			;6caf
espera_b:		; Espera B cuadros
	push hl			;6cb0
L_6CB1:
	call espera_cuadro		;6cb1   ; Espera la interrupcion siguiente
	djnz L_6CB1		;6cb4
	pop hl			;6cb6
	ret			;6cb7
descomprime_patrones:		; Descompresor de patrones: (C mascara, B marca); repeticiones y copias de un caracter ya hecho (al derecho o al reves)
	push de			;6cb8
	exx			;6cb9   ; DE' = el principio de lo descomprimido (para las copias)
	pop de			;6cba
	exx			;6cbb
	ld c,(hl)			;6cbc
	inc hl			;6cbd
	ld b,(hl)			;6cbe
	inc hl			;6cbf
L_6CC0:
	push bc			;6cc0   ; un byte con (byte AND C) = B es una orden
	ld a,(hl)			;6cc1
	and c			;6cc2
	cp b			;6cc3
	jr nz,L_6CDE		;6cc4
	ld a,c			;6cc6   ; la cuenta: los bits fuera de la mascara
	cpl			;6cc7
	and (hl)			;6cc8
	inc hl			;6cc9
	bit 0,c		;6cca
	jr z,L_6CCF		;6ccc
	rra			;6cce
L_6CCF:
	cp 002h		;6ccf   ; la cuenta: 2 o mas, repetir el byte siguiente
	jr c,L_6CE2		;6cd1
	inc a			;6cd3
	ld b,a			;6cd4
L_6CD5:
	ld a,(hl)			;6cd5
L_6CD6:
	ld (de),a			;6cd6
	inc de			;6cd7
	djnz L_6CD6		;6cd8
L_6CDA:
	inc hl			;6cda
	pop bc			;6cdb
	jr L_6CC0		;6cdc
L_6CDE:
	ld b,001h		;6cde   ; un byte normal: va tal cual
	jr L_6CD5		;6ce0
L_6CE2:
	and a			;6ce2   ; 0 y 0xFF: fin
	jr nz,L_6CEB		;6ce3
	ld b,(hl)			;6ce5
	inc b			;6ce6
	jr nz,L_6CEB		;6ce7
	pop bc			;6ce9
	ret			;6cea
L_6CEB:
	push hl			;6ceb   ; 0 o 1: copiar el caracter n ya descomprimido (1 = volteado)
	ld b,a			;6cec
	ld a,(hl)			;6ced   ; A = n
	exx			;6cee   ; la direccion del caracter n: inicio + 8n
	ld l,a			;6cef
	ld h,000h		;6cf0
	add hl,hl			;6cf2
	add hl,hl			;6cf3
	add hl,hl			;6cf4
	add hl,de			;6cf5   ; + el inicio (DE')
	push hl			;6cf6
	exx			;6cf7
	pop hl			;6cf8
	ld a,b			;6cf9   ; 0: tal cual; 1: volteado
	and a			;6cfa
	jr nz,L_6D05		;6cfb
	ld bc,00008h		;6cfd   ; tal cual: 8 bytes
	ldir		;6d00
L_6D02:
	pop hl			;6d02
	jr L_6CDA		;6d03
L_6D05:
	ld c,008h		;6d05   ; volteado: los bits de cada fila al reves
L_6D07:
	push de			;6d07
	ld a,(hl)			;6d08
	ld b,008h		;6d09
L_6D0B:
	rra			;6d0b   ; los 8 bits de la fila al reves
	rl d		;6d0c   ; D recibe los bits de la fila en orden contrario
	djnz L_6D0B		;6d0e
	ld a,d			;6d10
	pop de			;6d11
	ld (de),a			;6d12   ; la fila volteada al destino
	inc de			;6d13
	inc hl			;6d14
	dec c			;6d15   ; las 8 filas del caracter
	jr nz,L_6D07		;6d16
	jr L_6D02		;6d18   ; el byte siguiente de lo comprimido
descomprime_rle:		; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca repetida acaba
	ld c,(hl)			;6d1a
	inc hl			;6d1b
	ld b,(hl)			;6d1c
	inc hl			;6d1d
L_6D1E:
	push bc			;6d1e
	ld a,(hl)			;6d1f   ; con (byte & C) == B es una orden
	and c			;6d20
	cp b			;6d21
	jr nz,L_6D40		;6d22
	inc hl			;6d24   ; la marca seguida de la marca: fin
	cp (hl)			;6d25
	jr nz,L_6D2A		;6d26
	pop bc			;6d28
	ret			;6d29
L_6D2A:
	ld a,c			;6d2a   ; la cuenta + 3 veces el byte siguiente
	cpl			;6d2b
	dec hl			;6d2c
	and (hl)			;6d2d   ; la cuenta: los bits de fuera de la mascara
	inc hl			;6d2e
	bit 0,c		;6d2f
	jr z,L_6D34		;6d31
	rra			;6d33
L_6D34:
	add a,003h		;6d34
	ld b,a			;6d36
L_6D37:
	ld a,(hl)			;6d37
L_6D38:
	ld (de),a			;6d38   ; cuenta + 3 veces
	inc de			;6d39
	djnz L_6D38		;6d3a
	inc hl			;6d3c   ; despues del byte repetido
	pop bc			;6d3d   ; la cabecera (C, B) otra vez
	jr L_6D1E		;6d3e
L_6D40:
	ld b,001h		;6d40   ; un byte normal
	jr L_6D37		;6d42
pantalla_rle:		; Descomprime una pantalla (RLE) en 0xC000 y la pasa a la tabla de nombres
	ld de,0c000h		;6d44   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call descomprime_rle		;6d47   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld hl,0c000h		;6d4a   ; y la pantalla entera (768 bytes) a la tabla de nombres
	ld de,01800h		;6d4d   ; 0x1800: pantalla, fila 0 columna 0
	ld bc,00300h		;6d50
	jp 0005ch		;6d53   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; DATOS tabla_rondas: 21 punteros, uno por cada 5 rondas (1-105); el primero
;   es 0xD5F8: las rondas 1-5 se leen de la copia en RAM
;   0x6d56..0x6d80  (42 bytes)

; ----------------------------------------------------------------------
; ===== DATOS: graficos, rondas, textos =====
; ----------------------------------------------------------------------
DATA_tabla_rondas:
	defb 0f8h,0d5h,059h,06eh,097h,06fh,0f2h,070h,00ch,072h,04ch,073h,0cch,074h,009h,076h	; 6d56  ..Yn.o.p.rLs.t.v
	defb 077h,077h,0ceh,078h,024h,07ah,094h,07bh,0eeh,07ch,046h,07eh,0c1h,07fh,012h,081h	; 6d66  ww.x$z.{.|F~....
	defb 071h,082h,0eah,083h,033h,085h,053h,086h,0dbh,087h	; 6d76  q...3.S...

; ----------------------------------------------------------------------
; DATOS tabla_rondas_clave: 4 punteros para las salas BONUS (0xC81C): solo hay
;   10 salas, la 3a y 4a vuelta repiten
;   0x6d80..0x6d88  (8 bytes)
DATA_tabla_rondas_clave:
	defb 055h,089h,07ah,08ah,055h,089h,07ah,08ah	; 6d80  U.z.U.z.

; ----------------------------------------------------------------------
; DATOS rondas: Las rondas empaquetadas: 3 marcas, jugador, cofre, longitud y
;   casillas; 0x6D88-0x6FE5 se copia a 0xD5F8 al arrancar
;   0x6d88..0x8b97  (7695 bytes)
DATA_rondas:
	defb 000h,000h,000h,000h,085h,0a5h,088h,00fh,00ah,007h,000h,020h,00bh,0a8h,038h,0a8h	; 6d88  ........... ..8.
	defb 00bh,004h,008h,004h,00fh,00ah,007h,001h,020h,000h,00bh,038h,0a8h,00bh,004h,008h	; 6d98  ........ ..8....
	defb 004h,00ch,0f0h,00dh,007h,000h,00eh,020h,041h,000h,0a8h,000h,000h,000h,082h,088h	; 6da8  ....... A.......
	defb 0afh,00fh,00bh,007h,009h,040h,00eh,038h,040h,038h,008h,007h,00ah,000h,00ah,018h	; 6db8  .....@.8@8......
	defb 040h,00ch,004h,038h,002h,008h,040h,00bh,018h,00bh,040h,001h,038h,001h,008h,003h	; 6dc8  @..8..@...@.8...
	defb 008h,000h,008h,088h,009h,038h,009h,0f0h,000h,009h,038h,002h,008h,002h,00fh,00ch	; 6dd8  .....8....8.....
	defb 000h,000h,000h,011h,099h,019h,00fh,00bh,088h,00fh,00fh,00eh,048h,00ah,058h,00fh	; 6de8  ............H.X.
	defb 00fh,00ah,040h,00fh,00fh,00ah,050h,00ah,030h,00fh,00fh,00eh,0f8h,00fh,00bh,000h	; 6df8  ..@...P.0.......
	defb 000h,000h,052h,059h,022h,00fh,00fh,00fh,008h,040h,008h,088h,008h,040h,00fh,00eh	; 6e08  ..RY"....@...@..
	defb 038h,00eh,038h,00ah,038h,00ch,038h,00ch,010h,008h,040h,008h,010h,00bh,003h,038h	; 6e18  8.8.8.8...@....8
	defb 003h,00fh,00fh,008h,0f0h,00fh,00fh,000h,000h,000h,021h,081h,024h,00fh,00ch,088h	; 6e28  ..........!.$...
	defb 00ch,0f0h,009h,003h,039h,004h,040h,00fh,009h,040h,008h,028h,00fh,004h,039h,003h	; 6e38  ....9.@..@.(..9.
	defb 040h,00fh,009h,040h,008h,028h,00fh,005h,039h,002h,040h,00fh,009h,040h,008h,028h	; 6e48  @..@.(..9.@..@.(
	defb 00fh,000h,000h,000h,0a0h,0aah,033h,0a8h,008h,000h,00ah,038h,009h,000h,088h,009h	; 6e58  ......3....8....
	defb 038h,009h,018h,000h,009h,038h,008h,0d7h,0d1h,0b0h,040h,00ch,018h,00ah,0b1h,0c7h	; 6e68  8....8....@.....
	defb 0c1h,0b0h,00ch,018h,00ah,0a8h,0d7h,0d1h,0b0h,040h,009h,018h,00dh,0b1h,0c7h,0c1h	; 6e78  .........@......
	defb 0b0h,009h,018h,009h,0a8h,003h,0d7h,0d0h,008h,0f0h,000h,000h,000h,0aah,046h,03fh	; 6e88  ..............F?
	defb 018h,00fh,009h,040h,000h,038h,006h,009h,000h,00eh,000h,009h,000h,008h,004h,008h	; 6e98  ...@.8..........
	defb 000h,009h,000h,008h,000h,008h,0a8h,008h,000h,008h,000h,009h,000h,008h,000h,009h	; 6ea8  ................
	defb 038h,000h,008h,000h,009h,000h,008h,000h,0f0h,009h,038h,008h,000h,009h,000h,008h	; 6eb8  8.........8.....
	defb 004h,008h,000h,009h,000h,00ch,040h,018h,000h,009h,007h,000h,00fh,00ah,088h,088h	; 6ec8  ......@.........
	defb 000h,000h,07ah,03ah,0c9h,001h,00fh,008h,000h,008h,038h,040h,005h,009h,038h,040h	; 6ed8  ..z:......8@..8@
	defb 000h,00ch,000h,009h,040h,001h,008h,000h,040h,000h,008h,000h,0f0h,008h,002h,008h	; 6ee8  ....@...@.......
	defb 000h,038h,000h,070h,001h,038h,068h,00bh,068h,00ah,018h,008h,002h,008h,000h,038h	; 6ef8  .8.p.8h.h......8
	defb 000h,078h,001h,008h,040h,001h,008h,000h,040h,000h,008h,000h,088h,008h,038h,040h	; 6f08  .x..@...@.....8@
	defb 000h,00ch,000h,008h,000h,008h,038h,040h,005h,008h,001h,008h,038h,00eh,043h,045h	; 6f18  ......8@....8.CE
	defb 000h,011h,000h,0c6h,0f0h,009h,092h,020h,0a8h,020h,091h,008h,088h,008h,092h,022h	; 6f28  ....... . ....."
	defb 090h,0a8h,00ah,093h,0e8h,091h,038h,00ah,0e3h,008h,0e1h,040h,091h,0e8h,093h,0e8h	; 6f38  ......8....@....
	defb 091h,0e8h,090h,040h,038h,040h,092h,0e8h,091h,0e8h,090h,038h,040h,038h,092h,0e8h	; 6f48  ...@8@.....8@8..
	defb 091h,0e8h,090h,040h,038h,0a8h,0e1h,009h,091h,0e8h,095h,009h,0e0h,019h,009h,093h	; 6f58  ...@8...........
	defb 0e8h,091h,018h,040h,030h,008h,0e3h,008h,091h,019h,000h,000h,000h,054h,077h,01fh	; 6f68  ...@0........Tw.
	defb 010h,00fh,008h,010h,008h,03fh,038h,00dh,040h,00dh,03fh,038h,00dh,088h,00dh,03fh	; 6f78  .....?8.@.?8...?
	defb 038h,00fh,00ch,03dh,0f8h,039h,00fh,00ch,03fh,038h,008h,010h,00fh,008h,010h,000h	; 6f88  8..=.9..?8......
	defb 000h,000h,027h,09ah,046h,008h,058h,010h,018h,010h,018h,010h,018h,010h,058h,00fh	; 6f98  ..'.F.X.......X.
	defb 00fh,00fh,008h,040h,008h,040h,008h,040h,008h,040h,009h,000h,008h,000h,008h,000h	; 6fa8  ...@.@.@.@......
	defb 008h,000h,008h,000h,008h,000h,009h,038h,008h,038h,008h,038h,008h,038h,00ah,038h	; 6fb8  .......8.8.8.8.8
	defb 008h,038h,008h,038h,008h,038h,008h,038h,00ah,088h,00fh,004h,038h,004h,009h,000h	; 6fc8  .8.8.8.8....8...
	defb 008h,038h,008h,038h,008h,000h,00eh,028h,00ah,0f0h,008h,000h,000h,000h,000h,0aah	; 6fd8  .8.8...(........
	defb 0afh,088h,0e2h,008h,0a8h,0e3h,028h,093h,0e9h,097h,090h,0e9h,094h,040h,0e2h,038h	; 6fe8  ......(......@.8
	defb 040h,0e3h,018h,058h,0e2h,040h,038h,0e3h,018h,0e8h,092h,0e9h,094h,0e8h,092h,0e9h	; 6ff8  @..X.@8.........
	defb 094h,010h,0e2h,008h,040h,0e3h,020h,097h,091h,0e8h,097h,091h,0e8h,097h,091h,0f0h	; 7008  ....@. .........
	defb 000h,000h,000h,050h,075h,0cch,008h,020h,008h,020h,008h,020h,008h,020h,008h,020h	; 7018  ...Pu.. . . . . 
	defb 009h,000h,0a8h,000h,0a8h,000h,0a8h,000h,0a8h,038h,0a8h,008h,0a8h,000h,0a8h,000h	; 7028  .........8......
	defb 040h,000h,0a8h,000h,008h,000h,008h,000h,009h,000h,008h,000h,00ch,068h,008h,001h	; 7038  @............h..
	defb 008h,002h,009h,088h,000h,008h,020h,008h,020h,00ch,004h,008h,004h,058h,009h,0a8h	; 7048  ...... . ....X..
	defb 000h,0f0h,00fh,038h,005h,008h,010h,00eh,038h,00ch,040h,000h,018h,000h,018h,000h	; 7058  ...8....8.@.....
	defb 018h,000h,000h,000h,000h,030h,05ah,0d1h,00ch,070h,00dh,003h,008h,003h,00ah,040h	; 7068  .....0Z..p.....@
	defb 038h,008h,038h,008h,038h,040h,009h,088h,000h,079h,040h,070h,040h,079h,000h,008h	; 7078  8.8.8@...y@p@y..
	defb 018h,000h,008h,040h,000h,040h,000h,040h,008h,000h,018h,068h,038h,008h,040h,060h	; 7088  ...@.@.@...h8.@`
	defb 040h,060h,040h,008h,038h,0f0h,018h,000h,008h,040h,000h,040h,000h,040h,008h,000h	; 7098  @`@.8....@.@.@..
	defb 018h,008h,000h,009h,040h,078h,040h,009h,000h,009h,068h,040h,038h,008h,038h,008h	; 70a8  ....@x@...h@8.8.
	defb 038h,040h,060h,009h,003h,008h,003h,00fh,00bh,000h,000h,000h,005h,0a5h,0abh,00ch	; 70b8  8@`.............
	defb 088h,00ch,000h,03fh,038h,002h,008h,040h,00ah,040h,008h,004h,03ch,006h,008h,040h	; 70c8  ...?8..@.@..<..@
	defb 008h,007h,008h,038h,008h,007h,040h,008h,040h,006h,03ch,004h,00ah,040h,00ah,002h	; 70d8  ...8..@.@.<..@..
	defb 03fh,038h,000h,00ah,058h,008h,0f0h,008h,050h,00ah,000h,000h,000h,034h,0a6h,02ch	; 70e8  ?8..X...P....4.,
	defb 040h,00bh,040h,00bh,010h,000h,008h,005h,038h,001h,040h,00fh,008h,010h,009h,002h	; 70f8  @.@.....8.@.....
	defb 008h,005h,009h,088h,00dh,058h,009h,006h,009h,038h,00fh,008h,0f0h,009h,004h,008h	; 7108  .....X...8......
	defb 001h,008h,000h,00fh,00ah,03ah,004h,008h,000h,00ch,010h,00ch,000h,000h,000h,0aah	; 7118  .....:..........
	defb 000h,048h,0f0h,00fh,00ah,038h,008h,038h,008h,038h,008h,038h,008h,038h,009h,010h	; 7128  .H...8.8.8.8.8..
	defb 008h,040h,038h,040h,038h,040h,008h,010h,009h,038h,008h,038h,000h,009h,038h,008h	; 7138  .@8@8@...8.8..8.
	defb 038h,00ch,000h,00dh,004h,038h,004h,00eh,000h,00bh,038h,008h,038h,000h,038h,000h	; 7148  8....8....8.8.8.
	defb 038h,008h,038h,009h,010h,008h,040h,038h,040h,038h,040h,008h,010h,009h,038h,008h	; 7158  8.8...@8@8@...8.
	defb 038h,008h,038h,008h,038h,008h,038h,00fh,00ah,088h,000h,000h,000h,026h,052h,023h	; 7168  8.8.8.8......&R#
	defb 010h,01fh,018h,010h,00fh,00bh,001h,039h,0f8h,039h,001h,00fh,00ch,03fh,038h,00fh	; 7178  .......9.9...?8.
	defb 00dh,088h,009h,058h,00fh,00fh,008h,048h,00ah,040h,00ah,030h,00fh,00bh,010h,00bh	; 7188  ...X...H.@.0....
	defb 040h,00bh,010h,000h,000h,000h,003h,000h,0bch,0f0h,008h,000h,088h,002h,00ah,048h	; 7198  @..............H
	defb 009h,038h,008h,040h,0a8h,038h,00dh,038h,008h,002h,008h,030h,009h,007h,001h,00fh	; 71a8  .8.@.8.8...0....
	defb 00ch,003h,008h,003h,009h,000h,039h,000h,008h,000h,039h,000h,008h,018h,003h,048h	; 71b8  ......9...9....H
	defb 003h,019h,000h,039h,000h,008h,000h,039h,000h,019h,003h,0a8h,001h,038h,000h,018h	; 71c8  ...9...9.....8..
	defb 009h,0a8h,00ch,0a8h,009h,000h,000h,000h,00ah,000h,029h,0f0h,00fh,008h,010h,00fh	; 71d8  ..........).....
	defb 00ah,018h,008h,058h,038h,050h,038h,058h,038h,050h,009h,018h,00fh,009h,018h,00fh	; 71e8  ...X8P8X8P......
	defb 009h,007h,000h,009h,040h,00fh,00fh,00eh,050h,038h,058h,008h,050h,038h,058h,00fh	; 71f8  ....@...P8X.P8X.
	defb 00ch,088h,00fh,009h,000h,000h,000h,052h,05ah,042h,00ch,040h,00dh,000h,008h,000h	; 7208  .......RZB.@....
	defb 03ah,000h,008h,000h,008h,018h,00bh,088h,00bh,018h,008h,000h,040h,000h,03ah,000h	; 7218  :...........@.:.
	defb 040h,000h,008h,018h,00fh,008h,018h,008h,000h,008h,000h,03ah,000h,008h,000h,008h	; 7228  @..........:....
	defb 018h,00fh,008h,018h,008h,000h,040h,000h,03ah,000h,040h,000h,008h,018h,00fh,008h	; 7238  ......@.:.@.....
	defb 018h,008h,000h,00eh,000h,00ah,010h,009h,0f0h,009h,010h,009h,0c6h,000h,000h,08ah	; 7248  ................
	defb 013h,027h,008h,014h,009h,042h,00fh,00fh,009h,000h,00bh,0f0h,00ch,000h,00ah,010h	; 7258  .'...B..........
	defb 00dh,000h,00ah,010h,00dh,000h,00ah,010h,00dh,000h,042h,010h,00dh,000h,00ah,010h	; 7268  ..........B.....
	defb 00dh,000h,052h,000h,03dh,003h,00fh,088h,009h,000h,000h,000h,04ah,08ah,0adh,040h	; 7278  ..R.=.......J..@
	defb 00fh,009h,005h,038h,001h,008h,000h,00bh,018h,00dh,001h,008h,003h,008h,002h,00fh	; 7288  ...8............
	defb 009h,088h,004h,038h,002h,00fh,00bh,050h,000h,008h,001h,008h,005h,00ch,060h,058h	; 7298  ...8...P......`X
	defb 00ah,0f0h,001h,03ah,001h,038h,008h,001h,058h,00fh,008h,010h,000h,000h,000h,017h	; 72a8  ...:.8..X.......
	defb 05ah,04dh,000h,009h,040h,000h,0a8h,000h,040h,009h,000h,008h,038h,008h,000h,040h	; 72b8  ZM..@...@...8..@
	defb 038h,040h,000h,008h,038h,00ah,000h,0a8h,020h,040h,020h,040h,000h,009h,038h,000h	; 72c8  8@..8... @ @..8.
	defb 0a8h,020h,0a8h,000h,0a8h,020h,040h,000h,038h,008h,001h,0a8h,000h,0a8h,000h,0a8h	; 72d8  . ... @.8.......
	defb 001h,009h,002h,0a8h,038h,0a8h,020h,001h,00bh,000h,020h,0a8h,000h,008h,000h,00ah	; 72e8  ....8. ... .....
	defb 088h,008h,078h,00bh,078h,00ah,007h,000h,00fh,030h,00dh,030h,008h,0f0h,00ch,000h	; 72f8  ..x.x....0.0....
	defb 000h,000h,082h,051h,03fh,040h,00ah,038h,008h,038h,00ah,040h,020h,00ah,038h,0f0h	; 7308  ...Q?@.8.8.@ .8.
	defb 038h,00ah,020h,008h,048h,009h,038h,008h,038h,008h,088h,030h,00bh,000h,038h,008h	; 7318  8. .H.8.8..0..8.
	defb 038h,000h,00eh,000h,008h,000h,00bh,010h,00fh,008h,010h,004h,008h,004h,040h,00ah	; 7328  8.............@.
	defb 000h,040h,000h,00ah,040h,002h,008h,038h,040h,038h,008h,002h,00ch,040h,00ch,010h	; 7338  .@..@..8@8...@..
	defb 00bh,040h,00bh,010h,000h,000h,000h,033h,037h,0bdh,00fh,00bh,007h,000h,009h,000h	; 7348  .@.....37.......
	defb 00ah,000h,00ah,000h,009h,000h,008h,088h,008h,000h,038h,0f0h,038h,000h,00dh,0a8h	; 7358  ..........8.8...
	defb 00ch,018h,000h,00eh,000h,008h,018h,000h,00ah,010h,00ch,040h,007h,000h,008h,020h	; 7368  ...........@... 
	defb 000h,049h,008h,038h,0a8h,009h,018h,008h,020h,000h,00ah,039h,009h,000h,008h,0a9h	; 7378  .I.8.... ..9....
	defb 031h,008h,038h,0a8h,009h,018h,008h,000h,000h,000h,07ah,006h,0bbh,009h,058h,00ah	; 7388  1.8.......z...X.
	defb 0f0h,00bh,048h,001h,038h,008h,003h,00ah,000h,010h,008h,040h,00eh,002h,040h,003h	; 7398  ..H.8......@..@.
	defb 038h,009h,000h,010h,00dh,040h,008h,040h,002h,0a8h,002h,038h,000h,009h,000h,010h	; 73a8  8....@.@...8....
	defb 00ch,040h,00ah,002h,040h,001h,038h,001h,088h,008h,000h,010h,00bh,040h,00ah,030h	; 73b8  .@..@.8......@.0
	defb 002h,040h,000h,038h,002h,00eh,040h,00bh,000h,000h,000h,055h,0a0h,0d9h,040h,000h	; 73c8  .@.8..@....U..@.
	defb 00ah,071h,038h,068h,008h,060h,00ah,040h,000h,009h,000h,008h,078h,009h,003h,009h	; 73d8  .q8h.`.@....x...
	defb 001h,038h,040h,070h,008h,068h,008h,060h,079h,008h,000h,00ah,000h,008h,000h,008h	; 73e8  .8@p.h.`y.......
	defb 001h,008h,038h,060h,000h,078h,008h,070h,009h,088h,000h,008h,000h,009h,040h,000h	; 73f8  ..8`.x.p......@.
	defb 008h,010h,009h,000h,008h,001h,00eh,060h,070h,038h,040h,060h,000h,039h,078h,000h	; 7408  .......`p8@`.9x.
	defb 070h,000h,038h,001h,00ch,000h,008h,068h,008h,060h,070h,008h,0f0h,040h,000h,008h	; 7418  p.8....h.`p..@..
	defb 000h,008h,038h,078h,068h,008h,000h,000h,000h,000h,031h,004h,0cbh,009h,000h,008h	; 7428  ..8xh.....1.....
	defb 0f0h,090h,008h,000h,011h,008h,020h,00bh,090h,008h,038h,00ch,000h,008h,030h,090h	; 7438  ...... ...8...0.
	defb 008h,000h,00bh,088h,000h,009h,0e0h,008h,038h,00ah,090h,0e8h,097h,0e8h,008h,038h	; 7448  ........8......8
	defb 00ah,090h,018h,008h,018h,00ah,0a8h,000h,038h,008h,090h,00bh,018h,00bh,048h,090h	; 7458  ........8.....H.
	defb 008h,003h,008h,001h,009h,090h,008h,000h,00bh,019h,008h,038h,0e0h,008h,000h,018h	; 7468  ...........8....
	defb 0a8h,008h,010h,00bh,090h,040h,038h,00ah,000h,000h,000h,0aah,04ah,0c6h,009h,018h	; 7478  .....@8.....J...
	defb 000h,00dh,020h,0a8h,002h,070h,002h,008h,000h,00bh,068h,008h,060h,00ah,000h,020h	; 7488  .. ..p....h.`.. 
	defb 008h,000h,008h,000h,078h,002h,018h,000h,009h,000h,00bh,0a8h,000h,008h,000h,0f0h	; 7498  ....x...........
	defb 018h,000h,070h,000h,008h,002h,008h,001h,008h,068h,008h,060h,00fh,000h,078h,000h	; 74a8  ..p......h.`..x.
	defb 008h,002h,070h,000h,00dh,000h,008h,068h,008h,060h,009h,004h,008h,000h,078h,000h	; 74b8  ..p....h.`....x.
	defb 00dh,018h,00bh,088h,000h,000h,000h,07ah,03ah,03eh,00ch,010h,00dh,058h,008h,000h	; 74c8  .......z:>...X..
	defb 008h,058h,008h,000h,008h,058h,008h,040h,009h,000h,040h,009h,000h,040h,00fh,00ch	; 74d8  .X...X.@..@..@..
	defb 004h,008h,004h,01bh,000h,008h,000h,01ch,00ah,038h,008h,038h,00ah,018h,00bh,000h	; 74e8  .........8.8....
	defb 008h,000h,00ch,001h,038h,000h,008h,000h,008h,001h,009h,000h,00eh,000h,008h,040h	; 74f8  ....8..........@
	defb 000h,008h,0f0h,00ah,088h,008h,000h,040h,000h,000h,000h,028h,088h,036h,00ch,000h	; 7508  .......@...(.6..
	defb 00dh,03ah,008h,078h,009h,001h,00ah,038h,009h,000h,009h,018h,000h,00dh,040h,078h	; 7518  .:.x...8......@x
	defb 00eh,068h,00eh,000h,068h,000h,040h,008h,010h,008h,040h,000h,060h,000h,00eh,060h	; 7528  .h..h.@...@.`..`
	defb 00eh,070h,040h,00dh,000h,088h,009h,000h,009h,0f0h,000h,009h,001h,009h,070h,009h	; 7538  .p@...........p.
	defb 001h,00dh,000h,00ch,000h,000h,000h,0a9h,05ah,0b6h,009h,018h,009h,018h,000h,00ah	; 7548  ........Z.......
	defb 010h,00dh,000h,00bh,018h,008h,040h,00ah,040h,039h,000h,00eh,000h,00dh,018h,009h	; 7558  ......@.@9......
	defb 018h,000h,00bh,006h,03ah,0f0h,009h,048h,009h,048h,000h,00fh,009h,000h,00bh,058h	; 7568  ....:..H.H.....X
	defb 008h,040h,00ah,040h,039h,000h,00eh,000h,00dh,030h,009h,030h,000h,009h,088h,008h	; 7578  .@.@9....0.0....
	defb 08ah,000h,000h,065h,045h,0c8h,008h,040h,00fh,008h,010h,008h,005h,078h,000h,009h	; 7588  ...eE..@.....x..
	defb 040h,000h,00bh,000h,008h,000h,00ah,038h,008h,001h,008h,000h,008h,000h,009h,000h	; 7598  @......8........
	defb 008h,040h,000h,0f0h,00ah,000h,041h,000h,040h,008h,010h,003h,010h,009h,000h,008h	; 75a8  .@....A.@.......
	defb 040h,000h,088h,00ah,000h,040h,008h,040h,038h,008h,001h,008h,000h,008h,000h,008h	; 75b8  @....@.@8.......
	defb 018h,008h,000h,00bh,000h,008h,000h,009h,040h,005h,008h,000h,00fh,00bh,085h,000h	; 75c8  ........@.......
	defb 000h,0a3h,0a7h,0adh,00bh,040h,00ch,010h,078h,003h,038h,004h,00ch,040h,00bh,010h	; 75d8  .....@..x.8..@..
	defb 078h,004h,038h,003h,00dh,0a8h,00ah,010h,078h,005h,038h,002h,00eh,040h,009h,010h	; 75e8  x.8.....x.8..@..
	defb 078h,006h,008h,001h,00fh,040h,050h,009h,006h,039h,000h,00ah,088h,00ah,0f0h,009h	; 75f8  x....@P..9......
	defb 050h,000h,000h,000h,004h,006h,0b6h,009h,018h,008h,088h,008h,0f0h,008h,018h,009h	; 7608  P...............
	defb 002h,03ch,002h,00fh,00fh,00fh,008h,000h,008h,000h,008h,000h,00ch,010h,008h,010h	; 7618  .<..............
	defb 008h,010h,008h,010h,00ah,040h,008h,040h,008h,040h,008h,040h,008h,040h,009h,038h	; 7628  .....@.@.@.@.@.8
	defb 00fh,00ch,03ah,001h,038h,00ah,050h,00fh,040h,008h,010h,00eh,040h,000h,000h,000h	; 7638  ..:.8.P.@...@...
	defb 011h,0aah,036h,00fh,00bh,088h,00fh,008h,03ah,000h,03ah,000h,03ah,00ah,000h,00ah	; 7648  ..6.....:.:.:...
	defb 000h,00ah,000h,008h,002h,040h,002h,008h,001h,008h,040h,000h,040h,038h,040h,000h	; 7658  .....@....@.@8@.
	defb 040h,008h,001h,008h,002h,040h,004h,00ah,000h,00ah,003h,008h,020h,008h,000h,03ah	; 7668  @....@...... ..:
	defb 000h,01ah,00ah,038h,00ah,038h,00fh,00ch,0f0h,000h,000h,000h,09ah,0a9h,041h,009h	; 7678  ...8.8........A.
	defb 030h,003h,010h,009h,040h,008h,038h,00dh,040h,00ah,004h,009h,000h,038h,009h,040h	; 7688  0...@.8.@....8.@
	defb 00fh,009h,001h,068h,000h,068h,000h,068h,000h,068h,000h,009h,048h,008h,070h,008h	; 7698  ...h.h.h.h..H.p.
	defb 078h,008h,078h,009h,000h,060h,000h,060h,000h,060h,000h,060h,001h,00ah,078h,009h	; 76a8  x.x..`.`.`.`..x.
	defb 01ah,008h,040h,009h,000h,048h,00dh,001h,008h,007h,000h,0f0h,00fh,008h,088h,008h	; 76b8  ..@..H..........
	defb 000h,000h,000h,0a9h,055h,0d4h,040h,008h,0b1h,0d0h,092h,0c0h,042h,028h,0b1h,0d0h	; 76c8  ....U.@.....B(..
	defb 0a8h,0b1h,0c0h,028h,008h,0a1h,091h,0d0h,008h,0c0h,091h,0d1h,090h,0c0h,091h,0b1h	; 76d8  ...(............
	defb 0c0h,091h,0d1h,090h,0c0h,0a1h,008h,030h,008h,0d0h,0a2h,090h,0a8h,008h,0c0h,050h	; 76e8  .......0.......P
	defb 0f0h,058h,0d0h,008h,0a8h,090h,0b2h,0c0h,008h,048h,008h,0b1h,0d0h,090h,0c1h,091h	; 76f8  .X.......H......
	defb 0d0h,0a1h,091h,0d0h,090h,0c1h,091h,0d0h,008h,0c0h,091h,0b1h,008h,028h,0d0h,0a1h	; 7708  .............(..
	defb 0a8h,0c0h,0a1h,020h,0a8h,041h,0d0h,095h,088h,040h,000h,000h,000h,0aah,000h,04fh	; 7718  ... .A...@.....O
	defb 0f0h,00fh,00ah,000h,008h,000h,038h,000h,008h,000h,008h,000h,00ah,040h,009h,010h	; 7728  ......8......@..
	defb 009h,040h,00ah,000h,008h,040h,008h,000h,008h,040h,008h,000h,009h,038h,009h,038h	; 7738  .@...@...@...8.8
	defb 008h,038h,009h,038h,009h,000h,010h,000h,008h,040h,008h,000h,010h,000h,00ch,038h	; 7748  .8.8.....@.....8
	defb 008h,038h,00ch,000h,008h,040h,008h,000h,008h,040h,008h,000h,00ah,040h,009h,010h	; 7758  .8...@...@...@..
	defb 009h,040h,00ah,000h,008h,000h,008h,000h,038h,000h,008h,000h,00fh,00ah,088h,000h	; 7768  .@......8.......
	defb 000h,000h,082h,055h,02eh,043h,018h,010h,008h,044h,00fh,008h,041h,00eh,088h,008h	; 7778  ...U.C...D..A...
	defb 041h,00bh,038h,00bh,040h,018h,00bh,038h,00bh,018h,010h,009h,039h,0f0h,039h,009h	; 7788  A.8.@..8....9.9.
	defb 010h,00ch,038h,00ch,040h,00bh,038h,00bh,041h,00fh,008h,041h,00fh,008h,044h,008h	; 7798  ..8.@.8.A..A..D.
	defb 010h,018h,043h,082h,000h,000h,01ah,00ah,044h,00ah,038h,00ch,019h,008h,000h,00ah	; 77a8  ..C.....D.8.....
	defb 001h,008h,001h,018h,008h,000h,008h,020h,008h,000h,00dh,010h,00ah,000h,008h,002h	; 77b8  ....... ........
	defb 038h,008h,000h,008h,000h,040h,000h,008h,000h,00bh,070h,008h,001h,009h,000h,008h	; 77c8  8....@....p.....
	defb 000h,009h,000h,00ch,038h,008h,000h,008h,0a8h,004h,050h,090h,0e0h,090h,0e0h,00eh	; 77d8  ....8.....P.....
	defb 0e8h,008h,000h,008h,006h,090h,001h,008h,0f0h,088h,00ch,0e8h,00ah,000h,000h,000h	; 77e8  ................
	defb 050h,05ah,0c4h,000h,00ah,01ah,009h,040h,001h,020h,00eh,000h,040h,00ah,000h,03ah	; 77f8  PZ.....@. ..@..:
	defb 000h,010h,00ah,002h,00ah,001h,00bh,038h,008h,000h,040h,000h,008h,038h,009h,088h	; 7808  .......8..@..8..
	defb 008h,038h,008h,040h,038h,040h,008h,038h,008h,0f0h,009h,038h,008h,000h,040h,000h	; 7818  .8.@8@.8...8..@.
	defb 008h,038h,00ah,002h,00ah,001h,00ch,000h,03ah,000h,010h,009h,000h,020h,00eh,000h	; 7828  .8......:.... ..
	defb 040h,000h,00ah,01ah,009h,040h,000h,000h,000h,000h,058h,05ah,0c6h,0a8h,008h,038h	; 7838  @....@....XZ...8
	defb 00bh,0d0h,008h,000h,010h,00ah,038h,008h,000h,008h,0e0h,00ah,003h,078h,001h,0d0h	; 7848  ......8......x..
	defb 000h,009h,040h,00dh,0d0h,048h,00dh,038h,009h,0d0h,00ah,010h,001h,038h,040h,038h	; 7858  ..@..H.8.....8@8
	defb 068h,0e0h,088h,008h,0f0h,00bh,038h,009h,0d0h,00ah,040h,00dh,0d0h,030h,009h,003h	; 7868  h.....8...@..0..
	defb 070h,001h,0d0h,000h,00ch,038h,008h,000h,008h,0e0h,00ah,040h,008h,038h,00bh,0d0h	; 7878  p....8.....@.8..
	defb 008h,000h,010h,000h,000h,000h,033h,0a0h,03dh,008h,040h,008h,000h,010h,008h,000h	; 7888  ......3.=.@.....
	defb 009h,058h,0f0h,03ah,000h,009h,000h,048h,00fh,008h,000h,008h,070h,00ch,088h,009h	; 7898  .X.:...H....p...
	defb 038h,009h,060h,001h,068h,001h,038h,068h,008h,001h,008h,001h,00ah,070h,038h,078h	; 78a8  8.`.h.8h.....p8x
	defb 00ah,000h,040h,008h,001h,008h,060h,038h,000h,00fh,00fh,007h,008h,010h,008h,040h	; 78b8  ..@...`8.......@
	defb 018h,00ah,018h,00fh,018h,00ch,000h,000h,000h,0aah,00ah,0c3h,00fh,009h,0f0h,00fh	; 78c8  ................
	defb 00bh,001h,020h,000h,020h,001h,0a8h,00ah,000h,008h,038h,0a8h,038h,008h,003h,008h	; 78d8  .. . .....8.8...
	defb 020h,038h,0a8h,038h,0a8h,039h,009h,000h,008h,038h,0a8h,038h,0a8h,038h,0a8h,000h	; 78e8   8.8.9...8.8.8..
	defb 038h,0a8h,000h,008h,020h,038h,0a8h,038h,0a8h,039h,009h,000h,008h,000h,008h,038h	; 78f8  8... 8.8.9.....8
	defb 0a8h,038h,008h,003h,008h,001h,020h,000h,020h,001h,0a8h,00fh,00fh,00eh,088h,000h	; 7908  .8.... . .......
	defb 000h,000h,055h,035h,0c8h,010h,00ah,040h,018h,040h,00ah,010h,008h,038h,040h,008h	; 7918  ..U5...@.@...8@.
	defb 000h,078h,000h,008h,040h,038h,009h,038h,009h,000h,008h,000h,009h,038h,009h,000h	; 7928  .x..@8.8.....8..
	defb 008h,040h,000h,0f0h,000h,040h,008h,000h,009h,003h,008h,003h,009h,060h,009h,038h	; 7938  .@...@.......`.8
	defb 088h,038h,009h,068h,009h,003h,038h,003h,009h,000h,009h,000h,008h,000h,009h,000h	; 7948  .8.h..8.........
	defb 009h,060h,00eh,068h,009h,003h,008h,003h,00ch,040h,008h,040h,00bh,000h,000h,000h	; 7958  .`.h.....@.@....
	defb 050h,05ah,041h,008h,010h,008h,038h,008h,088h,008h,038h,008h,010h,008h,040h,00bh	; 7968  PZA...8...8...@.
	defb 038h,00bh,040h,00ah,004h,00ch,001h,01ah,001h,00bh,000h,008h,040h,000h,040h,008h	; 7978  8.@.........@.@.
	defb 000h,00bh,000h,008h,038h,0a8h,038h,008h,000h,00dh,020h,040h,020h,00dh,002h,038h	; 7988  ....8.8... @ ..8
	defb 002h,00bh,078h,038h,00ah,038h,078h,00bh,001h,00ah,001h,00bh,040h,000h,008h,0f0h	; 7998  ..x8.8x.....@...
	defb 008h,000h,0a8h,009h,000h,000h,000h,050h,00ah,025h,00ch,088h,00ah,040h,009h,007h	; 79a8  .......P.%...@..
	defb 000h,00fh,000h,010h,00ch,030h,001h,038h,00eh,002h,00fh,00dh,038h,008h,048h,00dh	; 79b8  .....0.8....8.H.
	defb 030h,008h,038h,00bh,038h,00eh,006h,00fh,009h,000h,00bh,0f0h,00fh,010h,008h,000h	; 79c8  0.8.8...........
	defb 000h,000h,000h,04ah,0c7h,088h,040h,000h,040h,00ah,019h,008h,010h,000h,038h,040h	; 79d8  ...J..@.@.....8@
	defb 000h,019h,00ch,000h,008h,038h,040h,001h,070h,001h,009h,010h,000h,008h,038h,00ah	; 79e8  .....8@.p.....8.
	defb 040h,001h,009h,040h,000h,008h,000h,070h,003h,0f0h,009h,018h,001h,008h,040h,000h	; 79f8  @..@...p......@.
	defb 00dh,018h,000h,008h,038h,040h,000h,00fh,008h,038h,040h,000h,008h,040h,00ch,000h	; 7a08  ....8@...8@..@..
	defb 008h,038h,040h,038h,00bh,000h,00bh,038h,008h,01bh,000h,00dh,000h,000h,000h,000h	; 7a18  .8@8...8........
	defb 02ah,0dah,088h,008h,000h,009h,001h,008h,000h,008h,010h,039h,068h,008h,038h,00ah	; 7a28  *..........9h.8.
	defb 068h,00bh,001h,008h,000h,040h,038h,000h,008h,0f0h,000h,070h,000h,040h,038h,001h	; 7a38  h....@8....p.@8.
	defb 078h,000h,008h,000h,009h,001h,070h,008h,068h,008h,038h,008h,040h,008h,038h,060h	; 7a48  x.....p.h.8.@.8`
	defb 009h,001h,070h,000h,008h,001h,070h,000h,040h,00ah,038h,068h,008h,040h,020h,008h	; 7a58  ..p...p.@.8h.@ .
	defb 004h,008h,000h,008h,001h,038h,000h,008h,018h,000h,00ch,040h,008h,068h,00ah,060h	; 7a68  .....8.....@.h.`
	defb 001h,009h,020h,008h,000h,008h,018h,040h,009h,040h,008h,010h,000h,000h,000h,035h	; 7a78  .. ....@.@.....5
	defb 0aah,03bh,00fh,008h,010h,009h,020h,000h,040h,004h,008h,018h,009h,000h,008h,010h	; 7a88  .;.... .@.......
	defb 00ah,038h,00bh,038h,009h,0a8h,009h,000h,00ah,001h,008h,002h,040h,000h,00bh,000h	; 7a98  .8.8........@...
	defb 088h,000h,040h,002h,00ah,038h,001h,008h,038h,008h,001h,00ch,002h,009h,038h,009h	; 7aa8  ..@..8..8.....8.
	defb 010h,00dh,001h,009h,005h,009h,038h,009h,040h,00dh,001h,008h,0f0h,000h,000h,000h	; 7ab8  ......8.@.......
	defb 051h,0aah,0ach,009h,038h,00fh,009h,038h,008h,000h,008h,028h,00dh,007h,000h,009h	; 7ac8  Q...8..8...(....
	defb 000h,01bh,003h,009h,000h,00fh,008h,088h,00ch,040h,039h,00ah,000h,00fh,009h,000h	; 7ad8  .........@9.....
	defb 01bh,003h,009h,007h,000h,009h,038h,008h,000h,00fh,038h,00ah,028h,00ah,0f0h,000h	; 7ae8  ......8...8.(...
	defb 000h,000h,08ah,091h,054h,001h,00ah,068h,00ah,001h,00ah,001h,038h,001h,008h,0f0h	; 7af8  ....T..h....8...
	defb 009h,000h,018h,000h,040h,008h,0a8h,000h,018h,000h,009h,001h,008h,000h,008h,000h	; 7b08  ....@...........
	defb 008h,001h,009h,000h,0a8h,039h,008h,039h,040h,000h,008h,070h,038h,009h,020h,040h	; 7b18  .....9.9@..p8. @
	defb 020h,009h,038h,060h,008h,000h,040h,039h,008h,039h,0a8h,000h,009h,001h,008h,000h	; 7b28   .8`..@9.9......
	defb 008h,000h,008h,001h,009h,000h,018h,038h,040h,008h,040h,000h,018h,000h,00bh,001h	; 7b38  .......8@.@.....
	defb 038h,001h,00ah,001h,00ah,060h,009h,088h,001h,000h,000h,000h,086h,00ah,0bdh,009h	; 7b48  8....`..........
	defb 040h,009h,050h,000h,00ah,0f0h,009h,000h,038h,002h,009h,001h,00fh,008h,038h,008h	; 7b58  @.P.....8.....8.
	defb 038h,018h,004h,00dh,000h,042h,000h,008h,010h,000h,038h,009h,000h,042h,060h,009h	; 7b68  8....B....8..B`.
	defb 038h,00ah,000h,042h,000h,00bh,038h,018h,001h,038h,001h,009h,001h,00dh,088h,00ah	; 7b78  8..B..8..8......
	defb 018h,002h,039h,002h,008h,018h,008h,019h,040h,00dh,000h,018h,000h,000h,000h,075h	; 7b88  ..9.....@......u
	defb 055h,034h,047h,043h,007h,000h,041h,078h,00eh,000h,041h,000h,008h,028h,008h,038h	; 7b98  U4GC..Ax..A..(.8
	defb 00ah,000h,041h,000h,009h,001h,038h,009h,000h,041h,001h,038h,008h,0f0h,038h,088h	; 7ba8  ..A...8..A.8..8.
	defb 001h,041h,000h,009h,001h,038h,009h,000h,041h,000h,00eh,000h,041h,000h,01ch,009h	; 7bb8  .A...8..A...A...
	defb 038h,041h,007h,000h,047h,043h,000h,000h,000h,051h,05ah,0bfh,009h,048h,009h,048h	; 7bc8  8A..GC...QZ..H.H
	defb 00fh,00dh,048h,009h,040h,008h,004h,00dh,040h,008h,038h,008h,040h,00ah,058h,009h	; 7bd8  ..H.@...@.8.@.X.
	defb 000h,038h,000h,038h,000h,018h,008h,050h,008h,088h,038h,009h,038h,00bh,0f0h,058h	; 7be8  .8.8...P..8.8..X
	defb 009h,000h,038h,000h,038h,000h,018h,008h,050h,00ah,040h,008h,038h,008h,040h,00bh	; 7bf8  ..8.8...P.@.8.@.
	defb 040h,008h,004h,00fh,00bh,030h,00ah,030h,009h,030h,00ch,000h,000h,000h,0a0h,00ah	; 7c08  @....0.0.0......
	defb 04dh,006h,008h,038h,0a8h,088h,005h,008h,038h,020h,038h,020h,004h,008h,038h,0a8h	; 7c18  M..8....8 8 ..8.
	defb 038h,0a8h,038h,003h,008h,038h,020h,038h,020h,038h,008h,002h,008h,038h,0a8h,038h	; 7c28  8.8..8 8 8...8.8
	defb 0a8h,038h,008h,002h,008h,038h,020h,038h,020h,038h,008h,002h,008h,038h,0a8h,038h	; 7c38  .8...8 8 8...8.8
	defb 0a8h,038h,008h,002h,008h,038h,020h,038h,020h,038h,008h,003h,038h,0a8h,038h,0a8h	; 7c48  .8...8 8 8..8.8.
	defb 038h,008h,004h,008h,038h,020h,038h,008h,005h,0f0h,0a8h,038h,008h,006h,087h,000h	; 7c58  8...8 8....8....
	defb 000h,004h,0aah,0c4h,040h,008h,060h,008h,088h,00ah,068h,008h,040h,001h,038h,002h	; 7c68  ....@.`...h.@.8.
	defb 078h,002h,070h,010h,00ah,060h,00ah,060h,00ah,001h,040h,000h,008h,003h,009h,068h	; 7c78  x.p..`.`..@....h
	defb 009h,068h,009h,040h,001h,070h,078h,003h,070h,001h,0a8h,000h,009h,038h,008h,020h	; 7c88  .h.@.px.p....8. 
	defb 00ah,060h,00bh,003h,070h,003h,00bh,060h,009h,060h,008h,040h,000h,040h,070h,005h	; 7c98  .`..p..`.`.@.@p.
	defb 008h,002h,00ah,068h,00bh,068h,008h,0f0h,000h,000h,000h,040h,04ah,038h,009h,0a8h	; 7ca8  ...h.h.....@J8..
	defb 000h,088h,004h,010h,008h,002h,00fh,00bh,000h,038h,002h,040h,003h,020h,000h,00ah	; 7cb8  .........8.@. ..
	defb 000h,00bh,038h,008h,000h,008h,000h,008h,000h,009h,000h,00ah,078h,008h,000h,00bh	; 7cc8  ..8.........x...
	defb 003h,008h,038h,000h,01ah,00eh,000h,00ah,001h,039h,003h,00ah,040h,008h,028h,00fh	; 7cd8  ..8......9..@.(.
	defb 040h,008h,028h,008h,0f0h,00dh,047h,000h,000h,0a7h,0a0h,0bch,009h,0e1h,092h,008h	; 7ce8  @.(...G.........
	defb 041h,008h,039h,090h,0e1h,091h,008h,001h,010h,009h,091h,0e1h,090h,00ch,040h,092h	; 7cf8  A.9...........@.
	defb 0e1h,009h,038h,008h,041h,094h,002h,008h,001h,094h,040h,000h,0a8h,008h,041h,094h	; 7d08  ..8.A.....@...A.
	defb 00bh,041h,094h,009h,020h,009h,038h,0e2h,091h,00ch,000h,091h,0e1h,090h,000h,038h	; 7d18  .A.. .8........8
	defb 000h,010h,0f0h,000h,092h,0e1h,088h,00ah,000h,000h,000h,0aah,08ah,041h,010h,00fh	; 7d28  .............A..
	defb 008h,0a8h,008h,002h,008h,000h,00bh,0a8h,00ah,038h,018h,000h,039h,001h,008h,040h	; 7d38  .........8..9..@
	defb 009h,000h,018h,000h,00ah,000h,008h,040h,009h,000h,018h,000h,0a8h,008h,0a8h,000h	; 7d48  .......@........
	defb 00bh,038h,018h,004h,009h,001h,038h,00ch,000h,008h,010h,00fh,000h,008h,001h,040h	; 7d58  .8....8........@
	defb 004h,008h,000h,008h,040h,002h,00ch,000h,008h,040h,00bh,052h,0f0h,000h,088h,000h	; 7d68  ....@....@.R....
	defb 000h,000h,06ah,055h,0c0h,0a8h,009h,000h,00eh,001h,008h,000h,00ah,000h,008h,0a8h	; 7d78  ..jU............
	defb 00bh,000h,009h,018h,000h,009h,019h,003h,038h,004h,00ah,038h,00ah,038h,009h,0a8h	; 7d88  ........8..8.8..
	defb 009h,018h,000h,008h,0f0h,008h,000h,018h,00ch,000h,00ah,000h,009h,088h,018h,003h	; 7d98  ................
	defb 038h,004h,00ah,000h,009h,018h,000h,009h,018h,001h,008h,000h,00ah,000h,008h,0a8h	; 7da8  8...............
	defb 008h,0a8h,009h,000h,00eh,000h,000h,000h,001h,059h,048h,00ch,040h,00ch,088h,008h	; 7db8  .........YH.@...
	defb 038h,00ch,038h,008h,040h,002h,009h,010h,009h,002h,009h,070h,008h,038h,008h,038h	; 7dc8  8.8.@......p.8.8
	defb 008h,078h,00ah,040h,000h,048h,008h,040h,008h,030h,000h,040h,008h,060h,003h,038h	; 7dd8  .x.@.H.@.0.@.`.8
	defb 003h,060h,008h,018h,000h,00ch,000h,018h,009h,018h,000h,038h,040h,008h,040h,038h	; 7de8  .`.........8@.@8
	defb 000h,018h,00dh,038h,00ch,048h,00bh,0f0h,00bh,030h,008h,040h,009h,010h,008h,010h	; 7df8  ...8.H...0.@....
	defb 009h,040h,008h,000h,000h,000h,099h,0a9h,035h,001h,009h,038h,009h,004h,009h,038h	; 7e08  .@......5..8...8
	defb 008h,038h,00ah,020h,001h,008h,03ch,008h,000h,008h,003h,008h,0a8h,008h,002h,008h	; 7e18  .8. ..<.........
	defb 007h,001h,008h,000h,048h,00fh,008h,000h,008h,038h,007h,000h,009h,006h,019h,00eh	; 7e28  ....H....8......
	defb 038h,00dh,03ah,008h,038h,008h,088h,0f0h,019h,000h,0a8h,008h,0a8h,004h,000h,000h	; 7e38  8.:.8...........
	defb 000h,021h,004h,042h,00ah,038h,00fh,008h,088h,038h,008h,0a9h,000h,0a8h,000h,0a8h	; 7e48  .!.B.8...8......
	defb 009h,007h,000h,00ah,01ch,009h,000h,0f0h,008h,000h,03dh,008h,000h,009h,000h,00ch	; 7e58  ..........=.....
	defb 000h,008h,000h,009h,006h,008h,000h,00ch,000h,009h,000h,008h,000h,008h,028h,00ah	; 7e68  ..............(.
	defb 000h,009h,038h,008h,000h,00ch,000h,009h,000h,008h,000h,0a8h,000h,0a8h,000h,0a8h	; 7e78  ..8.............
	defb 000h,0a8h,008h,000h,010h,000h,08bh,000h,000h,0a1h,0a0h,04dh,022h,0a8h,000h,0a8h	; 7e88  ...........M"...
	defb 020h,0a8h,020h,008h,0f0h,008h,000h,008h,001h,03ah,001h,088h,008h,0a8h,038h,0a8h	; 7e98   . ......:....8.
	defb 000h,00ah,0a8h,000h,008h,000h,038h,0a8h,038h,001h,039h,008h,000h,008h,000h,0a8h	; 7ea8  ......8.8.9.....
	defb 038h,0a8h,008h,038h,008h,0a8h,001h,00bh,000h,008h,001h,038h,001h,008h,020h,00fh	; 7eb8  8..8.......8.. .
	defb 038h,008h,0d2h,0b0h,008h,004h,008h,002h,0d7h,009h,078h,008h,080h,0a0h,0e0h,0a1h	; 7ec8  8.........x.....
	defb 0e0h,0a0h,0a8h,008h,000h,00bh,070h,009h,0a8h,000h,000h,000h,002h,0a7h,048h,008h	; 7ed8  ......p.......H.
	defb 000h,080h,000h,080h,000h,080h,000h,080h,000h,040h,008h,038h,0a8h,038h,0a8h,038h	; 7ee8  .........@.8.8.8
	defb 0a8h,038h,0a8h,000h,008h,088h,00fh,009h,006h,009h,001h,048h,00ch,020h,00ah,020h	; 7ef8  .8.........H. . 
	defb 048h,009h,038h,00bh,020h,008h,040h,000h,009h,007h,009h,000h,00ch,000h,008h,0f0h	; 7f08  H.8. .@.........
	defb 008h,038h,000h,038h,008h,000h,008h,038h,000h,038h,00dh,000h,00dh,018h,008h,018h	; 7f18  .8.8...8.8......
	defb 008h,000h,008h,018h,008h,018h,008h,000h,000h,000h,056h,02ah,037h,00fh,00fh,00eh	; 7f28  ..........V*7...
	defb 038h,002h,040h,002h,038h,00ah,002h,0a8h,002h,00ah,020h,000h,048h,00ah,058h,000h	; 7f38  8.@.8..... .H.X.
	defb 020h,00ah,000h,009h,040h,009h,000h,00bh,010h,008h,0a8h,088h,0a8h,008h,010h,00bh	; 7f48   ...@...........
	defb 000h,009h,040h,009h,000h,00bh,000h,050h,00ah,030h,000h,00ah,003h,018h,003h,00ah	; 7f58  ..@....P.0......
	defb 0f0h,009h,060h,00ch,000h,000h,000h,099h,019h,04fh,00fh,00bh,002h,008h,038h,008h	; 7f68  ..`......O....8.
	defb 002h,009h,000h,009h,040h,008h,040h,009h,000h,009h,000h,008h,038h,008h,028h,008h	; 7f78  ....@.@.....8.(.
	defb 038h,008h,000h,00ah,040h,008h,040h,008h,040h,008h,040h,00ah,038h,008h,040h,008h	; 7f88  8...@.@.@.@.8.@.
	defb 038h,008h,040h,008h,038h,00ah,040h,008h,040h,008h,040h,008h,040h,00ah,000h,008h	; 7f98  8.@.8.@.@.@.@...
	defb 038h,008h,028h,008h,038h,008h,000h,009h,000h,009h,040h,008h,040h,009h,000h,009h	; 7fa8  8.(.8.....@.@...
	defb 0f0h,001h,008h,038h,008h,001h,088h,00fh,00bh,000h,000h,000h,058h,05ah,02eh,010h	; 7fb8  ...8........XZ..
	defb 008h,041h,008h,010h,008h,041h,008h,010h,008h,043h,058h,043h,008h,047h,047h,045h	; 7fc8  .A...A...CXC.GGE
	defb 094h,0e0h,094h,00fh,00dh,038h,008h,038h,008h,038h,00eh,03ah,00fh,038h,088h,038h	; 7fd8  .....8.8.8.:.8.8
	defb 00eh,048h,008h,040h,008h,030h,00dh,000h,008h,0f0h,008h,000h,00ah,000h,000h,000h	; 7fe8  .H.@.0..........
	defb 071h,0aah,04ah,0a8h,00eh,000h,008h,0a8h,00ah,020h,00ah,088h,00ah,090h,0d0h,0b0h	; 7ff8  q.J...... ......
	defb 005h,038h,008h,010h,000h,0d0h,0b0h,008h,020h,008h,0a8h,000h,0a8h,00ah,020h,0d0h	; 8008  .8...... ..... .
	defb 0b0h,000h,020h,008h,002h,0a8h,00ah,0d0h,0b0h,000h,020h,009h,040h,000h,060h,002h	; 8018  .. ....... .@.`.
	defb 0d0h,0b0h,000h,020h,00ch,002h,0d0h,0b0h,000h,020h,0a8h,03ah,000h,0a8h,040h,000h	; 8028  ... ..... .:..@.
	defb 0d0h,0b0h,001h,00ch,038h,009h,0d0h,0b0h,008h,010h,00fh,090h,0f0h,000h,000h,000h	; 8038  ....8...........
	defb 01ah,054h,0bch,010h,00fh,040h,000h,00fh,009h,088h,00ah,000h,070h,000h,009h,038h	; 8048  .T...@......p..8
	defb 009h,078h,002h,008h,003h,038h,000h,040h,000h,00bh,050h,008h,038h,078h,000h,008h	; 8058  .x...8.@..P.8x..
	defb 060h,009h,0f0h,00ch,000h,040h,000h,00bh,050h,008h,038h,070h,000h,070h,002h,008h	; 8068  `....@..P.8p.p..
	defb 003h,038h,000h,00ah,000h,078h,000h,009h,038h,00fh,00ch,010h,00fh,040h,000h,000h	; 8078  .8...x..8....@..
	defb 000h,000h,05ah,050h,042h,018h,00bh,0f0h,00bh,018h,048h,008h,061h,002h,069h,008h	; 8088  ..ZPB.....H.a.i.
	defb 030h,00ch,038h,00ch,018h,000h,060h,000h,03ah,000h,068h,000h,018h,00ch,038h,00ch	; 8098  0.8...`.:.h...8.
	defb 018h,000h,068h,004h,060h,000h,018h,00fh,00ah,018h,000h,068h,000h,038h,000h,038h	; 80a8  ..h.`......h.8.8
	defb 000h,060h,000h,018h,00ch,038h,00ch,018h,000h,068h,000h,038h,000h,038h,000h,060h	; 80b8  .`...8...h.8.8.`
	defb 000h,018h,040h,00bh,088h,00bh,040h,000h,000h,000h,071h,060h,0bdh,00fh,038h,008h	; 80c8  ..@...@...q`..8.
	defb 018h,00fh,038h,00ah,002h,070h,001h,048h,000h,00bh,000h,00ah,020h,008h,000h,00ah	; 80d8  ..8..p.H.... ...
	defb 038h,002h,00ah,001h,00bh,050h,001h,039h,040h,000h,038h,0f0h,008h,002h,00ah,001h	; 80e8  8....P.9@.8.....
	defb 009h,088h,000h,00ah,020h,008h,000h,00ah,070h,001h,070h,001h,030h,000h,00bh,038h	; 80f8  .... ...p.p.0..8
	defb 009h,020h,009h,038h,009h,010h,008h,038h,00eh,018h,000h,000h,000h,011h,05ah,0bah	; 8108  . .8...8......Z.
	defb 009h,002h,019h,002h,048h,008h,088h,00ch,040h,00fh,00dh,038h,008h,000h,070h,005h	; 8118  ....H...@..8..p.
	defb 041h,008h,000h,009h,038h,040h,008h,018h,000h,008h,038h,040h,009h,039h,00ah,038h	; 8128  A...8@....8@.9.8
	defb 0f0h,040h,008h,000h,009h,038h,040h,008h,018h,000h,008h,038h,008h,000h,078h,005h	; 8138  .@...8@....8..x.
	defb 040h,00fh,00fh,009h,040h,00ch,002h,019h,002h,030h,000h,000h,000h,041h,0a6h,040h	; 8148  @...@....0...A.@
	defb 00eh,001h,0a8h,000h,00bh,088h,00ch,000h,00ah,002h,008h,001h,008h,001h,008h,000h	; 8158  ................
	defb 0b0h,0c3h,000h,009h,000h,008h,000h,0b0h,009h,010h,0a0h,048h,008h,040h,090h,0e0h	; 8168  ...........H.@..
	defb 090h,0b0h,008h,040h,008h,0a0h,0c2h,00ah,0b0h,00ah,0a0h,000h,020h,0f0h,03ah,0d3h	; 8178  ...@........ .:.
	defb 0a0h,000h,021h,00ah,002h,008h,001h,009h,000h,00fh,008h,030h,000h,048h,00fh,008h	; 8188  ..!........0.H..
	defb 000h,000h,000h,077h,057h,044h,00ch,020h,00ch,040h,008h,048h,009h,068h,009h,030h	; 8198  ...wWD. .@.H.h.0
	defb 008h,040h,000h,060h,002h,008h,002h,060h,000h,00fh,00bh,03fh,038h,009h,038h,008h	; 81a8  .@.`...`...?8.8.
	defb 028h,008h,040h,008h,028h,008h,038h,009h,03fh,038h,00dh,0f0h,008h,088h,00ah,000h	; 81b8  (.@.(.8.?8......
	defb 008h,002h,008h,002h,008h,000h,008h,018h,000h,018h,00ah,018h,000h,018h,008h,018h	; 81c8  ................
	defb 008h,000h,008h,010h,008h,040h,008h,000h,008h,018h,000h,000h,000h,045h,065h,04fh	; 81d8  .....@.......EeO
	defb 00ah,070h,008h,040h,00dh,000h,068h,000h,03ah,001h,018h,009h,070h,008h,000h,008h	; 81e8  .p.@..h.:...p...
	defb 040h,008h,000h,040h,000h,040h,060h,038h,060h,000h,03ah,070h,040h,00ch,000h,009h	; 81f8  @..@.@`8`.:p@...
	defb 001h,040h,008h,010h,00ah,078h,088h,008h,0f0h,070h,00ah,010h,008h,040h,001h,009h	; 8208  .@...x...p...@..
	defb 000h,00ch,040h,078h,03ah,000h,068h,038h,068h,040h,000h,040h,000h,008h,040h,008h	; 8218  ..@x:.h8h@.@..@.
	defb 000h,008h,078h,009h,018h,001h,03ah,000h,060h,000h,00dh,040h,008h,078h,00ah,000h	; 8228  ..x...:.`..@.x..
	defb 000h,000h,098h,0aah,0b4h,00eh,048h,009h,010h,020h,003h,00fh,009h,038h,00ah,000h	; 8238  ......H.. ...8..
	defb 00ah,001h,008h,000h,00ah,048h,00bh,058h,00bh,000h,00dh,001h,008h,001h,00bh,048h	; 8248  .....H.X.......H
	defb 00fh,008h,000h,009h,000h,008h,003h,00ch,000h,00fh,009h,000h,008h,020h,008h,000h	; 8258  ............. ..
	defb 088h,008h,050h,009h,0a8h,000h,010h,00ch,0f0h,000h,000h,000h,071h,091h,041h,0b0h	; 8268  ..P.........q.A.
	defb 0c4h,0d3h,0b1h,00ah,040h,0a1h,088h,008h,0f0h,0b1h,008h,010h,009h,0a1h,000h,009h	; 8278  ....@...........
	defb 0b1h,00bh,0a1h,008h,039h,0b1h,040h,009h,030h,0a1h,00ah,0b1h,000h,039h,000h,0a1h	; 8288  ....9.@.0....9..
	defb 000h,008h,000h,0b1h,00bh,0a1h,000h,008h,000h,0b1h,008h,039h,008h,0a1h,000h,0a8h	; 8298  ...........9....
	defb 000h,0b1h,00bh,0a1h,00ah,0b1h,018h,00ah,0a0h,0e8h,009h,018h,0b0h,0d4h,0a0h,0c4h	; 82a8  ................
	defb 000h,000h,000h,021h,019h,0c9h,0b7h,0b1h,0d0h,0c0h,0a8h,00dh,028h,0f0h,0d0h,0c0h	; 82b8  ...!........(...
	defb 088h,00fh,0d0h,0c0h,003h,070h,003h,0d0h,0c0h,000h,038h,0a8h,038h,0a8h,038h,0a8h	; 82c8  .....p....8.8.8.
	defb 038h,000h,0d0h,0c0h,068h,00ah,000h,00ah,060h,0d0h,0c0h,000h,0a8h,038h,0a8h,038h	; 82d8  8...h...`....8.8
	defb 0a8h,038h,0a8h,000h,0d0h,0c0h,001h,038h,000h,008h,000h,038h,001h,0d0h,0c0h,00ah	; 82e8  .8.....8...8....
	defb 000h,0a8h,000h,00ah,0d0h,0c0h,009h,028h,002h,028h,009h,0d0h,0c0h,0a7h,0a1h,0c5h	; 82f8  .......(.(......
	defb 046h,08bh,01ah,03ah,0cch,00ah,0e0h,00ah,060h,00ah,03ah,090h,03ah,090h,000h,008h	; 8308  F..:....`.:.:...
	defb 088h,008h,040h,008h,090h,008h,040h,008h,090h,001h,009h,000h,096h,000h,0f0h,009h	; 8318  ..@...@.........
	defb 0e1h,040h,000h,00eh,091h,008h,060h,008h,01ah,00bh,090h,008h,000h,008h,040h,038h	; 8328  .@....`.......@8
	defb 040h,008h,03ah,090h,010h,009h,018h,040h,018h,009h,040h,008h,090h,00ah,040h,038h	; 8338  @.:....@..@...@8
	defb 040h,008h,03ah,090h,008h,060h,008h,01ah,009h,040h,008h,090h,040h,000h,009h,060h	; 8348  @.:..`...@..@..`
	defb 009h,000h,000h,000h,024h,0a2h,039h,010h,00fh,008h,010h,009h,001h,008h,000h,008h	; 8358  ....$.9.........
	defb 001h,00eh,038h,00bh,0f0h,00ah,000h,008h,000h,008h,038h,00ch,088h,038h,008h,000h	; 8368  ..8.......8..8..
	defb 050h,000h,048h,00ah,007h,000h,00ah,000h,041h,000h,040h,00dh,038h,009h,000h,040h	; 8378  P.H.....A.@.8..@
	defb 00dh,000h,009h,001h,038h,000h,038h,00ah,038h,009h,000h,00ch,010h,00fh,008h,010h	; 8388  ....8.8.8.......
	defb 0c5h,088h,049h,0a1h,076h,04ch,040h,000h,091h,010h,00bh,038h,009h,000h,091h,009h	; 8398  ..I.vL@....8....
	defb 038h,040h,001h,088h,009h,0e8h,090h,008h,040h,000h,039h,040h,000h,008h,000h,091h	; 83a8  8@......@.9@....
	defb 008h,001h,008h,038h,00ah,000h,091h,040h,000h,009h,002h,008h,040h,091h,000h,040h	; 83b8  ...8...@....@..@
	defb 00bh,010h,060h,000h,091h,001h,008h,0f0h,008h,001h,009h,0e9h,00dh,010h,068h,000h	; 83c8  ..`...........h.
	defb 091h,001h,008h,000h,018h,001h,009h,0e8h,090h,009h,038h,000h,00ah,040h,000h,091h	; 83d8  ..........8..@..
	defb 00dh,040h,000h,000h,000h,091h,071h,037h,00fh,009h,030h,008h,001h,008h,040h,001h	; 83e8  .@....q7..0...@.
	defb 0f0h,008h,088h,009h,007h,001h,008h,001h,00bh,028h,009h,040h,008h,001h,00dh,000h	; 83f8  .........(.@....
	defb 009h,001h,040h,001h,00ah,000h,00dh,000h,03ah,000h,028h,002h,038h,00ch,000h,00fh	; 8408  ..@.....:.(.8...
	defb 009h,040h,00ah,000h,009h,022h,008h,000h,008h,040h,008h,000h,00dh,000h,040h,000h	; 8418  .@..."...@....@.
	defb 000h,000h,050h,080h,0b9h,020h,008h,038h,008h,003h,009h,018h,00eh,038h,009h,018h	; 8428  ..P.. .8.....8..
	defb 008h,002h,00bh,000h,008h,018h,00ah,000h,008h,080h,009h,000h,008h,002h,008h,000h	; 8438  ................
	defb 00ah,001h,009h,088h,009h,000h,0a8h,00fh,002h,009h,000h,038h,001h,00ch,010h,00ch	; 8448  ...........8....
	defb 0f0h,00ah,000h,00ch,010h,001h,038h,020h,003h,008h,001h,00fh,008h,041h,000h,000h	; 8458  ......8 .....A..
	defb 000h,01ah,09ah,049h,010h,000h,008h,018h,008h,000h,008h,018h,008h,000h,010h,008h	; 8468  ...I............
	defb 040h,00ah,040h,00ah,040h,009h,000h,068h,048h,040h,000h,040h,030h,060h,000h,00dh	; 8478  @.@.@..hH@.@0`..
	defb 010h,00fh,00fh,0e1h,000h,090h,0e0h,090h,0e0h,090h,000h,0e1h,009h,000h,040h,008h	; 8488  ..............@.
	defb 040h,008h,040h,000h,009h,03bh,030h,050h,048h,03bh,009h,000h,00ch,000h,00bh,000h	; 8498  @.@..;0PH;......
	defb 008h,028h,008h,028h,008h,000h,00ah,088h,000h,00ch,000h,0f0h,008h,000h,000h,000h	; 84a8  .(.(............
	defb 097h,070h,0bah,010h,009h,040h,00ah,040h,009h,010h,00fh,00ch,002h,038h,002h,00bh	; 84b8  .p...@.@.....8..
	defb 002h,00ah,000h,008h,040h,008h,038h,040h,001h,008h,018h,008h,000h,00bh,038h,040h	; 84c8  ....@.8@......8@
	defb 000h,040h,009h,038h,00ah,000h,008h,038h,040h,003h,078h,000h,0f0h,000h,010h,00fh	; 84d8  .@.8...8@.x.....
	defb 008h,006h,038h,00ah,038h,008h,038h,00ah,088h,00ah,045h,00bh,010h,000h,000h,000h	; 84e8  ..8.8.8...E.....
	defb 063h,033h,038h,010h,00dh,000h,008h,0a8h,000h,00fh,008h,000h,0a8h,008h,018h,006h	; 84f8  c38.............
	defb 00ch,0f0h,009h,088h,008h,000h,00ah,018h,000h,038h,008h,038h,008h,038h,000h,058h	; 8508  .........8.8.8.X
	defb 00ah,000h,008h,038h,040h,038h,008h,000h,00bh,000h,03ch,000h,00bh,000h,018h,00fh	; 8518  ...8@8....<.....
	defb 040h,005h,00bh,000h,00ah,048h,00ch,000h,040h,00fh,010h,000h,000h,000h,024h,084h	; 8528  @....H..@.....$.
	defb 030h,00ch,000h,00ch,0a8h,008h,028h,009h,000h,009h,028h,008h,0a8h,003h,01ah,003h	; 8538  0.....(...(.....
	defb 00fh,00ah,0a8h,008h,088h,009h,000h,009h,0f0h,008h,040h,039h,002h,0a8h,002h,039h	; 8548  ..........@9...9
	defb 00ah,000h,00ah,000h,00dh,000h,00ah,000h,00dh,000h,03ah,000h,00fh,00fh,00eh,010h	; 8558  ..........:.....
	defb 008h,000h,000h,000h,098h,055h,0b0h,00ah,004h,00fh,00fh,009h,03ah,00eh,030h,008h	; 8568  .....U......:.0.
	defb 048h,008h,030h,009h,0a8h,00ah,000h,00ah,000h,00ah,010h,009h,058h,008h,0f0h,008h	; 8578  H.0.........X...
	defb 050h,009h,010h,00ah,000h,00ah,000h,00ah,040h,009h,048h,008h,030h,008h,048h,00eh	; 8588  P.......@.H.0.H.
	defb 03ah,00fh,00bh,088h,00ch,004h,00ah,000h,000h,000h,001h,098h,0beh,008h,088h,000h	; 8598  :...............
	defb 00ah,000h,00bh,040h,008h,038h,008h,000h,008h,000h,008h,001h,00ah,000h,00ch,000h	; 85a8  ...@.8..........
	defb 00fh,000h,008h,000h,038h,008h,000h,008h,000h,008h,010h,00fh,00bh,001h,009h,000h	; 85b8  ....8...........
	defb 008h,030h,00fh,009h,000h,038h,002h,008h,038h,009h,000h,00ah,038h,00ch,010h,000h	; 85c8  .0...8..8...8...
	defb 00bh,001h,038h,000h,0f0h,008h,000h,010h,00fh,008h,050h,000h,000h,000h,080h,01ah	; 85d8  ..8.......P.....
	defb 0bch,040h,009h,002h,040h,00ah,050h,00bh,018h,000h,048h,00ah,0f0h,009h,038h,008h	; 85e8  .@..@.P...H...8.
	defb 010h,000h,00eh,038h,009h,000h,00bh,000h,008h,000h,00ah,038h,00bh,004h,03ah,004h	; 85f8  ...8.......8..:.
	defb 008h,010h,009h,038h,00bh,040h,000h,00bh,000h,018h,00bh,088h,00ah,018h,000h,03ah	; 8608  ...8.@.........:
	defb 001h,008h,038h,008h,038h,008h,000h,00bh,040h,00ch,002h,009h,028h,000h,000h,000h	; 8618  ..8.8...@...(...
	defb 054h,0a0h,0a8h,018h,00fh,008h,0a8h,008h,038h,000h,078h,006h,00fh,00dh,048h,008h	; 8628  T.......8.x...H.
	defb 030h,00fh,00eh,010h,008h,030h,009h,088h,009h,048h,00fh,00fh,008h,048h,008h,030h	; 8638  0....0...H...H.0
	defb 00fh,00fh,002h,078h,002h,038h,000h,009h,0f0h,00fh,009h,044h,000h,000h,040h,0a9h	; 8648  ...x.8.....D..@.
	defb 042h,00bh,088h,00eh,002h,068h,002h,03ah,020h,001h,038h,008h,038h,001h,00bh,0a8h	; 8658  B....h.: .8.8...
	defb 038h,0a8h,038h,0a8h,038h,008h,000h,008h,000h,0d4h,0b0h,020h,0a8h,000h,0a8h,003h	; 8668  8.8.8...... ....
	defb 009h,0d5h,0a8h,008h,038h,020h,008h,095h,009h,038h,020h,0a8h,090h,0d4h,020h,038h	; 8678  ....8 ...8 ... 8
	defb 001h,091h,0a0h,091h,0e0h,090h,009h,090h,0d2h,0a0h,090h,020h,038h,0f0h,0d2h,0a0h	; 8688  ........... 8...
	defb 093h,040h,009h,000h,000h,000h,009h,058h,056h,008h,010h,00ah,038h,00eh,038h,040h	; 8698  .@.....XV...8.8@
	defb 000h,038h,000h,040h,038h,00ah,038h,040h,000h,040h,008h,040h,000h,040h,038h,009h	; 86a8  .8.@8.8@.@.@.@8.
	defb 040h,000h,040h,038h,008h,038h,040h,000h,040h,008h,038h,001h,018h,040h,000h,040h	; 86b8  @.@8.8@.@.8..@.@
	defb 018h,001h,038h,060h,009h,000h,008h,000h,008h,000h,009h,068h,008h,000h,042h,000h	; 86c8  ..8`.......h..B.
	defb 042h,000h,009h,001h,008h,002h,008h,001h,00bh,000h,008h,0f0h,008h,000h,00ah,088h	; 86d8  B...............
	defb 008h,038h,008h,000h,008h,000h,008h,038h,00ah,048h,00ah,038h,00ah,010h,008h,000h	; 86e8  .8.....8.H.8....
	defb 000h,000h,05ah,058h,046h,0a8h,008h,030h,038h,010h,038h,010h,038h,048h,008h,040h	; 86f8  ..ZXF..08.8.8H.@
	defb 00ch,040h,00ch,050h,009h,000h,008h,0a8h,008h,000h,009h,050h,038h,009h,000h,008h	; 8708  .@.P.......P8...
	defb 000h,008h,000h,009h,038h,00ch,000h,00eh,038h,00ch,038h,00bh,038h,048h,00ah,030h	; 8718  ....8...8.8.8H.0
	defb 038h,009h,03bh,00ah,03bh,009h,038h,008h,018h,0f0h,018h,008h,038h,009h,090h,0e0h	; 8728  8.;.;.8.....8...
	defb 096h,0e0h,090h,009h,038h,009h,088h,009h,038h,008h,040h,000h,000h,000h,001h,0a0h	; 8738  ....8...8.@.....
	defb 04bh,008h,0a8h,000h,00eh,0f0h,088h,008h,000h,008h,006h,008h,020h,008h,0a8h,008h	; 8748  K........... ...
	defb 028h,009h,0a8h,020h,0a8h,007h,001h,00bh,018h,00eh,000h,038h,0a8h,000h,0a8h,038h	; 8758  (.. .......8...8
	defb 002h,060h,000h,00ah,028h,00ah,000h,008h,0a8h,008h,091h,0b0h,090h,0b0h,092h,0d1h	; 8768  .`..(...........
	defb 0e0h,090h,008h,0b0h,000h,0b0h,008h,0a8h,000h,0a0h,000h,008h,090h,0a8h,0b0h,000h	; 8778  ................
	defb 0b0h,000h,008h,000h,0a0h,000h,008h,091h,0d5h,0a0h,000h,0a8h,000h,000h,000h,05ah	; 8788  ...............Z
	defb 000h,0c1h,0f0h,00fh,009h,038h,003h,008h,003h,008h,040h,000h,0d0h,0a5h,000h,009h	; 8798  .....8....@.....
	defb 0e0h,0d0h,00ch,0c0h,000h,009h,000h,0d0h,008h,038h,030h,058h,008h,0c0h,00ah,000h	; 87a8  .........80X....
	defb 0d0h,00ah,038h,008h,0c0h,000h,088h,008h,000h,0d0h,009h,010h,000h,008h,0c0h,000h	; 87b8  ..8.............
	defb 00ah,0d0h,009h,018h,009h,0c0h,000h,009h,0a8h,0b5h,0c0h,000h,008h,038h,003h,020h	; 87c8  .............8. 
	defb 003h,00fh,00bh,044h,000h,000h,099h,09ah,049h,040h,008h,096h,008h,0a8h,008h,028h	; 87d8  ...D....I@.....(
	defb 0eah,008h,0eah,028h,008h,090h,0e0h,092h,0e0h,092h,0e0h,091h,0e0h,092h,0e0h,092h	; 87e8  ...(............
	defb 0e0h,091h,0e0h,091h,008h,038h,008h,091h,0e0h,091h,008h,0e9h,038h,0a8h,038h,0e9h	; 87f8  .....8......8.8.
	defb 008h,091h,0e0h,091h,008h,038h,008h,091h,0e0h,091h,0e0h,092h,0e0h,092h,0e0h,091h	; 8808  .....8..........
	defb 0e0h,092h,0e0h,092h,0e0h,090h,008h,028h,0eah,008h,0eah,088h,008h,040h,008h,096h	; 8818  .......(.....@..
	defb 0f0h,0a8h,000h,000h,000h,099h,0aah,0cah,0a8h,018h,0b2h,0d0h,091h,0a0h,018h,042h	; 8828  ...............B
	defb 092h,0d0h,092h,041h,018h,0e2h,090h,0b1h,0e2h,018h,0d0h,091h,0e1h,090h,0e2h,090h	; 8838  ...A............
	defb 0d1h,0a1h,090h,0e2h,090h,0d0h,0a1h,0d0h,0a0h,0c0h,090h,0e2h,090h,0d0h,0b0h,0d0h	; 8848  ................
	defb 0b0h,0c1h,090h,0e2h,090h,0b0h,0c0h,0d0h,0b1h,0c0h,0e1h,090h,0e2h,0d0h,0a0h,018h	; 8858  ................
	defb 0e2h,092h,0e2h,090h,041h,091h,0d0h,0a1h,091h,088h,008h,040h,018h,0b3h,0c0h,091h	; 8868  ....A......@....
	defb 008h,0f0h,082h,045h,000h,067h,04ah,039h,008h,038h,00eh,038h,008h,040h,03ah,00ah	; 8878  ...E.gJ9.8.8.@:.
	defb 03ah,040h,008h,038h,00eh,038h,008h,001h,040h,001h,068h,004h,094h,0e0h,094h,001h	; 8888  :@.8.8..@.h.....
	defb 040h,001h,060h,001h,009h,000h,040h,00eh,038h,008h,040h,00dh,088h,00fh,009h,000h	; 8898  @.`...@.8.@.....
	defb 018h,00dh,000h,009h,001h,00ah,040h,008h,010h,000h,0f0h,008h,010h,000h,040h,008h	; 88a8  ......@.......@.
	defb 010h,000h,000h,000h,051h,058h,0b3h,010h,009h,038h,00bh,020h,00ch,038h,008h,020h	; 88b8  ....QX...8. .8. 
	defb 00eh,040h,004h,078h,001h,00ah,000h,019h,000h,00eh,000h,00dh,010h,008h,088h,008h	; 88c8  .@.x............
	defb 068h,00bh,0f8h,00ch,000h,00fh,009h,000h,019h,000h,00dh,040h,004h,070h,001h,00ah	; 88d8  h..........@.p..
	defb 038h,008h,020h,00ch,010h,009h,038h,00bh,020h,009h,000h,000h,000h,0aah,003h,05dh	; 88e8  8. ...8. ......]
	defb 00ch,078h,00dh,000h,068h,000h,020h,000h,038h,000h,068h,000h,009h,020h,040h,018h	; 88f8  .x..h. .8.h.. @.
	defb 008h,010h,009h,040h,020h,008h,0f0h,000h,008h,040h,008h,000h,008h,040h,018h,000h	; 8908  ...@ ....@...@..
	defb 009h,030h,009h,038h,008h,038h,009h,020h,008h,068h,000h,010h,000h,008h,040h,008h	; 8918  .0.8.8. .h....@.
	defb 000h,010h,000h,060h,008h,020h,009h,038h,008h,038h,009h,020h,009h,000h,018h,040h	; 8928  ...`. .8.8. ...@
	defb 008h,000h,008h,040h,008h,000h,009h,030h,040h,009h,010h,008h,018h,040h,020h,009h	; 8938  ...@...0@....@ .
	defb 000h,068h,020h,000h,020h,000h,020h,068h,000h,00dh,070h,00bh,088h,000h,000h,000h	; 8948  .h . . h..p.....
	defb 000h,010h,031h,088h,0f0h,00fh,008h,007h,000h,00eh,018h,00eh,007h,000h,00ah,018h	; 8958  ..1.............
	defb 008h,020h,008h,018h,00ah,007h,000h,00bh,058h,008h,058h,008h,058h,008h,058h,00bh	; 8968  . ......X.X.X.X.
	defb 007h,000h,009h,020h,009h,028h,009h,020h,009h,007h,000h,009h,010h,008h,020h,009h	; 8978  ... .(. ...... .
	defb 028h,009h,020h,009h,000h,000h,000h,073h,077h,0a4h,020h,00fh,008h,020h,00fh,00bh	; 8988  (. ....sw. .. ..
	defb 028h,00eh,018h,00bh,020h,00fh,00bh,058h,00fh,008h,058h,010h,058h,018h,00fh,058h	; 8998  (... ..X..X.X..X
	defb 00fh,088h,00ah,0f0h,00bh,028h,00eh,018h,00fh,00bh,020h,00fh,008h,020h,000h,000h	; 89a8  .....(.... .. ..
	defb 000h,0a5h,065h,048h,00bh,058h,008h,058h,00ch,007h,000h,008h,018h,000h,009h,020h	; 89b8  ..eH.X.X....... 
	defb 008h,020h,009h,000h,009h,000h,008h,004h,008h,000h,009h,000h,028h,000h,00ah,000h	; 89c8  . ..........(...
	defb 008h,000h,009h,000h,008h,000h,010h,008h,0f0h,008h,018h,000h,088h,008h,000h,028h	; 89d8  ...............(
	defb 000h,00ah,000h,008h,000h,00bh,004h,008h,000h,009h,000h,008h,020h,008h,020h,008h	; 89e8  ............ . .
	defb 020h,008h,000h,008h,018h,007h,000h,00ch,058h,008h,058h,00bh,000h,000h,000h,021h	; 89f8   .......X.X....!
	defb 081h,03ah,00fh,00bh,000h,088h,000h,020h,000h,020h,000h,0f0h,000h,00dh,010h,00dh	; 8a08  .:..... . ......
	defb 000h,028h,000h,020h,000h,020h,000h,028h,000h,00fh,00ch,000h,020h,000h,008h,000h	; 8a18  .(. . .(.... ...
	defb 008h,000h,018h,000h,00fh,00ch,000h,018h,000h,058h,000h,058h,000h,018h,000h,00fh	; 8a28  .........X.X....
	defb 00ch,000h,008h,000h,058h,000h,058h,000h,008h,000h,00fh,00bh,000h,000h,000h,01ah	; 8a38  ....X.X.........
	defb 09ah,0b0h,018h,00fh,00ah,020h,002h,008h,002h,008h,088h,00ah,058h,00fh,020h,002h	; 8a48  ..... ......X. .
	defb 008h,002h,008h,028h,00ah,058h,00eh,018h,010h,002h,008h,002h,020h,00bh,058h,00fh	; 8a58  ...(.X...... .X.
	defb 020h,002h,008h,002h,008h,028h,00ah,058h,00fh,020h,002h,008h,002h,008h,0f0h,018h	; 8a68   ....(.X. ......
	defb 00fh,009h,000h,000h,000h,04ah,06ah,03ch,00ah,028h,00ah,028h,00fh,010h,00dh,000h	; 8a78  .....Jj<.(.(....
	defb 008h,000h,008h,000h,008h,000h,008h,000h,00ah,018h,009h,018h,009h,018h,00fh,00ch	; 8a88  ................
	defb 000h,008h,000h,008h,000h,058h,000h,008h,000h,008h,000h,009h,020h,009h,020h,009h	; 8a98  .....X...... . .
	defb 020h,009h,0d7h,0d2h,008h,020h,008h,058h,008h,058h,008h,058h,008h,020h,00fh,00fh	; 8aa8   .... .X.X.X. ..
	defb 088h,008h,0f0h,00bh,000h,000h,000h,03ah,07ah,03eh,058h,00fh,008h,058h,009h,020h	; 8ab8  .......:z>X..X. 
	defb 00ch,020h,00bh,0b0h,0c5h,00bh,0b0h,009h,018h,009h,0a0h,00bh,0b0h,008h,000h,008h	; 8ac8  . ..............
	defb 000h,008h,0a0h,00ah,020h,0b0h,028h,008h,010h,008h,028h,0a0h,020h,00ah,0b0h,008h	; 8ad8  .... .(...(. ...
	defb 000h,008h,000h,008h,0a0h,00bh,0b0h,018h,00ah,018h,0a0h,00bh,0d5h,0a0h,00eh,020h	; 8ae8  ............... 
	defb 00ch,058h,009h,088h,00ah,0f0h,009h,058h,000h,000h,000h,04ah,06ah,027h,00ch,010h	; 8af8  .X.....X...Jj'..
	defb 00eh,028h,009h,020h,009h,028h,00dh,000h,020h,000h,00bh,020h,000h,059h,000h,020h	; 8b08  .(. .(.. .. .Y. 
	defb 000h,059h,000h,020h,097h,097h,095h,00fh,00fh,018h,00fh,00fh,009h,018h,00ch,018h	; 8b18  .Y. ............
	defb 00dh,088h,008h,0f0h,00bh,000h,000h,000h,07ah,03ah,030h,00fh,00bh,018h,009h,000h	; 8b28  ........z:0.....
	defb 010h,000h,009h,018h,00ah,028h,008h,002h,008h,028h,009h,0d7h,0d2h,00ch,018h,00ch	; 8b38  .....(...(......
	defb 000h,020h,000h,020h,000h,020h,000h,020h,000h,020h,000h,00fh,00ah,0c7h,0c2h,00fh	; 8b48  . . . . . ......
	defb 00eh,058h,00ah,058h,00bh,058h,0f0h,009h,058h,088h,00ah,000h,000h,000h,036h,046h	; 8b58  .X.X.X..X.....6F
	defb 0aeh,023h,010h,000h,00dh,003h,00fh,008h,058h,00ah,018h,008h,028h,00bh,058h,009h	; 8b68  .#......X...(.X.
	defb 088h,00bh,028h,008h,002h,008h,0f0h,00fh,008h,000h,00ah,000h,00eh,002h,00bh,018h	; 8b78  ..(.............
	defb 00bh,058h,00fh,009h,002h,00dh,018h,00ah,000h,008h,058h,00eh,000h,020h,008h	; 8b88  .X........X.. .

; ----------------------------------------------------------------------
; DATOS graficos_patrones: Los patrones de los 256 caracteres (0x6CB8: 2048
;   bytes; medido con tools/egg_formatos.py)
;   0x8b97..0x9090  (1273 bytes)
DATA_graficos_patrones:
	defb 0f8h,0a0h,0a7h,000h,0a0h,000h,01ch,03ch,0a3h,01ch,03eh,000h,03eh,067h,007h,01ch	; 8b97  .......<..>.>g..
	defb 030h,070h,07fh,000h,0c0h,0a2h,0dfh,0c0h,0a2h,0dfh,0a1h,004h,0ffh,0ffh,000h,0a4h	; 8ba7  0p..............
	defb 0eeh,0a3h,0eeh,000h,0ffh,0ffh,000h,007h,01fh,038h,076h,066h,0dah,0dch,0c0h,0c0h	; 8bb7  .........8vf....
	defb 0f0h,038h,0dch,0cch,0b6h,076h,006h,0deh,0deh,0c0h,0deh,0deh,0c0h,0ffh,000h,0f6h	; 8bc7  .8...v..........
	defb 0f6h,006h,0f6h,0f6h,006h,0feh,000h,083h,0cfh,0f8h,0f0h,0a3h,0e0h,0a1h,00ch,0a5h	; 8bd7  ................
	defb 0e0h,0ffh,000h,0a1h,00eh,000h,01fh,020h,041h,043h,047h,04fh,043h,0a1h,010h,0a4h	; 8be7  ....... ACGOC...
	defb 043h,020h,01fh,000h,0a1h,012h,000h,01fh,020h,0a4h,043h,0a1h,014h,043h,04fh,047h	; 8bf7  C ...... .C..COG
	defb 043h,041h,020h,01fh,000h,0a1h,016h,000h,01fh,020h,0a2h,040h,05fh,05fh,000h,0f8h	; 8c07  CA ...... .@__..
	defb 004h,002h,042h,062h,0f2h,0fah,05fh,05fh,0a2h,040h,020h,01fh,000h,0fah,0f2h,062h	; 8c17  ..Bb..__.@ ....b
	defb 042h,002h,004h,0f8h,000h,0a1h,019h,0a1h,018h,0a1h,01bh,0a1h,01ah,0a0h,000h,000h	; 8c27  B...............
	defb 008h,03eh,01ch,01ch,022h,000h,000h,0a0h,021h,000h,0a2h,0ffh,0a3h,03ch,0a2h,000h	; 8c37  .>.."...!....<..
	defb 007h,00fh,01fh,01eh,01ch,0a2h,000h,0a2h,0ffh,000h,000h,0a1h,024h,0a7h,01ch,0a1h	; 8c47  ............$...
	defb 027h,01eh,01fh,00fh,007h,0a3h,000h,000h,0a2h,0ffh,0a3h,000h,0a1h,029h,000h,000h	; 8c57  '............)..
	defb 01ch,03eh,0a3h,07fh,000h,000h,070h,0f8h,0a3h,0fch,03fh,01fh,00fh,007h,003h,001h	; 8c67  .>....p...?.....
	defb 000h,000h,0f8h,0f0h,0e0h,0c0h,080h,0a2h,000h,03eh,063h,063h,0a2h,073h,03eh,000h	; 8c77  .........>cc.s>.
	defb 0a0h,002h,0a0h,003h,03eh,067h,007h,01eh,007h,067h,03eh,000h,00eh,01eh,02eh,04eh	; 8c87  ....>g...g>....N
	defb 04eh,07fh,00eh,000h,07fh,060h,060h,07eh,007h,007h,07eh,000h,01eh,030h,070h,07eh	; 8c97  N....``~..~..0p~
	defb 073h,073h,03eh,000h,07fh,043h,006h,00ch,0a2h,01ch,000h,03eh,073h,073h,03eh,073h	; 8ca7  ss>..C.....>ss>s
	defb 073h,03eh,000h,03eh,073h,073h,03fh,003h,006h,03ch,000h,018h,03ch,03ch,018h,000h	; 8cb7  s>.>ss?..<..<<..
	defb 018h,018h,000h,0a4h,000h,018h,018h,000h,07fh,0a5h,01ch,000h,03eh,0a4h,073h,03eh	; 8cc7  ............>.s>
	defb 000h,0a5h,073h,03eh,000h,07eh,0a2h,073h,07eh,070h,070h,000h,03ch,042h,09dh,0b1h	; 8cd7  ..s>.~.s~pp.<B..
	defb 0b1h,09dh,042h,03ch,01ch,032h,073h,073h,07fh,073h,073h,000h,07eh,073h,073h,07eh	; 8ce7  ..B<.2ss.ss.~ss~
	defb 073h,073h,07eh,000h,03eh,073h,073h,070h,073h,073h,03eh,000h,07ch,072h,0a2h,073h	; 8cf7  ss~.>sspss>.|r.s
	defb 072h,07ch,000h,07fh,070h,070h,07ch,070h,070h,07fh,000h,07fh,070h,070h,07ch,0a2h	; 8d07  r|..pp|pp...pp|.
	defb 070h,000h,03eh,073h,070h,077h,073h,073h,03eh,000h,0a2h,073h,07fh,0a2h,073h,000h	; 8d17  p.>spwss>..s..s.
	defb 03eh,0a4h,01ch,03eh,000h,01fh,0a2h,00eh,06eh,06eh,03ch,000h,073h,076h,07ch,078h	; 8d27  >..>....nn<.sv|x
	defb 07ch,076h,073h,000h,0a4h,070h,071h,07fh,000h,063h,077h,07fh,06bh,0a2h,063h,000h	; 8d37  |vs..pq..cw.k.c.
	defb 073h,07bh,07fh,077h,0a2h,073h,000h,0a0h,03dh,0a0h,03fh,03eh,0a2h,073h,07fh,072h	; 8d47  s{.w.s..=.?>.s.r
	defb 03dh,000h,07eh,0a2h,073h,07eh,076h,073h,000h,03eh,073h,070h,03eh,007h,067h,03eh	; 8d57  =.~.s~vs.>sp>.g>
	defb 000h,0a0h,03ch,0a0h,03eh,0a4h,073h,03eh,01ch,000h,063h,06bh,06bh,07fh,07fh,036h	; 8d67  ..<.>.s>..ckk..6
	defb 036h,000h,073h,073h,03eh,01ch,03eh,073h,073h,000h,0a2h,073h,03eh,0a2h,01ch,000h	; 8d77  6.ss>.>ss..s>...
	defb 07fh,047h,00eh,01ch,038h,071h,07fh,000h,0a2h,000h,0ffh,0ffh,0a2h,000h,000h,020h	; 8d87  .G..8q......... 
	defb 050h,000h,004h,00ah,000h,000h,028h,06ch,07ch,07ch,038h,0d6h,07ch,038h,036h,0a2h	; 8d97  P.....(l||8.|86.
	defb 07fh,03eh,01ch,008h,000h,0c0h,0f0h,0fch,0ffh,0ffh,0fch,0f0h,0c0h,0a2h,000h,001h	; 8da7  .>..............
	defb 003h,007h,00fh,003h,0a1h,060h,0a4h,003h,0a2h,000h,0a1h,062h,0a2h,000h,0a4h,003h	; 8db7  .....`.....b....
	defb 0a1h,064h,003h,00fh,007h,003h,001h,0a2h,000h,0a1h,066h,0a5h,000h,01fh,01fh,0a3h	; 8dc7  .d........f.....
	defb 000h,040h,060h,0f0h,0f8h,01fh,01fh,0a5h,000h,0f8h,0f0h,060h,040h,0a3h,000h,0a1h	; 8dd7  .@`........`@...
	defb 069h,0a1h,068h,0a1h,06bh,0a1h,06ah,000h,0a2h,0efh,000h,0a2h,07dh,000h,0a2h,07dh	; 8de7  i.h.k.j.....}..}
	defb 000h,0a2h,0efh,088h,0aah,0a5h,0ffh,0a7h,0ffh,000h,080h,0a5h,0c0h,0a1h,074h,0a4h	; 8df7  ..............t.
	defb 0c0h,080h,000h,000h,0a1h,076h,03fh,07fh,0e0h,0c0h,0c1h,0c3h,0c7h,0cfh,0a1h,078h	; 8e07  .....v?........x
	defb 0c7h,0c3h,0c1h,0c0h,0e0h,07fh,03fh,000h,0a1h,07ah,0a0h,078h,0a1h,078h,0a0h,07ah	; 8e17  ......?..z.x.x.z
	defb 0a1h,07ah,0a3h,000h,001h,019h,031h,031h,036h,068h,078h,0feh,0e7h,0cfh,0cfh,0e7h	; 8e27  .z....116hx.....
	defb 0a2h,070h,038h,03fh,03fh,01fh,007h,0eeh,0f0h,0fch,0a3h,0f8h,0f0h,0a1h,081h,0a1h	; 8e37  .p8??...........
	defb 080h,0a1h,083h,0a1h,082h,06ch,016h,01eh,07fh,0c9h,0beh,0beh,0c9h,0a1h,080h,05dh	; 8e47  .....l.........]
	defb 063h,0a2h,07fh,03fh,03fh,01fh,08eh,00eh,00eh,01ch,0fch,0fch,0f8h,0e0h,0a0h,080h	; 8e57  c..??...........
	defb 0a1h,088h,0a1h,08bh,0a1h,08ah,001h,003h,00bh,01bh,01dh,02dh,036h,03bh,0f8h,0feh	; 8e67  ...........-6;..
	defb 0e7h,0c3h,0c7h,0c3h,0e7h,0feh,01ch,027h,039h,00fh,033h,03dh,07bh,0f3h,0a3h,0f8h	; 8e77  .......'9.3={...
	defb 0f0h,0e0h,0f0h,0f8h,0a1h,091h,0a1h,090h,0a1h,093h,0a1h,092h,01fh,07fh,0f3h,0e1h	; 8e87  ................
	defb 0e3h,0e1h,0f3h,06fh,0a1h,098h,0b0h,07fh,0bfh,07fh,03fh,00ch,03eh,07eh,0a1h,09ah	; 8e97  ...o......?.>~..
	defb 00fh,038h,067h,05fh,0b8h,067h,0dfh,0bfh,0a1h,09ch,070h,0cfh,03fh,060h,01fh,00fh	; 8ea7  .8g_.g....p.?`..
	defb 077h,0f9h,0a1h,09eh,006h,003h,00fh,007h,01fh,00fh,007h,01fh,0fch,0feh,0ffh,0efh	; 8eb7  w...............
	defb 0f1h,0ffh,0bfh,0c0h,08fh,08fh,0dfh,0ffh,0ffh,07eh,03dh,001h,0feh,0fch,0fch,0f8h	; 8ec7  .........~=.....
	defb 0f0h,0ech,0fch,0f4h,0a1h,0a1h,0a1h,0a0h,0a1h,0a3h,0a1h,0a2h,067h,07fh,0ffh,0efh	; 8ed7  ............g...
	defb 0f1h,0ffh,0dfh,0e0h,0a1h,0a8h,0a2h,07fh,03fh,01fh,0cch,0feh,0beh,0a1h,0aah,04fh	; 8ee7  ........?......O
	defb 07fh,07fh,0bfh,0ffh,0ffh,07eh,0feh,0a1h,0ach,0fdh,07dh,07bh,03bh,01fh,0cch,0feh	; 8ef7  .....~....}{;...
	defb 0beh,0a1h,0aeh,0fch,0feh,0e3h,0c7h,0c7h,0e3h,0bfh,0c0h,0e0h,0f0h,0feh,0fch,0f0h	; 8f07  ................
	defb 0ech,0fch,0f4h,0a1h,0b0h,0a1h,0b1h,067h,07fh,0f1h,0e7h,0e7h,0f1h,0dfh,0e0h,0a1h	; 8f17  .......g........
	defb 0b4h,070h,078h,07fh,03fh,01fh,0cch,0feh,0beh,0a1h,0b6h,00fh,03fh,07fh,071h,0e1h	; 8f27  .px.?.......?.q.
	defb 0e1h,0e2h,0fch,0e0h,0f8h,0fch,01ch,00eh,00eh,08eh,07eh,07dh,00fh,02ah,015h,01fh	; 8f37  ..........~}.*..
	defb 00fh,000h,000h,07ch,0e0h,0a8h,050h,0f0h,0e0h,000h,000h,00fh,03fh,07fh,071h,0e1h	; 8f47  ...|..P.....?.q.
	defb 0e5h,0e2h,0fch,0e0h,0f8h,0fch,01ch,00eh,04eh,08eh,07eh,07dh,00fh,02ah,020h,010h	; 8f57  ........N.~}.* .
	defb 015h,01fh,00fh,07ch,0e0h,0a8h,008h,010h,050h,0f0h,0e0h,0a0h,0bch,0a0h,0bdh,0a0h	; 8f67  ...|....P.......
	defb 0bch,0a0h,0bdh,01bh,06ah,02ah,0adh,0d2h,07eh,03eh,02eh,068h,0ach,095h,02bh,0aah	; 8f77  ....j*..~>.h..+.
	defb 0feh,0fch,0f4h,030h,01eh,01eh,00eh,003h,033h,07fh,0ffh,08ch,0f8h,0f8h,070h,0c0h	; 8f87  ...0....3.....p.
	defb 0cch,0feh,0ffh,01bh,06ah,02ah,0adh,0d2h,07eh,020h,02ch,068h,0ach,095h,02bh,0aah	; 8f97  ....j*..~ ,h..+.
	defb 0feh,084h,0b4h,020h,01eh,01eh,00eh,003h,033h,07fh,0ffh,084h,0f8h,0f8h,070h,0c0h	; 8fa7  ... ....3.....p.
	defb 0cch,0feh,0ffh,0a2h,000h,007h,01fh,03ch,073h,06fh,0a1h,0cch,06fh,073h,03ch,01fh	; 8fb7  .......<so..os<.
	defb 007h,0a2h,000h,0a1h,0ceh,027h,0bfh,07fh,0ffh,07fh,0f8h,0f0h,0f1h,0f0h,0fch,0feh	; 8fc7  .....'..........
	defb 0feh,0ffh,0e7h,043h,0f3h,0f1h,0f0h,098h,00fh,00fh,09fh,03eh,07fh,0f3h,043h,0e7h	; 8fd7  ...C.......>..C.
	defb 0feh,0fch,0f0h,07ch,07eh,0a1h,0d1h,0a1h,0d0h,0a1h,0d3h,0a1h,0d2h,097h,003h,003h	; 8fe7  ...|~...........
	defb 023h,027h,0f8h,0f0h,0f1h,0a0h,0d1h,0a0h,0d2h,0a0h,0d3h,0a1h,0d1h,0a1h,0d8h,0a1h	; 8ff7  #'..............
	defb 0d3h,0a1h,0d2h,000h,007h,01fh,03fh,03fh,0a2h,07fh,0a1h,0e0h,0a2h,07fh,03fh,03fh	; 9007  ......??......??
	defb 01fh,007h,000h,0a1h,0e2h,000h,006h,01fh,03eh,03ch,07ah,076h,07dh,000h,060h,078h	; 9017  ........><zv}.`x
	defb 07ch,0bch,0deh,0feh,07eh,07bh,07dh,07bh,03dh,03fh,01fh,007h,000h,0beh,0feh,0feh	; 9027  |...~{}{=?......
	defb 0fch,0fch,0f8h,0e0h,000h,000h,007h,01fh,038h,030h,0a2h,060h,0a1h,0e8h,0a2h,060h	; 9037  ........80.`...`
	defb 030h,038h,01fh,007h,000h,0a1h,0eah,0a0h,078h,0a1h,078h,0a0h,07ah,0a1h,07ah,0a2h	; 9047  08......x.x.z.z.
	defb 0ffh,0c0h,0dfh,0dfh,0d9h,0d9h,0a1h,0f0h,0dfh,0dfh,0d8h,0d3h,0c0h,0a2h,0ffh,0a1h	; 9057  ................
	defb 0f2h,0ffh,0ffh,0c0h,0a2h,0c7h,0c0h,0cfh,0ffh,0ffh,007h,023h,023h,0e3h,003h,0f3h	; 9067  ...........##...
	defb 0a4h,0cfh,0c0h,0ffh,0ffh,0a1h,0f6h,0a0h,074h,0a1h,074h,0a0h,076h,0a1h,076h,0a0h	; 9077  ........t.t.v.v.
	defb 000h,0a0h,000h,0a0h,000h,0a0h,000h,0a0h,0ffh	; 9087  .........

; ----------------------------------------------------------------------
; DATOS sobra_9090: 7 bytes tras el fin de los patrones: el descompresor acaba
;   antes y nadie los lee (sin lecturas en las sondas)
;   0x9090..0x9097  (7 bytes)
DATA_sobra_9090:
	defb 0e3h,0e3h,0c7h,0fdh,003h,007h,00fh	; 9090

; ----------------------------------------------------------------------
; DATOS graficos_colores: Los colores de los 256 caracteres (RLE 0x6D1A: 2048
;   bytes)
;   0x9097..0x9279  (482 bytes)
DATA_graficos_colores:
	defb 0e0h,000h,00dh,0f1h,00dh,051h,01ch,0a6h,0a1h,01fh,071h,071h,002h,075h,000h,071h	; 9097  .....Q....qq.u.q
	defb 002h,075h,073h,079h,072h,078h,07ch,07ch,071h,071h,073h,079h,072h,078h,07ch,07ch	; 90a7  .usyrx||qqsyrx||
	defb 01fh,071h,01fh,071h,01fh,071h,019h,071h,005h,0f1h,005h,091h,005h,071h,000h,0f1h	; 90b7  .q.q.q.q.....q..
	defb 0e1h,001h,0a1h,00ah,0f1h,0e1h,01ah,0f1h,0e1h,004h,0f1h,0e1h,004h,0f1h,0e1h,001h	; 90c7  ................
	defb 0f1h,01dh,081h,01fh,0f1h,01fh,0f1h,019h,0f1h,01dh,051h,01fh,0f1h,01fh,0f1h,01fh	; 90d7  ..........Q.....
	defb 0f1h,01fh,0f1h,01fh,0f1h,01fh,0f1h,009h,0f1h,005h,051h,005h,075h,002h,081h,000h	; 90e7  ..........Q.u...
	defb 031h,005h,081h,005h,0b1h,01fh,075h,01fh,075h,01fh,075h,017h,075h,00dh,06eh,031h	; 90f7  1.....u.u.u.u.n1
	defb 021h,031h,021h,031h,021h,031h,021h,031h,021h,031h,021h,031h,021h,031h,021h,0efh	; 9107  !1!1!1!1!1!1!1!.
	defb 0efh,0e1h,002h,0ech,0ffh,0ffh,0f1h,002h,0fch,002h,0ech,0eeh,0eeh,0e1h,002h,0fch	; 9117  ................
	defb 0feh,0feh,0f1h,000h,0b1h,002h,0b6h,000h,0b1h,007h,0bdh,000h,0b1h,002h,0b6h,003h	; 9127  ................
	defb 0b1h,002h,0b6h,000h,0b1h,007h,0bdh,000h,0b1h,002h,0b6h,000h,0b1h,005h,021h,000h	; 9137  ..............!.
	defb 091h,021h,001h,02fh,008h,021h,0b1h,0b1h,000h,021h,000h,091h,021h,001h,02fh,008h	; 9147  .!./.!...!..!./.
	defb 021h,0b1h,0b1h,008h,021h,000h,091h,021h,001h,02fh,008h,021h,0b1h,0b1h,010h,021h	; 9157  !...!..!./.!...!
	defb 000h,091h,021h,001h,02fh,008h,021h,0b1h,0b1h,000h,021h,007h,061h,002h,06fh,010h	; 9167  ..!./.!...!.a.o.
	defb 061h,002h,06fh,018h,061h,002h,06fh,000h,061h,002h,06fh,01fh,061h,00ch,061h,013h	; 9177  a.o.a.o.a.o.a.a.
	defb 0d1h,081h,081h,002h,0d1h,000h,081h,012h,0d1h,000h,081h,003h,0d1h,081h,081h,012h	; 9187  ................
	defb 0d1h,000h,081h,002h,0d1h,000h,081h,012h,0d1h,000h,081h,002h,0d1h,000h,081h,0d1h	; 9197  ................
	defb 0d1h,001h,0dfh,004h,0d1h,000h,081h,0d1h,0d1h,001h,0dfh,004h,0d1h,000h,081h,0d1h	; 91a7  ................
	defb 0d1h,001h,0dfh,001h,0d1h,001h,0dfh,004h,0d1h,000h,081h,002h,0d1h,000h,081h,013h	; 91b7  ................
	defb 0f1h,0e1h,0e1h,003h,0f1h,0e1h,0e1h,001h,0f1h,001h,0f6h,001h,0f1h,001h,0f6h,004h	; 91c7  ................
	defb 0f1h,0e1h,004h,0f1h,0e1h,001h,0f1h,001h,0fch,001h,0f1h,001h,0fch,001h,0f1h,001h	; 91d7  ................
	defb 0f4h,001h,0f1h,001h,0f4h,003h,0c1h,071h,071h,003h,0c1h,004h,071h,000h,081h,002h	; 91e7  .......qq...q...
	defb 071h,000h,081h,002h,031h,021h,0f1h,0f1h,002h,031h,021h,004h,0f1h,000h,091h,002h	; 91f7  q...1!...1!.....
	defb 0f1h,000h,091h,01dh,0f1h,002h,041h,000h,04fh,002h,041h,006h,04fh,0f1h,0f1h,000h	; 9207  ......A.O.A.O...
	defb 04fh,000h,041h,0f1h,0f1h,002h,041h,000h,04fh,002h,041h,003h,04fh,000h,041h,0f1h	; 9217  O.A...A.O.A.O.A.
	defb 0f1h,003h,04fh,0f1h,0f1h,002h,08bh,000h,08fh,002h,081h,006h,08fh,0b1h,0b1h,000h	; 9227  ..O.............
	defb 08fh,000h,081h,0b1h,0b1h,002h,081h,000h,08fh,002h,08bh,003h,08fh,000h,081h,0b1h	; 9237  ................
	defb 0b1h,003h,08fh,01fh,0b1h,01dh,0b1h,01dh,0f1h,000h,0b1h,002h,0b4h,000h,0b1h,007h	; 9247  ................
	defb 0b5h,000h,0b1h,002h,0b4h,000h,0b1h,01dh,031h,01dh,091h,0efh,0efh,0e1h,002h,0e7h	; 9257  ........1.......
	defb 0ffh,0ffh,0f1h,002h,0f7h,002h,0e7h,0eeh,0eeh,0e1h,002h,0f7h,0feh,0feh,01eh,0f1h	; 9267  ................
	defb 000h,000h	; 9277

; ----------------------------------------------------------------------
; DATOS sobra_9279: 14 bytes tras los colores que nadie lee
;   0x9279..0x9287  (14 bytes)
DATA_sobra_9279:
	defb 009h,0f1h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 9279  ..............

; ----------------------------------------------------------------------
; DATOS graficos_sprites: Los dibujos de los sprites (0x6CB8: 1792 bytes, 56
;   de 16x16) para 0x3800
;   0x9287..0x967e  (1015 bytes)
DATA_graficos_sprites:
	defb 0f8h,090h,00fh,03fh,07fh,071h,0e1h,0e5h,0e2h,0fch,07dh,00fh,02ah,020h,010h,015h	; 9287  ...?.q....}.* ..
	defb 01fh,00fh,0e0h,0f8h,0fch,01ch,00eh,04eh,08eh,07eh,07ch,0e0h,0a8h,008h,010h,050h	; 9297  .......N.~|....P
	defb 0f0h,0e0h,090h,000h,07dh,00fh,02ah,015h,01fh,00fh,000h,000h,090h,002h,07ch,0e0h	; 92a7  ....}.*.......|.
	defb 0a8h,050h,0f0h,0e0h,000h,000h,093h,000h,01eh,01ah,01dh,003h,002h,096h,000h,093h	; 92b7  .P..............
	defb 000h,0f0h,0b0h,070h,080h,080h,096h,000h,092h,000h,001h,007h,05fh,00fh,0bfh,00fh	; 92c7  ...p........_...
	defb 05fh,007h,001h,093h,000h,000h,000h,078h,0feh,0feh,092h,0ffh,0ffh,0ffh,0feh,0feh	; 92d7  _......x........
	defb 078h,092h,000h,091h,00eh,091h,00fh,091h,00ch,091h,00dh,007h,01fh,01fh,093h,03fh	; 92e7  x..............?
	defb 01fh,01fh,00fh,00fh,007h,005h,001h,004h,001h,0c0h,0f0h,0f0h,093h,0f8h,0f0h,0f0h	; 92f7  ................
	defb 0e0h,0e0h,0c0h,040h,000h,040h,000h,001h,004h,001h,005h,007h,00fh,00fh,01fh,01fh	; 9307  ...@.@..........
	defb 093h,03fh,01fh,01fh,007h,000h,040h,000h,040h,0c0h,0e0h,0e0h,0f0h,0f0h,093h,0f8h	; 9317  .?....@.@.......
	defb 0f0h,0f0h,0c0h,01ch,026h,037h,007h,00fh,05fh,00fh,0beh,00fh,05fh,00fh,007h,037h	; 9327  ....&7.._..._..7
	defb 026h,01ch,000h,097h,000h,090h,01eh,090h,01eh,090h,01eh,091h,01ch,091h,01dh,090h	; 9337  &...............
	defb 01eh,03eh,07fh,0ffh,08fh,0a5h,061h,004h,001h,090h,01eh,0f8h,0fch,0feh,0e2h,04ah	; 9347  .>....a........J
	defb 00ch,040h,000h,001h,004h,061h,0a5h,08fh,0ffh,07fh,03eh,090h,01eh,000h,040h,00ch	; 9357  .@...a....>...@.
	defb 04ah,0e2h,0feh,0fch,0f8h,090h,01eh,094h,000h,01fh,000h,0ffh,000h,01fh,000h,0ffh	; 9367  J...............
	defb 093h,000h,093h,000h,0ffh,000h,0f8h,000h,0ffh,000h,0f8h,094h,000h,092h,008h,094h	; 9377  ................
	defb 00ah,094h,005h,092h,001h,092h,080h,094h,0a0h,094h,050h,092h,010h,01fh,07fh,0e7h	; 9387  ..........P.....
	defb 0c3h,0e3h,0c3h,0e7h,07fh,093h,01fh,00fh,007h,00fh,01fh,080h,0c0h,0d0h,0d8h,0b8h	; 9397  ................
	defb 0b4h,06ch,0dch,038h,0e4h,09ch,0f0h,0cch,0bch,0deh,0cfh,090h,034h,093h,01fh,0efh	; 93a7  .l.8........4...
	defb 0fch,07bh,01bh,090h,036h,038h,0e4h,09ch,0f0h,0deh,0eeh,0e7h,0c0h,000h,000h,018h	; 93b7  .{..68..........
	defb 03ch,01ch,03ch,018h,000h,090h,01eh,090h,01eh,090h,01eh,091h,036h,091h,037h,091h	; 93c7  <.<.........6.7.
	defb 034h,091h,035h,091h,036h,091h,03bh,091h,034h,091h,039h,090h,01eh,090h,01eh,091h	; 93d7  4.5.6.;.4.9.....
	defb 03ch,090h,01eh,01fh,07fh,0f3h,0e1h,0e3h,0e1h,0f3h,06fh,0b0h,07fh,0bfh,07fh,03fh	; 93e7  <.........o....?
	defb 00ch,03eh,07fh,091h,04ch,00dh,0feh,0fdh,0c2h,0bch,07eh,07eh,03ch,090h,04ch,091h	; 93f7  .>..L.....~~<.L.
	defb 04fh,091h,04ch,091h,04dh,090h,04ch,0b0h,07fh,0bfh,07fh,03fh,00ch,03eh,07eh,091h	; 9407  O.L.M.L....?.>~.
	defb 04ch,091h,055h,000h,000h,00ch,01eh,01ch,01eh,00ch,000h,090h,01eh,091h,058h,090h	; 9417  L.U...........X.
	defb 01eh,00fh,038h,067h,05fh,0b8h,067h,0dfh,0bfh,070h,0cfh,03fh,000h,06fh,0f7h,003h	; 9427  ..8g_.g..p.?.o..
	defb 001h,091h,05ch,00eh,0f3h,0fch,006h,0f8h,0f0h,0eeh,09fh,090h,05ch,091h,05fh,091h	; 9437  ..\.........\._.
	defb 05ch,091h,05dh,090h,05ch,091h,05fh,091h,05ch,090h,05fh,007h,007h,037h,07bh,07bh	; 9447  \.].\._.\._..7{{
	defb 01dh,0e7h,0fbh,0ffh,0e7h,09dh,07dh,07bh,03bh,017h,007h,0a0h,0b8h,0bch,07ah,076h	; 9457  ......}{;.....zv
	defb 06fh,0dfh,0f8h,0c7h,0ffh,05fh,066h,07ah,0bch,0b8h,0a0h,005h,01dh,03dh,03eh,05eh	; 9467  o...._fz.....=>^
	defb 0e6h,0fbh,0ffh,003h,0ffh,0fah,076h,06eh,01eh,01eh,006h,0e0h,0e0h,0ech,0deh,0deh	; 9477  ......vn........
	defb 0b8h,0e7h,0ffh,0dfh,0e7h,0b9h,0deh,0deh,0ech,0f0h,0e0h,000h,007h,01fh,03fh,03fh	; 9487  ..............??
	defb 092h,07fh,092h,07fh,03fh,03fh,01fh,007h,000h,091h,070h,091h,071h,000h,006h,01fh	; 9497  ....??....p.q...
	defb 03eh,03ch,07ah,076h,07dh,07bh,07dh,07bh,03dh,03fh,01fh,007h,000h,000h,060h,078h	; 94a7  ><zv}{}{=?....`x
	defb 07ch,0bch,0deh,0feh,07eh,0beh,0feh,0feh,0fch,0fch,0f8h,0e0h,000h,0ffh,0ffh,095h	; 94b7  |...~...........
	defb 0c0h,094h,0c0h,0ffh,0ffh,000h,091h,078h,091h,079h,092h,000h,094h,0ffh,094h,0ffh	; 94c7  .......x.y......
	defb 092h,000h,090h,07ch,090h,07dh,007h,01fh,03fh,07fh,07fh,092h,0ffh,092h,0ffh,07fh	; 94d7  ...|.}..?.......
	defb 07fh,03fh,000h,000h,0e4h,0fdh,0fah,0fdh,0feh,092h,0ffh,091h,081h,094h,000h,01ch	; 94e7  .?..............
	defb 03eh,00eh,00eh,03eh,01ch,092h,000h,007h,00fh,090h,01eh,000h,030h,0f8h,0f8h,070h	; 94f7  >..>........0..p
	defb 000h,0f0h,0f0h,090h,084h,00eh,03eh,01dh,001h,000h,070h,07eh,01eh,090h,01eh,000h	; 9507  ......>...p~....
	defb 060h,0f0h,0f0h,0e0h,006h,03eh,078h,091h,082h,090h,081h,091h,080h,091h,081h,090h	; 9517  `....>x.........
	defb 01eh,091h,087h,091h,084h,091h,085h,090h,01eh,091h,08bh,091h,084h,091h,089h,094h	; 9527  ................
	defb 000h,01ch,03eh,038h,038h,0beh,09ch,080h,040h,000h,03ch,07eh,094h,000h,070h,0f8h	; 9537  ..>88...@.<~..p.
	defb 038h,038h,0fbh,073h,003h,006h,000h,078h,0fch,091h,09ah,01ch,0dfh,0ceh,0c0h,05eh	; 9547  88.s...x.......^
	defb 03fh,03fh,01eh,091h,098h,091h,099h,090h,098h,090h,099h,090h,09ah,091h,09dh,090h	; 9557  ??..............
	defb 01eh,000h,092h,080h,040h,000h,03ch,07eh,090h,01eh,000h,092h,003h,006h,000h,078h	; 9567  ....@.<~.......x
	defb 0fch,090h,01eh,000h,092h,080h,040h,000h,03ch,000h,090h,01eh,000h,092h,003h,07ah	; 9577  ......@.<......z
	defb 092h,0fch,090h,01eh,091h,0abh,090h,01eh,091h,0a9h,092h,000h,003h,00fh,00fh,01fh	; 9587  ................
	defb 01fh,01fh,01fh,00fh,00fh,003h,092h,000h,091h,0b0h,091h,0b1h,094h,000h,003h,007h	; 9597  ................
	defb 007h,007h,007h,003h,094h,000h,091h,0b4h,091h,0b5h,092h,000h,007h,01fh,03ch,073h	; 95a7  ..............<s
	defb 06fh,06fh,073h,03ch,01fh,007h,092h,000h,091h,0b8h,091h,0b9h,000h,003h,007h,00eh	; 95b7  oos<............
	defb 00dh,01dh,01bh,01bh,01bh,01bh,01dh,00dh,00eh,007h,003h,000h,091h,0bch,091h,0bdh	; 95c7  ................
	defb 093h,000h,01ch,03eh,032h,02ch,0beh,080h,0bch,092h,07eh,03ch,000h,093h,000h,070h	; 95d7  ...>2,....~<...p
	defb 0f8h,098h,068h,0fbh,003h,07bh,092h,0fch,078h,000h,093h,000h,030h,00ch,003h,00ch	; 95e7  ..h..{..x...0...
	defb 0b0h,080h,0bch,092h,07eh,03ch,000h,093h,000h,018h,060h,080h,060h,01bh,003h,07bh	; 95f7  ....~<....`.`..{
	defb 092h,0fch,078h,000h,000h,000h,03fh,07fh,07fh,092h,0ffh,092h,0ffh,07fh,07fh,03fh	; 9607  ..x...?........?
	defb 01fh,007h,091h,0c8h,092h,0ffh,0feh,0fdh,0fah,0fdh,0e4h,000h,03ch,092h,07eh,0bch	; 9617  ............<.~.
	defb 080h,0b0h,00ch,003h,00ch,030h,093h,000h,000h,078h,092h,0fch,07bh,003h,01bh,060h	; 9627  .....0...x..{..`
	defb 080h,060h,018h,093h,000h,090h,080h,092h,0ffh,07fh,07fh,0dfh,02fh,057h,0e0h,0f8h	; 9637  .`........../W..
	defb 095h,0fch,095h,0fch,0f8h,0e0h,000h,000h,008h,008h,005h,005h,002h,002h,002h,005h	; 9647  ................
	defb 005h,008h,008h,092h,000h,0e0h,01ch,0beh,0beh,03eh,03eh,01ch,000h,01ch,03eh,03eh	; 9657  .........>>...>>
	defb 0beh,0beh,01ch,0e0h,0e0h,091h,0d2h,091h,0d3h,091h,080h,091h,0d1h,091h,0d6h,091h	; 9667  ................
	defb 0d7h,091h,0d4h,091h,0d5h,090h,0ffh	; 9677

; ----------------------------------------------------------------------
; DATOS sobra_967e: 9 bytes tras los sprites que nadie lee
;   0x967e..0x9687  (9 bytes)
DATA_sobra_967e:
	defb 000h,091h,0b5h,092h,000h,007h,01fh,03ch,073h	; 967e  .......<s

; ----------------------------------------------------------------------
; DATOS graficos_f0: Patrones de los caracteres de 0xC140: los 0xF0-0xFF de
;   cada tercio (0x6CB8: 448 bytes)
;   0x9687..0x97d8  (337 bytes)
DATA_graficos_f0:
	defb 0f1h,091h,006h,00fh,00fh,077h,0fbh,0fdh,07eh,07eh,093h,000h,0fbh,0f7h,06fh,00fh	; 9687  .....w..~~....o.
	defb 006h,07eh,00fh,003h,093h,002h,060h,097h,030h,035h,035h,065h,00ch,018h,018h,019h	; 9697  .~....`.055e....
	defb 019h,058h,058h,04ch,065h,0e5h,0e5h,0f5h,0ffh,0fah,07fh,01fh,04ch,04eh,04eh,05eh	; 96a7  .XXLe.......LNN^
	defb 0feh,0beh,0fch,0f0h,001h,003h,007h,003h,005h,095h,006h,000h,080h,0c0h,080h,040h	; 96b7  ...............@
	defb 095h,0c0h,006h,026h,07fh,07fh,023h,095h,003h,0c0h,0c8h,0fch,0fch,088h,095h,080h	; 96c7  ...&..#.........
	defb 099h,000h,00fh,03fh,07fh,000h,001h,003h,00eh,07eh,0f9h,0e7h,01eh,070h,0efh,0dfh	; 96d7  ...?.....~...p..
	defb 0dfh,05fh,06fh,03bh,000h,0fch,0fah,0e4h,09ch,0f8h,0f0h,0c0h,000h,000h,000h,007h	; 96e7  ._o;............
	defb 00fh,00fh,01ch,01bh,01bh,010h,070h,0e8h,0f8h,0f0h,078h,0b8h,0f8h,01bh,00dh,006h	; 96f7  ......p...x.....
	defb 03fh,01fh,007h,003h,007h,0f0h,0e0h,000h,0fch,0f8h,0e0h,0c0h,0e0h,003h,003h,001h	; 9707  ?...............
	defb 003h,006h,00eh,04ch,03fh,000h,080h,080h,040h,020h,010h,00fh,0feh,044h,00ch,00eh	; 9717  ...L?...@ ...D..
	defb 006h,003h,001h,003h,003h,00fh,008h,010h,020h,040h,080h,080h,000h,007h,001h,06ch	; 9727  ........ @.....l
	defb 095h,0feh,07ch,038h,0e0h,0f8h,0fch,07eh,07eh,095h,03fh,010h,080h,0e1h,07fh,07fh	; 9737  ..|8...~~.?.....
	defb 03fh,01fh,007h,07fh,07fh,0ffh,0feh,0feh,0fch,0f8h,0e0h,00ch,018h,016h,05ch,0d0h	; 9747  ?.............\.
	defb 0c8h,0d8h,0f8h,093h,01ch,070h,0a8h,0cch,06ch,07eh,01fh,002h,006h,093h,01eh,021h	; 9757  .....p..l~.....!
	defb 039h,023h,077h,0efh,000h,073h,0aah,0c4h,007h,0c4h,0eeh,0f7h,000h,0ceh,055h,0f2h	; 9767  9#w..s........U.
	defb 00dh,0efh,0a0h,0f7h,0b6h,0f4h,0f4h,093h,022h,00fh,030h,040h,040h,098h,0a5h,0c2h	; 9777  ........".0@@...
	defb 0cdh,0feh,049h,041h,041h,0ebh,01eh,009h,089h,0cdh,0c2h,0a3h,05ch,020h,013h,03eh	; 9787  ..IAA.......\ .>
	defb 07eh,089h,00fh,01fh,0efh,00eh,088h,07ch,0feh,080h,001h,003h,001h,01bh,095h,024h	; 9797  ~......|.......$
	defb 001h,000h,080h,000h,0b0h,095h,048h,024h,012h,012h,01fh,02ah,01fh,000h,080h,048h	; 97a7  ......H$...*...H
	defb 090h,090h,0f0h,0a8h,0f0h,000h,001h,091h,028h,091h,029h,091h,02ah,091h,02bh,091h	; 97b7  ........(.).*.+.
	defb 028h,091h,029h,091h,02ah,091h,02bh,091h,028h,091h,029h,091h,02ah,091h,02bh,091h	; 97c7  (.).*.+.(.).*.+.
	defb 0ffh	; 97d7

; ----------------------------------------------------------------------
; DATOS graficos_f0_colores: Sus colores (RLE: 448 bytes)
;   0x97d8..0x9875  (157 bytes)
DATA_graficos_f0_colores:
	defb 0c1h,040h,044h,081h,040h,08bh,044h,081h,040h,08bh,042h,081h,083h,040h,021h,042h	; 97d8  .@D.@.D.@.B..@!B
	defb 081h,083h,040h,021h,040h,0d1h,0d9h,0d9h,046h,0d1h,0d9h,0d9h,060h,0d1h,048h,0f1h	; 97e8  ..@!@...F...`.H.
	defb 0e1h,048h,0f1h,0e1h,0f1h,0f1h,0b1h,0b1h,040h,051h,040h,0f1h,0b1h,0b1h,042h,051h	; 97f8  .H......@Q@...BQ
	defb 07ah,0f1h,060h,091h,0f1h,0f1h,0e1h,0e1h,0f1h,040h,091h,0f1h,0f1h,0e1h,0e1h,0f1h	; 9808  z.`......@......
	defb 046h,071h,0f1h,0bfh,071h,071h,044h,0f1h,0b1h,0f1h,048h,071h,046h,0f1h,071h,071h	; 9818  Fq..qqD...HqF.qq
	defb 0b1h,0b1h,046h,081h,04ah,0b1h,081h,046h,0b1h,0a1h,048h,0b1h,0a1h,07ah,021h,031h	; 9828  ..F.J..F..H..z!1
	defb 031h,040h,061h,040h,0e1h,031h,031h,040h,061h,04ch,0e1h,0e6h,0e6h,046h,0e1h,0e6h	; 9838  1@a@.11@aL...F..
	defb 0e6h,07ah,0b1h,018h,048h,0f8h,018h,056h,0f8h,018h,048h,0f8h,018h,01dh,048h,0fdh	; 9848  .z..H..V..H...H.
	defb 01dh,056h,0fdh,01dh,048h,0fdh,01dh,012h,048h,0f2h,012h,056h,0f2h,012h,048h,0f2h	; 9858  .V..H...H..V..H.
	defb 012h,014h,048h,0f4h,014h,056h,0f4h,014h,048h,0f4h,014h,040h,040h	; 9868  ..H..V..H..@@

; ======================================================================
; CODIGO 0x9875..0x98b0  (59 bytes)
; ======================================================================


editor:		; CONSTRUCTION: el editor de rondas, con el teclado (CHGET) y la tabla de teclas 0x98B0
	xor a			;9875
	ld (0d003h),a		;9876   ; 0xD003: la cuenta de cuadros
	call espera_cuadro		;9879   ; espera un cuadro (cuenta de cuadros a 0: tabla de sprites fija)
	call editor_cursor		;987c   ; El cursor del editor (sprites en 0x3800, 0xABD3)
	call editor_borra_datos		;987f   ; 0xD88A-0xD893 a 0xFF y 0xD87B-0xD889 a 0
	call editor_fondo		;9882   ; El fondo del editor: los caracteres 0x70 0x71 por toda la pantalla
	call editor_nuevo		;9885   ; Las 5 rondas del editor: vacias y luego las de 0xD5F8 (al empezar, las rondas 1-5 del...
	call 00156h		;9888   ; BIOS KILBUF - Clears keyboard buffer
L_988B:
	call sin_tecla_cap		;988b   ; Quita el modo KANA: la luz (bit 7 del registro 15 del PSG) y KANAST (0xFCAC)
	call 0009ch		;988e   ; BIOS CHSNS - Tests the status of the keyboard buffer | una tecla en el buffer: a su rutina
	call nz,tecla_editor		;9891   ; Lee una tecla y salta a su rutina (tabla de teclas)
	call editor_parpadeo		;9894   ; Cada cuadro, el color del cursor cambia
	jr L_988B		;9897
tecla_editor:		; Lee una tecla y salta a su rutina (tabla de teclas)
	call 0009fh		;9899   ; BIOS CHGET - One character input (waiting)
	ld hl,098b0h		;989c
busca_tecla:		; Busca A en una tabla (tecla, rutina) hasta un 0 y salta
	ld b,(hl)			;989f
	inc b			;98a0
	dec b			;98a1
	ret z			;98a2
	cp (hl)			;98a3   ; la tecla en la tabla
	inc hl			;98a4
	jr z,L_98AB		;98a5
	inc hl			;98a7
	inc hl			;98a8
	jr busca_tecla		;98a9   ; -> Busca A en una tabla (tecla, rutina) hasta un 0 y salta
L_98AB:
	ld e,(hl)			;98ab   ; salta a su rutina
	inc hl			;98ac
	ld d,(hl)			;98ad
	ex de,hl			;98ae
	jp (hl)			;98af

; ----------------------------------------------------------------------
; DATOS teclas_editor: Las teclas del editor: 0x1C-0x1F cursores, espacio,
;   0x0C HOME, 0x18 SELECT, 0x1B ESC
;   0x98b0..0x98c9  (25 bytes)
DATA_teclas_editor:
	defb 01ch,08dh,09bh,01dh,0a0h,09bh,01eh,0b3h,09bh,01fh,0c6h,09bh,020h,0d9h,09bh,00ch	; 98b0  ............ ...
	defb 031h,09eh,018h,089h,09eh,01bh,0c9h,098h,000h	; 98c0  1........

; ======================================================================
; CODIGO 0x98c9..0x9b02  (569 bytes)
; ======================================================================


editor_esc:		; ESC: si las 5 rondas tienen jugador y cofre, las empaqueta en 0xD5F8 (de donde el juego lee sus rondas 1-5) y vuelve al titulo; si no, aviso
	call esconde_cursores		;98c9   ; Guarda los dos cursores (0xD922) y los saca de la pantalla
	ld hl,0d88ah		;98cc   ; 0xD88A: el jugador y el cofre de las rondas del editor
	ld b,00ah		;98cf
	call busca_ff		;98d1   ; B veces: si algun byte es 0xFF (sin poner)
	ld a,b			;98d4   ; alguna sin poner: aviso y vuelta al menu
	and a			;98d5
	jr z,L_98E4		;98d6
	call aviso_incompleto		;98d8   ; El aviso de ronda sin jugador o sin cofre
	call 0009fh		;98db   ; BIOS CHGET - One character input (waiting)
	ld a,(0d90fh)		;98de   ; 0xD90F: la opcion del editor
	jp L_9E99		;98e1
L_98E4:
	pop hl			;98e4   ; todas: se quedan como rondas 1-5 y al titulo
	call empaqueta_rondas		;98e5   ; Las 5 rondas del editor, empaquetadas una tras otra en 0xD5F8
	jp titulo		;98e8   ; -> El titulo y el menu (0xB2DA); con boton, la partida del TYPE elegido; sin el, la...
editor_cursor:		; El cursor del editor (sprites en 0x3800, 0xABD3)
	ld hl,01a08h		;98eb   ; 0x1A08: pantalla, fila 16 columna 8
	ld (0d915h),hl		;98ee   ; el cursor de la paleta en la fila 8 columna 0x1A; el del campo en la fila 1 columna 2
	ld hl,00201h		;98f1
	ld (0d917h),hl		;98f4   ; 0xD917: el cursor del campo: fila
	xor a			;98f7
	ld (0d91bh),a		;98f8
	ld (0d91fh),a		;98fb
	ld a,00eh		;98fe
	ld (0d91ch),a		;9900
	ld (0d920h),a		;9903
	ld de,03800h		;9906   ; el dibujo del cursor (0xABD3) en el sprite 0
	ld hl,0abd3h		;9909
	ld bc,00020h		;990c
	jp 0005ch		;990f   ; BIOS LDIRVM - Block transfers to VRAM from memory
vuelve_al_editor:		; Tras la lista del disco (en SCREEN 1) o un error: SCREEN 2, graficos y el editor otra vez
	call 00072h		;9912   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels)
	call 00041h		;9915   ; BIOS DISSCR - Inhibits the screen display
	call carga_graficos		;9918   ; Los patrones (0x8B97, comprimidos con diccionario) y los colores (0x9097, RLE) en los...
	call editor_cursor		;991b   ; El cursor del editor (sprites en 0x3800, 0xABD3)
	call editor_fondo		;991e   ; El fondo del editor: los caracteres 0x70 0x71 por toda la pantalla
	call editor_menu		;9921   ; El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
	call editor_opciones		;9924   ; Las opciones (0xAA60) y la flecha en la que esta
	call flecha_fichero		;9927   ; La flecha del submenu de ficheros
	call pinta_soporte		;992a   ; El dibujo de cinta o de disco
	call esconde_cursores		;992d   ; Guarda los dos cursores (0xD922) y los saca de la pantalla
	call 00044h		;9930   ; BIOS ENASCR - Displays the screen
	call desempaqueta_rondas		;9933   ; las rondas de 0xD5F8 vuelven al editor
	ld a,(0d97ch)		;9936   ; 0xD97C: la ronda del editor
	add a,030h		;9939
	jp elige_ronda		;993b   ; -> La ronda A ('1'-'5') del editor
editor_borra_datos:		; 0xD88A-0xD893 a 0xFF y 0xD87B-0xD889 a 0
	ld a,0ffh		;993e
	ld b,00ah		;9940   ; los sitios de jugador y cofre a 0xFF (sin poner)
	ld hl,0d88ah		;9942   ; 0xD88A: el jugador y el cofre de las rondas del editor
	call llena_hl		;9945   ; B bytes de A desde HL
	xor a			;9948
	ld b,00fh		;9949   ; las marcas a 0
	ld hl,0d87bh		;994b   ; 0xD87B: las marcas de las rondas del editor
llena_hl:		; B bytes de A desde HL
	ld (hl),a			;994e
	inc hl			;994f
	djnz llena_hl		;9950
	ret			;9952
editor_fondo:		; El fondo del editor: los caracteres 0x70 0x71 por toda la pantalla
	call editor_sprites		;9953   ; Los dos cursores (0xD915, 0xD917) a sprites
	ld bc,00180h		;9956
	ld hl,01800h		;9959   ; 0x1800: pantalla, fila 0 columna 0
L_995C:
	ld a,070h		;995c   ; toda la pantalla con 0x70 0x71 (384 veces)
	call 0004dh		;995e   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9961
	inc a			;9962
	call 0004dh		;9963   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9966
	dec bc			;9967
	ld a,b			;9968
	or c			;9969
	jr nz,L_995C		;996a
	ret			;996c
editor_nuevo:		; Las 5 rondas del editor: vacias y luego las de 0xD5F8 (al empezar, las rondas 1-5 del juego)
	call editor_vacia		;996d   ; Las 5 rondas del editor a 0x08 (vacias), separadas por 0xFF
	call desempaqueta_rondas		;9970   ; Las 5 rondas de 0xD5F8 a las del editor (0xC000...)
	call editor_repinta		;9973   ; La ronda del editor a las capas y a la pantalla
	jp editor_pinta		;9976   ; -> La ronda 1 en pantalla
editor_sprites:		; Los dos cursores (0xD915, 0xD917) a sprites
	ld hl,(0d915h)		;9979   ; 0xD915: el cursor de la paleta: fila
	add hl,hl			;997c   ; los cursores en caracteres x 8 = pixeles
	add hl,hl			;997d
	add hl,hl			;997e
	dec l			;997f
	ld (0d919h),hl		;9980
	ld hl,(0d917h)		;9983   ; 0xD917: el cursor del campo: fila
	add hl,hl			;9986
	add hl,hl			;9987
	add hl,hl			;9988
	dec l			;9989
	ld (0d91dh),hl		;998a
L_998D:
	ld a,0d0h		;998d   ; 0xD0 tras los dos sprites: fin de la lista
	ld (0d921h),a		;998f
	ld hl,0d919h		;9992
	ld de,01b00h		;9995   ; 0x1B00: atributos de sprites (tabla 1), el 0
	ld bc,00009h		;9998
	jp 0005ch		;999b   ; BIOS LDIRVM - Block transfers to VRAM from memory
editor_parpadeo:		; Cada cuadro, el color del cursor cambia
	ld hl,0d002h		;999e   ; 0xD002: el cuadro marcado por la interrupcion
	ld a,(hl)			;99a1
	and a			;99a2
	ret z			;99a3
	ld (hl),000h		;99a4
	ld hl,0d91ch		;99a6
	ld a,(hl)			;99a9   ; el color del cursor cambia cada cuadro
	inc a			;99aa
	and 00fh		;99ab
	ld (0d920h),a		;99ad
	ld (hl),a			;99b0
	jr L_998D		;99b1
editor_vacia:		; Las 5 rondas del editor a 0x08 (vacias), separadas por 0xFF
	ld a,001h		;99b3
	ld (0d97ch),a		;99b5   ; 0xD97C: la ronda del editor
L_99B8:
	ld hl,0c000h		;99b8   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	ld c,005h		;99bb
L_99BD:
	ld b,079h		;99bd   ; 121 casillas a 0x08 (vacia) y un 0xFF, 5 veces
	ld a,008h		;99bf
L_99C1:
	ld (hl),a			;99c1   ; 121 casillas
	inc hl			;99c2
	djnz L_99C1		;99c3
	ld a,0ffh		;99c5   ; el 0xFF de fin
	ld (hl),a			;99c7
	inc hl			;99c8
	dec c			;99c9   ; las 5 rondas
	jr nz,L_99BD		;99ca
editor_repinta:		; La ronda del editor a las capas y a la pantalla
	call editor_a_capas		;99cc   ; De la ronda del editor a las dos capas (0xD97D, 0xDB61)
	jp editor_dibuja		;99cf   ; -> Dibuja las dos capas y el jugador y el cofre en el editor
editor_pinta:		; La ronda 1 en pantalla
	ld a,001h		;99d2
	ld (0d90fh),a		;99d4   ; 0xD90F: la opcion del editor
	call editor_menu		;99d7   ; El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
	jp editor_opciones		;99da   ; -> Las opciones (0xAA60) y la flecha en la que esta
editor_a_capas:		; De la ronda del editor a las dos capas (0xD97D, 0xDB61)
	call ronda_editor		;99dd   ; HL = la ronda 0xD97C del editor en 0xC000 (tabla 0x9E7F)
ronda_hl_a_capas:		; La ronda de HL (121 codigos) a las dos capas del editor
	ld ix,0d97dh		;99e0   ; 0xD97D: la capa 1
	ld iy,0db61h		;99e4   ; 0xDB61: la capa 2
	ld de,0d97dh		;99e8   ; 0xD97D: la capa 1
	ld b,00bh		;99eb
L_99ED:
	ld a,(hl)			;99ed   ; 0xFF: fin de la ronda
	cp 0ffh		;99ee
	ret z			;99f0
	cp 088h		;99f1   ; el jugador (0x88) y el cofre (0xF0 o 0xF8) no se buscan en la tabla
	jr z,L_9A12		;99f3
	cp 0f0h		;99f5
	jr z,L_9A12		;99f7
	cp 0f8h		;99f9
	jr z,L_9A0C		;99fb
	push hl			;99fd   ; el codigo en la tabla de piezas (0xAAD7, 9 bytes cada una)
	ld hl,0aad7h		;99fe
L_9A01:
	cp (hl)			;9a01   ; busca el codigo en la tabla
	jr z,L_9A16		;9a02
	push bc			;9a04
	ld bc,00009h		;9a05   ; 9 bytes por pieza
	add hl,bc			;9a08
	pop bc			;9a09
	jr L_9A01		;9a0a
L_9A0C:
	push hl			;9a0c   ; el cofre con bloque: la entrada 0xF8
	ld hl,0aaf2h		;9a0d
	jr L_9A16		;9a10
L_9A12:
	push hl			;9a12   ; jugador o cofre: la entrada del hueco vacio (0x08)
	ld hl,0aad7h		;9a13
L_9A16:
	call copia_si_no_08		;9a16   ; la fila de arriba de la capa 2: dos caracteres
	push de			;9a19
	ld a,e			;9a1a   ; la fila de abajo: 22 bytes mas alla (la capa es de 22x22)
	add a,015h		;9a1b
	ld e,a			;9a1d
	jr nc,L_9A21		;9a1e
	inc d			;9a20
L_9A21:
	call copia_si_no_08		;9a21   ; Copia la pieza si no es 0x08-0x0B
	pop de			;9a24
	inc de			;9a25
	push de			;9a26
	push hl			;9a27
	ld hl,001e2h		;9a28   ; la capa 1 esta 0x1E4 bytes despues (0xD97D -> 0xDB61, menos los dos ya avanzados)
	add hl,de			;9a2b
	ex de,hl			;9a2c
	pop hl			;9a2d
	call copia_si_no_d0		;9a2e   ; Copia la pieza si no es 0xD0-0xD3
	ld a,e			;9a31
	add a,015h		;9a32
	ld e,a			;9a34
	jr nc,L_9A38		;9a35
	inc d			;9a37
L_9A38:
	call copia_si_no_d0		;9a38   ; Copia la pieza si no es 0xD0-0xD3
	pop de			;9a3b
	pop hl			;9a3c
	inc hl			;9a3d   ; la casilla siguiente
	djnz L_99ED		;9a3e
	ld bc,00016h		;9a40   ; al acabar la fila de 11, salta la fila de abajo que ya se escribio
	ex de,hl			;9a43
	add hl,bc			;9a44
	ex de,hl			;9a45
	ld b,00bh		;9a46
	jr L_99ED		;9a48
copia_si_no_d0:		; Copia la pieza si no es 0xD0-0xD3
	inc hl			;9a4a   ; 0xD0-0xD3 (el jugador) no se copia: se pinta aparte
	ld a,(hl)			;9a4b
	cp 0d0h		;9a4c
	jr c,L_9A61		;9a4e
	cp 0d4h		;9a50
	jr nc,L_9A61		;9a52
L_9A54:
	inc hl			;9a54
	inc de			;9a55
	ret			;9a56
copia_si_no_08:		; Copia la pieza si no es 0x08-0x0B
	inc hl			;9a57   ; 0x08-0x0B (el cofre) no se copia
	ld a,(hl)			;9a58
	cp 008h		;9a59
	jr c,L_9A61		;9a5b
	cp 00ch		;9a5d
	jr c,L_9A54		;9a5f
L_9A61:
	ld (de),a			;9a61   ; dos caracteres de la tabla a la capa
	inc hl			;9a62
	inc de			;9a63
	ld a,(hl)			;9a64
	ld (de),a			;9a65
	ret			;9a66
editor_dibuja:		; Dibuja las dos capas y el jugador y el cofre en el editor
	ld de,0d97dh		;9a67   ; 0xD97D: la capa 1
	ld a,001h		;9a6a
	call editor_capa		;9a6c   ; Una capa (DE) en pantalla, 22x22 caracteres desde 0x1822
	ld de,0db61h		;9a6f   ; 0xDB61: la capa 2
	xor a			;9a72
	call editor_capa		;9a73   ; Una capa (DE) en pantalla, 22x22 caracteres desde 0x1822
	call sitio_jugador		;9a76   ; el jugador: 0xFF si no esta puesto
	ld a,(hl)			;9a79
	inc a			;9a7a
	jr z,L_9A89		;9a7b
	ex de,hl			;9a7d
	call casilla_a_vram		;9a7e   ; HL = la VRAM de la casilla (DE) y DE = su byte en la ronda
	ld b,0d0h		;9a81   ; su dibujo de la tabla 0xABCA
	ld de,0abcah		;9a83
	call dibuja_marca		;9a86   ; Busca la pieza B en la tabla DE (5 bytes) y la dibuja
L_9A89:
	call sitio_cofre		;9a89   ; el cofre, si esta puesto
	ld a,(hl)			;9a8c
	inc a			;9a8d
	ret z			;9a8e
	ex de,hl			;9a8f
	call casilla_a_vram		;9a90   ; HL = la VRAM de la casilla (DE) y DE = su byte en la ronda
	call 0004ah		;9a93   ; BIOS RDVRM - Reads the content of VRAM | si en la pantalla ya hay un 0xF8, ya esta
	cp 0f8h		;9a96
	ret z			;9a98
	cp 074h		;9a99   ; sobre un bloque (0x74): el cofre con bloque 0xF8
	jr nz,L_9AA4		;9a9b
	ld b,0f8h		;9a9d
	ld de,0ab8bh		;9a9f
	jr dibuja_marca		;9aa2   ; -> Busca la pieza B en la tabla DE (5 bytes) y la dibuja
L_9AA4:
	ld b,008h		;9aa4   ; si no, el cofre solo (0x08)
	ld de,0ab82h		;9aa6
dibuja_marca:		; Busca la pieza B en la tabla DE (5 bytes) y la dibuja
	inc de			;9aa9   ; dos entradas de 5 bytes: la que empieza por B
	ld a,(de)			;9aaa
	cp b			;9aab
	jr z,L_9AB2		;9aac
	inc de			;9aae
	inc de			;9aaf
	inc de			;9ab0
	inc de			;9ab1
L_9AB2:
	call dos_caracteres		;9ab2   ; Dos caracteres de DE en la VRAM HL
	ld bc,0001fh		;9ab5   ; y la fila de abajo
	add hl,bc			;9ab8
dos_caracteres:		; Dos caracteres de DE en la VRAM HL
	ld a,(de)			;9ab9
	inc de			;9aba
	call 0004dh		;9abb   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9abe
	ld a,(de)			;9abf
	inc de			;9ac0
	jp 0004dh		;9ac1   ; BIOS WRTVRM - Writes data in VRAM
editor_capa1:		; La capa 1 en pantalla
	ld de,0d97dh		;9ac4   ; 0xD97D: la capa 1
	xor a			;9ac7
editor_capa:		; Una capa (DE) en pantalla, 22x22 caracteres desde 0x1822
	ld (0d875h),a		;9ac8   ; 0xD875: el hueco del icono
	ld hl,01822h		;9acb   ; 22 filas de 22 caracteres desde la fila 1 columna 2
	ld c,016h		;9ace
L_9AD0:
	ld b,016h		;9ad0
L_9AD2:
	ld a,(0d875h)		;9ad2   ; con 0xD875 a 0 los ceros no se escriben (la capa de encima no borra)
	and a			;9ad5
	ld a,(de)			;9ad6
	jr nz,L_9ADA		;9ad7
	and a			;9ad9
L_9ADA:
	call nz,0004dh		;9ada   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9add
	inc de			;9ade
	djnz L_9AD2		;9adf
	push de			;9ae1   ; la fila siguiente: 32 - 22 = 10
	ld de,0000ah		;9ae2
	add hl,de			;9ae5
	pop de			;9ae6
	dec c			;9ae7
	jr nz,L_9AD0		;9ae8
	ret			;9aea
editor_menu:		; El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
	ld a,(0d90fh)		;9aeb   ; 0xD90F: la opcion del editor
	add a,a			;9aee   ; la tabla 0x9B00: un panel por opcion
	ld e,a			;9aef
	ld d,000h		;9af0
	ld hl,09b00h		;9af2
	add hl,de			;9af5
	ld e,(hl)			;9af6
	inc hl			;9af7
	ld d,(hl)			;9af8
	ld bc,07707h		;9af9   ; 7 columnas por 17 filas desde la fila 7 columna 25
	ld hl,018f9h		;9afc   ; 0x18F9: pantalla, fila 7 columna 25
	jp texto_bloque		;9aff   ; -> B caracteres de DE en filas de C, desde la VRAM HL

; ----------------------------------------------------------------------
; DATOS textos_menu: Las direcciones de los 4 textos del menu del editor
;   0x9b02..0x9b0a  (8 bytes)
DATA_textos_menu:
	defb 084h,0a8h,0fbh,0a8h,072h,0a9h,0e9h,0a9h	; 9b02  ....r...

; ======================================================================
; CODIGO 0x9b0a..0x9e7f  (885 bytes)
; ======================================================================


editor_opciones:		; Las opciones (0xAA60) y la flecha en la que esta
	ld de,0aa60h		;9b0a
	ld hl,01819h		;9b0d   ; 0x1819: pantalla, fila 0 columna 25
	ld bc,03107h		;9b10
	call texto_bloque		;9b13   ; B caracteres de DE en filas de C, desde la VRAM HL
flecha_opcion:		; Borra la columna de flechas y pone 0x5E en la opcion 0xD90F
	ld hl,01819h		;9b16   ; 0x1819: pantalla, fila 0 columna 25
	call borra_columna		;9b19   ; 5 filas de la columna HL a 0
	ld a,(0d90fh)		;9b1c   ; 0xD90F: la opcion del editor
	ld hl,01819h		;9b1f   ; 32 bytes por fila hasta la opcion
L_9B22:
	dec a			;9b22
	jr z,L_9B2B		;9b23
	ld bc,00020h		;9b25
	add hl,bc			;9b28
	jr L_9B22		;9b29
L_9B2B:
	ld a,05eh		;9b2b   ; 0x5E: la flecha
	jp 0004dh		;9b2d   ; BIOS WRTVRM - Writes data in VRAM
borra_columna:		; 5 filas de la columna HL a 0
	ld b,005h		;9b30
L_9B32:
	xor a			;9b32
	call 0004dh		;9b33   ; BIOS WRTVRM - Writes data in VRAM
	push de			;9b36
	ld de,00020h		;9b37
	add hl,de			;9b3a
	pop de			;9b3b
	djnz L_9B32		;9b3c
	ret			;9b3e
texto_bloque:		; B caracteres de DE en filas de C, desde la VRAM HL
	ld a,(de)			;9b3f
	call 0004dh		;9b40   ; BIOS WRTVRM - Writes data in VRAM
	dec c			;9b43   ; al acabar las 7 columnas, la fila siguiente (25 + 7 = 32)
	jr nz,L_9B4E		;9b44
	push bc			;9b46
	ld bc,00019h		;9b47
	add hl,bc			;9b4a
	pop bc			;9b4b
	ld c,007h		;9b4c
L_9B4E:
	inc hl			;9b4e
	inc de			;9b4f
	djnz texto_bloque		;9b50
	ret			;9b52
cursor_derecha_salta:		; El cursor del campo a la derecha (de 2 en 2; al final de la fila, a la siguiente)
	ld hl,0d918h		;9b53   ; 0xD918: el cursor del campo: columna
	ld a,(hl)			;9b56   ; dos caracteres por casilla
	add a,002h		;9b57
	cp 018h		;9b59
	jr c,L_9B89		;9b5b
	ld (hl),002h		;9b5d   ; pasado el final de la fila: columna 2 y una fila abajo
	jr cursor_baja		;9b5f   ; -> El cursor del campo baja (de abajo salta arriba)
cursor_izquierda_salta:		; El cursor del campo a la izquierda (al principio, a la fila de arriba)
	ld hl,0d918h		;9b61   ; 0xD918: el cursor del campo: columna
	ld a,(hl)			;9b64
	sub 002h		;9b65
	cp 002h		;9b67
	jr nc,L_9B89		;9b69
	ld (hl),016h		;9b6b   ; antes del principio: la ultima columna y una fila arriba
	jr cursor_sube		;9b6d   ; -> El cursor del campo sube (de arriba salta abajo)
cursor_sube:		; El cursor del campo sube (de arriba salta abajo)
	ld hl,0d917h		;9b6f   ; 0xD917: el cursor del campo: fila
	ld a,(hl)			;9b72
	sub 002h		;9b73
	cp 0ffh		;9b75   ; de la fila 1 se va a la 0x15
	jr nz,L_9B89		;9b77
	ld a,015h		;9b79
	jr L_9B89		;9b7b
cursor_baja:		; El cursor del campo baja (de abajo salta arriba)
	ld hl,0d917h		;9b7d   ; 0xD917: el cursor del campo: fila
	ld a,(hl)			;9b80
	add a,002h		;9b81
	cp 017h		;9b83
	jr c,L_9B89		;9b85   ; de la 0x15 a la 1
	ld a,001h		;9b87
L_9B89:
	ld (hl),a			;9b89
	jp editor_sprites		;9b8a   ; -> Los dos cursores (0xD915, 0xD917) a sprites
tecla_derecha:		; Derecha: el cursor del campo; con SHIFT, el de la paleta (columnas 0x1A-0x1C)
	call shift		;9b8d   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr nz,cursor_derecha_salta		;9b90   ; sin SHIFT: el cursor del campo
	ld hl,0d916h		;9b92   ; con SHIFT: la paleta, columnas 0x1A y 0x1C
	ld a,(hl)			;9b95
	add a,002h		;9b96
	cp 01eh		;9b98
	jr c,L_9B89		;9b9a
	ld a,01ah		;9b9c
	jr L_9B89		;9b9e
tecla_izquierda:		; Izquierda: el cursor del campo; con SHIFT, el de la paleta
	call shift		;9ba0   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr nz,cursor_izquierda_salta		;9ba3   ; -> El cursor del campo a la izquierda (al principio, a la fila de arriba)
	ld hl,0d916h		;9ba5   ; 0xD916: el cursor de la paleta: columna
	ld a,(hl)			;9ba8
	sub 002h		;9ba9
	cp 01ah		;9bab
	jr nc,L_9B89		;9bad
	ld a,01ch		;9baf
	jr L_9B89		;9bb1
tecla_arriba:		; Arriba: el cursor del campo; con SHIFT, el de la paleta (filas 8-0x16)
	call shift		;9bb3   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr nz,cursor_sube		;9bb6   ; -> El cursor del campo sube (de arriba salta abajo)
	ld hl,0d915h		;9bb8   ; filas 8 a 0x16 de la paleta
	ld a,(hl)			;9bbb
	sub 002h		;9bbc
	cp 008h		;9bbe
	jr nc,L_9B89		;9bc0
	ld a,016h		;9bc2
	jr L_9B89		;9bc4
tecla_abajo:		; Abajo: el cursor del campo; con SHIFT, el de la paleta
	call shift		;9bc6   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr nz,cursor_baja		;9bc9   ; -> El cursor del campo baja (de abajo salta arriba)
	ld hl,0d915h		;9bcb   ; 0xD915: el cursor de la paleta: fila
	ld a,(hl)			;9bce
	add a,002h		;9bcf
	cp 018h		;9bd1
	jr c,L_9B89		;9bd3
	ld a,008h		;9bd5
	jr L_9B89		;9bd7
tecla_espacio:		; Espacio: la pieza de la paleta (cursor 0xD915) en la casilla del campo (cursor 0xD917); el hueco vacio de la paleta borra
	xor a			;9bd9   ; 0xD876 = 1 cuando se ha puesto la pieza
	ld (0d876h),a		;9bda
	ld hl,(0d915h)		;9bdd   ; lo que hay en la paleta bajo su cursor
	call dir_vram_cursor		;9be0   ; HL = la VRAM de la columna L, fila H
	call 0004ah		;9be3   ; BIOS RDVRM - Reads the content of VRAM
	ld b,a			;9be6
	cp 0d0h		;9be7
	jr z,pon_jugador		;9be9   ; -> El jugador (0xD0) en la casilla: su sitio en 0xD88A
	cp 008h		;9beb
	jr z,pon_cofre		;9bed   ; -> El cofre (0x08) en la casilla: su sitio en 0xD88B
	cp 0ech		;9bef
	jp z,pon_marca		;9bf1   ; -> El corazon de 2 disparos (caracter 0xEC, codigo 0xA8): con 49 ya puestos no pone mas
	and a			;9bf4   ; 0: el hueco vacio de la paleta borra la casilla
	jp nz,pon_pieza		;9bf5   ; -> La pieza de la paleta en la casilla, si cabe (con limites por clase de enemigo)
	ld b,a			;9bf8
	call casilla_editor		;9bf9   ; lo que habia en la casilla
	push hl			;9bfc
	ld a,(de)			;9bfd
	cp 088h		;9bfe   ; si era el jugador o el cofre, sus sitios a 0xFF
	call z,quita_jugador		;9c00   ; Borra el sitio del jugador
	cp 0f0h		;9c03
	call z,quita_cofre		;9c05   ; Borra el sitio del cofre
	cp 0f8h		;9c08
	call z,quita_cofre		;9c0a   ; Borra el sitio del cofre
	ld hl,0aad7h		;9c0d   ; la casilla vacia: el codigo 0x08
	ld a,(hl)			;9c10
	ld (de),a			;9c11
	ex de,hl			;9c12
	pop hl			;9c13
	jp L_9CE5		;9c14
pon_jugador:		; El jugador (0xD0) en la casilla: su sitio en 0xD88A
	call pon_pieza		;9c17   ; La pieza de la paleta en la casilla, si cabe (con limites por clase de enemigo)
	ld a,(0d876h)		;9c1a   ; no se ha puesto: nada mas
	and a			;9c1d
	ret z			;9c1e
	call sitio_jugador		;9c1f   ; donde estaba el jugador antes
	ld a,(hl)			;9c22
	ex de,hl			;9c23
	cp 0ffh		;9c24   ; no estaba: solo apunta el sitio nuevo
	jp z,cursor_a_casilla		;9c26   ; -> El byte de casilla (columna arriba, fila abajo) del cursor del campo en (DE)
	call casilla_a_vram		;9c29   ; el sitio viejo queda vacio (0x08) en la ronda y en la pantalla
	ld a,008h		;9c2c
	ld (de),a			;9c2e
	ld b,000h		;9c2f
	ld de,0aad7h		;9c31
	call dibuja_marca		;9c34   ; Busca la pieza B en la tabla DE (5 bytes) y la dibuja
	call sitio_jugador		;9c37   ; y el sitio nuevo
	ex de,hl			;9c3a
	jp cursor_a_casilla		;9c3b   ; -> El byte de casilla (columna arriba, fila abajo) del cursor del campo en (DE)
pon_cofre:		; El cofre (0x08) en la casilla: su sitio en 0xD88B
	call pon_pieza		;9c3e   ; La pieza de la paleta en la casilla, si cabe (con limites por clase de enemigo)
	ld a,(0d876h)		;9c41
	and a			;9c44
	ret z			;9c45
	call sitio_cofre		;9c46   ; donde estaba el cofre antes
	ld a,(hl)			;9c49   ; el sitio viejo del cofre
	ex de,hl			;9c4a
	cp 0ffh		;9c4b   ; 0xFF: no habia
	jp z,cursor_a_casilla		;9c4d   ; -> El byte de casilla (columna arriba, fila abajo) del cursor del campo en (DE)
	call casilla_a_vram		;9c50   ; HL = la VRAM de la casilla (DE) y DE = su byte en la ronda
	push hl			;9c53
	push de			;9c54
	call 0004ah		;9c55   ; BIOS RDVRM - Reads the content of VRAM | en la pantalla: el cofre solo (0x08) o con bloque
	pop de			;9c58
	pop hl			;9c59
	cp 008h		;9c5a   ; en la pantalla habia el cofre solo
	jr z,L_9C68		;9c5c
	ld a,038h		;9c5e   ; con bloque: en la ronda queda el bloque (0x38), en la pantalla tambien (0x74)
	ld (de),a			;9c60
	ld de,0aaf2h		;9c61   ; el bloque (0x74) de la tabla 0xAAF2
	ld b,074h		;9c64
	jr L_9C70		;9c66
L_9C68:
	ld a,008h		;9c68   ; solo: la casilla vacia
	ld (de),a			;9c6a
	ld de,0aad7h		;9c6b   ; el hueco vacio de la tabla 0xAAD7
	ld b,000h		;9c6e
L_9C70:
	call dibuja_marca		;9c70   ; Busca la pieza B en la tabla DE (5 bytes) y la dibuja
	call sitio_cofre		;9c73   ; HL = el sitio del cofre de la ronda
	ex de,hl			;9c76   ; DE = el byte del sitio del cofre
	jp cursor_a_casilla		;9c77   ; -> El byte de casilla (columna arriba, fila abajo) del cursor del campo en (DE)
pon_marca:		; El corazon de 2 disparos (caracter 0xEC, codigo 0xA8): con 49 ya puestos no pone mas
	exx			;9c7a
	call cuenta_a8		;9c7b   ; se cuentan en la otra tanda de registros
	ld a,b			;9c7e
	sub 031h		;9c7f
	ret nc			;9c81
	exx			;9c82
pon_pieza:		; La pieza de la paleta en la casilla, si cabe (con limites por clase de enemigo)
	ld hl,(0d917h)		;9c83   ; lo que hay ahora en la casilla del campo
	call dir_vram_cursor		;9c86   ; HL = la VRAM de la columna L, fila H
	call 0004ah		;9c89   ; BIOS RDVRM - Reads the content of VRAM
	ld (0d910h),a		;9c8c   ; 0xD910: el caracter que hay en la casilla del campo
	and a			;9c8f   ; vacia: la pieza se pone sin mas
	jr z,L_9CA8		;9c90
	cp 074h		;9c92   ; un bloque (0x74): solo el cofre puede ir encima
	jr z,L_9C9F		;9c94
	cp 008h		;9c96   ; el cofre: solo puede ir encima un bloque
	ret nz			;9c98
	ld a,b			;9c99
	cp 074h		;9c9a
	ret nz			;9c9c
	jr L_9CA6		;9c9d
L_9C9F:
	ld a,b			;9c9f
	cp 008h		;9ca0
	ret nz			;9ca2
	ld (0d910h),a		;9ca3   ; el cofre sobre un bloque se queda como 0x08
L_9CA6:
	ld b,0f8h		;9ca6   ; los dos juntos: el cofre con bloque (0xF8)
L_9CA8:
	call casilla_editor		;9ca8   ; DE = el byte de la ronda del editor en la casilla del cursor del campo; HL = su VRAM
	push hl			;9cab
	push de			;9cac
	call busca_pieza		;9cad   ; el codigo de la ronda de la pieza
	pop de			;9cb0
	ld a,(hl)			;9cb1   ; A = el codigo de la pieza
	exx			;9cb2
	push af			;9cb3
	call ronda_editor		;9cb4   ; HL = la ronda 0xD97C del editor en 0xC000 (tabla 0x9E7F)
	pop af			;9cb7
	ld e,00ah		;9cb8   ; limite por omision 10
	ld b,000h		;9cba
	cp 010h		;9cbc   ; 0x10, 0x18, 0x20 y 0x80: hasta 10 de cada
	jr z,limite_10		;9cbe   ; -> Cuenta cuantos hay de la clase C; si llega al limite, no se pone
	cp 018h		;9cc0   ; 0x18
	jr z,limite_10		;9cc2   ; -> Cuenta cuantos hay de la clase C; si llega al limite, no se pone
	cp 020h		;9cc4   ; 0x20
	jr z,limite_10		;9cc6   ; -> Cuenta cuantos hay de la clase C; si llega al limite, no se pone
	cp 028h		;9cc8   ; 0x28: hasta 5
	jr z,limite_5		;9cca   ; -> Clase con limite de 5
	cp 030h		;9ccc   ; 0x30, 0x48, 0x50 y 0x58: hasta 10 entre las cuatro
	jr z,limite_grupo		;9cce   ; -> Las clases 0x30, 0x48, 0x50 y 0x58 cuentan juntas
	cp 048h		;9cd0   ; 0x48
	jr z,limite_grupo		;9cd2   ; -> Las clases 0x30, 0x48, 0x50 y 0x58 cuentan juntas
	cp 050h		;9cd4   ; 0x50
	jr z,limite_grupo		;9cd6   ; -> Las clases 0x30, 0x48, 0x50 y 0x58 cuentan juntas
	cp 058h		;9cd8   ; 0x58
	jr z,limite_grupo		;9cda   ; -> Las clases 0x30, 0x48, 0x50 y 0x58 cuentan juntas
	cp 080h		;9cdc   ; 0x80
	jr z,limite_10		;9cde   ; -> Cuenta cuantos hay de la clase C; si llega al limite, no se pone
L_9CE0:
	exx			;9ce0   ; cabe: el codigo a la ronda
	ex de,hl			;9ce1   ; el codigo a la casilla de la ronda
	ld a,(de)			;9ce2
	ld (hl),a			;9ce3
	pop hl			;9ce4
L_9CE5:
	call dibuja_marca		;9ce5   ; el dibujo en la pantalla
	ld a,001h		;9ce8   ; 0xD876 = 1: puesta
	ld (0d876h),a		;9cea
	jp cursor_derecha_salta		;9ced   ; y el cursor del campo pasa a la casilla siguiente
casilla_editor:		; DE = el byte de la ronda del editor en la casilla del cursor del campo; HL = su VRAM
	ld hl,(0d917h)		;9cf0   ; 0xD917: el cursor del campo: fila
	ld a,0f4h		;9cf3   ; la fila: 0xF4 + 11 por cada fila de casillas (empieza en -1)
	inc l			;9cf5
L_9CF6:
	add a,00bh		;9cf6
	dec l			;9cf8
	dec l			;9cf9
	jr nz,L_9CF6		;9cfa
L_9CFC:
	inc a			;9cfc   ; la columna: +1 por cada 2 columnas
	dec h			;9cfd
	dec h			;9cfe
	jr nz,L_9CFC		;9cff
	ld e,a			;9d01
	ld d,000h		;9d02
	call ronda_editor		;9d04   ; la casilla dentro de la ronda
	add hl,de			;9d07
	ex de,hl			;9d08
	push de			;9d09
	ld hl,(0d917h)		;9d0a   ; 0xD917: el cursor del campo: fila
	call dir_vram_cursor		;9d0d   ; HL = la VRAM de la columna L, fila H
	pop de			;9d10
	ret			;9d11
limite_5:		; Clase con limite de 5
	ld e,005h		;9d12
limite_10:		; Cuenta cuantos hay de la clase C; si llega al limite, no se pone
	ld c,a			;9d14
	call cuenta_pieza		;9d15   ; B = cuantas veces sale C en HL hasta un 0xFF
L_9D18:
	ld a,b			;9d18   ; por debajo del limite: se pone
	cp e			;9d19
	jr c,L_9CE0		;9d1a
	pop hl			;9d1c   ; en el limite: nada
	ret			;9d1d
limite_grupo:		; Las clases 0x30, 0x48, 0x50 y 0x58 cuentan juntas
	ld c,030h		;9d1e
	call cuenta_clase		;9d20   ; Suma a B las piezas de codigo C de la ronda; HL vuelve al principio (-121)
	ld c,048h		;9d23
	call cuenta_clase		;9d25   ; Suma a B las piezas de codigo C de la ronda; HL vuelve al principio (-121)
	ld c,050h		;9d28
	call cuenta_clase		;9d2a   ; Suma a B las piezas de codigo C de la ronda; HL vuelve al principio (-121)
	ld c,058h		;9d2d
	call cuenta_clase		;9d2f   ; Suma a B las piezas de codigo C de la ronda; HL vuelve al principio (-121)
	jr L_9D18		;9d32
cuenta_clase:		; Suma a B las piezas de codigo C de la ronda; HL vuelve al principio (-121)
	call cuenta_desde_hl		;9d34   ; desde HL hasta el 0xFF
	push bc			;9d37
	ld bc,00079h		;9d38   ; HL - 121: vuelve al principio
	and a			;9d3b
	sbc hl,bc		;9d3c
	pop bc			;9d3e
	ret			;9d3f
quita_jugador:		; Borra el sitio del jugador
	push de			;9d40
	call sitio_jugador		;9d41   ; HL = el sitio del jugador de la ronda 0xD97C del editor
	jr L_9D4A		;9d44
quita_cofre:		; Borra el sitio del cofre
	push de			;9d46
	call sitio_cofre		;9d47   ; HL = el sitio del cofre de la ronda
L_9D4A:
	ld (hl),0ffh		;9d4a
	pop de			;9d4c
	ret			;9d4d
busca_pieza:		; Busca la pieza B en la tabla de piezas del editor (0xAAD8, 9 bytes)
	ld a,b			;9d4e
	ld c,000h		;9d4f   ; primero, la parte de la capa 2 (0xAAD8)
	ld hl,0aad8h		;9d51
L_9D54:
	ld de,00009h		;9d54
	ld b,01ch		;9d57
L_9D59:
	cp (hl)			;9d59   ; 28 entradas
	jr z,L_9D66		;9d5a
L_9D5C:
	add hl,de			;9d5c
	djnz L_9D59		;9d5d
	ld hl,0aadch		;9d5f   ; no esta: la parte de la capa 1 (0xAADC)
	ld c,001h		;9d62
	jr L_9D54		;9d64
L_9D66:
	ld b,a			;9d66   ; encontrada: la casilla del campo (0xD910) tiene que coincidir con la otra parte
	ld de,00004h		;9d67
	ld a,c			;9d6a
	and a			;9d6b
	jr z,L_9D7D		;9d6c
	sbc hl,de		;9d6e
	ld a,(0d910h)		;9d70   ; 0xD910: el caracter que hay en la casilla del campo
	cp (hl)			;9d73
	jr z,L_9D89		;9d74
	add hl,de			;9d76
L_9D77:
	ld de,00009h		;9d77
	ld a,b			;9d7a
	jr L_9D5C		;9d7b
L_9D7D:
	add hl,de			;9d7d
	ld a,(0d910h)		;9d7e   ; 0xD910: el caracter que hay en la casilla del campo
	cp (hl)			;9d81
	jr z,L_9D89		;9d82
	and a			;9d84
	sbc hl,de		;9d85
	jr L_9D77		;9d87
L_9D89:
	ld a,c			;9d89   ; HL = el codigo de la entrada
	and a			;9d8a
	jr z,L_9D8F		;9d8b
	dec hl			;9d8d
	ret			;9d8e
L_9D8F:
	ld de,00005h		;9d8f
	and a			;9d92
	sbc hl,de		;9d93
	ret			;9d95
dir_vram_cursor:		; HL = la VRAM de la columna L, fila H
	ld e,h			;9d96   ; E = la columna, HL = la fila
	ld h,000h		;9d97
	ld d,h			;9d99
	add hl,hl			;9d9a   ; la fila x 32
	add hl,hl			;9d9b
	add hl,hl			;9d9c
	add hl,hl			;9d9d
	add hl,hl			;9d9e
	add hl,de			;9d9f
	ld de,01800h		;9da0   ; 0x1800: pantalla, fila 0 columna 0
	add hl,de			;9da3
	ret			;9da4
sitio_jugador:		; HL = el sitio del jugador de la ronda 0xD97C del editor
	ld hl,0d88ah		;9da5   ; 0xD88A: el jugador y el cofre de las rondas del editor
	jr L_9DAD		;9da8
sitio_cofre:		; HL = el sitio del cofre de la ronda
	ld hl,0d88bh		;9daa
L_9DAD:
	ld e,002h		;9dad   ; 2 bytes por ronda (jugador y cofre)
	jr L_9DB6		;9daf
marcas_ronda:		; HL = las 3 marcas de la ronda
	ld hl,0d87bh		;9db1   ; 0xD87B: las marcas de las rondas del editor
	ld e,003h		;9db4   ; 3 bytes por ronda (las marcas)
L_9DB6:
	ld d,000h		;9db6
	ld a,(0d97ch)		;9db8   ; 0xD97C: la ronda del editor
L_9DBB:
	dec a			;9dbb   ; salta las rondas de antes
	ret z			;9dbc
	add hl,de			;9dbd
	jr L_9DBB		;9dbe
casilla_a_vram:		; HL = la VRAM de la casilla (DE) y DE = su byte en la ronda
	ld a,(de)			;9dc0   ; la fila (nibble bajo): 64 bytes por fila de casillas, desde 0x1820
	and 00fh		;9dc1
	ld hl,017e0h		;9dc3
	ld bc,00040h		;9dc6
	inc a			;9dc9
L_9DCA:
	add hl,bc			;9dca
	dec a			;9dcb
	jr nz,L_9DCA		;9dcc
	ld a,(de)			;9dce   ; la columna (nibble alto): 2 por casilla
	and 0f0h		;9dcf
	add a,010h		;9dd1
L_9DD3:
	inc hl			;9dd3
	inc hl			;9dd4
	sub 010h		;9dd5
	jr nz,L_9DD3		;9dd7
	push hl			;9dd9
	call ronda_editor		;9dda   ; y el byte de la ronda: 11 por fila
	ld bc,0000bh		;9ddd
	ld a,(de)			;9de0
	and 00fh		;9de1
L_9DE3:
	jr z,L_9DE9		;9de3
	add hl,bc			;9de5
	dec a			;9de6
	jr L_9DE3		;9de7
L_9DE9:
	ld a,(de)			;9de9   ; + la columna
	and 0f0h		;9dea
	jr z,L_9DF3		;9dec
L_9DEE:
	inc hl			;9dee
	sub 010h		;9def
	jr nz,L_9DEE		;9df1
L_9DF3:
	ex de,hl			;9df3
	pop hl			;9df4
	ret			;9df5
cursor_a_casilla:		; El byte de casilla (columna arriba, fila abajo) del cursor del campo en (DE)
	ld a,(0d918h)		;9df6   ; la columna del campo / 2 - 1, en el nibble alto (16 por casilla)
	sub 002h		;9df9
	jr nz,L_9DFF		;9dfb
	ld a,016h		;9dfd
L_9DFF:
	ld hl,00000h		;9dff
	ld bc,00010h		;9e02
L_9E05:
	sub 002h		;9e05
	jr z,L_9E0C		;9e07
	add hl,bc			;9e09
	jr L_9E05		;9e0a
L_9E0C:
	ld a,(0d918h)		;9e0c   ; la fila / 2, en el nibble bajo
	sub 002h		;9e0f
	jr nz,L_9E23		;9e11
	ld a,(0d917h)		;9e13   ; 0xD917: el cursor del campo: fila
	cp 001h		;9e16
	jr nz,L_9E1F		;9e18
	ld a,014h		;9e1a
	and a			;9e1c
	jr L_9E27		;9e1d
L_9E1F:
	sub 003h		;9e1f
	jr L_9E27		;9e21
L_9E23:
	ld a,(0d917h)		;9e23   ; 0xD917: el cursor del campo: fila
	dec a			;9e26
L_9E27:
	jr z,L_9E2E		;9e27
	inc hl			;9e29
	sub 002h		;9e2a
	jr L_9E27		;9e2c
L_9E2E:
	ld a,l			;9e2e   ; el byte en la ronda del editor (jugador o cofre)
	ld (de),a			;9e2f
	ret			;9e30
tecla_home:		; HOME en la opcion 1: borrar la ronda (pregunta Y/N)
	ld a,(0d90fh)		;9e31   ; solo en la opcion 1 (FIELD)
	dec a			;9e34
	ret nz			;9e35
	ld hl,(0d915h)		;9e36   ; la pieza de la paleta bajo su cursor
	call dir_vram_cursor		;9e39   ; HL = la VRAM de la columna L, fila H
	call 0004ah		;9e3c   ; BIOS RDVRM - Reads the content of VRAM
	cp 0e8h		;9e3f   ; con la salida (0xE8), el jugador o el cofre no se rellena
	ret z			;9e41
	cp 0d0h		;9e42   ; el jugador
	ret z			;9e44
	cp 008h		;9e45   ; el cofre
	ret z			;9e47
	ld b,a			;9e48   ; B = la pieza para rellenar
	exx			;9e49
	xor a			;9e4a   ; sin caracter en la casilla
	ld (0d910h),a		;9e4b   ; 0xD910: el caracter que hay en la casilla del campo
	call pregunta_sn		;9e4e   ; "SURE? (Y/N)": con N se vuelve a pintar
	and a			;9e51   ; N: nada
	jp z,editor_repinta		;9e52   ; -> La ronda del editor a las capas y a la pantalla
	call sitio_jugador		;9e55   ; sin jugador ni cofre
	ld a,0ffh		;9e58   ; los dos sitios a 0xFF
	ld (hl),a			;9e5a
	inc hl			;9e5b
	ld (hl),a			;9e5c
	exx			;9e5d
	call busca_pieza		;9e5e   ; todas las 121 casillas con el codigo de esa pieza
	ld a,(hl)			;9e61   ; A = el codigo de la pieza
	push af			;9e62
	call ronda_editor		;9e63   ; HL = la ronda 0xD97C del editor en 0xC000 (tabla 0x9E7F)
	pop af			;9e66
	ld c,001h		;9e67   ; 1 ronda de 121 casillas
	ld b,079h		;9e69
	jp L_99C1		;9e6b
ronda_editor:		; HL = la ronda 0xD97C del editor en 0xC000 (tabla 0x9E7F)
	ld a,(0d97ch)		;9e6e   ; 0xD97C: la ronda del editor
	add a,a			;9e71   ; la tabla 0x9E7F: la direccion de cada ronda en 0xC000
	ld hl,l9e7dh		;9e72
	add a,l			;9e75
	ld l,a			;9e76
	jr nc,L_9E7A		;9e77
	inc h			;9e79
L_9E7A:
	ld a,(hl)			;9e7a
	inc hl			;9e7b
	ld h,(hl)			;9e7c
L_9E7D:
	ld l,a			;9e7d
	ret			;9e7e

; ----------------------------------------------------------------------
; DATOS rondas_editor: Las 5 rondas del editor en RAM: 0xC000, 0xC07A, 0xC0F4,
;   0xC16E, 0xC1E8
;   0x9e7f..0x9e89  (10 bytes)
DATA_rondas_editor:
	defb 000h,0c0h,07ah,0c0h,0f4h,0c0h,06eh,0c1h,0e8h,0c1h	; 9e7f  ..z...n...

; ======================================================================
; CODIGO 0x9e89..0x9f24  (155 bytes)
; ======================================================================


tecla_select:		; SELECT: la opcion siguiente del menu (con SHIFT, la anterior)
	call esconde_cursores		;9e89   ; Guarda los dos cursores (0xD922) y los saca de la pantalla
cambia_opcion:		; La opcion 0xD90F: 5 ronda, 4 cinta/disco, 3 marcas, 1-2 editar
	call shift		;9e8c   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	ld a,(0d90fh)		;9e8f   ; SHIFT+SELECT va hacia atras
	jr nz,L_9EB2		;9e92
	dec a			;9e94
	jr nz,L_9E99		;9e95
	ld a,005h		;9e97
L_9E99:
	ld (0d90fh),a		;9e99   ; 0xD90F: la opcion del editor
	cp 005h		;9e9c
	jr z,opcion_ronda		;9e9e   ; -> Opcion 5: elegir la ronda del editor con 1-5
	cp 004h		;9ea0
	jr z,opcion_fichero		;9ea2   ; -> Opcion 4: el submenu de guardar y cargar (0xD914, 1-5)
	cp 003h		;9ea4
	jp z,opcion_marcas		;9ea6   ; -> Opcion 3: las marcas de la ronda con el teclado (tabla 0xA141)
	call recupera_cursores		;9ea9   ; Los cursores guardados en 0xD922 vuelven
	call flecha_opcion		;9eac   ; Borra la columna de flechas y pone 0x5E en la opcion 0xD90F
	jp editor_menu		;9eaf   ; -> El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
L_9EB2:
	inc a			;9eb2   ; SELECT: la opcion siguiente, de la 5 a la 1
	cp 006h		;9eb3
	jr nz,L_9E99		;9eb5
	ld a,001h		;9eb7
	jr L_9E99		;9eb9
shift:		; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	ld a,006h		;9ebb
	call 00141h		;9ebd   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT: la fila 6 del teclado
	and 001h		;9ec0
	ret			;9ec2
opcion_ronda:		; Opcion 5: elegir la ronda del editor con 1-5
	call flecha_opcion		;9ec3   ; Borra la columna de flechas y pone 0x5E en la opcion 0xD90F
	call cursores_fuera		;9ec6   ; Los dos cursores a la fila 0x18
L_9EC9:
	call sin_tecla_cap		;9ec9   ; espera '1'-'5' o SELECT (0x18)
	call 0009fh		;9ecc   ; BIOS CHGET - One character input (waiting)
	and a			;9ecf
	cp 031h		;9ed0
	jr c,L_9ED8		;9ed2
	cp 036h		;9ed4
	jr c,L_9EDF		;9ed6
L_9ED8:
	cp 018h		;9ed8
	jr nz,L_9EC9		;9eda
	jp cambia_opcion		;9edc   ; -> La opcion 0xD90F: 5 ronda, 4 cinta/disco, 3 marcas, 1-2 editar
L_9EDF:
	call elige_ronda		;9edf   ; La ronda A ('1'-'5') del editor
	jr L_9EC9		;9ee2
elige_ronda:		; La ronda A ('1'-'5') del editor
	ld hl,018bdh		;9ee4   ; el numero de la ronda en la fila 5 columna 29
	push af			;9ee7
	call 0004dh		;9ee8   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: A en 0x18BD (pantalla, fila 5 columna 29)
	pop af			;9eeb
	sub 030h		;9eec
	ld (0d97ch),a		;9eee   ; 0xD97C: la ronda del editor
	call sitio_jugador		;9ef1   ; el jugador y el cofre de esa ronda en 0xDD45 y 0xDD46
	ld a,(hl)			;9ef4
	ld (0dd45h),a		;9ef5
	inc hl			;9ef8
	ld a,(hl)			;9ef9
	ld (0dd46h),a		;9efa
	jp editor_repinta		;9efd   ; -> La ronda del editor a las capas y a la pantalla
opcion_fichero:		; Opcion 4: el submenu de guardar y cargar (0xD914, 1-5)
	call flecha_opcion		;9f00   ; Borra la columna de flechas y pone 0x5E en la opcion 0xD90F
	call editor_menu		;9f03   ; El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
	call pinta_soporte		;9f06   ; El dibujo de cinta o de disco
	call cursores_fuera		;9f09   ; Los dos cursores a la fila 0x18
	ld a,005h		;9f0c   ; empieza en la opcion 5
	ld (0d914h),a		;9f0e   ; 0xD914: la opcion de ficheros
	call flecha_fichero		;9f11   ; La flecha del submenu de ficheros
L_9F14:
	call 0009fh		;9f14   ; BIOS CHGET - One character input (waiting) | SELECT sale; las demas teclas en la tabla 0x9F24
	cp 018h		;9f17
	jp z,cambia_opcion		;9f19   ; -> La opcion 0xD90F: 5 ronda, 4 cinta/disco, 3 marcas, 1-2 editar
	ld hl,09f24h		;9f1c
	call busca_tecla		;9f1f   ; Busca A en una tabla (tecla, rutina) hasta un 0 y salta
	jr L_9F14		;9f22

; ----------------------------------------------------------------------
; DATOS teclas_fichero: Teclas del submenu de ficheros (tecla, rutina): 0x1E
;   arriba, 0x1F abajo, 0x0D RETURN; 0 al final
;   0x9f24..0x9f2e  (10 bytes)
DATA_teclas_fichero:
	defb 01eh,02eh,09fh,01fh,038h,09fh,00dh,05ah,09fh,000h	; 9f24  ....8..Z..

; ======================================================================
; CODIGO 0x9f2e..0xa0dd  (431 bytes)
; ======================================================================


sube_fichero:		; Arriba en el submenu
	ld hl,0d914h		;9f2e   ; 0xD914: la opcion de ficheros
	dec (hl)			;9f31   ; de la 1 se pasa a la 5
	jr nz,pinta_fichero		;9f32   ; -> Repinta el submenu
	ld (hl),005h		;9f34
	jr pinta_fichero		;9f36   ; -> Repinta el submenu
baja_fichero:		; Abajo en el submenu
	ld hl,0d914h		;9f38   ; 0xD914: la opcion de ficheros
	inc (hl)			;9f3b   ; de la 5 a la 1
	ld a,(hl)			;9f3c
	cp 006h		;9f3d
	jr nz,pinta_fichero		;9f3f   ; -> Repinta el submenu
	ld (hl),001h		;9f41
pinta_fichero:		; Repinta el submenu
	call flecha_fichero		;9f43   ; La flecha del submenu de ficheros
L_9F46:
	call editor_menu		;9f46   ; El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
	call flecha_fichero		;9f49   ; La flecha del submenu de ficheros
	call pinta_soporte		;9f4c   ; El dibujo de cinta o de disco
	ld a,(0d914h)		;9f4f   ; al llegar a 1 (SAVE) o 2 (LOAD) se pide el nombre en seguida
	dec a			;9f52
	jr z,guarda		;9f53   ; -> Guardar: si faltan jugadores en alguna ronda, aviso; si no, pide el nombre y guarda
	dec a			;9f55
	jp z,carga		;9f56   ; -> Cargar: pide el nombre y carga
	ret			;9f59
return_fichero:		; RETURN: 3 cinta/disco, 4 lista del disco, 5 borrar todo (en 1 y 2 el nombre se pide nada mas llegar)
	call editor_menu		;9f5a   ; El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
	call flecha_fichero		;9f5d   ; La flecha del submenu de ficheros
	call pinta_soporte		;9f60   ; El dibujo de cinta o de disco
	ld a,(0d914h)		;9f63   ; 3: cinta o disco
	sub 003h		;9f66
	jr z,cambia_soporte		;9f68   ; -> Cambia entre cinta y disco (si hay disquetera)
	dec a			;9f6a
	jp z,lista_disco		;9f6b   ; -> Opcion 4: en SCREEN 1, los ficheros .PZL del disco; luego vuelve al editor
	dec a			;9f6e   ; 5: borrar las 5 rondas, si se contesta Y
	ret nz			;9f6f
	call pregunta_sn		;9f70   ; Pregunta (0xA0DD, 0xA0EC) y espera Y o N
	and a			;9f73
	jp z,editor_repinta		;9f74   ; -> La ronda del editor a las capas y a la pantalla
	call editor_borra_datos		;9f77   ; 0xD88A-0xD893 a 0xFF y 0xD87B-0xD889 a 0
	jp L_99B8		;9f7a
cambia_soporte:		; Cambia entre cinta y disco (si hay disquetera)
	ld a,(0d930h)		;9f7d   ; sin disquetera, siempre cinta
	and a			;9f80
	ret z			;9f81
	ld hl,0d931h		;9f82   ; 0xD931: el soporte (0 cinta, 1 disco)
	ld a,(hl)			;9f85
	xor 001h		;9f86
	ld (hl),a			;9f88
pinta_soporte:		; El dibujo de cinta o de disco
	ld hl,019dbh		;9f89   ; 2x2 caracteres desde 0xF0 (cinta) o 0xF4 (disco) en la fila 14 columna 27
	ld a,(0d931h)		;9f8c   ; 0xD931: el soporte (0 cinta, 1 disco)
	add a,a			;9f8f
	add a,a			;9f90
	add a,0f0h		;9f91
	call dos_seguidos_vram		;9f93   ; A y A + 1 en la VRAM HL y HL + 1
	ld bc,0001fh		;9f96
	add hl,bc			;9f99
dos_seguidos_vram:		; A y A + 1 en la VRAM HL y HL + 1
	call 0004dh		;9f9a   ; BIOS WRTVRM - Writes data in VRAM
	inc a			;9f9d
	inc hl			;9f9e
	call 0004dh		;9f9f   ; BIOS WRTVRM - Writes data in VRAM
	inc a			;9fa2
	ret			;9fa3
guarda:		; Guardar: si faltan jugadores en alguna ronda, aviso; si no, pide el nombre y guarda
	ld hl,0d88ah		;9fa4   ; los 10 bytes de jugador y cofre de las 5 rondas
	ld b,00ah		;9fa7
	call busca_ff		;9fa9   ; B veces: si algun byte es 0xFF (sin poner)
	ld a,b			;9fac
	and a			;9fad
	jr z,L_9FCF		;9fae
aviso_incompleto:		; El aviso de ronda sin jugador o sin cofre
	ld hl,01a39h		;9fb0   ; "ERROR:" y "NO PLAYER OR CHEST"
	ld de,0aa91h		;9fb3
	ld bc,01c07h		;9fb6
	call texto_bloque		;9fb9   ; B caracteres de DE en filas de C, desde la VRAM HL
	ld hl,01ab9h		;9fbc   ; 0x1AB9: pantalla, fila 21 columna 25
	ld de,0aaadh		;9fbf
	ld bc,01507h		;9fc2
	jp texto_bloque		;9fc5   ; -> B caracteres de DE en filas de C, desde la VRAM HL
busca_ff:		; B veces: si algun byte es 0xFF (sin poner)
	ld a,(hl)			;9fc8   ; un 0xFF: Z con B distinto de 0
	inc a			;9fc9
	ret z			;9fca
	inc hl			;9fcb   ; el siguiente
	djnz busca_ff		;9fcc
	ret			;9fce
L_9FCF:
	call pide_nombre		;9fcf   ; con nombre (RETURN): empaqueta y graba
	and a			;9fd2
	jp nz,guarda_rondas		;9fd3   ; -> Empaqueta las 5 rondas en 0xD5F8 y las graba (0xA59F)
L_9FD6:
	ld a,c			;9fd6   ; sin nombre: arriba y abajo mueven el submenu, SELECT sale
	cp 01eh		;9fd7
	jp z,sube_fichero		;9fd9   ; -> Arriba en el submenu
	cp 01fh		;9fdc
	jp z,baja_fichero		;9fde   ; -> Abajo en el submenu
	pop hl			;9fe1   ; se tira la vuelta: SELECT cambia de opcion
	jp cambia_opcion		;9fe2   ; -> La opcion 0xD90F: 5 ronda, 4 cinta/disco, 3 marcas, 1-2 editar
carga:		; Cargar: pide el nombre y carga
	call pide_nombre		;9fe5   ; Lee un nombre de hasta 6 letras con el teclado; RETURN lo copia a FILNAM (0xF866)
	and a			;9fe8
	jr z,L_9FD6		;9fe9
	call carga_rondas		;9feb   ; carga y vuelve a pintar la ronda
	call editor_repinta		;9fee   ; La ronda del editor a las capas y a la pantalla
	jp L_9F46		;9ff1
pide_nombre:		; Lee un nombre de hasta 6 letras con el teclado; RETURN lo copia a FILNAM (0xF866)
	ld b,006h		;9ff4   ; 6 espacios en el nombre
	ld a,020h		;9ff6
	ld de,0d926h		;9ff8
L_9FFB:
	ld (de),a			;9ffb
	inc de			;9ffc
	djnz L_9FFB		;9ffd
	ld hl,01a79h		;9fff   ; el nombre en la fila 19 columna 25; B = 7 mientras no hay letras
	ld de,0d926h		;a002
	ld b,007h		;a005
L_A007:
	call sin_tecla_cap		;a007   ; Quita el modo KANA: la luz (bit 7 del registro 15 del PSG) y KANAST (0xFCAC)
	call 0009fh		;a00a   ; BIOS CHGET - One character input (waiting)
	ld c,a			;a00d   ; digitos, mayusculas y minusculas valen; DEL y BS borran
	cp 030h		;a00e   ; menos de '0': otra tecla
	jr c,L_A02A		;a010
	cp 03ah		;a012   ; '0'-'9'
	jr c,L_A046		;a014
	cp 041h		;a016   ; 'A'-'Z'
	jr c,L_A02A		;a018
	cp 05bh		;a01a
	jr c,L_A050		;a01c
	cp 061h		;a01e   ; 'a'-'z'
	jr c,L_A02A		;a020
	cp 07bh		;a022
	jr c,L_A04E		;a024
	cp 07fh		;a026   ; DEL
	jr z,L_A060		;a028
L_A02A:
	cp 008h		;a02a   ; BS
	jr z,L_A060		;a02c
	cp 00dh		;a02e   ; RETURN acaba
	jr z,L_A077		;a030
	ld a,b			;a032   ; sin letras: arriba, abajo y SELECT salen con A = 0
	sub 007h		;a033
	jr nz,L_A007		;a035
	ld a,c			;a037
	cp 01eh		;a038
	jr z,L_A044		;a03a
	cp 01fh		;a03c
	jr z,L_A044		;a03e
	cp 018h		;a040
	jr nz,L_A007		;a042
L_A044:
	xor a			;a044
	ret			;a045
L_A046:
	ld a,b			;a046   ; un digito no puede ir el primero
	sub 007h		;a047
	jr z,L_A007		;a049
	ld a,c			;a04b
	jr L_A050		;a04c
L_A04E:
	sub 020h		;a04e   ; minuscula a mayuscula
L_A050:
	djnz L_A057		;a050   ; con 6 letras no caben mas
	ld b,001h		;a052
	jp L_A007		;a054
L_A057:
	ld (de),a			;a057   ; la letra al nombre y a la pantalla
	inc de			;a058
	call 0004dh		;a059   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a05c
	jp L_A007		;a05d
L_A060:
	inc b			;a060   ; borrar: una letra atras, si hay
	ld a,b			;a061
	sub 008h		;a062
	jr z,L_A073		;a064
	ld a,020h		;a066
	dec de			;a068
	ld (de),a			;a069
	dec hl			;a06a
	ld a,021h		;a06b   ; 0x21 en la pantalla tapa la letra borrada
	call 0004dh		;a06d   ; BIOS WRTVRM - Writes data in VRAM
	jp L_A007		;a070
L_A073:
	dec b			;a073
	jp L_A007		;a074
L_A077:
	ld hl,0d926h		;a077   ; el nombre a FILNAM (0xF866): 6 letras y 2 espacios
	ld de,0f866h		;a07a
	ld bc,00006h		;a07d
	ldir		;a080
	ld a,020h		;a082
	ld (0f86ch),a		;a084
	ld (0f86dh),a		;a087
	ld a,0ffh		;a08a   ; A = 0xFF: hay nombre
	ret			;a08c
sin_tecla_cap:		; Quita el modo KANA: la luz (bit 7 del registro 15 del PSG) y KANAST (0xFCAC)
	push de			;a08d
	push af			;a08e
	ld a,00fh		;a08f   ; el bit 7 del registro 15 a 1: la luz KANA apagada
	call 00096h		;a091   ; BIOS RDPSG - Reads value from PSG-register
	or 080h		;a094
	ld e,a			;a096
	ld a,00fh		;a097
	call 00093h		;a099   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;a09c   ; KANAST a 0: se escribe en letras latinas
	ld (0fcach),a		;a09d
	pop af			;a0a0
	pop de			;a0a1
	ret			;a0a2
pregunta_sn:		; Pregunta (0xA0DD, 0xA0EC) y espera Y o N
	ld de,0a0ddh		;a0a3   ; "ARE YOU SURE" en la fila 10 columna 4 y "Y OR N" en la fila 11 columna 16
	ld hl,01944h		;a0a6   ; 0x1944: pantalla, fila 10 columna 4
	call texto_0		;a0a9   ; Texto de DE hasta un 0 en la VRAM HL
	ld de,0a0ech		;a0ac
	ld hl,01970h		;a0af   ; 0x1970: pantalla, fila 11 columna 16
	call texto_0		;a0b2   ; Texto de DE hasta un 0 en la VRAM HL
L_A0B5:
	call sin_tecla_cap		;a0b5   ; mientras no hay tecla, el cursor parpadea
	call editor_parpadeo		;a0b8   ; Cada cuadro, el color del cursor cambia
	call 0009ch		;a0bb   ; BIOS CHSNS - Tests the status of the keyboard buffer
	jr z,L_A0B5		;a0be
	call 0009fh		;a0c0   ; BIOS CHGET - One character input (waiting)
	cp 059h		;a0c3   ; Y o y: A distinto de 0
	ret z			;a0c5
	cp 079h		;a0c6
	ret z			;a0c8
	cp 04eh		;a0c9
	jr z,L_A0D1		;a0cb
	cp 06eh		;a0cd
	jr nz,L_A0B5		;a0cf
L_A0D1:
	xor a			;a0d1   ; N o n: A = 0
	ret			;a0d2
texto_0:		; Texto de DE hasta un 0 en la VRAM HL
	ld a,(de)			;a0d3
	and a			;a0d4
	ret z			;a0d5
	call 0004dh		;a0d6   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a0d9
	inc de			;a0da
	jr texto_0		;a0db   ; -> Texto de DE hasta un 0 en la VRAM HL

; ----------------------------------------------------------------------
; DATOS textos_pregunta: "ARE YOU SURE" y "(Y/N)"
;   0xa0dd..0xa0f5  (24 bytes)
DATA_textos_pregunta:
	defb 020h,041h,052h,045h,020h,059h,04fh,055h,020h,053h,055h,052h,045h,020h,000h,020h	; a0dd   ARE YOU SURE . 
	defb 059h,020h,04fh,052h,020h,04eh,020h,000h	; a0ed  Y OR N .

; ======================================================================
; CODIGO 0xa0f5..0xa141  (76 bytes)
; ======================================================================


flecha_fichero:		; La flecha del submenu de ficheros
	ld hl,018f9h		;a0f5   ; 0x18F9: pantalla, fila 7 columna 25
	call borra_columna		;a0f8   ; 5 filas de la columna HL a 0
	ld a,(0d914h)		;a0fb   ; la flecha en la fila de la opcion de ficheros
	ld hl,018f9h		;a0fe   ; 0x18F9: pantalla, fila 7 columna 25
	jp L_9B22		;a101
opcion_marcas:		; Opcion 3: las marcas de la ronda con el teclado (tabla 0xA141)
	call flecha_opcion		;a104   ; Borra la columna de flechas y pone 0x5E en la opcion 0xD90F
	call editor_menu		;a107   ; El menu del editor segun la opcion 0xD90F (texto de la tabla 0x9B00), en 0x18F9
	call ajusta_marcas		;a10a   ; ninguna marca por encima de los corazones de la ronda
	call dibuja_marcas_editor		;a10d   ; Los dibujos de las 3 marcas segun su tipo: 0x00 nada, 0x40 pieza 0x04, 0x80 flecha 0x10...
	ld hl,01b08h		;a110   ; el cursor de las marcas (0xD915) en la fila 8 columna 0x1B
	ld (0d915h),hl		;a113   ; 0xD915: el cursor de la paleta: fila
	ld hl,01a0fh		;a116   ; el de los tipos (0xD917) en la fila 0x0F columna 0x1A
	ld (0d917h),hl		;a119   ; 0xD917: el cursor del campo: fila
	call editor_sprites		;a11c   ; Los dos cursores (0xD915, 0xD917) a sprites
L_A11F:
	call 00156h		;a11f   ; BIOS KILBUF - Clears keyboard buffer | espera una tecla con el cursor parpadeando
L_A122:
	call 0009ch		;a122   ; BIOS CHSNS - Tests the status of the keyboard buffer
	jr nz,L_A12C		;a125
	call editor_parpadeo		;a127   ; Cada cuadro, el color del cursor cambia
	jr L_A122		;a12a
L_A12C:
	call 0009fh		;a12c   ; BIOS CHGET - One character input (waiting)
	cp 018h		;a12f   ; SELECT sale; las demas en la tabla 0xA141
	jr nz,L_A139		;a131
	call cursores_fuera		;a133   ; Los dos cursores a la fila 0x18
	jp cambia_opcion		;a136   ; -> La opcion 0xD90F: 5 ronda, 4 cinta/disco, 3 marcas, 1-2 editar
L_A139:
	ld hl,0a141h		;a139
	call busca_tecla		;a13c   ; Busca A en una tabla (tecla, rutina) hasta un 0 y salta
	jr L_A11F		;a13f

; ----------------------------------------------------------------------
; DATOS teclas_marcas: Las teclas de la opcion de marcas
;   0xa141..0xa151  (16 bytes)
DATA_teclas_marcas:
	defb 01eh,051h,0a1h,01fh,063h,0a1h,01ch,097h,0a1h,01dh,0a9h,0a1h,020h,0a8h,0a2h,000h	; a141  .Q..c....... ...

; ======================================================================
; CODIGO 0xa151..0xa720  (1487 bytes)
; ======================================================================


marcas_arriba:		; Arriba: el cursor de los tipos (filas 0x0F-0x11); con SHIFT, el de las 3 marcas
	call shift		;a151   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr z,marcas_arriba_shift		;a154   ; -> Con SHIFT, el otro cursor arriba
	ld a,(0d917h)		;a156   ; filas 0x0F y 0x11
	sub 002h		;a159
	cp 00dh		;a15b
	jr nz,L_A173		;a15d
	ld a,011h		;a15f
	jr L_A173		;a161
marcas_abajo:		; Abajo: el cursor de los tipos; con SHIFT, el de las 3 marcas (filas 8, 10, 12)
	call shift		;a163   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr z,marcas_abajo_shift		;a166   ; -> Con SHIFT, abajo
	ld a,(0d917h)		;a168   ; 0xD917: el cursor del campo: fila
	add a,002h		;a16b
	cp 013h		;a16d
	jr nz,L_A173		;a16f
	ld a,00fh		;a171
L_A173:
	ld (0d917h),a		;a173   ; 0xD917: el cursor del campo: fila
	jp editor_sprites		;a176   ; -> Los dos cursores (0xD915, 0xD917) a sprites
marcas_arriba_shift:		; Con SHIFT, el otro cursor arriba
	ld a,(0d915h)		;a179   ; filas 8, 10 y 12
	sub 002h		;a17c
	cp 006h		;a17e
	jr nz,L_A191		;a180
	ld a,00ch		;a182
	jr L_A191		;a184
marcas_abajo_shift:		; Con SHIFT, abajo
	ld a,(0d915h)		;a186   ; 0xD915: el cursor de la paleta: fila
	add a,002h		;a189
	cp 00eh		;a18b
	jr nz,L_A191		;a18d
	ld a,008h		;a18f
L_A191:
	ld (0d915h),a		;a191   ; 0xD915: el cursor de la paleta: fila
	jp editor_sprites		;a194   ; -> Los dos cursores (0xD915, 0xD917) a sprites
marcas_derecha:		; Derecha: el cursor de los tipos (columnas 0x1A-0x1C); con SHIFT, el numero de la marca + 1
	call shift		;a197   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr z,marca_mas		;a19a   ; -> El numero de la marca + 1 (hasta los corazones que hay)
	ld a,(0d918h)		;a19c   ; columnas 0x1A y 0x1C
	add a,002h		;a19f
	cp 01eh		;a1a1
	jr nz,L_A1B9		;a1a3
	ld a,01ah		;a1a5
	jr L_A1B9		;a1a7
marcas_izquierda:		; Izquierda: el cursor de los tipos; con SHIFT, el numero de la marca - 1
	call shift		;a1a9   ; NZ si SHIFT no esta pulsado (fila 6, bit 0)
	jr z,marca_menos		;a1ac   ; -> El numero de la marca - 1
	ld a,(0d918h)		;a1ae   ; 0xD918: el cursor del campo: columna
	sub 002h		;a1b1
	cp 018h		;a1b3
	jr nz,L_A1B9		;a1b5
	ld a,01ch		;a1b7
L_A1B9:
	ld (0d918h),a		;a1b9   ; 0xD918: el cursor del campo: columna
	jp editor_sprites		;a1bc   ; -> Los dos cursores (0xD915, 0xD917) a sprites
marca_mas:		; El numero de la marca + 1 (hasta los corazones que hay)
	call marca_elegida		;a1bf   ; HL = la marca de la ronda en la que esta el cursor
	push hl			;a1c2
	ld a,(hl)			;a1c3   ; el numero (bits 0-5) + 1
	and 03fh		;a1c4
	inc a			;a1c6
	push af			;a1c7
	call cuenta_a8		;a1c8   ; los corazones de la ronda: los de 2 disparos (0xA8) y los normales (0x40)
	push bc			;a1cb
	call cuenta_40		;a1cc   ; B = cuantas piezas 0x40 hay en la ronda
	pop af			;a1cf
	add a,b			;a1d0
	ld b,a			;a1d1
	pop af			;a1d2
	cp b			;a1d3   ; no puede pasar de ellos
	jr c,L_A1E5		;a1d4
	ld a,b			;a1d6
	jr L_A1E5		;a1d7
marca_menos:		; El numero de la marca - 1
	call marca_elegida		;a1d9   ; HL = la marca de la ronda en la que esta el cursor
	push hl			;a1dc
	ld a,(hl)			;a1dd
	and 03fh		;a1de
	sub 001h		;a1e0   ; no baja de 0
	jr nc,L_A1E5		;a1e2
	xor a			;a1e4
L_A1E5:
	pop hl			;a1e5   ; el tipo (bits 6-7) se queda
	ld b,a			;a1e6
	ld a,(hl)			;a1e7
	and 0c0h		;a1e8
	or b			;a1ea
	ld (hl),a			;a1eb
pinta_numeros:		; Los numeros de las 3 marcas
	call marcas_ronda		;a1ec   ; HL = las 3 marcas de la ronda
	ex de,hl			;a1ef
	ld hl,0191eh		;a1f0   ; los 3 numeros en la columna 30 desde la fila 8, cada 2 filas
L_A1F3:
	ld b,000h		;a1f3
	ld a,(de)			;a1f5
	and 03fh		;a1f6
L_A1F8:
	sub 00ah		;a1f8   ; las decenas en B
	jr c,L_A200		;a1fa
	inc b			;a1fc
	jp L_A1F8		;a1fd
L_A200:
	add a,00ah		;a200
	call dos_cifras		;a202   ; Dos cifras en la VRAM
	inc de			;a205
	ld bc,00041h		;a206   ; dos filas abajo y una columna a la derecha (0x41): la cifra de las decenas va delante
	add hl,bc			;a209
	ld a,l			;a20a
	sub 0deh		;a20b   ; hasta la direccion 0x19DE (despues de la tercera)
	ret z			;a20d
	jr L_A1F3		;a20e
dos_cifras:		; Dos cifras en la VRAM
	add a,030h		;a210   ; las unidades y, a la izquierda, las decenas
	call 0004dh		;a212   ; BIOS WRTVRM - Writes data in VRAM
	dec hl			;a215
	ld a,b			;a216
	add a,030h		;a217
	jp 0004dh		;a219   ; BIOS WRTVRM - Writes data in VRAM
ajusta_marcas:		; Las marcas no pueden pasar del numero de corazones
	call marcas_ronda		;a21c   ; HL = las 3 marcas de la ronda
	ld b,003h		;a21f
L_A221:
	push bc			;a221
	push hl			;a222
	call cuenta_a8		;a223   ; los corazones de la ronda
	push bc			;a226
	call cuenta_40		;a227   ; B = cuantas piezas 0x40 hay en la ronda
	pop af			;a22a
	add a,b			;a22b
	ld b,a			;a22c
	pop hl			;a22d
	ld a,(hl)			;a22e
	and 0c0h		;a22f   ; una marca sin tipo se queda a 0
	jr nz,L_A237		;a231
	xor a			;a233
	ld (hl),a			;a234
	jr L_A242		;a235
L_A237:
	ld a,(hl)			;a237   ; con tipo: el numero no pasa de los corazones
	and 03fh		;a238
	cp b			;a23a
	jr c,L_A242		;a23b
	ld a,(hl)			;a23d
	and 0c0h		;a23e
	or b			;a240
	ld (hl),a			;a241
L_A242:
	inc hl			;a242   ; la marca siguiente
	pop bc			;a243
	djnz L_A221		;a244   ; las 3
	ld bc,00003h		;a246   ; vuelve a la primera marca
	and a			;a249
	sbc hl,bc		;a24a
	ld a,(hl)			;a24c   ; la 1a con la 2a: se cambian si la 1a esta vacia o la 2a (no vacia) va antes
	and 03fh		;a24d
	ld b,a			;a24f
	ld a,(hl)			;a250
	inc hl			;a251
	and a			;a252
	jr z,L_A25E		;a253
	ld a,(hl)			;a255
	and a			;a256
	jr z,L_A268		;a257
	and 03fh		;a259
	cp b			;a25b
	jr nc,L_A268		;a25c
L_A25E:
	ld a,(hl)			;a25e   ; ordena las 3 marcas de menor a mayor (las vacias al final)
	ld c,a			;a25f
	dec hl			;a260
	ld a,(hl)			;a261
	push af			;a262
	ld a,c			;a263
	ld (hl),a			;a264
	pop af			;a265
	inc hl			;a266
	ld (hl),a			;a267
L_A268:
	dec hl			;a268   ; la 1a con la 3a, igual
	ld a,(hl)			;a269
	and 03fh		;a26a
	ld b,a			;a26c
	ld a,(hl)			;a26d   ; el numero de la 1a
	inc hl			;a26e
	inc hl			;a26f
	and a			;a270
	jr z,L_A27C		;a271
	ld a,(hl)			;a273   ; la 3a vacia: no se cambia
	and a			;a274
	jr z,L_A288		;a275
	and 03fh		;a277
	cp b			;a279
	jr nc,L_A288		;a27a
L_A27C:
	ld a,(hl)			;a27c   ; se cambian la 1a y la 3a
	ld c,a			;a27d
	dec hl			;a27e
	dec hl			;a27f
	ld a,(hl)			;a280
	push af			;a281
	ld a,c			;a282
	ld (hl),a			;a283
	inc hl			;a284   ; la 3a en su sitio
	inc hl			;a285
	pop af			;a286
	ld (hl),a			;a287
L_A288:
	ld a,(hl)			;a288   ; la 2a con la 3a: si la 3a esta vacia, ya esta
	and a			;a289
	jp z,pinta_numeros		;a28a   ; -> Los numeros de las 3 marcas
	and 03fh		;a28d
	ld b,a			;a28f
	dec hl			;a290
	ld a,(hl)			;a291
	and a			;a292
	jr z,L_A29B		;a293
	and 03fh		;a295
	cp b			;a297
	jp c,pinta_numeros		;a298   ; -> Los numeros de las 3 marcas
L_A29B:
	ld a,(hl)			;a29b   ; se cambian: las vacias quedan al final
	ld c,a			;a29c
	inc hl			;a29d
	ld a,(hl)			;a29e
	push af			;a29f
	ld a,c			;a2a0
	ld (hl),a			;a2a1
	dec hl			;a2a2
	pop af			;a2a3
	ld (hl),a			;a2a4
	jp pinta_numeros		;a2a5   ; -> Los numeros de las 3 marcas
marcas_tipo:		; RETURN en las marcas: el tipo (bits 6-7) segun la casilla del cursor de abajo
	ld a,(0d918h)		;a2a8   ; el tipo segun la casilla del cursor: columna 0x1A fila 0x0F nada, fila 0x11 puente (0x40)
	cp 01ch		;a2ab
	jr z,L_A2C0		;a2ad
	ld a,(0d917h)		;a2af   ; 0xD917: el cursor del campo: fila
	cp 00fh		;a2b2
	jr z,L_A2BB		;a2b4
	ld c,040h		;a2b6
	jp L_A2CE		;a2b8
L_A2BB:
	ld c,000h		;a2bb
	jp L_A2CE		;a2bd
L_A2C0:
	ld a,(0d917h)		;a2c0   ; columna 0x1C: fila 0x0F flecha (0x80), fila 0x11 bloque (0xC0)
	cp 00fh		;a2c3
	jr z,L_A2CC		;a2c5
	ld c,0c0h		;a2c7
	jp L_A2CE		;a2c9
L_A2CC:
	ld c,080h		;a2cc
L_A2CE:
	call marca_elegida		;a2ce   ; HL = la marca de la ronda en la que esta el cursor
	ld a,(hl)			;a2d1   ; el numero se queda, el tipo cambia
	and 03fh		;a2d2
	or c			;a2d4
	ld (hl),a			;a2d5
	jp dibuja_marcas_editor		;a2d6   ; -> Los dibujos de las 3 marcas segun su tipo: 0x00 nada, 0x40 pieza 0x04, 0x80 flecha 0x10...
marca_elegida:		; HL = la marca de la ronda en la que esta el cursor
	call marcas_ronda		;a2d9   ; HL = las 3 marcas de la ronda
	ld a,(0d915h)		;a2dc   ; la fila del cursor de las marcas: 8, 10 o 12
	cp 008h		;a2df
	ret z			;a2e1
	cp 00ah		;a2e2
	jr z,L_A2E7		;a2e4
	inc hl			;a2e6
L_A2E7:
	inc hl			;a2e7
	ret			;a2e8
dibuja_marcas_editor:		; Los dibujos de las 3 marcas segun su tipo: 0x00 nada, 0x40 pieza 0x04, 0x80 flecha 0x10, 0xC0 bloque 0x74
	call marcas_ronda		;a2e9   ; HL = las 3 marcas de la ronda
	ld b,003h		;a2ec
L_A2EE:
	push hl			;a2ee
	push bc			;a2ef
	ld a,(hl)			;a2f0
	ld hl,0199bh		;a2f1   ; la marca n en la fila 12 - 2 (3 - n) columna 27
	ld de,00040h		;a2f4
L_A2F7:
	dec b			;a2f7
	jr z,L_A300		;a2f8
	and a			;a2fa
	sbc hl,de		;a2fb
	jp L_A2F7		;a2fd
L_A300:
	and 0c0h		;a300   ; su dibujo: nada, puente (0x04, tabla 0xAB70), flecha (0x10, tabla 0xABA6) o bloque (0x74)
	jr z,L_A321		;a302
	cp 040h		;a304
	jr z,L_A31A		;a306
	cp 080h		;a308
	jr z,L_A313		;a30a
	ld de,0aaf2h		;a30c
	ld b,074h		;a30f
	jr L_A326		;a311
L_A313:
	ld de,0aba6h		;a313
	ld b,010h		;a316
	jr L_A326		;a318
L_A31A:
	ld de,0ab70h		;a31a
	ld b,004h		;a31d
	jr L_A326		;a31f
L_A321:
	ld de,0aad7h		;a321
	ld b,000h		;a324
L_A326:
	call dibuja_marca		;a326   ; Busca la pieza B en la tabla DE (5 bytes) y la dibuja
	pop bc			;a329
	pop hl			;a32a
	inc hl			;a32b   ; la marca siguiente
	djnz L_A2EE		;a32c
	ret			;a32e
esconde_cursores:		; Guarda los dos cursores (0xD922) y los saca de la pantalla
	ld hl,(0d915h)		;a32f   ; 0xD915: el cursor de la paleta: fila
	ld (0d922h),hl		;a332   ; 0xD922: los cursores guardados
	ld hl,(0d917h)		;a335   ; 0xD917: el cursor del campo: fila
	ld (0d924h),hl		;a338
cursores_fuera:		; Los dos cursores a la fila 0x18
	ld a,018h		;a33b   ; fila 0x18: debajo de la pantalla
	ld (0d915h),a		;a33d   ; 0xD915: el cursor de la paleta: fila
	ld (0d917h),a		;a340   ; 0xD917: el cursor del campo: fila
	jp editor_sprites		;a343   ; -> Los dos cursores (0xD915, 0xD917) a sprites
recupera_cursores:		; Los cursores guardados en 0xD922 vuelven
	ld hl,(0d922h)		;a346   ; 0xD922: los cursores guardados
	ld (0d915h),hl		;a349   ; 0xD915: el cursor de la paleta: fila
	ld hl,(0d924h)		;a34c
	ld (0d917h),hl		;a34f   ; 0xD917: el cursor del campo: fila
	jp editor_sprites		;a352   ; -> Los dos cursores (0xD915, 0xD917) a sprites
cuenta_a8:		; B = cuantas piezas 0xA8 hay en la ronda del editor
	ld c,0a8h		;a355
	jr L_A35B		;a357
cuenta_40:		; B = cuantas piezas 0x40 hay en la ronda
	ld c,040h		;a359
L_A35B:
	call ronda_editor		;a35b   ; HL = la ronda 0xD97C del editor en 0xC000 (tabla 0x9E7F)
cuenta_pieza:		; B = cuantas veces sale C en HL hasta un 0xFF
	ld b,000h		;a35e
cuenta_desde_hl:		; B + cuantas veces sale C desde HL hasta el 0xFF
	ld a,(hl)			;a360
	cp 0ffh		;a361   ; 0xFF: fin
	ret z			;a363
	cp c			;a364   ; uno mas si es C
	jr nz,L_A368		;a365
	inc b			;a367
L_A368:
	inc hl			;a368
	jr cuenta_desde_hl		;a369   ; -> B + cuantas veces sale C desde HL hasta el 0xFF
guarda_rondas:		; Empaqueta las 5 rondas en 0xD5F8 y las graba (0xA59F)
	call empaqueta_rondas		;a36b   ; Las 5 rondas del editor, empaquetadas una tras otra en 0xD5F8
	ld hl,0d5f8h		;a36e   ; 0xD5F8: las rondas 1-5 (copia en RAM) y el buffer del fichero
	ld de,(0dd4bh)		;a371   ; 0xDD4B: el final de lo empaquetado
	call graba		;a375   ; Graba de HL a DE: en cinta con el BSAVE del BASIC (0x6FD7), en disco como fichero BSAVE
	jp L_9F46		;a378
empaqueta_rondas:		; Las 5 rondas del editor, empaquetadas una tras otra en 0xD5F8
	ld hl,0d5f8h		;a37b   ; 0xD5F8: las rondas 1-5 (copia en RAM) y el buffer del fichero
	ld (0dd4bh),hl		;a37e
	ld hl,0d87bh		;a381   ; 0xDD47: las marcas de la ronda que toca; 0xDD49: lo que falta hasta su jugador y cofre
	ld (0dd47h),hl		;a384
	ld hl,0000ch		;a387
	ld (0dd49h),hl		;a38a
	ld hl,0c000h		;a38d   ; las 5 rondas del editor: 0xC000, 0xC07A, 0xC0F4, 0xC16E y 0xC1E8 (122 bytes cada una)
	call empaqueta_ronda		;a390   ; Una ronda: sus 3 marcas, el jugador y el cofre, y las casillas empaquetadas
	ld hl,0c07ah		;a393
	call empaqueta_ronda		;a396   ; Una ronda: sus 3 marcas, el jugador y el cofre, y las casillas empaquetadas
	ld hl,0c0f4h		;a399
	call empaqueta_ronda		;a39c   ; Una ronda: sus 3 marcas, el jugador y el cofre, y las casillas empaquetadas
	ld hl,0c16eh		;a39f
	call empaqueta_ronda		;a3a2   ; Una ronda: sus 3 marcas, el jugador y el cofre, y las casillas empaquetadas
	ld hl,0c1e8h		;a3a5
empaqueta_ronda:		; Una ronda: sus 3 marcas, el jugador y el cofre, y las casillas empaquetadas
	call empaqueta_mejor		;a3a8   ; Empaqueta por filas y por columnas y se queda con lo que ocupe menos
	ld hl,(0dd4bh)		;a3ab
	ld de,(0dd47h)		;a3ae
	ld bc,(0dd49h)		;a3b2
	call copia_ronda_paquete		;a3b6   ; Copia las 3 marcas, los 2 sitios y la ronda empaquetada al buffer 0xDD4B
	ld hl,(0dd47h)		;a3b9   ; la ronda siguiente: 3 marcas mas alla, y 1 menos de distancia (3 marcas menos, 2 sitios mas)
	inc hl			;a3bc
	inc hl			;a3bd
	inc hl			;a3be
	ld (0dd47h),hl		;a3bf
	ld hl,(0dd49h)		;a3c2
	dec hl			;a3c5
	ld (0dd49h),hl		;a3c6
	ret			;a3c9
empaqueta_mejor:		; Empaqueta por filas y por columnas y se queda con lo que ocupe menos
	ld de,0d895h		;a3ca   ; 0xD895: la ronda empaquetada
	call por_columnas		;a3cd   ; Igual bajando por columnas (11 x 11); la longitud con el bit 7 puesto
	ld de,0d895h		;a3d0   ; 0xD895: la ronda empaquetada
	call por_filas		;a3d3   ; Repeticiones seguidas (hasta 8): pieza + cuenta-1 en un byte; deja la longitud en 0xD894
	ld a,(0d911h)		;a3d6   ; 0xD911 los pares por filas, 0xD912 por columnas: se queda el mas corto (con empate, por filas)
	ld c,a			;a3d9
	ld a,(0d912h)		;a3da
	and a			;a3dd
	cp c			;a3de
	ld c,000h		;a3df
	ret nc			;a3e1
	ld de,0d895h		;a3e2   ; por columnas es mas corto: se repite (por_filas piso 0xD895)
	jr por_columnas		;a3e5   ; -> Igual bajando por columnas (11 x 11); la longitud con el bit 7 puesto
por_filas:		; Repeticiones seguidas (hasta 8): pieza + cuenta-1 en un byte; deja la longitud en 0xD894
	push hl			;a3e7
	xor a			;a3e8
	ld (0d911h),a		;a3e9
	ld b,008h		;a3ec   ; hasta 8 iguales seguidas
	ld c,000h		;a3ee
L_A3F0:
	ld a,(hl)			;a3f0
	cp 0ffh		;a3f1
	jr z,L_A40D		;a3f3
L_A3F5:
	inc hl			;a3f5   ; cuenta las repeticiones
	cp (hl)			;a3f6
	jr nz,L_A3FD		;a3f7
	inc c			;a3f9
	djnz L_A3F5		;a3fa
	dec c			;a3fc
L_A3FD:
	add a,c			;a3fd   ; el par: el codigo (multiplo de 8) mas la cuenta - 1
	ld c,000h		;a3fe
	ld (de),a			;a400
	inc de			;a401
	ld a,(0d911h)		;a402
	inc a			;a405
	ld (0d911h),a		;a406
	ld b,008h		;a409
	jr L_A3F0		;a40b
L_A40D:
	ld a,(0d911h)		;a40d   ; la cantidad de pares
	ld (0d894h),a		;a410   ; 0xD894: la longitud empaquetada
	pop hl			;a413
	ret			;a414
por_columnas:		; Igual bajando por columnas (11 x 11); la longitud con el bit 7 puesto
	push hl			;a415
	ld b,00bh		;a416   ; 11 casillas por columna, 11 columnas (0xD913)
	xor a			;a418
	ld (0d912h),a		;a419
	ld a,00bh		;a41c
	ld (0d913h),a		;a41e
	ld c,000h		;a421
L_A423:
	ld a,(hl)			;a423
L_A424:
	push bc			;a424   ; la casilla de abajo: 11 bytes mas
	ld bc,0000bh		;a425   ; la casilla de abajo
	add hl,bc			;a428
	pop bc			;a429
	djnz L_A442		;a42a
	push de			;a42c   ; al acabar la columna, arriba de la siguiente (-120)
	ld de,00078h		;a42d   ; al acabar la columna, la de al lado
	and a			;a430
	sbc hl,de		;a431
	pop de			;a433
	ld b,00bh		;a434   ; otras 11 filas
	push af			;a436
	ld a,(0d913h)		;a437   ; una columna menos
	sub 001h		;a43a   ; acabadas las 11: el ultimo par
	jr z,L_A45F		;a43c
	ld (0d913h),a		;a43e
	pop af			;a441
L_A442:
	cp (hl)			;a442   ; igual: una repeticion mas, hasta 8
	jr nz,L_A451		;a443
	inc c			;a445   ; una repeticion mas
	push af			;a446
	ld a,c			;a447   ; hasta 8
	sub 008h		;a448
	jr z,L_A44F		;a44a
	pop af			;a44c
	jr L_A424		;a44d
L_A44F:
	pop af			;a44f   ; con 8, la cuenta queda en 7 (cuenta - 1)
	dec c			;a450
L_A451:
	add a,c			;a451   ; distinta: el par
	ld (de),a			;a452
	inc de			;a453
	ld c,000h		;a454
	ld a,(0d912h)		;a456
	inc a			;a459
	ld (0d912h),a		;a45a
	jr L_A423		;a45d
L_A45F:
	ld a,c			;a45f   ; el ultimo par
	sub 008h		;a460
	jr nz,L_A465		;a462
	dec c			;a464
L_A465:
	pop af			;a465
	add a,c			;a466
	ld (de),a			;a467
	ld a,(0d912h)		;a468
	inc a			;a46b
	ld (0d912h),a		;a46c
	pop hl			;a46f
	ld a,(0d912h)		;a470   ; la cantidad, con el bit 7: por columnas
	or 080h		;a473
	ld (0d894h),a		;a475   ; 0xD894: la longitud empaquetada
	ret			;a478
copia_ronda_paquete:		; Copia las 3 marcas, los 2 sitios y la ronda empaquetada al buffer 0xDD4B
	push bc			;a479
	ld b,003h		;a47a   ; las 3 marcas
	call copia_b		;a47c   ; B bytes de DE a HL
	ex de,hl			;a47f
	pop bc			;a480   ; el jugador y el cofre
	add hl,bc			;a481
	ex de,hl			;a482
	ld b,002h		;a483
	call copia_b		;a485   ; B bytes de DE a HL
	ld a,(0d894h)		;a488   ; la longitud (con el bit 7) y los pares
	ld (hl),a			;a48b
	and 07fh		;a48c
	ld b,a			;a48e
	inc hl			;a48f
	ld de,0d895h		;a490   ; 0xD895: la ronda empaquetada
	call copia_b		;a493   ; B bytes de DE a HL
	ld (0dd4bh),hl		;a496   ; 0xDD4B: donde va la ronda siguiente
	ret			;a499
copia_b:		; B bytes de DE a HL
	ld a,(de)			;a49a   ; un byte
	ld (hl),a			;a49b
	inc hl			;a49c
	inc de			;a49d
	djnz copia_b		;a49e   ; B veces
	ret			;a4a0
carga_rondas:		; Lee del soporte a 0xD5F8 y, si no hay error, desempaqueta
	ld hl,0d5f8h		;a4a1   ; 0xD5F8: las rondas 1-5 (copia en RAM) y el buffer del fichero
	call lee		;a4a4   ; Lee a HL: de cinta con las rutinas del BASIC o de disco
	ret c			;a4a7   ; con error (acarreo) no toca el editor
desempaqueta_rondas:		; Las 5 rondas de 0xD5F8 a las del editor (0xC000...)
	ld hl,0d5f8h		;a4a8   ; 0xD5F8: las rondas 1-5 (copia en RAM) y el buffer del fichero
	call desempaqueta_ronda		;a4ab   ; Las marcas a 0xD87B, el jugador y el cofre a 0xD88A y las casillas a DE
	jr desempaqueta_otras		;a4ae   ; -> Las rondas 2 a 5, con sus marcas y sitios detras de los de la 1
desempaqueta_ronda:		; Las marcas a 0xD87B, el jugador y el cofre a 0xD88A y las casillas a DE
	ld de,0d87bh		;a4b0   ; las 3 marcas de la ronda 1
	ld bc,00003h		;a4b3
	ldir		;a4b6
	ld de,0d88ah		;a4b8   ; su jugador y su cofre
	ld bc,00002h		;a4bb
	ldir		;a4be
	ld de,0c000h		;a4c0   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	jp desempaqueta_casillas		;a4c3   ; -> Byte de longitud (bit 7: por columnas) y pares pieza/cuenta (bits 0-2 = cuenta-1); 0xFF...
desempaqueta_otras:		; Las rondas 2 a 5, con sus marcas y sitios detras de los de la 1
	ld hl,0d87eh		;a4c6   ; las rondas 2-5: marcas desde 0xD87E y sitios desde 0xD88C
	ld (0dd47h),hl		;a4c9
	ld hl,0d88ch		;a4cc
	ld (0dd49h),hl		;a4cf
	ld de,0c07ah		;a4d2
	call desempaqueta_siguiente		;a4d5   ; Una ronda mas desde 0xDD4D
	ld de,0c0f4h		;a4d8
	call desempaqueta_siguiente		;a4db   ; Una ronda mas desde 0xDD4D
	ld de,0c16eh		;a4de
	call desempaqueta_siguiente		;a4e1   ; Una ronda mas desde 0xDD4D
	ld de,0c1e8h		;a4e4
desempaqueta_siguiente:		; Una ronda mas desde 0xDD4D
	push de			;a4e7
	ld hl,(0dd4dh)		;a4e8   ; 0xDD4D: por donde va lo empaquetado
	ld de,(0dd47h)		;a4eb
	ld bc,00003h		;a4ef
	ldir		;a4f2
	ld (0dd47h),de		;a4f4   ; los punteros avanzan para la ronda siguiente
	ld de,(0dd49h)		;a4f8
	ld bc,00002h		;a4fc
	ldir		;a4ff
	ld (0dd49h),de		;a501
	pop de			;a505
desempaqueta_casillas:		; Byte de longitud (bit 7: por columnas) y pares pieza/cuenta (bits 0-2 = cuenta-1); 0xFF al final
	ld a,(hl)			;a506   ; B = cuantos pares; bit 7: por columnas
	and 07fh		;a507
	ld b,a			;a509
	ld a,(hl)			;a50a
	inc hl			;a50b
	and 080h		;a50c
	jp z,L_A55C		;a50e
	push de			;a511   ; por columnas: 11 casillas hacia abajo (0xD912)
	ld a,00bh		;a512
	ld (0d912h),a		;a514
L_A517:
	ld a,(hl)			;a517   ; el par: la pieza (bits 3-7) cuenta veces (bits 0-2, + 1)
	and 007h		;a518
	ld c,a			;a51a
	inc c			;a51b
	ld a,(hl)			;a51c
	and 0f8h		;a51d
L_A51F:
	ld (de),a			;a51f   ; una casilla y la de abajo (+11)
	push bc			;a520
	ld bc,0000bh		;a521
	ex de,hl			;a524
	add hl,bc			;a525
	ex de,hl			;a526
	pop bc			;a527
	push af			;a528
	ld a,(0d912h)		;a529   ; al acabar la columna, arriba de la siguiente (-120)
	sub 001h		;a52c
	jr z,L_A548		;a52e
	ld (0d912h),a		;a530
	pop af			;a533
L_A534:
	dec c			;a534
	jr nz,L_A51F		;a535
	inc hl			;a537
	djnz L_A517		;a538
	ld (0dd4dh),hl		;a53a   ; 0xDD4D: la ronda siguiente
	pop de			;a53d
	ex de,hl			;a53e   ; el 0xFF de fin tras las 121 casillas
	ld bc,00079h		;a53f
	add hl,bc			;a542
	ex de,hl			;a543
	ld a,0ffh		;a544
	ld (de),a			;a546
	ret			;a547
L_A548:
	pop af			;a548
	push bc			;a549   ; DE - 120: arriba de la columna siguiente
	ld bc,00078h		;a54a
	ex de,hl			;a54d
	and a			;a54e
	sbc hl,bc		;a54f
	ex de,hl			;a551
	pop bc			;a552
	push af			;a553   ; otra vez 11 casillas
	ld a,00bh		;a554
	ld (0d912h),a		;a556
	pop af			;a559
	jr L_A534		;a55a
L_A55C:
	ld a,(hl)			;a55c   ; por filas: las casillas seguidas
	and 007h		;a55d
	ld c,a			;a55f
	inc c			;a560
	ld a,(hl)			;a561
	and 0f8h		;a562
L_A564:
	ld (de),a			;a564   ; la pieza C veces seguidas
	inc de			;a565
	dec c			;a566
	jr nz,L_A564		;a567
	inc hl			;a569   ; el par siguiente
	djnz L_A55C		;a56a
	ld (0dd4dh),hl		;a56c   ; 0xDD4D: la ronda siguiente
	ld a,0ffh		;a56f   ; el 0xFF de fin
	ld (de),a			;a571
	ret			;a572
prepara_soporte:		; El error de BASIC salta a 0xA7FF; con disquetera (H.PHYD no es RET) el DTA en 0xD957 y disco por defecto
	ld a,0f7h		;a573   ; un gancho de la BIOS (0xFEFD): RST 30h al slot del cartucho, a 0xA7FF
	ld (0fefdh),a		;a575
	ld a,(0fedbh)		;a578
	ld (0fefeh),a		;a57b
	ld hl,0a7ffh		;a57e
	ld (0feffh),hl		;a581
	ld a,(0ffa7h)		;a584   ; H.PHYD (0xFFA7) a RET: no hay disquetera
	cp 0c9h		;a587
	jr z,L_A597		;a589
	ld de,0d957h		;a58b   ; con disquetera: el DTA (BDOS 0x1A) en 0xD957, de 1 byte
	ld c,01ah		;a58e
	call 0f37dh		;a590
	ld a,001h		;a593
	jr L_A598		;a595
L_A597:
	xor a			;a597
L_A598:
	ld (0d931h),a		;a598   ; el soporte empieza en disco si lo hay
	ld (0d930h),a		;a59b   ; 0xD930: hay disquetera
	ret			;a59e
graba:		; Graba de HL a DE: en cinta con el BSAVE del BASIC (0x6FD7), en disco como fichero BSAVE
	ld (0d92ch),sp		;a59f   ; si el BASIC da error, 0xA7FF vuelve con esta pila
	ld (0d92eh),hl		;a5a3   ; 0xD92E: la direccion del fichero
	ld (0f87dh),de		;a5a6   ; el final en 0xF87D y la ejecucion (0xFCBF) a 0, como pide BSAVE
	ld hl,00000h		;a5aa
	ld (0fcbfh),hl		;a5ad
	ld a,(0d931h)		;a5b0   ; 0xD931: el soporte (0 cinta, 1 disco)
	and a			;a5b3
	jr nz,graba_disco		;a5b4   ; -> Crea el fichero y escribe la cabecera 0xFE, inicio, fin, ejecucion y los bytes
	call basic_pagina1		;a5b6   ; cinta: el BSAVE del BASIC a mitad (0x6FD7), con la vuelta y el principio en la pila
	ld hl,L_A5C5		;a5b9
	push hl			;a5bc
	ld hl,(0d92eh)		;a5bd   ; 0xD92E: la direccion del fichero
	push hl			;a5c0
	push hl			;a5c1
	jp 06fd7h		;a5c2
L_A5C5:
	call cartucho_pagina1		;a5c5   ; El cartucho en la pagina 1 (0x4000)
	call 000e7h		;a5c8   ; BIOS TAPIOF - Stops reading from the tape | para el motor de la cinta
L_A5CB:
	and a			;a5cb
	ret			;a5cc
graba_disco:		; Crea el fichero y escribe la cabecera 0xFE, inicio, fin, ejecucion y los bytes
	call crea_fichero		;a5cd   ; Borra (BDOS 0x13) y crea (BDOS 0x16) el fichero
	jr nz,L_A611		;a5d0
	ld a,0feh		;a5d2   ; disco: la cabecera de BSAVE: 0xFE, el principio, el final y la ejecucion
	call escribe_byte		;a5d4   ; Un byte al fichero (BDOS 0x26)
	ld hl,(0d92eh)		;a5d7   ; 0xD92E: la direccion del fichero
	ld a,l			;a5da
	call escribe_byte		;a5db   ; Un byte al fichero (BDOS 0x26)
	ld a,h			;a5de
	call escribe_byte		;a5df   ; Un byte al fichero (BDOS 0x26)
	ld hl,(0f87dh)		;a5e2
	ld a,l			;a5e5
	call escribe_byte		;a5e6   ; Un byte al fichero (BDOS 0x26)
	ld a,h			;a5e9
	call escribe_byte		;a5ea   ; Un byte al fichero (BDOS 0x26)
	ld hl,(0fcbfh)		;a5ed
	ld a,l			;a5f0
	call escribe_byte		;a5f1   ; Un byte al fichero (BDOS 0x26)
	ld a,h			;a5f4
	call escribe_byte		;a5f5   ; Un byte al fichero (BDOS 0x26)
	ld de,(0d92eh)		;a5f8   ; y los bytes, de uno en uno
	ld hl,(0f87dh)		;a5fc
	and a			;a5ff
	sbc hl,de		;a600
L_A602:
	ld a,(de)			;a602
	call escribe_byte		;a603   ; Un byte al fichero (BDOS 0x26)
	inc de			;a606
	dec hl			;a607
	ld a,l			;a608
	or h			;a609
	jr nz,L_A602		;a60a
	call cierra_fichero		;a60c   ; Cierra el fichero (BDOS 0x10)
	jr z,L_A5CB		;a60f
L_A611:
	scf			;a611   ; acarreo: error
	ret			;a612
escribe_byte:		; Un byte al fichero (BDOS 0x26)
	ld (0d957h),a		;a613   ; 0xD957: el byte del fichero
	push de			;a616
	push hl			;a617
	ld de,0d932h		;a618   ; BDOS 0x26 (escribir registros), 1 registro de 1 byte desde el DTA
	ld hl,00001h		;a61b
	ld c,026h		;a61e
	call 0f37dh		;a620
	and a			;a623
	pop hl			;a624
	pop de			;a625
	ret			;a626
lee:		; Lee a HL: de cinta con las rutinas del BASIC o de disco
	ld (0d92ch),sp		;a627   ; 0xD92C: la pila para volver de un error
	ld (0d92eh),hl		;a62b   ; 0xD92E: la direccion del fichero
	ld a,(0d931h)		;a62e   ; 0xD931: el soporte (0 cinta, 1 disco)
	and a			;a631
	jr nz,lee_disco		;a632   ; -> Abre el fichero, comprueba la cabecera 0xFE y lee hasta el final (sin pasar de 0xE000)
	call basic_pagina1		;a634   ; cinta: busca la cabecera y lee BC bytes con la rutina del BASIC (0x72D4)
	call cabecera_cinta		;a637   ; Busca en la cinta la cabecera de fichero binario (0xD0) y lee inicio, fin y ejecucion
L_A63A:
	push bc			;a63a
	call 072d4h		;a63b
	ld (hl),a			;a63e
	inc hl			;a63f
	pop bc			;a640
	and a			;a641
	dec bc			;a642
	ld a,c			;a643
	or b			;a644
	jr nz,L_A63A		;a645
	call 000e7h		;a647   ; BIOS TAPIOF - Stops reading from the tape
	call cartucho_pagina1		;a64a   ; El cartucho en la pagina 1 (0x4000)
	and a			;a64d
	ret			;a64e
L_A64F:
	scf			;a64f
	ret			;a650
lee_disco:		; Abre el fichero, comprueba la cabecera 0xFE y lee hasta el final (sin pasar de 0xE000)
	call abre_fichero		;a651   ; Abre el fichero (BDOS 0x0F) con registros de 1 byte
	jr nz,error_disco		;a654   ; disco: tiene que empezar por 0xFE (fichero BSAVE)
	ld de,(0d92eh)		;a656   ; 0xD92E: la direccion del fichero
	call lee_byte		;a65a   ; Un byte del fichero (BDOS 0x27) en A
	cp 0feh		;a65d
	jr nz,error_disco		;a65f   ; -> "ERROR: NO SUCH FILE" (u otro) y espera una tecla
	call lee_byte		;a661   ; el principio y el final no se usan
	call lee_byte		;a664   ; Un byte del fichero (BDOS 0x27) en A
	call lee_byte		;a667   ; Un byte del fichero (BDOS 0x27) en A
	call lee_byte		;a66a   ; Un byte del fichero (BDOS 0x27) en A
	call lee_byte		;a66d   ; la ejecucion: si es 0, el fichero va a 0xD5F8
	ld l,a			;a670
	call lee_byte		;a671   ; Un byte del fichero (BDOS 0x27) en A
	ld h,a			;a674
	ld (0fcbfh),hl		;a675
	or l			;a678
	jr nz,L_A67E		;a679
	ld de,0d5f8h		;a67b   ; 0xD5F8: las rondas 1-5 (copia en RAM) y el buffer del fichero
L_A67E:
	call lee_byte		;a67e   ; hasta el fin del fichero; si llega a 0xE000, error
	jr nz,L_A68F		;a681
	ld (de),a			;a683
	inc de			;a684
	ld hl,0e000h		;a685
	and a			;a688
	sbc hl,de		;a689
	jr z,L_A64F		;a68b
	jr L_A67E		;a68d
L_A68F:
	call cierra_fichero		;a68f   ; Cierra el fichero (BDOS 0x10)
	jp nz,L_A611		;a692
	and a			;a695
	ret			;a696
error_disco:		; "ERROR: NO SUCH FILE" (u otro) y espera una tecla
	ld hl,01a39h		;a697   ; "ERROR:" y "NO SUCH FILE"; espera una tecla
	ld de,0aa91h		;a69a
	ld c,007h		;a69d
	ld b,01ch		;a69f
	call texto_bloque		;a6a1   ; B caracteres de DE en filas de C, desde la VRAM HL
	ld hl,01ab9h		;a6a4   ; 0x1AB9: pantalla, fila 21 columna 25
	ld de,0aac2h		;a6a7
	ld c,007h		;a6aa
	ld b,015h		;a6ac
	call texto_bloque		;a6ae   ; B caracteres de DE en filas de C, desde la VRAM HL
	call 0009fh		;a6b1   ; BIOS CHGET - One character input (waiting)
	scf			;a6b4
	ret			;a6b5
lee_byte:		; Un byte del fichero (BDOS 0x27) en A
	push de			;a6b6
	push hl			;a6b7
	ld de,0d932h		;a6b8   ; BDOS 0x27 (leer registros), 1 registro de 1 byte
	ld hl,00001h		;a6bb
	ld c,027h		;a6be
	call 0f37dh		;a6c0
	and a			;a6c3
	ld a,(0d957h)		;a6c4   ; 0xD957: el byte del fichero
	pop hl			;a6c7
	pop de			;a6c8
	ret			;a6c9
cabecera_cinta:		; Busca en la cinta la cabecera de fichero binario (0xD0) y lee inicio, fin y ejecucion
	ld hl,0ffffh		;a6ca   ; CURLIN a 0xFFFF (modo directo) y la cabecera de fichero binario (0xD0) en la cinta
	ld (0f41ch),hl		;a6cd
	ld c,0d0h		;a6d0
	call 070b8h		;a6d2
	call 072e9h		;a6d5
	call 0700bh		;a6d8   ; el principio, el final y la ejecucion del fichero
	push hl			;a6db
	call 0700bh		;a6dc
	push hl			;a6df
	call 0700bh		;a6e0
	ld (0fcbfh),hl		;a6e3
	ld a,l			;a6e6
	or h			;a6e7
	jr nz,L_A6F0		;a6e8   ; ejecucion 0: se carga en 0xD5F8
	ld hl,0d5f8h		;a6ea   ; 0xD5F8: las rondas 1-5 (copia en RAM) y el buffer del fichero
	ld (0d92eh),hl		;a6ed   ; 0xD92E: la direccion del fichero
L_A6F0:
	pop hl			;a6f0   ; BC = final - principio
	pop de			;a6f1
	and a			;a6f2
	sbc hl,de		;a6f3
	ld c,l			;a6f5
	ld b,h			;a6f6
	ld hl,(0d92eh)		;a6f7   ; 0xD92E: la direccion del fichero
	ret			;a6fa
pulsa_tecla:		; "Push any Key !!" y espera
	ld hl,0a720h		;a6fb   ; el texto de 0xA720
	call escribe_chput		;a6fe   ; Texto hasta un 0 con CHPUT
	call 00156h		;a701   ; BIOS KILBUF - Clears keyboard buffer
	jp 0009fh		;a704   ; BIOS CHGET - One character input (waiting)
screen1:		; SCREEN 1 en blanco sobre azul y sin teclas de funcion
	ld a,004h		;a707   ; blanco (15) sobre azul (4)
	ld (0f3eah),a		;a709
	ld a,00fh		;a70c
	ld (0f3e9h),a		;a70e
	call 0006fh		;a711   ; BIOS INIT32 - Switches to SCREEN 1 (text screen with 32*24 characters)
	jp 000cch		;a714   ; BIOS ERAFNK - Erases function key display
escribe_chput:		; Texto hasta un 0 con CHPUT
	ld a,(hl)			;a717
	and a			;a718
	ret z			;a719
	call 000a2h		;a71a   ; BIOS CHPUT - Displays one character
	inc hl			;a71d
	jr escribe_chput		;a71e   ; -> Texto hasta un 0 con CHPUT

; ----------------------------------------------------------------------
; DATOS textos_disco: "Push any Key !!" y "Directory of Drive "
;   0xa720..0xa744  (36 bytes)
DATA_textos_disco:
	defb 050h,075h,073h,068h,020h,061h,06eh,079h,020h,04bh,065h,079h,020h,021h,021h,000h	; a720  Push any Key !!.
	defb 044h,069h,072h,065h,063h,074h,06fh,072h,079h,020h,06fh,066h,020h,044h,072h,069h	; a730  Directory of Dri
	defb 076h,065h,020h,000h	; a740

; ======================================================================
; CODIGO 0xa744..0xa768  (36 bytes)
; ======================================================================


prepara_fcb:		; El FCB en 0xD932: disco, nombre de FILNAM y extension
	xor a			;a744
	ld hl,0d932h		;a745   ; 37 bytes de FCB a 0
	ld b,025h		;a748
L_A74A:
	ld (hl),a			;a74a
	inc hl			;a74b
	djnz L_A74A		;a74c
	ld a,(0d931h)		;a74e   ; la unidad: 1 (la A:)
	ld (0d932h),a		;a751   ; 0xD932: el FCB del fichero
	ld hl,0f866h		;a754   ; el nombre de FILNAM y la extension "PZL" (0xA768)
	ld de,0d933h		;a757
	ld bc,00008h		;a75a
	ldir		;a75d
	ld hl,0a768h		;a75f
	ld bc,00003h		;a762
	ldir		;a765
	ret			;a767

; ----------------------------------------------------------------------
; DATOS extension: "PZL"
;   0xa768..0xa76b  (3 bytes)
DATA_extension:
	defb 050h,05ah,04ch	; a768

; ======================================================================
; CODIGO 0xa76b..0xa884  (281 bytes)
; ======================================================================


abre_fichero:		; Abre el fichero (BDOS 0x0F) con registros de 1 byte
	call prepara_fcb		;a76b   ; El FCB en 0xD932: disco, nombre de FILNAM y extension
	ld de,0d932h		;a76e   ; 0xD932: el FCB del fichero
	ld c,00fh		;a771   ; BDOS 0x0F: abrir
L_A773:
	call 0f37dh		;a773
	ld hl,00001h		;a776   ; registros de 1 byte
	ld (0d940h),hl		;a779
	and a			;a77c
	ret			;a77d
cierra_fichero:		; Cierra el fichero (BDOS 0x10)
	ld de,0d932h		;a77e   ; 0xD932: el FCB del fichero
	ld c,010h		;a781
	call 0f37dh		;a783
	and a			;a786
	ret			;a787
crea_fichero:		; Borra (BDOS 0x13) y crea (BDOS 0x16) el fichero
	call prepara_fcb		;a788   ; El FCB en 0xD932: disco, nombre de FILNAM y extension
	ld de,0d932h		;a78b   ; 0xD932: el FCB del fichero
	push de			;a78e
	ld c,013h		;a78f   ; BDOS 0x13: borrar el que hubiera; BDOS 0x16: crear
	call 0f37dh		;a791
	pop de			;a794
	ld c,016h		;a795
	jr L_A773		;a797
lista_disco:		; Opcion 4: en SCREEN 1, los ficheros .PZL del disco; luego vuelve al editor
	ld (0d92ch),sp		;a799   ; 0xD92C: la pila para volver de un error
	ld a,(0d931h)		;a79d   ; 0xD931: el soporte (0 cinta, 1 disco)
	and a			;a7a0
	jp z,000c0h		;a7a1   ; BIOS BEEP - Generates beep | en cinta no hay lista: un pitido
	call empaqueta_rondas		;a7a4   ; las rondas a 0xD5F8 antes de que SCREEN 1 las pise
	call screen1		;a7a7   ; SCREEN 1 en blanco sobre azul y sin teclas de funcion
	ld hl,0a730h		;a7aa   ; el texto de 0xA730 y la letra de la unidad (0x40 + 1 = A)
	call escribe_chput		;a7ad   ; Texto hasta un 0 con CHPUT
	ld a,(0d931h)		;a7b0   ; 0xD931: el soporte (0 cinta, 1 disco)
	add a,040h		;a7b3
	call 000a2h		;a7b5   ; BIOS CHPUT - Displays one character
	ld a,00dh		;a7b8
	call 000a2h		;a7ba   ; BIOS CHPUT - Displays one character
	ld a,00ah		;a7bd
	call 000a2h		;a7bf   ; BIOS CHPUT - Displays one character
	call lista_ficheros		;a7c2   ; Busca *.PZL (BDOS 0x11 y 0x12) y escribe cada nombre
	call pulsa_tecla		;a7c5   ; "Push any Key !!" y espera
	call vuelve_al_editor		;a7c8   ; Tras la lista del disco (en SCREEN 1) o un error: SCREEN 2, graficos y el editor otra vez
	and a			;a7cb
	ret			;a7cc
lista_ficheros:		; Busca *.PZL (BDOS 0x11 y 0x12) y escribe cada nombre
	call prepara_fcb		;a7cd   ; El FCB en 0xD932: disco, nombre de FILNAM y extension
	ld a,03fh		;a7d0   ; el nombre "????????" con la extension PZL
	ld b,008h		;a7d2
	ld hl,0d933h		;a7d4
L_A7D7:
	ld (hl),a			;a7d7
	inc hl			;a7d8
	djnz L_A7D7		;a7d9
	ld de,0d932h		;a7db   ; 0xD932: el FCB del fichero
	ld c,011h		;a7de   ; BDOS 0x11 (primero) y 0x12 (siguiente); 0xFF: no hay mas
L_A7E0:
	call 0f37dh		;a7e0
	and a			;a7e3
	ret m			;a7e4
	ld hl,0d958h		;a7e5   ; el nombre y la extension (11 letras) que deja en el DTA
	ld b,00bh		;a7e8
L_A7EA:
	ld a,(hl)			;a7ea
	call 000a2h		;a7eb   ; BIOS CHPUT - Displays one character
	inc hl			;a7ee
	djnz L_A7EA		;a7ef
	ld a,00dh		;a7f1
	call 000a2h		;a7f3   ; BIOS CHPUT - Displays one character
	ld a,00ah		;a7f6
	call 000a2h		;a7f8   ; BIOS CHPUT - Displays one character
	ld c,012h		;a7fb
	jr L_A7E0		;a7fd
error_basic:		; Error de cinta o disco: la pila de antes, el cartucho en la pagina 1 y acarreo
	ld sp,(0d92ch)		;a7ff   ; el error del BASIC vuelve aqui: la pila de antes y el cartucho otra vez
	call cartucho_pagina1		;a803   ; El cartucho en la pagina 1 (0x4000)
	ld a,(0d914h)		;a806   ; desde la lista del disco, vuelve a pintar el editor
	cp 004h		;a809
	jr nz,L_A810		;a80b
	call vuelve_al_editor		;a80d   ; Tras la lista del disco (en SCREEN 1) o un error: SCREEN 2, graficos y el editor otra vez
L_A810:
	scf			;a810
	ret			;a811
cartucho_pagina1:		; El cartucho en la pagina 1 (0x4000)
	ld a,(0fedbh)		;a812   ; 0xFEDB: el slot del cartucho
	ld hl,04000h		;a815
	jp 00024h		;a818   ; BIOS ENASLT - Switches to specified slot and page definitively
basic_pagina1:		; El BASIC en la pagina 1, para llamar a sus rutinas de cinta
	ld a,(0fcc1h)		;a81b   ; 0xFCC1: el slot de la ROM de la BIOS y el BASIC
	ld hl,04000h		;a81e
	jp 00024h		;a821   ; BIOS ENASLT - Switches to specified slot and page definitively
desempaqueta_ronda_juego:		; La ronda 0xC81B (o la sala BONUS 0xC81C) de las tablas 0x6D56 / 0x6D80, a 0xC000
	ld a,(0c81ch)		;a824   ; 0xC81C: la sala BONUS (0 = ronda normal)
	ld hl,06d56h		;a827
	and a			;a82a
	jr z,L_A833		;a82b
	ld hl,06d80h		;a82d   ; las salas BONUS: de la tabla 0x6D80
	dec a			;a830
	jr L_A837		;a831
L_A833:
	ld a,(0c81bh)		;a833   ; 0xC81B: la ronda
	dec a			;a836
L_A837:
	cp 005h		;a837   ; de 5 en 5 rondas, un puntero por grupo
	jr c,L_A841		;a839
	sub 005h		;a83b
	inc hl			;a83d
	inc hl			;a83e
	jr L_A837		;a83f
L_A841:
	push af			;a841   ; el puntero del grupo de 5
	ld a,(hl)			;a842   ; el puntero del grupo
	ld c,a			;a843
	inc hl			;a844
	ld a,(hl)			;a845
	ld h,a			;a846
	ld l,c			;a847
	pop af			;a848
	and a			;a849   ; A = la ronda dentro del grupo (0-4)
	jr z,L_A85B		;a84a
	ld b,a			;a84c
L_A84D:
	ld de,00005h		;a84d   ; salta las rondas de delante: 5 bytes y la longitud
	add hl,de			;a850
	ld a,(hl)			;a851
	and 07fh		;a852
	inc a			;a854
	ld e,a			;a855
	ld d,000h		;a856
	add hl,de			;a858
	djnz L_A84D		;a859
L_A85B:
	ld a,(0c81ch)		;a85b   ; en una sala BONUS las marcas no se copian
	and a			;a85e
	jr z,L_A875		;a85f
	ld de,00003h		;a861
	add hl,de			;a864
	ld de,0d88ah		;a865   ; 0xD88A: el jugador y el cofre de las rondas del editor
	ld bc,00002h		;a868
	ldir		;a86b
	ld de,0c000h		;a86d   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call desempaqueta_casillas		;a870   ; Byte de longitud (bit 7: por columnas) y pares pieza/cuenta (bits 0-2 = cuenta-1); 0xFF...
	jr L_A878		;a873
L_A875:
	call desempaqueta_ronda		;a875   ; Las marcas a 0xD87B, el jugador y el cofre a 0xD88A y las casillas a DE
L_A878:
	ld a,001h		;a878   ; la ronda queda como la ronda 1 del editor, en las dos capas
	ld (0d97ch),a		;a87a   ; 0xD97C: la ronda del editor
	ld hl,0c000h		;a87d   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call ronda_hl_a_capas		;a880   ; La ronda de HL (121 codigos) a las dos capas del editor
	ret			;a883

; ----------------------------------------------------------------------
; DATOS panel_field: El panel FIELD del editor: titulo y las piezas del campo
;   (119 bytes, los pinta 0x9AEB)
;   0xa884..0xa8fb  (119 bytes)

; ----------------------------------------------------------------------
; ===== DATOS: el editor (textos, piezas y dibujos) =====
; ----------------------------------------------------------------------
DATA_panel_field:
	defb 020h,046h,049h,045h,04ch,044h,020h,000h,000h,000h,0e8h,0e9h,000h,000h,000h,000h	; a884   FIELD .........
	defb 000h,0eah,0ebh,000h,000h,000h,070h,071h,05ch,05ch,000h,000h,000h,070h,071h,05ch	; a894  ......pq\\...pq\
	defb 05ch,000h,000h,000h,060h,061h,064h,065h,000h,000h,000h,062h,063h,066h,067h,000h	; a8a4  \...`ade...bcfg.
	defb 000h,000h,068h,069h,06ch,06dh,000h,000h,000h,06ah,06bh,06eh,06fh,000h,000h,000h	; a8b4  ..hilm...jkno...
	defb 004h,005h,006h,006h,000h,000h,000h,004h,005h,007h,007h,000h,000h,000h,010h,011h	; a8c4  ................
	defb 014h,015h,000h,000h,000h,012h,013h,016h,017h,000h,000h,000h,018h,019h,01ch,01dh	; a8d4  ................
	defb 000h,000h,000h,01ah,01bh,01eh,01fh,000h,000h,000h,0d0h,0d1h,008h,009h,000h,000h	; a8e4  ................
	defb 000h,0d2h,0d3h,00ah,00bh,000h,000h	; a8f4

; ----------------------------------------------------------------------
; DATOS panel_cast: El panel CAST: los personajes y objetos
;   0xa8fb..0xa972  (119 bytes)
DATA_panel_cast:
	defb 020h,043h,041h,053h,054h,020h,020h,000h,000h,000h,0e8h,0e9h,000h,000h,000h,000h	; a8fb   CAST  .........
	defb 000h,0eah,0ebh,000h,000h,000h,070h,071h,074h,075h,000h,000h,000h,070h,071h,076h	; a90b  ......pqtu...pqv
	defb 077h,000h,000h,000h,078h,079h,0ech,0edh,000h,000h,000h,07ah,07bh,0eeh,0efh,000h	; a91b  w...xy.....z{...
	defb 000h,000h,0c4h,0c5h,0b8h,0b9h,000h,000h,000h,0c6h,0c7h,0bah,0bbh,000h,000h,000h	; a92b  ................
	defb 098h,099h,088h,089h,000h,000h,000h,09ah,09bh,08ah,08bh,000h,000h,000h,0a0h,0b0h	; a93b  ................
	defb 0b2h,0a5h,000h,000h,000h,0a2h,0a3h,0a6h,0a7h,000h,000h,000h,0b4h,0b5h,0ach,0adh	; a94b  ................
	defb 000h,000h,000h,0aah,0abh,0aeh,0afh,000h,000h,000h,0d0h,0d1h,008h,009h,000h,000h	; a95b  ................
	defb 000h,0d2h,0d3h,00ah,00bh,000h,000h	; a96b

; ----------------------------------------------------------------------
; DATOS panel_power: El panel POWER: las 3 marcas
;   0xa972..0xa9e9  (119 bytes)
DATA_panel_power:
	defb 020h,050h,04fh,057h,045h,052h,020h,020h,031h,020h,020h,030h,030h,020h,020h,020h	; a972   POWER  1  00   
	defb 020h,020h,020h,020h,020h,020h,032h,020h,020h,030h,030h,020h,020h,020h,020h,020h	; a982        2  00     
	defb 020h,020h,020h,020h,033h,020h,020h,030h,030h,020h,020h,020h,020h,020h,020h,020h	; a992      3  00       
	defb 020h,05bh,04dh,045h,04eh,055h,05bh,020h,000h,000h,000h,010h,011h,000h,000h,000h	; a9a2   [MENU[ ........
	defb 000h,000h,012h,013h,000h,000h,000h,004h,005h,074h,075h,000h,000h,000h,004h,005h	; a9b2  .........tu.....
	defb 076h,077h,000h,000h,025h,025h,025h,025h,025h,025h,025h,000h,000h,02ch,02dh,000h	; a9c2  vw..%%%%%%%..,-.
	defb 000h,000h,000h,05eh,02eh,02fh,05eh,000h,000h,0d0h,0d1h,00ch,00dh,0dch,0ddh,000h	; a9d2  ...^./^.........
	defb 0d2h,0d3h,00eh,00fh,0deh,0dfh,000h	; a9e2

; ----------------------------------------------------------------------
; DATOS panel_filer: El panel FILER: SAVE, LOAD, DEV, FILES, CLEAR, DEVICE,
;   FILE NAME
;   0xa9e9..0xaa60  (119 bytes)
DATA_panel_filer:
	defb 020h,053h,041h,056h,045h,020h,020h,020h,04ch,04fh,041h,044h,020h,020h,020h,044h	; a9e9   SAVE   LOAD   D
	defb 045h,056h,03bh,020h,020h,020h,046h,049h,04ch,045h,053h,020h,020h,043h,04ch,045h	; a9f9  EV;   FILES  CLE
	defb 041h,052h,020h,025h,025h,025h,025h,025h,025h,025h,044h,045h,056h,049h,043h,045h	; aa09  AR %%%%%%%DEVICE
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,02ah	; aa19                 *
	defb 02ah,02ah,02ah,02ah,02ah,02ah,020h,046h,049h,04ch,045h,020h,020h,020h,020h,04eh	; aa29  ****** FILE    N
	defb 041h,04dh,045h,020h,021h,021h,021h,021h,021h,021h,000h,025h,025h,025h,025h,025h	; aa39  AME !!!!!!.%%%%%
	defb 025h,025h,020h,020h,020h,020h,020h,020h,020h,0d0h,0d1h,008h,009h,0dch,0ddh,000h	; aa49  %%       .......
	defb 0d2h,0d3h,00ah,00bh,0deh,0dfh,000h	; aa59

; ----------------------------------------------------------------------
; DATOS texto_opciones: "FIELD CAST POWER FILER ROUND 01" con la linea de
;   asteriscos
;   0xaa60..0xaa91  (49 bytes)
DATA_texto_opciones:
	defb 020h,046h,049h,045h,04ch,044h,020h,020h,043h,041h,053h,054h,020h,020h,020h,050h	; aa60   FIELD  CAST   P
	defb 04fh,057h,045h,052h,020h,020h,046h,049h,04ch,045h,052h,020h,020h,052h,04fh,055h	; aa70  OWER  FILER  ROU
	defb 04eh,044h,020h,020h,020h,020h,030h,031h,020h,020h,02ah,02ah,02ah,02ah,02ah,02ah	; aa80  ND    01  ******
	defb 02ah	; aa90

; ----------------------------------------------------------------------
; DATOS textos_aviso: "ERROR:", "NO PLAYER OR CHEST" (con los dibujos) y "NO
;   SUCH FILE"
;   0xaa91..0xaad7  (70 bytes)
DATA_textos_aviso:
	defb 020h,020h,020h,020h,020h,020h,020h,045h,052h,052h,04fh,052h,03ah,020h,020h,020h	; aa91         ERROR:   
	defb 020h,020h,020h,020h,020h,020h,020h,04eh,04fh,020h,020h,020h,0d0h,0d1h,000h,000h	; aaa1         NO   ....
	defb 008h,009h,000h,0d2h,0d3h,04fh,052h,00ah,00bh,000h,020h,020h,020h,020h,020h,020h	; aab1  .....OR...      
	defb 020h,020h,053h,055h,043h,048h,020h,020h,020h,046h,049h,04ch,045h,020h,020h,020h	; aac1    SUCH   FILE   
	defb 020h,020h,020h,020h,020h,020h	; aad1

; ----------------------------------------------------------------------
; DATOS piezas_editor: 28 piezas de 9 bytes: el codigo de la ronda, sus 4
;   caracteres si van en la capa 2 y si van en la capa 1
;   0xaad7..0xabd3  (252 bytes)
DATA_piezas_editor:
	defb 008h,000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,000h,078h,079h	; aad7  .........@....xy
	defb 07ah,07bh,0a8h,000h,000h,000h,000h,0ech,0edh,0eeh,0efh,038h,000h,000h,000h,000h	; aae7  z{.........8....
	defb 074h,075h,076h,077h,010h,000h,000h,000h,000h,0c4h,0c5h,0c6h,0c7h,018h,000h,000h	; aaf7  tuvw............
	defb 000h,000h,0b8h,0b9h,0bah,0bbh,020h,000h,000h,000h,000h,088h,089h,08ah,08bh,028h	; ab07  ...... ........(
	defb 000h,000h,000h,000h,098h,099h,09ah,09bh,030h,000h,000h,000h,000h,0b2h,0a5h,0a6h	; ab17  ........0.......
	defb 0a7h,048h,000h,000h,000h,000h,0a0h,0b0h,0a2h,0a3h,050h,000h,000h,000h,000h,0ach	; ab27  .H........P.....
	defb 0adh,0aeh,0afh,058h,000h,000h,000h,000h,0b4h,0b5h,0aah,0abh,090h,000h,000h,000h	; ab37  ...X............
	defb 000h,05ch,05ch,05ch,05ch,0a0h,000h,000h,000h,000h,060h,061h,062h,063h,0b0h,000h	; ab47  .\\\\.....`abc..
	defb 000h,000h,000h,064h,065h,066h,067h,0c0h,000h,000h,000h,000h,06ch,06dh,06eh,06fh	; ab57  ...defg.....lmno
	defb 0d0h,000h,000h,000h,000h,068h,069h,06ah,06bh,0e0h,004h,005h,004h,005h,000h,000h	; ab67  .....hijk.......
	defb 000h,000h,0e8h,006h,006h,007h,007h,000h,000h,000h,000h,0f0h,008h,009h,00ah,00bh	; ab77  ................
	defb 000h,000h,000h,000h,0f8h,008h,009h,00ah,00bh,0f8h,0f9h,0fah,0fbh,080h,0e8h,0e9h	; ab87  ................
	defb 0eah,0ebh,000h,000h,000h,000h,000h,000h,000h,000h,000h,070h,071h,070h,071h,060h	; ab97  ...........pqpq`
	defb 010h,011h,012h,013h,000h,000h,000h,000h,068h,014h,015h,016h,017h,000h,000h,000h	; aba7  ........h.......
	defb 000h,070h,018h,019h,01ah,01bh,000h,000h,000h,000h,078h,01ch,01dh,01eh,01fh,000h	; abb7  .p........x.....
	defb 000h,000h,000h,088h,000h,000h,000h,000h,0d0h,0d1h,0d2h,0d3h	; abc7  ............

; ----------------------------------------------------------------------
; DATOS sprite_cursor: El dibujo del cursor del editor (16x16) para 0x3800
;   0xabd3..0xabf3  (32 bytes)
DATA_sprite_cursor:
	defb 0ffh,0ffh,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0ffh,0ffh	; abd3  ................
	defb 0ffh,0ffh,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,0ffh,0ffh	; abe3  ................

; ----------------------------------------------------------------------
; DATOS sin_uso_abf3: Codigo que nada llama (push bc / ld hl,0xD86F / color +
;   0x10 en 0x2680, 0x2E80 y 0x3680 con FILVRM): sin lecturas en las sondas
;   0xabf3..0xac17  (36 bytes)
DATA_sin_uso_abf3:
	defb 0c5h,021h,06fh,0d8h,07eh,0c6h,010h,077h,05fh,021h,080h,026h,0cdh,010h,0ach,021h	; abf3  .!o.~..w_!.&...!
	defb 080h,02eh,0cdh,010h,0ach,021h,080h,036h,0cdh,010h,0ach,0c1h,0c9h,07bh,001h,020h	; ac03  .....!.6.....{. 
	defb 000h,0c3h,056h,000h	; ac13

; ======================================================================
; CODIGO 0xac17..0xafdf  (968 bytes)
; ======================================================================


tres_cifras:		; A en decimal de 3 cifras con WRTVRM (sin ceros delante)
	ld b,000h		;ac17   ; B cuenta las cifras escritas: los ceros de delante salen en blanco
	ld c,064h		;ac19
	call una_cifra_vram		;ac1b   ; Una cifra: cuantas veces cabe C en A
dos_cifras_vram:		; A en 2 cifras con WRTVRM
	ld c,00ah		;ac1e
	call una_cifra_vram		;ac20   ; Una cifra: cuantas veces cabe C en A
	inc b			;ac23
	ld c,001h		;ac24   ; la ultima cifra se escribe siempre (aunque sea 0)
una_cifra_vram:		; Una cifra: cuantas veces cabe C en A
	push de			;ac26
	ld e,030h		;ac27
L_AC29:
	cp c			;ac29   ; resta C mientras quepa: E = '0' + las veces
	jr c,L_AC30		;ac2a
	sub c			;ac2c
	inc e			;ac2d
	jr L_AC29		;ac2e
L_AC30:
	push af			;ac30
	ld a,e			;ac31
	inc b			;ac32   ; un '0' sin cifras delante: espacio
	cp 030h		;ac33
	jr nz,L_AC3C		;ac35
	dec b			;ac37
	jr nz,L_AC3C		;ac38
	ld a,020h		;ac3a
L_AC3C:
	call 0004dh		;ac3c   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;ac3f
	pop af			;ac40
	pop de			;ac41
	ret			;ac42
copia_rectangulo:		; Copia filas de 0xD870 bytes, saltando 0xD871 en el destino, hasta un 0
	ld b,000h		;ac43
L_AC45:
	ld a,(0d870h)		;ac45   ; una fila del rectangulo
	ld c,a			;ac48
	ldir		;ac49
	ld a,(hl)			;ac4b   ; un 0 en el origen: se acabo
	and a			;ac4c
	ret z			;ac4d
	ld a,(0d871h)		;ac4e   ; el salto hasta la fila siguiente del destino
	ld c,a			;ac51
	ex de,hl			;ac52
	add hl,bc			;ac53
	ex de,hl			;ac54
	jr L_AC45		;ac55
capas_a_espacio:		; Las dos capas del editor (0xD97D, 0x1E4 bytes) a espacios
	ld hl,0d97dh		;ac57   ; 0xD97D: la capa 1
	ld bc,001e4h		;ac5a   ; 0x1E4 bytes desde la capa 1 a espacios (0x20)
L_AC5D:
	ld a,020h		;ac5d   ; un espacio
	ld (hl),a			;ac5f
	inc hl			;ac60
	dec bc			;ac61   ; hasta acabar
	ld a,b			;ac62
	or c			;ac63
	jr nz,L_AC5D		;ac64
	ret			;ac66
pantalla_clave:		; La pantalla de la clave: 0xD864 = 0 PASSWORD (5 iconos), 1 SPECIAL WORD (10)
	ld (0d864h),a		;ac67   ; 0xD864: el modo de la clave (0 PASSWORD, 1 SPECIAL WORD)
L_AC6A:
	xor a			;ac6a   ; la cuenta de cuadros a 0: la tabla de sprites 1 fija
	ld (0d003h),a		;ac6b   ; 0xD003: la cuenta de cuadros
	call espera_cuadro		;ac6e   ; Espera la interrupcion siguiente
	call editor_cursor		;ac71   ; El cursor del editor (sprites en 0x3800, 0xABD3)
	ld hl,00603h		;ac74   ; el cursor de los iconos en la fila 3 columna 6
	ld (0d915h),hl		;ac77   ; 0xD915: el cursor de la paleta: fila
	ld a,(0d864h)		;ac7a   ; el cursor de la clave en la fila 0x13: columna 7 (PASSWORD) o 6 (SPECIAL WORD)
	and a			;ac7d
	ld hl,00713h		;ac7e
	jr z,L_AC84		;ac81
	dec h			;ac83
L_AC84:
	ld (0d917h),hl		;ac84   ; 0xD917: el cursor del campo: fila
	call editor_sprites		;ac87   ; Los dos cursores (0xD915, 0xD917) a sprites
	call fondo_clave		;ac8a   ; La pantalla de iconos (0xB0B8, RLE) a la tabla de nombres
	call textos_clave		;ac8d   ; "SPECIAL WORD" o "PASSWORD", "ROUND" y los huecos
	xor a			;ac90   ; la clave metida a 0
	ld hl,0d85ah		;ac91   ; 0xD85A: la clave metida
	ld b,00ah		;ac94
	call llena_b		;ac96   ; B bytes de A desde HL
	inc a			;ac99   ; la ronda 1
	ld (0c81bh),a		;ac9a   ; 0xC81B: la ronda
	ld a,(0d864h)		;ac9d   ; 0xD864: el modo de la clave (0 PASSWORD, 1 SPECIAL WORD)
	and a			;aca0
	call z,pinta_ronda_elegida		;aca1   ; La ronda elegida o " NG"
L_ACA4:
	call espera_soltar		;aca4   ; Espera a soltar el boton y la palanca
L_ACA7:
	call editor_parpadeo		;aca7   ; el cursor parpadea hasta que se pulsa el boton o la palanca
	call boton		;acaa   ; NZ si el boton del mando 0xD004 esta pulsado (GTTRIG)
	jr nz,icono_elegido		;acad   ; -> El boton: el icono de la casilla (1-34); el 35 borra el ultimo
	call palanca		;acaf   ; A = la direccion del mando 0xD004 (GTSTCK)
	jr z,L_ACA7		;acb2
	ld hl,0d916h		;acb4   ; el cursor salta de 3 en 3: 5 filas (3-15) y 7 columnas (6-24)
	cp 003h		;acb7   ; derecha: +3 hasta la columna 24; despues, la 6
	jr z,L_ACCC		;acb9
	cp 007h		;acbb   ; izquierda: -3; antes de la 6, la 24
	jr z,L_ACD7		;acbd
	ld hl,0d915h		;acbf   ; 0xD915: el cursor de la paleta: fila
	cp 001h		;acc2   ; arriba: -3; antes de la 3, la 15
	jr z,L_ACE2		;acc4
	cp 005h		;acc6   ; abajo: +3; despues de la 15, la 3
	jr z,L_ACED		;acc8
	jr L_ACA4		;acca
L_ACCC:
	ld a,(hl)			;accc
	add a,003h		;accd   ; la columna + 3
	cp 01bh		;accf
	jr c,L_ACF6		;acd1
	ld a,006h		;acd3
	jr L_ACF6		;acd5
L_ACD7:
	ld a,(hl)			;acd7
	sub 003h		;acd8   ; la columna - 3
	cp 006h		;acda
	jr nc,L_ACF6		;acdc
	ld a,018h		;acde
	jr L_ACF6		;ace0
L_ACE2:
	ld a,(hl)			;ace2
	sub 003h		;ace3   ; la fila - 3
	cp 003h		;ace5
	jr nc,L_ACF6		;ace7
	ld a,00fh		;ace9
	jr L_ACF6		;aceb
L_ACED:
	ld a,(hl)			;aced
	add a,003h		;acee   ; la fila + 3
	cp 012h		;acf0
	jr c,L_ACF6		;acf2
	ld a,003h		;acf4
L_ACF6:
	ld (hl),a			;acf6
	call editor_sprites		;acf7   ; Los dos cursores (0xD915, 0xD917) a sprites
	jr L_ACA4		;acfa
icono_elegido:		; El boton: el icono de la casilla (1-34); el 35 borra el ultimo
	ld a,(0d915h)		;acfc   ; el icono: 7 por fila, desde 1
	ld c,001h		;acff
L_AD01:
	sub 003h		;ad01   ; 3 filas de pantalla por fila de iconos
	jr z,L_AD0D		;ad03
	push af			;ad05   ; 7 iconos mas por fila
	ld a,c			;ad06
	add a,007h		;ad07
	ld c,a			;ad09
	pop af			;ad0a
	jr L_AD01		;ad0b
L_AD0D:
	ld a,(0d916h)		;ad0d   ; + 1 por cada 3 columnas
	sub 006h		;ad10
L_AD12:
	jr z,L_AD19		;ad12
	inc c			;ad14
	sub 003h		;ad15
	jr L_AD12		;ad17
L_AD19:
	ld a,c			;ad19   ; el icono 35 borra
	cp 023h		;ad1a
	jp z,borra_icono		;ad1c   ; -> El ultimo icono metido se quita
	ld (0d855h),a		;ad1f   ; 0xD855: el icono elegido
	ld hl,0d915h		;ad22   ; los 2x2 caracteres del icono, de la pantalla
	call vram_de_cursor		;ad25   ; HL = 0x1800 + fila (HL) * 32 + columna (HL+1)
	ld de,0d856h		;ad28   ; 0xD856: los caracteres del icono
	call lee_dos_vram		;ad2b   ; Dos bytes de la VRAM HL a DE
	ld bc,0001eh		;ad2e
	add hl,bc			;ad31
	call lee_dos_vram		;ad32   ; Dos bytes de la VRAM HL a DE
	call pon_icono		;ad35   ; El icono elegido en su hueco de la clave (0xD85A + n)
	ld hl,0d918h		;ad38   ; el cursor de la clave al hueco siguiente
	inc (hl)			;ad3b
	inc (hl)			;ad3c
	call editor_sprites		;ad3d   ; Los dos cursores (0xD915, 0xD917) a sprites
	ld a,(0d864h)		;ad40   ; SPECIAL WORD: con 10 iconos (columna 0x1A), se compara
	and a			;ad43
	ld a,(0d918h)		;ad44   ; 0xD918: el cursor del campo: columna
	jr z,L_AD50		;ad47
	cp 01ah		;ad49
	jr z,L_AD91		;ad4b
L_AD4D:
	jp L_ACA4		;ad4d
L_AD50:
	cp 011h		;ad50   ; con 5 iconos: busca la clave en la tabla 0xB04A (rondas 6, 11, ..., 96 y 100)
	jp nz,L_AD4D		;ad52
	ld hl,0b04ah		;ad55   ; la tabla 0xB04A: 5 iconos por clave, para las rondas 6, 11, ... 96 y 100
	ld c,006h		;ad58
L_AD5A:
	push hl			;ad5a
	ld b,005h		;ad5b
	ld de,0d85ah		;ad5d   ; compara los 5 iconos
L_AD60:
	ld a,(de)			;ad60
	cp (hl)			;ad61
	jp nz,L_AD76		;ad62
	inc hl			;ad65
	inc de			;ad66
	djnz L_AD60		;ad67
	pop hl			;ad69   ; coincide: esa ronda es la mas alta que se puede elegir
	ld a,c			;ad6a
	ld (0d866h),a		;ad6b   ; 0xD866: la ronda mas alta que da la clave
	ld (0c81bh),a		;ad6e   ; 0xC81B: la ronda
	call pinta_ronda_elegida		;ad71   ; La ronda elegida o " NG"
	jr elige_ronda_clave		;ad74   ; -> Arriba y abajo eligen la ronda de 1 a la que da la clave; mas alla, "NG" y se vuelve a...
L_AD76:
	pop hl			;ad76   ; la clave siguiente: 5 rondas mas
	ld de,00005h		;ad77
	add hl,de			;ad7a
	ld a,c			;ad7b
	add a,005h		;ad7c
	cp 065h		;ad7e   ; despues de la 96, la 100
	jr nz,L_AD84		;ad80
	ld a,064h		;ad82
L_AD84:
	ld c,a			;ad84
	and a			;ad85
	sub 065h		;ad86   ; hasta pasar la 100
	jr c,L_AD5A		;ad88
	ld a,001h		;ad8a   ; no esta: solo la ronda 1
	ld (0d866h),a		;ad8c   ; 0xD866: la ronda mas alta que da la clave
	jr elige_ronda_clave		;ad8f   ; -> Arriba y abajo eligen la ronda de 1 a la que da la clave; mas alla, "NG" y se vuelve a...
L_AD91:
	ld hl,0b0aeh		;ad91   ; con 10: la clave especial de 0xB0AE (acarreo si no es)
	ld de,0d85ah		;ad94   ; 0xD85A: la clave metida
	ld b,00ah		;ad97
L_AD99:
	ld a,(de)			;ad99
	cp (hl)			;ad9a
	jr nz,L_ADA3		;ad9b
	inc hl			;ad9d
	inc de			;ad9e
	djnz L_AD99		;ad9f   ; los 10 iguales: sin acarreo
	and a			;ada1
	ret			;ada2
L_ADA3:
	scf			;ada3   ; alguno distinto: acarreo
	ret			;ada4
elige_ronda_clave:		; Arriba y abajo eligen la ronda de 1 a la que da la clave; mas alla, "NG" y se vuelve a meter
	call 00069h		;ada5   ; BIOS CLRSPR - Initialises all sprites | los cursores fuera
L_ADA8:
	call espera_soltar		;ada8   ; Espera a soltar el boton y la palanca
L_ADAB:
	call boton		;adab   ; el boton: la ronda elegida vale
	ret nz			;adae
	ld a,(0d866h)		;adaf   ; 0xD866: la ronda mas alta que da la clave
	ld c,a			;adb2
	ld hl,0c81bh		;adb3   ; 0xC81B: la ronda
	call palanca		;adb6   ; A = la direccion del mando 0xD004 (GTSTCK)
	jr z,L_ADAB		;adb9
	cp 001h		;adbb   ; arriba sube la ronda, abajo la baja
	jr z,L_ADCE		;adbd
	cp 005h		;adbf
	jr nz,L_ADA8		;adc1
	ld a,(hl)			;adc3   ; abajo: de la 1 a " NG"; desde " NG", la mas alta
	dec a			;adc4
	jr z,L_ADE0		;adc5
	cp 0feh		;adc7
	jr nz,L_ADDA		;adc9
	ld a,c			;adcb
	jr L_ADDA		;adcc
L_ADCE:
	ld a,(hl)			;adce   ; arriba: desde " NG", la 1; de la mas alta, " NG"
	cp 0ffh		;adcf
	ld a,001h		;add1
	jr z,L_ADDA		;add3
	ld a,(hl)			;add5
	cp c			;add6
	jr nc,L_ADE0		;add7
	inc a			;add9
L_ADDA:
	ld (hl),a			;adda
	call pinta_ronda_elegida		;addb   ; La ronda elegida o " NG"
	jr elige_ronda_clave		;adde   ; -> Arriba y abajo eligen la ronda de 1 a la que da la clave; mas alla, "NG" y se vuelve a...
L_ADE0:
	ld a,0ffh		;ade0   ; " NG" (0xFF): con el boton, a meter la clave otra vez
	ld (0c81bh),a		;ade2   ; 0xC81B: la ronda
	call pinta_ronda_elegida		;ade5   ; La ronda elegida o " NG"
L_ADE8:
	call espera_palanca_suelta		;ade8   ; Espera a soltar la palanca
	call boton		;adeb   ; NZ si el boton del mando 0xD004 esta pulsado (GTTRIG)
	jp nz,L_AC6A		;adee
	call palanca		;adf1   ; arriba o abajo vuelven a elegir
	cp 001h		;adf4
	jp z,L_ADAB		;adf6
	cp 005h		;adf9
	jp z,L_ADAB		;adfb
	jr L_ADE8		;adfe
borra_icono:		; El ultimo icono metido se quita
	ld a,(0d864h)		;ae00   ; en el primer hueco no hay nada que borrar: columna 7 (PASSWORD) o 6 (SPECIAL WORD)
	and a			;ae03
	ld a,(0d918h)		;ae04   ; 0xD918: el cursor del campo: columna
	jr z,L_AE0D		;ae07
	cp 006h		;ae09
	jr L_AE0F		;ae0b
L_AE0D:
	cp 007h		;ae0d
L_AE0F:
	jp z,L_ACA4		;ae0f
	sub 002h		;ae12   ; el cursor un hueco atras
	ld (0d918h),a		;ae14   ; 0xD918: el cursor del campo: columna
	call editor_sprites		;ae17   ; Los dos cursores (0xD915, 0xD917) a sprites
	xor a			;ae1a   ; el icono 0 y caracteres 0: el hueco vacio
	ld b,005h		;ae1b
	ld hl,0d855h		;ae1d   ; 0xD855: el icono elegido
L_AE20:
	ld (hl),a			;ae20
	inc hl			;ae21
	djnz L_AE20		;ae22
	call pon_icono		;ae24   ; El icono elegido en su hueco de la clave (0xD85A + n)
	jp L_ACA4		;ae27
lee_dos_vram:		; Dos bytes de la VRAM HL a DE
	ld b,002h		;ae2a
L_AE2C:
	call 0004ah		;ae2c   ; BIOS RDVRM - Reads the content of VRAM
	ld (de),a			;ae2f
	inc de			;ae30
	inc hl			;ae31
	djnz L_AE2C		;ae32
	ret			;ae34
muestra_clave:		; Al pasar una sala BONUS: la clave de la ronda siguiente y un icono de la especial
	ld (0d867h),a		;ae35   ; 0xD867: sin icono especial
	call sprites_fuera		;ae38   ; Todos los sprites fuera: 256 bytes de 0xD1 desde 0x1B00 (las dos tablas)
	call capas_a_espacio		;ae3b   ; Las dos capas del editor (0xD97D, 0x1E4 bytes) a espacios
	ld hl,0b212h		;ae3e   ; la pantalla de la clave (0xB212, RLE) en la capa 2
	ld de,0db61h		;ae41   ; 0xDB61: la capa 2
	call descomprime_rle		;ae44   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld hl,0db61h		;ae47   ; y de ahi, 14 de ancho, a la capa 1 (22 de ancho: salto 8) desde 0xD9D9
	ld de,0d9d9h		;ae4a
	ld a,00eh		;ae4d
	ld (0d870h),a		;ae4f   ; 0xD870: el ancho del rectangulo
	ld a,008h		;ae52
	ld (0d871h),a		;ae54   ; 0xD871: el salto del rectangulo
	call copia_rectangulo		;ae57   ; Copia filas de 0xD870 bytes, saltando 0xD871 en el destino, hasta un 0
	call iconos_clave		;ae5a   ; Los 5 iconos de la clave de la ronda 0xC81B, copiados de la tabla de iconos
	call icono_especial		;ae5d   ; Un icono de la clave especial de 0xB0AE, el de esta decena
	call editor_capa1		;ae60   ; La capa 1 en pantalla
	jp numero_pieza		;ae63   ; -> Que pieza de la clave especial se ensena (1 cada 10 rondas)
iconos_clave:		; Los 5 iconos de la clave de la ronda 0xC81B, copiados de la tabla de iconos
	ld hl,0b0b8h		;ae66   ; la pantalla de iconos (0xB0B8) en 0xC000, para sacar de ella los dibujos
	ld de,0c000h		;ae69   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call descomprime_rle		;ae6c   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld a,(0c81bh)		;ae6f   ; la clave de la ronda: 0xB04A + 5 por cada 5 rondas (la ronda es 5n + 1)
	dec a			;ae72
	ld hl,0b045h		;ae73
L_AE76:
	inc hl			;ae76
	inc hl			;ae77
	inc hl			;ae78
	inc hl			;ae79
	inc hl			;ae7a
	sub 005h		;ae7b
	jr nz,L_AE76		;ae7d
	ld a,005h		;ae7f   ; 5 iconos
L_AE81:
	ld (0d875h),a		;ae81   ; 0xD875: el hueco del icono
	push hl			;ae84
	ld a,(hl)			;ae85   ; el icono n de la pantalla de iconos (desde 0xC066)
	ld hl,0c066h		;ae86
	call icono_en_tabla		;ae89   ; HL = el icono A en la pantalla de iconos (7 por fila)
	call copia_icono		;ae8c   ; Los 2x2 caracteres del icono a la casilla 0xD875
	pop hl			;ae8f
	inc hl			;ae90
	ld a,(0d875h)		;ae91   ; 0xD875: el hueco del icono
	dec a			;ae94
	ret z			;ae95
	jr L_AE81		;ae96
icono_en_tabla:		; HL = el icono A en la pantalla de iconos (7 por fila)
	ld b,007h		;ae98   ; 3 bytes por icono, 7 por fila
L_AE9A:
	dec a			;ae9a
	ret z			;ae9b
	inc hl			;ae9c
	inc hl			;ae9d
	inc hl			;ae9e
	djnz L_AE9A		;ae9f
	ld bc,0004bh		;aea1   ; la fila de iconos siguiente: 3 filas de pantalla (96 - 21 = 0x4B)
	add hl,bc			;aea4
	jr icono_en_tabla		;aea5   ; -> HL = el icono A en la pantalla de iconos (7 por fila)
copia_icono:		; Los 2x2 caracteres del icono a la casilla 0xD875
	ld de,0da1dh		;aea7   ; el hueco 5 en 0xDA1D, cada hueco 2 mas alla
	ld a,(0d875h)		;aeaa   ; 0xD875: el hueco del icono
	ld c,a			;aead
	ld a,005h		;aeae
L_AEB0:
	cp c			;aeb0   ; 2 bytes por hueco
	jr z,L_AEB8		;aeb1
	dec a			;aeb3
	inc de			;aeb4   ; el hueco de la izquierda
	inc de			;aeb5
	jr L_AEB0		;aeb6
L_AEB8:
	ld bc,00002h		;aeb8   ; la fila de arriba del icono, y la de abajo (22 en la capa, 32 en la pantalla)
	ldir		;aebb
	ld bc,00014h		;aebd   ; la fila de abajo en la capa: 22 - 2
	ex de,hl			;aec0
	add hl,bc			;aec1
	ex de,hl			;aec2
	ld bc,0001eh		;aec3   ; y en la pantalla de iconos: 32 - 2
	add hl,bc			;aec6
	ld bc,00002h		;aec7
	ldir		;aeca
	ret			;aecc
numero_pieza:		; Que pieza de la clave especial se ensena (1 cada 10 rondas)
	ld a,(0c81bh)		;aecd   ; (ronda - 2) / 10 + 1: que pieza de la palabra especial
	sub 002h		;aed0
	ld c,000h		;aed2
L_AED4:
	inc c			;aed4
	sub 00ah		;aed5
	jr nc,L_AED4		;aed7
	ld a,c			;aed9
	ld hl,01a11h		;aeda   ; en la fila 16 columna 17
	ld b,001h		;aedd
	jp dos_cifras_vram		;aedf   ; -> A en 2 cifras con WRTVRM
icono_especial:		; Un icono de la clave especial de 0xB0AE, el de esta decena
	ld a,(0d867h)		;aee2   ; 0xD867: sin icono especial
	and a			;aee5
	ret nz			;aee6
	ld a,(0c81bh)		;aee7   ; el icono (ronda - 2) / 10 de la palabra especial (0xB0AE)
	sub 002h		;aeea
	ld hl,0b0aeh		;aeec
L_AEEF:
	sub 00ah		;aeef
	jr c,L_AEF6		;aef1
	inc hl			;aef3
	jr L_AEEF		;aef4
L_AEF6:
	ld a,(hl)			;aef6
	ld hl,0c066h		;aef7
	call icono_en_tabla		;aefa   ; HL = el icono A en la pantalla de iconos (7 por fila)
	ld de,0dabeh		;aefd   ; en 0xDABE de la capa 1
	jp L_AEB8		;af00
pantalla_fin:		; GAME OVER con musica 11 y la cuenta de 10 a 1: con el boton, NC (seguir)
	call sprites_fuera		;af03   ; Todos los sprites fuera: 256 bytes de 0xD1 desde 0x1B00 (las dos tablas)
	call capas_a_espacio		;af06   ; Las dos capas del editor (0xD97D, 0x1E4 bytes) a espacios
	ld hl,0b27dh		;af09   ; la pantalla de fin (0xB27D, RLE): 16 de ancho, salto 6, desde 0xDA04
	ld de,0db61h		;af0c   ; 0xDB61: la capa 2
	call descomprime_rle		;af0f   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld hl,0db61h		;af12   ; 0xDB61: la capa 2
	ld de,0da04h		;af15
	ld a,010h		;af18
	ld (0d870h),a		;af1a   ; 0xD870: el ancho del rectangulo
	ld a,006h		;af1d
	ld (0d871h),a		;af1f   ; 0xD871: el salto del rectangulo
	call copia_rectangulo		;af22   ; Copia filas de 0xD870 bytes, saltando 0xD871 en el destino, hasta un 0
	call editor_capa1		;af25   ; La capa 1 en pantalla
	call espera_soltar		;af28   ; Espera a soltar el boton y la palanca
	call inicia_sonido		;af2b   ; Los dos canales de sonido parados
	ld a,00bh		;af2e   ; el sonido 11
	call toca		;af30   ; Toca el sonido A guardando los registros
	ld e,00ah		;af33   ; cuenta atras de 10 a 1
L_AF35:
	ld hl,019cch		;af35   ; 0x19CC: pantalla, fila 14 columna 12
	ld b,0ffh		;af38
	ld a,e			;af3a
	call dos_cifras_vram		;af3b   ; A en 2 cifras con WRTVRM
	ld b,03ch		;af3e   ; 60 cuadros por numero
L_AF40:
	call espera_cuadro		;af40   ; Espera la interrupcion siguiente
	call boton		;af43   ; NZ si el boton del mando 0xD004 esta pulsado (GTTRIG)
	jr nz,L_AF4F		;af46   ; el boton: sin acarreo
	djnz L_AF40		;af48
	dec e			;af4a
	jr nz,L_AF35		;af4b
	scf			;af4d   ; acabada la cuenta: acarreo
	ret			;af4e
L_AF4F:
	and a			;af4f
	ret			;af50
espera_soltar:		; Espera a soltar el boton y la palanca
	call boton		;af51   ; NZ si el boton del mando 0xD004 esta pulsado (GTTRIG)
	jr nz,espera_soltar		;af54   ; -> Espera a soltar el boton y la palanca
espera_palanca_suelta:		; Espera a soltar la palanca
	call palanca		;af56   ; A = la direccion del mando 0xD004 (GTSTCK)
	jr nz,espera_palanca_suelta		;af59   ; -> Espera a soltar la palanca
	ret			;af5b
pon_icono:		; El icono elegido en su hueco de la clave (0xD85A + n)
	ld a,(0d864h)		;af5c   ; 0xD864: el modo de la clave (0 PASSWORD, 1 SPECIAL WORD)
	and a			;af5f
	ld a,(0d918h)		;af60   ; el hueco segun la columna del cursor: desde 7 (PASSWORD) o 6 (SPECIAL WORD), cada 2
	ld c,000h		;af63
	jr z,L_AF6D		;af65
	sub 006h		;af67
	jr z,L_AF76		;af69
	jr L_AF71		;af6b
L_AF6D:
	sub 007h		;af6d
L_AF6F:
	jr z,L_AF76		;af6f
L_AF71:
	inc c			;af71
	sub 002h		;af72
	jr L_AF6F		;af74
L_AF76:
	ld b,000h		;af76   ; el icono en la clave metida
	ld hl,0d85ah		;af78   ; 0xD85A: la clave metida
	add hl,bc			;af7b
	ld a,(0d855h)		;af7c   ; 0xD855: el icono elegido
	ld (hl),a			;af7f
	ld hl,0d917h		;af80   ; y sus 2x2 caracteres en la pantalla, en el cursor
	call vram_de_cursor		;af83   ; HL = 0x1800 + fila (HL) * 32 + columna (HL+1)
	ld de,0d856h		;af86   ; 0xD856: los caracteres del icono
	ld b,002h		;af89
	call escribe_b_vram		;af8b   ; B bytes de DE a la VRAM HL
	ld bc,0001eh		;af8e
	add hl,bc			;af91
	ld b,002h		;af92
escribe_b_vram:		; B bytes de DE a la VRAM HL
	ld a,(de)			;af94
	call 0004dh		;af95   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;af98
	inc de			;af99
	djnz escribe_b_vram		;af9a
	ret			;af9c
vram_de_cursor:		; HL = 0x1800 + fila (HL) * 32 + columna (HL+1)
	ld a,(hl)			;af9d   ; (HL) la fila, (HL+1) la columna
	inc hl			;af9e
	push hl			;af9f
	ld hl,00000h		;afa0
	and a			;afa3
	jr z,L_AFAD		;afa4
	ld b,a			;afa6
	ld de,00020h		;afa7
L_AFAA:
	add hl,de			;afaa
	djnz L_AFAA		;afab
L_AFAD:
	ex de,hl			;afad   ; DE = la fila x 32
	pop hl			;afae
	ld a,(hl)			;afaf   ; + la columna
	ld l,a			;afb0
	ld h,000h		;afb1
	ld bc,01800h		;afb3   ; + 0x1800
	add hl,bc			;afb6
	add hl,de			;afb7
	ret			;afb8
fondo_clave:		; La pantalla de iconos (0xB0B8, RLE) a la tabla de nombres
	ld hl,0b0b8h		;afb9
	ld de,0c000h		;afbc   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call descomprime_rle		;afbf   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld hl,0c000h		;afc2   ; la pantalla entera
	ld de,01800h		;afc5   ; 0x1800: pantalla, fila 0 columna 0
	ld bc,00300h		;afc8
	jp 0005ch		;afcb   ; BIOS LDIRVM - Block transfers to VRAM from memory
pinta_ronda_elegida:		; La ronda elegida o " NG"
	ld hl,01a95h		;afce   ; 0x1A95: pantalla, fila 20 columna 21
	ld a,(0c81bh)		;afd1   ; 0xC81B: la ronda
	cp 0ffh		;afd4   ; 0xFF: " NG"
	jp nz,tres_cifras		;afd6   ; -> A en decimal de 3 cifras con WRTVRM (sin ceros delante)
	ld de,0afdfh		;afd9
	jp texto_0		;afdc   ; -> Texto de DE hasta un 0 en la VRAM HL

; ----------------------------------------------------------------------
; DATOS texto_ng: " NG"
;   0xafdf..0xafe3  (4 bytes)
DATA_texto_ng:
	defb 020h,04eh,047h,000h	; afdf

; ======================================================================
; CODIGO 0xafe3..0xb024  (65 bytes)
; ======================================================================


llena_b:		; B bytes de A desde HL
	ld (hl),a			;afe3
	inc hl			;afe4
	djnz llena_b		;afe5
	ret			;afe7
textos_clave:		; "SPECIAL WORD" o "PASSWORD", "ROUND" y los huecos
	ld a,(0d864h)		;afe8   ; 0xD864: el modo de la clave (0 PASSWORD, 1 SPECIAL WORD)
	and a			;afeb
	jr z,L_B000		;afec
	ld hl,01829h		;afee   ; SPECIAL WORD arriba y abajo
	ld de,0b024h		;aff1
	call texto_0		;aff4   ; Texto de DE hasta un 0 en la VRAM HL
	ld hl,01a49h		;aff7   ; 0x1A49: pantalla, fila 18 columna 9
	ld de,0b024h		;affa
	jp texto_0		;affd   ; -> Texto de DE hasta un 0 en la VRAM HL
L_B000:
	ld hl,0182bh		;b000   ; PASSWORD arriba y abajo, "ROUND" y la linea de la ronda
	ld de,0b033h		;b003
	call texto_0		;b006   ; Texto de DE hasta un 0 en la VRAM HL
	ld hl,01a47h		;b009   ; 0x1A47: pantalla, fila 18 columna 7
	ld de,0b033h		;b00c
	call texto_0		;b00f   ; Texto de DE hasta un 0 en la VRAM HL
	ld hl,01a54h		;b012   ; 0x1A54: pantalla, fila 18 columna 20
	ld de,0b03eh		;b015
	call texto_0		;b018   ; Texto de DE hasta un 0 en la VRAM HL
	ld hl,01a74h		;b01b   ; 0x1A74: pantalla, fila 19 columna 20
	ld de,0b044h		;b01e
	jp texto_0		;b021   ; -> Texto de DE hasta un 0 en la VRAM HL

; ----------------------------------------------------------------------
; DATOS textos_clave_d: "SPECIAL WORD", "PASSWORD", "ROUND" y los 5 huecos
;   0xb024..0xb04a  (38 bytes)

; ----------------------------------------------------------------------
; ===== DATOS: claves y pantallas =====
; ----------------------------------------------------------------------
DATA_textos_clave_d:
	defb 022h,053h,050h,045h,043h,049h,041h,04ch,020h,057h,04fh,052h,044h,022h,000h,022h	; b024  "SPECIAL WORD"."
	defb 050h,041h,053h,053h,057h,04fh,052h,044h,022h,000h,052h,04fh,055h,04eh,044h,000h	; b034  PASSWORD".ROUND.
	defb 05bh,05bh,05bh,05bh,05bh,000h	; b044

; ----------------------------------------------------------------------
; DATOS claves: 20 claves de 5 iconos: rondas 6, 11, 16 ... 96 y 100
;   0xb04a..0xb0ae  (100 bytes)
DATA_claves:
	defb 01dh,007h,00bh,00eh,01fh,01eh,001h,01bh,009h,005h,002h,022h,014h,003h,008h,004h	; b04a  ..........."....
	defb 016h,013h,00ah,010h,018h,015h,006h,021h,020h,00dh,00fh,012h,01ch,022h,00ch,001h	; b05a  .......! ...."..
	defb 019h,00ah,01eh,017h,008h,00bh,01fh,008h,00eh,004h,018h,009h,013h,01ah,01ah,011h	; b06a  ................
	defb 002h,021h,015h,017h,011h,014h,020h,00fh,006h,01dh,00dh,00ah,019h,016h,005h,003h	; b07a  .!.... .........
	defb 01ch,007h,012h,010h,01bh,00ch,00ah,001h,018h,009h,021h,003h,015h,020h,01eh,004h	; b08a  ..........!.. ..
	defb 007h,00ah,00fh,022h,014h,01bh,01dh,017h,00dh,019h,010h,01ch,012h,01ah,011h,013h	; b09a  ..."............
	defb 00bh,016h,00eh,01eh	; b0aa

; ----------------------------------------------------------------------
; DATOS clave_especial: La clave especial de 10 iconos
;   0xb0ae..0xb0b8  (10 bytes)
DATA_clave_especial:
	defb 00eh,002h,005h,001h,00ch,001h,006h,00ah,01fh,021h	; b0ae  .........!

; ----------------------------------------------------------------------
; DATOS pantalla_iconos: La pantalla de los iconos (RLE)
;   0xb0b8..0xb212  (346 bytes)
DATA_pantalla_iconos:
	defb 0e0h,0e0h,0ffh,000h,000h,000h,024h,0f3h,025h,026h,0e5h,000h,027h,0f3h,000h,028h	; b0b8  ......$.%&..'..(
	defb 0e5h,000h,027h,000h,0d0h,0d1h,000h,0d4h,0d5h,000h,0d8h,0d9h,000h,0dch,0ddh,000h	; b0c8  ..'.............
	defb 008h,009h,000h,00ch,00dh,000h,078h,079h,000h,028h,0e5h,000h,027h,000h,0d2h,0d3h	; b0d8  ......xy.(..'...
	defb 000h,0d6h,0d7h,000h,0dah,0dbh,000h,0deh,0dfh,000h,00ah,00bh,000h,00eh,00fh,000h	; b0e8  ................
	defb 07ah,07bh,000h,028h,0e5h,000h,027h,0f3h,000h,028h,0e5h,000h,027h,000h,080h,081h	; b0f8  z{.(..'..(..'...
	defb 000h,084h,085h,000h,088h,089h,000h,08ch,08dh,000h,004h,005h,000h,006h,006h,000h	; b108  ................
	defb 074h,075h,000h,028h,0e5h,000h,027h,000h,082h,083h,000h,086h,087h,000h,08ah,08bh	; b118  tu.(..'.........
	defb 000h,08eh,08fh,000h,004h,005h,000h,007h,007h,000h,076h,077h,000h,028h,0e5h,000h	; b128  ..........vw.(..
	defb 027h,0f3h,000h,028h,0e5h,000h,027h,000h,0a0h,0b0h,000h,0b2h,0a5h,000h,0b4h,0b5h	; b138  '..(..'.........
	defb 000h,0ach,0adh,000h,0c4h,0c5h,000h,0c8h,0c9h,000h,070h,071h,000h,028h,0e5h,000h	; b148  ..........pq.(..
	defb 027h,000h,0a2h,0a3h,000h,0a6h,0a7h,000h,0aah,0abh,000h,0aeh,0afh,000h,0c6h,0c7h	; b158  '...............
	defb 000h,0cah,0cbh,000h,070h,071h,000h,028h,0e5h,000h,027h,0f3h,000h,028h,0e5h,000h	; b168  ....pq.(..'..(..
	defb 027h,000h,090h,091h,000h,094h,095h,000h,098h,099h,000h,09ch,09dh,000h,0b8h,0b9h	; b178  '...............
	defb 000h,0bch,0bdh,000h,05ch,05ch,000h,028h,0e5h,000h,027h,000h,092h,093h,000h,096h	; b188  ....\\.(..'.....
	defb 097h,000h,09ah,09bh,000h,09eh,09fh,000h,0bah,0bbh,000h,0beh,0bfh,000h,05ch,05ch	; b198  ..............\\
	defb 000h,028h,0e5h,000h,027h,0f3h,000h,028h,0e5h,000h,027h,000h,010h,011h,000h,014h	; b1a8  .(..'..(..'.....
	defb 015h,000h,018h,019h,000h,01ch,01dh,000h,02ch,02dh,000h,0cch,0cdh,000h,042h,000h	; b1b8  ........,-....B.
	defb 000h,028h,0e5h,000h,027h,000h,012h,013h,000h,016h,017h,000h,01ah,01bh,000h,01eh	; b1c8  .(..'...........
	defb 01fh,000h,02eh,02fh,000h,0ceh,0cfh,000h,000h,053h,000h,028h,0e5h,000h,027h,0f3h	; b1d8  .../.....S.(..'.
	defb 05bh,028h,0e5h,000h,027h,0f3h,000h,028h,0e5h,000h,027h,0f3h,000h,028h,0e5h,000h	; b1e8  [(..'..(..'..(..
	defb 027h,0f3h,000h,028h,0e1h,000h,0e1h,05dh,029h,0e0h,02ah,023h,0ebh,02ah,023h,0e0h	; b1f8  '..(...]).*#.*#.
	defb 02ah,02bh,0e1h,05dh,0fdh,072h,0fdh,073h,0e0h,0e0h	; b208  *+.].r.s..

; ----------------------------------------------------------------------
; DATOS pantalla_muestra_clave: La pantalla que ensena la clave (RLE)
;   0xb212..0xb27d  (107 bytes)
DATA_pantalla_muestra_clave:
	defb 0c0h,080h,024h,089h,025h,026h,027h,020h,020h,050h,041h,053h,053h,057h,04fh,052h	; b212  ..$.%&'  PASSWOR
	defb 044h,020h,020h,028h,027h,089h,05bh,028h,027h,089h,020h,028h,027h,089h,020h,028h	; b222  D  ('.[('. ('. (
	defb 029h,080h,02ah,023h,081h,02ah,023h,080h,02ah,02bh,080h,020h,0d0h,0d1h,081h,020h	; b232  ).*#.*#.*+. ... 
	defb 0dch,0ddh,083h,020h,0d2h,0d3h,081h,020h,0deh,0dfh,08eh,020h,024h,089h,025h,026h	; b242  ... ... ... $.%&
	defb 027h,053h,050h,045h,043h,049h,041h,04ch,082h,020h,028h,027h,020h,020h,057h,04fh	; b252  'SPECIAL. ('  WO
	defb 052h,044h,083h,020h,028h,029h,089h,02ah,02bh,08ch,020h,050h,055h,053h,048h,020h	; b262  RD. ().*+. PUSH 
	defb 041h,04eh,059h,020h,04bh,045h,059h,03ah,000h,080h,080h	; b272  ANY KEY:...

; ----------------------------------------------------------------------
; DATOS pantalla_game_over: La pantalla de fin (RLE)
;   0xb27d..0xb2da  (93 bytes)
DATA_pantalla_game_over:
	defb 0c0h,080h,024h,08bh,025h,026h,027h,08bh,020h,028h,027h,020h,020h,05eh,043h,04fh	; b27d  ..$.%&'. ('  ^CO
	defb 04eh,054h,049h,04eh,055h,045h,05eh,020h,020h,028h,027h,020h,089h,05bh,020h,028h	; b28d  NTINUE^  (' .[ (
	defb 027h,020h,050h,055h,053h,048h,020h,041h,04eh,059h,020h,04bh,045h,059h,020h,028h	; b29d  ' PUSH ANY KEY (
	defb 027h,020h,089h,05bh,020h,028h,027h,020h,020h,0d0h,0d1h,083h,020h,0dch,0ddh,020h	; b2ad  ' .[ ('  ... .. 
	defb 020h,028h,027h,020h,020h,0d2h,0d3h,022h,022h,020h,020h,022h,022h,0deh,0dfh,020h	; b2bd   ('  ..""  "".. 
	defb 020h,028h,027h,08bh,020h,028h,029h,08bh,02ah,02bh,000h,080h,080h	; b2cd   ('. ().*+...

; ======================================================================
; CODIGO 0xb2da..0xb3f0  (278 bytes)
; ======================================================================


muestra_titulo:		; El titulo; si se pulsa, musica 8 (salvo CONSTRUCTION) y los graficos del juego; acarreo si se acaba el tiempo (demostracion)
	call titulo_espera		;b2da   ; sin tocar nada en 600 cuadros: acarreo (la demostracion)
	push af			;b2dd
	jr c,L_B2ED		;b2de
	ld a,(0c81ah)		;b2e0   ; con el boton: el sonido 8 (salvo CONSTRUCTION) y espera a que acabe
	cp 002h		;b2e3
	ld a,008h		;b2e5
	call nz,toca		;b2e7   ; Toca el sonido A guardando los registros
	call espera_musica		;b2ea   ; Espera a que acabe el efecto que suena
L_B2ED:
	call 00041h		;b2ed   ; BIOS DISSCR - Inhibits the screen display | los graficos del juego otra vez, con la pantalla apagada
	call carga_graficos		;b2f0   ; Los patrones (0x8B97, comprimidos con diccionario) y los colores (0x9097, RLE) en los...
	call 00044h		;b2f3   ; BIOS ENASCR - Displays the screen
	pop af			;b2f6
	ret			;b2f7
titulo_espera:		; 600 cuadros esperando el boton de cualquiera de los 3 mandos (el que pulsa queda en 0xD004)
	call graficos_titulo		;b2f8   ; Patrones (0xB506) y colores (0xB585) de los 27 caracteres del titulo en los 3 tercios
	call pantalla_titulo		;b2fb   ; El titulo (0xB3F0) y el texto de abajo (0xB5DF)
	ld hl,00258h		;b2fe   ; 600 cuadros
L_B301:
	push hl			;b301
	call espera_cuadro		;b302   ; Espera la interrupcion siguiente
	ld b,003h		;b305   ; el boton de las palancas 2 y 1 y la barra del teclado: el que se pulse queda como mando
L_B307:
	ld a,b			;b307
	dec a			;b308
	ld (0d004h),a		;b309   ; 0xD004: el mando (0 teclado, 1-2 palancas)
	call boton		;b30c   ; NZ si el boton del mando 0xD004 esta pulsado (GTTRIG)
	jr nz,menu		;b30f   ; -> El menu: 1/2 jugadores con izquierda y derecha, TYPE A, TYPE B, CONSTRUCTION con arriba y...
	djnz L_B307		;b311
	pop hl			;b313
	dec hl			;b314
	ld a,l			;b315
	or h			;b316
	jr nz,L_B301		;b317
	scf			;b319
	ret			;b31a
menu:		; El menu: 1/2 jugadores con izquierda y derecha, TYPE A, TYPE B, CONSTRUCTION con arriba y abajo
	pop hl			;b31b
	ld hl,0b631h		;b31c   ; el menu de abajo (0xB631)
	call texto_abajo		;b31f   ; Un texto RLE a la VRAM 0x1A20 (7 filas)
	call flecha_menu		;b322   ; La flecha 0x5E en la opcion 0xC81A y el numero de jugadores
L_B325:
	call espera_soltar		;b325   ; Espera a soltar el boton y la palanca
L_B328:
	call boton		;b328   ; el boton empieza
	ret nz			;b32b
	call palanca		;b32c   ; A = la direccion del mando 0xD004 (GTSTCK)
	jr z,L_B328		;b32f
	ld hl,0c81ah		;b331   ; 0xC81A: el menu (0 TYPE A, 1 TYPE B, 2 CONSTRUCTION)
	cp 001h		;b334   ; arriba y abajo: la opcion (de 2 a 0 y de 0 a 2 dan la vuelta)
	jr z,L_B34D		;b336
	cp 005h		;b338
	jr z,L_B355		;b33a
	cp 003h		;b33c   ; izquierda o derecha: 1 o 2 jugadores
	jr z,L_B344		;b33e
	cp 007h		;b340
	jr nz,L_B325		;b342
L_B344:
	ld hl,0c80eh		;b344   ; 0xC80E: dos jugadores
	ld a,(hl)			;b347
	xor 001h		;b348
	ld (hl),a			;b34a
	jr L_B35D		;b34b
L_B34D:
	dec (hl)			;b34d
	jp p,L_B35D		;b34e
	ld (hl),002h		;b351
	jr L_B35D		;b353
L_B355:
	inc (hl)			;b355
	ld a,(hl)			;b356
	cp 003h		;b357
	jr c,L_B35D		;b359
	ld (hl),000h		;b35b
L_B35D:
	call flecha_menu		;b35d   ; La flecha 0x5E en la opcion 0xC81A y el numero de jugadores
	jr L_B325		;b360
flecha_menu:		; La flecha 0x5E en la opcion 0xC81A y el numero de jugadores
	ld b,003h		;b362   ; borra las 3 flechas (filas 19-21 columna 10)
	ld de,00020h		;b364
	ld hl,01a6ah		;b367   ; 0x1A6A: pantalla, fila 19 columna 10
	push hl			;b36a
L_B36B:
	ld a,020h		;b36b
	call 0004dh		;b36d   ; BIOS WRTVRM - Writes data in VRAM
	add hl,de			;b370
	djnz L_B36B		;b371
	pop de			;b373
	ld a,(0c81ah)		;b374   ; la flecha en la fila de la opcion (x 32 con 3 rrca)
	rrca			;b377
	rrca			;b378
	rrca			;b379
	ld l,a			;b37a
	ld h,000h		;b37b
	add hl,de			;b37d
	ld a,05eh		;b37e
	call 0004dh		;b380   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,01a2dh		;b383   ; el numero de jugadores ('1' o '2') en la fila 17 columna 13
	ld a,(0c80eh)		;b386   ; 0xC80E: dos jugadores
	add a,031h		;b389
	jp 0004dh		;b38b   ; BIOS WRTVRM - Writes data in VRAM
graficos_titulo:		; Patrones (0xB506) y colores (0xB585) de los 27 caracteres del titulo en los 3 tercios
	ld hl,0b506h		;b38e   ; los patrones del titulo (0xB506): 216 bytes (27 caracteres) en los tres tercios
	ld de,0c000h		;b391   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call descomprime_patrones		;b394   ; Descompresor de patrones: (C mascara, B marca); repeticiones y copias de un caracter ya...
	ld de,00000h		;b397
	call titulo_a_vram		;b39a   ; 216 bytes de 0xC000 a la VRAM DE
	ld de,00800h		;b39d
	call titulo_a_vram		;b3a0   ; 216 bytes de 0xC000 a la VRAM DE
	ld de,01000h		;b3a3
	call titulo_a_vram		;b3a6   ; 216 bytes de 0xC000 a la VRAM DE
	ld hl,0b585h		;b3a9   ; y sus colores (0xB585)
	ld de,0c000h		;b3ac   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call descomprime_rle		;b3af   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld de,02000h		;b3b2
	call titulo_a_vram		;b3b5   ; 216 bytes de 0xC000 a la VRAM DE
	ld de,02800h		;b3b8
	call titulo_a_vram		;b3bb   ; 216 bytes de 0xC000 a la VRAM DE
	ld de,03000h		;b3be
titulo_a_vram:		; 216 bytes de 0xC000 a la VRAM DE
	ld hl,0c000h		;b3c1   ; 216 bytes de 0xC000
	ld bc,000d8h		;b3c4
	jp 0005ch		;b3c7   ; BIOS LDIRVM - Block transfers to VRAM from memory
pantalla_titulo:		; El titulo (0xB3F0) y el texto de abajo (0xB5DF)
	ld hl,0b3f0h		;b3ca
	call pantalla_rle		;b3cd   ; Descomprime una pantalla (RLE) en 0xC000 y la pasa a la tabla de nombres
	ld hl,019e0h		;b3d0   ; las filas 15 y 16 en blanco
	ld bc,00040h		;b3d3
	ld a,020h		;b3d6
	call 00056h		;b3d8   ; BIOS FILVRM - Fills VRAM with value | FILVRM: 64 bytes de 0x20 desde 0x19E0 (pantalla, fila 15 columna 0)
	ld hl,0b5dfh		;b3db   ; y el texto de abajo (0xB5DF)
texto_abajo:		; Un texto RLE a la VRAM 0x1A20 (7 filas)
	ld de,0c000h		;b3de   ; 0xC000: el buffer de descompresion (y las rondas del editor)
	call descomprime_rle		;b3e1   ; RLE con (C mascara, B marca): una orden repite el byte siguiente (cuenta + 3); la marca...
	ld hl,0c000h		;b3e4   ; 7 filas (224 bytes) desde la fila 17
	ld de,01a20h		;b3e7   ; 0x1A20: pantalla, fila 17 columna 0
	ld bc,000e0h		;b3ea
	jp 0005ch		;b3ed   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; DATOS titulo_nombres: La pantalla del titulo (RLE)
;   0xb3f0..0xb506  (278 bytes)

; ----------------------------------------------------------------------
; ===== DATOS: el titulo =====
; ----------------------------------------------------------------------
DATA_titulo_nombres:
	defb 0c0h,0c0h,0dfh,020h,024h,0d8h,025h,026h,0c0h,020h,027h,006h,003h,004h,006h,003h	; b3f0  ... $.%&. '.....
	defb 007h,006h,003h,007h,006h,003h,004h,002h,003h,007h,005h,070h,071h,006h,003h,007h	; b400  ...........pq...
	defb 001h,00dh,005h,002h,003h,007h,028h,0c0h,020h,027h,005h,070h,071h,005h,070h,00bh	; b410  ......(. '.pq.p.
	defb 005h,070h,00bh,005h,070h,071h,005h,070h,005h,005h,070h,071h,005h,070h,005h,005h	; b420  .p..pq.p..pq.p..
	defb 00ch,005h,005h,070h,005h,028h,0c0h,020h,027h,002h,004h,071h,005h,003h,007h,005h	; b430  ...p.(. '..q....
	defb 003h,007h,002h,004h,071h,002h,003h,00ah,005h,070h,071h,002h,003h,005h,005h,070h	; b440  ....q....pq....p
	defb 005h,005h,070h,005h,028h,0c0h,020h,027h,005h,070h,071h,005h,070h,005h,005h,070h	; b450  ..p.(. '.pq.p..p
	defb 005h,005h,070h,071h,005h,070h,005h,005h,070h,071h,005h,070h,005h,005h,070h,005h	; b460  ..pq.p..pq.p..p.
	defb 005h,070h,005h,028h,0c0h,020h,027h,008h,003h,004h,008h,003h,009h,008h,003h,009h	; b470  .p.(. '.........
	defb 008h,003h,004h,004h,070h,004h,008h,003h,004h,004h,070h,004h,004h,070h,004h,003h	; b480  ....p.....p..p..
	defb 003h,009h,028h,0c0h,020h,029h,0d8h,02ah,02bh,0c7h,020h,013h,01ah,014h,014h,017h	; b490  ..(. ).*+. .....
	defb 013h,014h,017h,020h,013h,014h,013h,014h,014h,017h,0cch,020h,0a0h,0b0h,0c3h,018h	; b4a0  ... ....... ....
	defb 019h,00eh,012h,0c0h,018h,019h,018h,018h,0b2h,0a5h,0cah,020h,0a2h,0a3h,0c0h,018h	; b4b0  ........... ....
	defb 015h,00fh,015h,014h,018h,020h,018h,016h,018h,020h,015h,00fh,0a6h,0a7h,0cah,020h	; b4c0  ..... ... ..... 
	defb 090h,091h,0c0h,018h,020h,018h,017h,018h,018h,017h,018h,017h,018h,017h,020h,018h	; b4d0  .... ......... .
	defb 094h,095h,0cah,020h,092h,093h,019h,019h,015h,011h,016h,015h,016h,015h,016h,015h	; b4e0  ... ............
	defb 016h,019h,015h,011h,016h,096h,097h,0efh,020h,040h,048h,041h,04ch,020h,031h,039h	; b4f0  ........ @HAL 19
	defb 038h,035h,0c8h,020h,0c0h,0c0h	; b500

; ----------------------------------------------------------------------
; DATOS titulo_patrones: Patrones del titulo (comprimidos)
;   0xb506..0xb585  (127 bytes)
DATA_titulo_patrones:
	defb 0e0h,0a0h,0a7h,000h,03fh,07fh,0a5h,0ffh,0a5h,0ffh,0feh,0feh,0a6h,0ffh,000h,0a6h	; b506  ....?...........
	defb 0feh,000h,0a7h,0feh,03fh,07fh,0a3h,0ffh,0feh,0feh,0f8h,0fch,0a5h,0feh,0a4h,0ffh	; b516  ....?...........
	defb 07fh,03fh,000h,0a4h,0feh,0fch,0f8h,000h,0a4h,0feh,0fch,0f8h,0fch,0a2h,0feh,082h	; b526  .?..............
	defb 0ffh,0a2h,010h,0ffh,07fh,03fh,01fh,00fh,047h,043h,041h,080h,0c8h,0e8h,0f8h,0f8h	; b536  .....?..GCA.....
	defb 0fdh,0feh,0ffh,0c3h,0c3h,0a3h,0c0h,0c3h,0c3h,0a1h,00eh,0ffh,0ffh,0a3h,0c0h,0ffh	; b546  ................
	defb 0ffh,0ffh,0ffh,0a3h,000h,0ffh,0ffh,0a1h,010h,03fh,07fh,0e0h,0a2h,0c0h,0c3h,0c3h	; b556  .........?......
	defb 0a1h,013h,0c3h,0c3h,0a2h,0c0h,0e0h,07fh,03fh,0a1h,015h,0ffh,0ffh,0a5h,0c3h,0a7h	; b566  ........?.......
	defb 0c3h,0a5h,0c3h,0ffh,0ffh,0c3h,0e7h,03ch,018h,018h,000h,081h,0c3h,0a0h,0ffh	; b576  .......<.......

; ----------------------------------------------------------------------
; DATOS titulo_colores: Colores del titulo (RLE)
;   0xb585..0xb5df  (90 bytes)
DATA_titulo_colores:
	defb 0c0h,040h,045h,0f1h,0f6h,0f6h,049h,0f1h,0feh,0f1h,043h,0feh,0e1h,044h,0f1h,0e1h	; b585  .@E...I...C..D..
	defb 046h,0f1h,0f6h,0f6h,041h,0f1h,0feh,0f1h,0f6h,0f6h,048h,0f1h,0f6h,0e6h,044h,0f1h	; b595  F...A.....H...D.
	defb 0e1h,047h,0f1h,0e1h,011h,042h,0e6h,041h,0f6h,0feh,0f6h,0f6h,0e6h,0feh,040h,0f6h	; b5a5  .G...B.A......@.
	defb 0feh,0f6h,0feh,0f6h,04dh,0f4h,040h,0f1h,042h,0f4h,040h,0f1h,042h,0f4h,040h,0f1h	; b5b5  ....M.@.B.@.B.@.
	defb 042h,0f4h,040h,0f1h,042h,0f4h,040h,0f1h,048h,0f4h,0f1h,0f1h,043h,0f4h,042h,0f1h	; b5c5  B.@.B.@.H...C.B.
	defb 052h,0f4h,040h,0f1h,0f4h,014h,040h,0f4h,040h,040h	; b5d5  R.@...@.@@

; ----------------------------------------------------------------------
; DATOS titulo_texto: El texto de abajo del titulo (RLE)
;   0xb5df..0xb631  (82 bytes)
DATA_titulo_texto:
	defb 080h,080h,085h,020h,013h,08ch,011h,014h,08ch,020h,018h,08ch,020h,018h,08ch,020h	; b5df  ... ..... .. .. 
	defb 018h,020h,020h,022h,046h,03bh,04eh,041h,04bh,041h,04dh,055h,052h,041h,020h,020h	; b5ef  .  "F;NAKAMURA  
	defb 018h,08ch,020h,018h,020h,020h,022h,049h,03bh,04fh,04bh,055h,059h,041h,04dh,041h	; b5ff  .. .  "I;OKUYAMA
	defb 080h,020h,018h,08ch,020h,018h,020h,020h,022h,048h,03bh,053h,055h,047h,049h,083h	; b60f  . .. .  "H;SUGI.
	defb 020h,018h,08ch,020h,018h,08ch,020h,018h,08ch,020h,015h,08ch,011h,016h,084h,020h	; b61f   .. .. .. ..... 
	defb 080h,080h	; b62f

; ----------------------------------------------------------------------
; DATOS titulo_menu: El menu (RLE)
;   0xb631..0xb68b  (90 bytes)
DATA_titulo_menu:
	defb 080h,080h,085h,020h,013h,011h,011h,012h,020h,020h,050h,04ch,041h,059h,045h,052h	; b631  ... ....  PLAYER
	defb 020h,010h,011h,011h,014h,08ch,020h,018h,08ch,020h,018h,08ch,020h,018h,020h,020h	; b641   ..... .. .. .  
	defb 054h,059h,050h,045h,020h,041h,084h,020h,018h,08ch,020h,018h,020h,020h,054h,059h	; b651  TYPE A. .. .  TY
	defb 050h,045h,020h,042h,084h,020h,018h,08ch,020h,018h,020h,020h,043h,04fh,04eh,053h	; b661  PE B. .. .  CONS
	defb 054h,052h,055h,043h,054h,049h,04fh,04eh,020h,018h,08ch,020h,018h,08ch,020h,018h	; b671  TRUCTION .. .. .
	defb 08ch,020h,015h,08ch,011h,016h,084h,020h,080h,080h	; b681  . ..... ..

; ======================================================================
; CODIGO 0xb68b..0xb723  (152 bytes)
; ======================================================================


inicia_sonido:		; Los dos canales de sonido parados
	xor a			;b68b   ; los dos canales parados: espera 0 y sonido 0xFF
	ld (0dd54h),a		;b68c   ; 0xDD54: el efecto: espera
	ld (0dd7bh),a		;b68f   ; 0xDD7B: la musica: espera
	dec a			;b692
	ld (0dd4fh),a		;b693   ; 0xDD4F: el efecto que suena
	ld (0dd76h),a		;b696   ; 0xDD76: la musica que suena
	ld (0dd55h),a		;b699   ; 0xDD55: el efecto: prioridad
	ld a,022h		;b69c   ; el ritmo de las prisas: 0x22
	ld (0ddaah),a		;b69e   ; 0xDDAA: el ritmo de la musica deprisa (y el fondo de su pila)
	ret			;b6a1
espera_musica:		; Espera a que acabe el efecto que suena
	ld a,(0dd54h)		;b6a2   ; lo pone a 0 la interrupcion al acabar el efecto
	and a			;b6a5
	jr nz,espera_musica		;b6a6   ; -> Espera a que acabe el efecto que suena
	ret			;b6a8
toca:		; Toca el sonido A guardando los registros
	push af			;b6a9
	push bc			;b6aa
	push de			;b6ab
	push hl			;b6ac
	call toca_sonido		;b6ad   ; 0 para la musica; si la prioridad (0xB74F) es 0x28 es musica (0xDD77); si no, efecto con...
	pop hl			;b6b0
	pop de			;b6b1
	pop bc			;b6b2
	pop af			;b6b3
	ret			;b6b4
toca_sonido:		; 0 para la musica; si la prioridad (0xB74F) es 0x28 es musica (0xDD77); si no, efecto con prioridad (0xDD50)
	and a			;b6b5   ; 0x80 o mas: nada
	ret m			;b6b6
	jr nz,L_B6BF		;b6b7   ; 0: para la musica (y se toca el sonido 0)
	ld a,0ffh		;b6b9
	ld (0dd76h),a		;b6bb   ; 0xDD76: la musica que suena
	inc a			;b6be
L_B6BF:
	ld e,a			;b6bf
	ld c,e			;b6c0
	ld b,000h		;b6c1
	ld hl,0b74fh		;b6c3   ; su prioridad (0xB74F)
	add hl,bc			;b6c6
	ld a,(hl)			;b6c7
	cp 028h		;b6c8
	jr z,L_B6DB		;b6ca
	ld a,(0dd55h)		;b6cc   ; un efecto de menos prioridad que el que suena no se toca
	cp (hl)			;b6cf
	ret c			;b6d0
	ld a,(hl)			;b6d1
	ld (0dd55h),a		;b6d2   ; 0xDD55: el efecto: prioridad
	cp 01eh		;b6d5   ; prioridad 0x1E o mas: si ya suena ese mismo, no empieza otra vez
	jr c,L_B704		;b6d7
	jr nc,L_B6FF		;b6d9
L_B6DB:
	ld a,(0dd76h)		;b6db   ; musica: si ya suena esa, nada
	cp e			;b6de
	ret z			;b6df
	ld a,e			;b6e0
	ld (0dd76h),a		;b6e1   ; 0xDD76: la musica que suena
	add a,a			;b6e4
	ld c,a			;b6e5
	ld hl,0b723h		;b6e6   ; la partitura de la tabla 0xB723
	add hl,bc			;b6e9
	ld e,(hl)			;b6ea
	inc hl			;b6eb
	ld d,(hl)			;b6ec
	di			;b6ed   ; con las interrupciones cerradas: partitura, pila (desde 0xDDAA) y espera 1 (el cuadro siguiente)
	ld (0dd77h),de		;b6ee   ; 0xDD77: la musica: partitura
	ld hl,0ddaah		;b6f2   ; 0xDDAA: el ritmo de la musica deprisa (y el fondo de su pila)
	ld (0dd79h),hl		;b6f5   ; 0xDD79: la musica: pila
	ld a,001h		;b6f8
	ld (0dd7bh),a		;b6fa   ; 0xDD7B: la musica: espera
	ei			;b6fd
	ret			;b6fe
L_B6FF:
	ld a,(0dd4fh)		;b6ff   ; 0xDD4F: el efecto que suena
	cp e			;b702
	ret z			;b703
L_B704:
	ld a,e			;b704   ; efecto: la partitura, la pila (desde 0xDD75) y espera 1
	ld (0dd4fh),a		;b705   ; 0xDD4F: el efecto que suena
	add a,a			;b708
	ld c,a			;b709
	ld hl,0b723h		;b70a
	add hl,bc			;b70d
	ld e,(hl)			;b70e
	inc hl			;b70f
	ld d,(hl)			;b710
	di			;b711
	ld (0dd50h),de		;b712   ; 0xDD50: el efecto: partitura
	ld hl,0dd75h		;b716   ; 0xDD75: escribir en la copia (musica)
	ld (0dd52h),hl		;b719   ; 0xDD52: el efecto: pila
	ld a,001h		;b71c
	ld (0dd54h),a		;b71e   ; 0xDD54: el efecto: espera
	ei			;b721
	ret			;b722

; ----------------------------------------------------------------------
; DATOS sonidos: Las direcciones de los 22 sonidos
;   0xb723..0xb74f  (44 bytes)
DATA_sonidos:
	defb 07bh,0b9h,07dh,0b9h,0c2h,0bbh,0c2h,0bbh,0deh,0bbh,007h,0bch,041h,0bch,06fh,0bch	; b723  {.}.........A.o.
	defb 096h,0bch,037h,0bdh,082h,0bdh,0bdh,0bdh,01ch,0beh,01ch,0beh,059h,0beh,059h,0beh	; b733  ..7.........Y.Y.
	defb 08dh,0beh,08dh,0beh,08dh,0beh,0d8h,0beh,039h,0bfh,09eh,0bfh	; b743  ........9...

; ----------------------------------------------------------------------
; DATOS prioridades: La prioridad de cada sonido: 0x28 = musica
;   0xb74f..0xb765  (22 bytes)
DATA_prioridades:
	defb 005h,028h,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; b74f  .(..............
	defb 01eh,01eh,01eh,01eh,01eh,01eh	; b75f

; ======================================================================
; CODIGO 0xb765..0xb8fb  (406 bytes)
; ======================================================================


sonido_cuadro:		; Cada cuadro: avanza el efecto (al PSG) y la musica (a la copia 0xDD7C); sin efecto, la copia al PSG
	xor a			;b765   ; cada cuadro; el efecto escribe directo en el PSG
	ld (0dd75h),a		;b766   ; 0xDD75: escribir en la copia (musica)
	ld hl,0dd54h		;b769   ; 0xDD54: el efecto: espera
	ld a,(hl)			;b76c
	and a			;b76d
	jr nz,L_B77A		;b76e
	ld a,0ffh		;b770   ; sin efecto: prioridad y sonido a 0xFF
	ld (0dd55h),a		;b772   ; 0xDD55: el efecto: prioridad
	ld (0dd4fh),a		;b775   ; 0xDD4F: el efecto que suena
	jr L_B791		;b778
L_B77A:
	dec (hl)			;b77a   ; el efecto: cuando se acaba la espera, sus ordenes
	jr nz,L_B791		;b77b
	ld hl,(0dd50h)		;b77d   ; 0xDD50: el efecto: partitura
	ld ix,(0dd52h)		;b780   ; 0xDD52: el efecto: pila
	call interpreta		;b784   ; Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
	ld (0dd54h),a		;b787   ; 0xDD54: el efecto: espera
	ld (0dd50h),hl		;b78a   ; 0xDD50: el efecto: partitura
	ld (0dd52h),ix		;b78d   ; 0xDD52: el efecto: pila
L_B791:
	ld a,001h		;b791   ; la musica va a la copia del PSG (0xDD7C)
	ld (0dd75h),a		;b793   ; 0xDD75: escribir en la copia (musica)
	call musica_paso		;b796   ; Un paso de la musica cuando se acaba su espera
	ld a,(0d1f2h)		;b799   ; con 0xD1F2 a 0 la musica a veces da dos pasos: va mas deprisa
	and a			;b79c
	jr nz,L_B7A9		;b79d
	ld hl,0ddaah		;b79f   ; con 0 corazones: un paso de mas cuando el bit que sale de 0xDDAA (rotando con el acarreo) es 0
	rr (hl)		;b7a2
	jr c,L_B7A9		;b7a4
	call musica_paso		;b7a6   ; Un paso de la musica cuando se acaba su espera
L_B7A9:
	xor a			;b7a9   ; si suena un efecto, la copia no va al PSG
	ld (0dd75h),a		;b7aa   ; 0xDD75: escribir en la copia (musica)
	ld a,(0dd4fh)		;b7ad   ; 0xDD4F: el efecto que suena
	and a			;b7b0
	ret p			;b7b1
	ld a,(0dd76h)		;b7b2   ; sin musica tampoco
	and a			;b7b5
	ret m			;b7b6
	ld b,00eh		;b7b7   ; los 14 registros de la copia (0xDD7C-0xDD89) al PSG, del 13 al 0
	ld hl,0dd89h		;b7b9
L_B7BC:
	ld e,(hl)			;b7bc
	ld a,b			;b7bd
	dec a			;b7be
	call escribe_psg		;b7bf   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	dec hl			;b7c2
	djnz L_B7BC		;b7c3
	ret			;b7c5
musica_paso:		; Un paso de la musica cuando se acaba su espera
	ld hl,0dd7bh		;b7c6   ; 0xDD7B: la musica: espera
	ld a,(hl)			;b7c9
	and a			;b7ca
	jr nz,L_B7D3		;b7cb   ; espera 0: la musica se acabo
	ld a,0ffh		;b7cd
	ld (0dd76h),a		;b7cf   ; 0xDD76: la musica que suena
	ret			;b7d2
L_B7D3:
	dec (hl)			;b7d3   ; cuando se acaba la espera, las ordenes hasta la espera siguiente
	ret nz			;b7d4
	ld hl,(0dd77h)		;b7d5   ; 0xDD77: la musica: partitura
	ld ix,(0dd79h)		;b7d8   ; 0xDD79: la musica: pila
	call interpreta		;b7dc   ; Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
	ld (0dd7bh),a		;b7df   ; 0xDD7B: la musica: espera
	ld (0dd77h),hl		;b7e2   ; 0xDD77: la musica: partitura
	ld (0dd79h),ix		;b7e5   ; 0xDD79: la musica: pila
	ret			;b7e9
interpreta:		; Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro, silencio 0x3D, salto 0x33, llamada 0x34, vuelta 0x35, bucle 0x36/0x37, volumen y tono relativos
	ld a,(hl)			;b7ea
	and 0c0h		;b7eb
	jr z,L_B80F		;b7ed
	rlca			;b7ef   ; el canal (1-3) x 2: el registro del tono
	rlca			;b7f0
	dec a			;b7f1
	add a,a			;b7f2   ; x 2 (registros 0, 2, 4)
	push af			;b7f3
	ld a,(hl)			;b7f4   ; la nota (6 bits) x 2 en la tabla 0xB8FB
	and 03fh		;b7f5
	add a,a			;b7f7
	exx			;b7f8   ; con los otros registros
	ld b,000h		;b7f9
	ld c,a			;b7fb
	ld hl,0b8fbh		;b7fc
	add hl,bc			;b7ff
	ld e,(hl)			;b800   ; el byte bajo del tono
	pop af			;b801
	call escribe_psg		;b802   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	inc a			;b805   ; el byte alto en el registro siguiente
	inc hl			;b806
	ld e,(hl)			;b807
	call escribe_psg		;b808   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	exx			;b80b
	inc hl			;b80c   ; la orden siguiente
	jr interpreta		;b80d   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B80F:
	ld a,(hl)			;b80f   ; 0x00-0x1F: espera (0x1F, la de 0xDD56)
	and 020h		;b810
	jr nz,L_B81E		;b812
	ld a,(hl)			;b814   ; 0x00-0x1E: la espera tal cual
	cp 01fh		;b815
	jr nz,L_B81C		;b817
	ld a,(0dd56h)		;b819   ; 0xDD56: la duracion por omision
L_B81C:
	inc hl			;b81c   ; A = la espera en cuadros
	ret			;b81d
L_B81E:
	ld a,(hl)			;b81e   ; 0x20-0x2F: registro (4 bits) = byte siguiente
	bit 4,a		;b81f   ; 0x20-0x2F
	jr nz,L_B82D		;b821
	and 00fh		;b823   ; el numero de registro
	inc hl			;b825
	ld e,(hl)			;b826   ; el valor
	call escribe_psg		;b827   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	inc hl			;b82a
	jr interpreta		;b82b   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B82D:
	cp 03dh		;b82d   ; 0x3D: los registros 0-5 a 0 (los tonos)
	jr nz,L_B840		;b82f
	ld e,000h		;b831
	ld a,000h		;b833
	ld b,006h		;b835
L_B837:
	call escribe_psg		;b837   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	inc a			;b83a   ; los registros 0-5
	djnz L_B837		;b83b
	inc hl			;b83d
	jr interpreta		;b83e   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B840:
	cp 033h		;b840   ; 0x33: salto
	jr nz,L_B84B		;b842
	inc hl			;b844   ; la direccion nueva
	ld e,(hl)			;b845
	inc hl			;b846
	ld d,(hl)			;b847
	ex de,hl			;b848
	jr interpreta		;b849   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B84B:
	cp 034h		;b84b   ; 0x34: llamada; la vuelta en la pila (IX baja)
	jr nz,L_B862		;b84d
	inc hl			;b84f
	ld e,(hl)			;b850   ; la direccion de la llamada
	inc hl			;b851
	ld d,(hl)			;b852
	inc hl			;b853
	ld (ix-001h),h		;b854   ; la vuelta (despues de la orden)
	ld (ix-002h),l		;b857
	dec ix		;b85a
	dec ix		;b85c
	ex de,hl			;b85e
	jp interpreta		;b85f   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B862:
	cp 035h		;b862   ; 0x35: vuelta
	jr nz,L_B873		;b864
	inc ix		;b866   ; saca la vuelta de la pila
	inc ix		;b868
	ld h,(ix-001h)		;b86a
	ld l,(ix-002h)		;b86d
	jp interpreta		;b870   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B873:
	cp 036h		;b873   ; 0x36: principio de bucle: las veces (0x1F, las de 0xDD56) y la direccion en la pila
	jr nz,L_B893		;b875
	inc hl			;b877
	ld a,(hl)			;b878   ; las veces
	cp 01fh		;b879
	jr nz,L_B880		;b87b
	ld a,(0dd56h)		;b87d   ; 0xDD56: la duracion por omision
L_B880:
	inc hl			;b880   ; la direccion del cuerpo del bucle
	ld (ix-001h),h		;b881
	ld (ix-002h),l		;b884
	ld (ix-003h),a		;b887
	dec ix		;b88a
	dec ix		;b88c
	dec ix		;b88e
	jp interpreta		;b890   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B893:
	cp 037h		;b893   ; 0x37: fin de bucle: si quedan veces, al principio
	jr nz,L_B8AF		;b895
	dec (ix+000h)		;b897
	jr z,L_B8A5		;b89a
	ld l,(ix+001h)		;b89c   ; quedan: al principio del cuerpo
	ld h,(ix+002h)		;b89f
	jp interpreta		;b8a2   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B8A5:
	inc ix		;b8a5   ; se acabo: fuera de la pila
	inc ix		;b8a7
	inc ix		;b8a9
	inc hl			;b8ab   ; la orden de despues
	jp interpreta		;b8ac   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B8AF:
	bit 3,a		;b8af   ; 0x30-0x32: volumen del canal + byte con signo (0 a 16)
	jr nz,L_B8D2		;b8b1
	and 003h		;b8b3   ; el registro de volumen del canal (8-10)
	add a,008h		;b8b5
	push af			;b8b7
	call lee_psg		;b8b8   ; Lee el registro A del PSG o de la copia
	and 01fh		;b8bb
	inc hl			;b8bd
	add a,(hl)			;b8be   ; mas el desplazamiento, entre 0 y 16
	jp p,L_B8C3		;b8bf
	xor a			;b8c2
L_B8C3:
	cp 011h		;b8c3
	jr c,L_B8C9		;b8c5
	ld a,010h		;b8c7
L_B8C9:
	ld e,a			;b8c9
	pop af			;b8ca
	call escribe_psg		;b8cb   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	inc hl			;b8ce
	jp interpreta		;b8cf   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...
L_B8D2:
	and 006h		;b8d2   ; 0x38-0x3F: el tono del canal + desplazamiento con signo
	ld c,a			;b8d4
	call lee_psg		;b8d5   ; Lee el registro A del PSG o de la copia
	ld e,a			;b8d8
	ld a,c			;b8d9
	inc a			;b8da
	call lee_psg		;b8db   ; Lee el registro A del PSG o de la copia
	ld d,a			;b8de
	inc hl			;b8df   ; el desplazamiento con signo a 16 bits
	push hl			;b8e0
	ld a,(hl)			;b8e1
	ld h,000h		;b8e2
	and a			;b8e4
	jp p,L_B8E9		;b8e5
	dec h			;b8e8
L_B8E9:
	ld l,a			;b8e9
	add hl,de			;b8ea
	ex de,hl			;b8eb
	pop hl			;b8ec
	ld a,c			;b8ed   ; el tono nuevo, byte bajo y alto
	call escribe_psg		;b8ee   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	ld a,c			;b8f1
	inc a			;b8f2
	ld e,d			;b8f3
	call escribe_psg		;b8f4   ; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	inc hl			;b8f7
	jp interpreta		;b8f8   ; -> Ordenes hasta una espera: nota (bits 7-6 = canal, 6 bits = nota de 0xB8FB), registro...

; ----------------------------------------------------------------------
; DATOS notas: Los tonos de las 64 notas
;   0xb8fb..0xb97b  (128 bytes)

; ----------------------------------------------------------------------
; ===== DATOS: la musica =====
; ----------------------------------------------------------------------
DATA_notas:
	defb 0aeh,006h,04eh,006h,0f3h,005h,09eh,005h,04dh,005h,001h,005h,0b9h,004h,075h,004h	; b8fb  ..N.....M.....u.
	defb 035h,004h,0f1h,003h,0c0h,003h,08ah,003h,057h,003h,027h,003h,0f9h,002h,0cfh,002h	; b90b  5.......W.'.....
	defb 0a6h,002h,080h,002h,05ch,002h,03ah,002h,01ah,002h,0f8h,001h,0e0h,001h,0c5h,001h	; b91b  ....\.:.........
	defb 0abh,001h,093h,001h,07ch,001h,067h,001h,053h,001h,040h,001h,02eh,001h,01dh,001h	; b92b  ....|.g.S.@.....
	defb 00dh,001h,0fch,000h,0f0h,000h,0e2h,000h,0d5h,000h,0c9h,000h,0beh,000h,0b3h,000h	; b93b  ................
	defb 0a9h,000h,0a0h,000h,097h,000h,08eh,000h,086h,000h,07eh,000h,078h,000h,071h,000h	; b94b  ..........~.x.q.
	defb 06ah,000h,064h,000h,05fh,000h,059h,000h,054h,000h,050h,000h,04bh,000h,047h,000h	; b95b  j.d._.Y.T.P.K.G.
	defb 043h,000h,03fh,000h,03ch,000h,038h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b96b  C.?.<.8.........

; ----------------------------------------------------------------------
; DATOS partituras: Las partituras de los 22 sonidos
;   0xb97b..0xbf9e  (1571 bytes)
DATA_partituras:
	defb 03dh,000h,027h,0b8h,028h,00fh,029h,00ch,02ah,00eh,07fh,0bfh,0cch,005h,03dh,00ah	; b97b  =.'.(.).*.....=.
	defb 05fh,09ch,005h,03dh,00ah,064h,09dh,0c7h,005h,03dh,00ah,05fh,09dh,005h,03dh,00ah	; b98b  _..=.d...=._..=.
	defb 064h,09ch,0c0h,005h,03dh,00ah,066h,09fh,005h,03dh,00ah,067h,09eh,0c7h,005h,03dh	; b99b  d...=.f..=.g...=
	defb 00ah,066h,09dh,005h,03dh,00ah,064h,09ch,0cch,005h,03dh,00ah,05fh,09ch,005h,03dh	; b9ab  .f..=.d...=._..=
	defb 00ah,05eh,09bh,0d3h,005h,03dh,005h,0d1h,005h,05dh,09ah,0cfh,005h,03dh,005h,0cdh	; b9bb  .^...=...]...=..
	defb 005h,05ch,098h,0cch,005h,0ffh,00ah,0c7h,005h,0ffh,005h,0c7h,005h,0cah,005h,0ffh	; b9cb  .\..............
	defb 005h,0cah,005h,07fh,0bfh,0cbh,005h,03dh,005h,0cbh,005h,0cch,005h,03dh,00ah,05fh	; b9db  .......=.....=._
	defb 09ch,005h,03dh,00ah,064h,09dh,0c7h,005h,03dh,00ah,05fh,09dh,005h,03dh,00ah,064h	; b9eb  ..=.d...=._..=.d
	defb 09ch,0cch,005h,03dh,005h,0cch,005h,066h,09fh,0ffh,005h,03dh,00ah,067h,09eh,0ceh	; b9fb  ...=...f...=.g..
	defb 005h,028h,010h,029h,010h,02ch,020h,067h,09eh,0ffh,02dh,000h,005h,0ceh,005h,0ffh	; ba0b  .(.)., g..-.....
	defb 007h,066h,09eh,02dh,000h,003h,065h,09eh,003h,064h,09eh,002h,028h,00fh,029h,00ch	; ba1b  .f.-..e..d..(.).
	defb 063h,09dh,0d3h,005h,03dh,00ah,0ceh,00ah,0cfh,005h,0d0h,005h,03dh,00ah,0c7h,00ah	; ba2b  c...=.......=...
	defb 0c8h,005h,0c9h,005h,03dh,00ah,0c8h,005h,03dh,00ah,0c7h,005h,03dh,00ah,06bh,0a3h	; ba3b  ....=...=...=.k.
	defb 007h,03dh,003h,06bh,0a3h,005h,07fh,0bfh,0cch,005h,03dh,00ah,068h,0a4h,005h,03dh	; ba4b  .=.k......=.h..=
	defb 00ah,064h,09fh,0c7h,005h,03dh,00ah,05fh,09ch,005h,03dh,00ah,05ch,098h,0cch,005h	; ba5b  .d...=._..=.\...
	defb 03dh,005h,0cch,005h,05dh,09ah,0ffh,005h,03dh,00ah,05dh,09ah,0cbh,005h,03dh,00ah	; ba6b  =...]...=.]...=.
	defb 05ch,098h,0cch,005h,03dh,00ah,05bh,097h,0c7h,007h,03dh,003h,05bh,097h,0c7h,005h	; ba7b  \...=.[...=.[...
	defb 03dh,01eh,05bh,097h,0c7h,007h,03dh,003h,05bh,097h,0c7h,005h,03dh,01eh,063h,09bh	; ba8b  =.[...=.[...=.c.
	defb 003h,065h,09dh,003h,068h,09fh,003h,068h,0a0h,002h,069h,0a1h,002h,06ah,0a2h,002h	; ba9b  .e..h..h..i..j..
	defb 06bh,0a3h,005h,03dh,00ah,0cch,005h,03dh,00ah,068h,0a4h,005h,03dh,00ah,068h,09fh	; baab  k..=...=.h..=.h.
	defb 0c7h,005h,03dh,00ah,064h,09fh,0cch,005h,03dh,014h,05fh,09ch,0cch,005h,03dh,00ah	; babb  ..=.d...=._...=.
	defb 05eh,09bh,0cch,005h,05dh,09ah,0cbh,005h,03dh,00ah,05ch,098h,0cch,005h,03dh,00ah	; bacb  ^...]...=.\...=.
	defb 05bh,097h,0c7h,005h,03dh,00ah,05fh,09bh,0c7h,005h,03dh,00ah,063h,09fh,0d1h,005h	; badb  [...=._...=.c...
	defb 07fh,0bfh,0d1h,005h,0d2h,005h,06bh,0a3h,0d3h,005h,03dh,014h,0d3h,005h,03dh,00ah	; baeb  ......k...=...=.
	defb 0d2h,005h,0d3h,005h,03dh,00ah,0c7h,00ah,0c6h,005h,0c5h,005h,03dh,005h,061h,09dh	; bafb  ....=.......=.a.
	defb 005h,03dh,00ah,060h,09ch,005h,061h,09dh,0d1h,005h,03dh,00ah,069h,0a1h,005h,03dh	; bb0b  .=.`..a...=.i..=
	defb 00ah,068h,09fh,0cch,005h,03dh,00ah,067h,09eh,005h,03dh,00ah,068h,09fh,0c7h,005h	; bb1b  .h...=.g..=.h...
	defb 03dh,00ah,05fh,09ch,0c6h,005h,03dh,00ah,061h,09dh,0c5h,005h,03dh,00ah,060h,09ch	; bb2b  =._...=.a...=.`.
	defb 005h,03dh,00ah,061h,09dh,0d1h,005h,03dh,00ah,064h,0a1h,0cfh,005h,03dh,00ah,068h	; bb3b  .=.a...=.d...=.h
	defb 09fh,0cch,005h,03dh,00ah,0cch,005h,03dh,005h,0d3h,005h,0d5h,005h,03dh,00ah,0d4h	; bb4b  ...=...=.....=..
	defb 005h,03dh,00ah,0d3h,005h,03dh,00ah,06bh,0a3h,005h,03dh,00ah,061h,09dh,005h,03dh	; bb5b  .=...=.k..=.a..=
	defb 00ah,062h,09eh,005h,03dh,00ah,063h,09fh,005h,03dh,005h,062h,09ah,005h,061h,099h	; bb6b  .b..=.c..=.b..a.
	defb 005h,03dh,005h,060h,098h,005h,05fh,097h,005h,03dh,00ah,068h,09dh,0c7h,005h,03dh	; bb7b  .=.`.._..=.h...=
	defb 00ah,064h,09ch,0cch,005h,03dh,019h,0c7h,005h,03dh,019h,0cch,005h,03dh,014h,0c7h	; bb8b  .d...=...=...=..
	defb 005h,03dh,00ah,0c7h,005h,0cah,005h,03dh,005h,0cbh,005h,0cch,005h,03dh,019h,0c7h	; bb9b  .=.....=.....=..
	defb 005h,03dh,019h,0cch,005h,03dh,014h,0d5h,005h,03dh,00ah,0d4h,005h,0d3h,005h,03dh	; bbab  .=...=...=.....=
	defb 005h,0d0h,005h,03dh,033h,085h,0b9h,027h,0bch,028h,00dh,029h,00ch,06ah,0aeh,0ffh	; bbbb  ...=3..'.(.).j..
	defb 006h,069h,0afh,006h,036h,004h,064h,0b4h,002h,068h,0abh,002h,05fh,0b0h,002h,037h	; bbcb  .i..6.d..h.._..7
	defb 07fh,0bfh,000h,027h,0b8h,028h,00fh,029h,00fh,02ah,00fh,041h,081h,0c1h,00ch,042h	; bbdb  ...'.(.).*.A...B
	defb 082h,0c2h,006h,043h,083h,0c3h,00ch,049h,089h,0c9h,006h,036h,003h,048h,088h,0c8h	; bbeb  ...C...I...6.H..
	defb 002h,07fh,002h,048h,0bfh,002h,088h,0ffh,002h,037h,03dh,000h,027h,088h,028h,00fh	; bbfb  ...H.....7=.'.(.
	defb 029h,00fh,02ah,00fh,026h,0ffh,040h,080h,0c0h,002h,041h,002h,042h,081h,002h,043h	; bc0b  ).*.&.@...A.B..C
	defb 082h,0c1h,002h,044h,083h,0c2h,002h,045h,084h,0c3h,002h,046h,085h,0c4h,002h,047h	; bc1b  ...D...E...F...G
	defb 086h,0c5h,002h,048h,087h,0c6h,002h,049h,088h,0c7h,002h,04ah,089h,0c8h,002h,04bh	; bc2b  ...H...I...J...K
	defb 08ah,0c9h,002h,027h,0bfh,000h,027h,0b8h,028h,00fh,029h,00ch,02ah,00dh,069h,0a1h	; bc3b  ...'..'.(.).*.i.
	defb 0dbh,006h,067h,09fh,0d9h,006h,069h,0a1h,0dbh,006h,06ah,0a2h,0dch,006h,068h,0a0h	; bc4b  ..g...i...j...h.
	defb 0dah,006h,069h,0a1h,0dbh,006h,06ah,0a2h,0dch,006h,06bh,0a3h,0ddh,006h,06eh,0a9h	; bc5b  ..i...j...k...n.
	defb 0dah,018h,03dh,000h,027h,0b8h,028h,00fh,029h,00bh,02ah,00eh,03dh,00ah,068h,09fh	; bc6b  ..=.'.(.).*.=.h.
	defb 0cfh,005h,03dh,00ah,065h,09ch,0d7h,005h,068h,0a0h,0d1h,005h,03dh,00ah,06bh,09bh	; bc7b  ..=.e...h...=.k.
	defb 0cah,005h,03dh,00ah,068h,0a7h,0e5h,01eh,00fh,03dh,000h,027h,0b8h,028h,00eh,029h	; bc8b  ..=.h....=.'.(.)
	defb 00ch,02ah,00eh,05fh,09bh,0cfh,004h,0ffh,008h,07fh,0bfh,004h,060h,09dh,0c7h,004h	; bc9b  .*._........`...
	defb 061h,09eh,0cbh,004h,03dh,008h,062h,09fh,0cah,004h,03dh,010h,05fh,09bh,0cfh,004h	; bcab  a...=.b...=._...
	defb 03dh,004h,0cdh,004h,060h,09dh,0d7h,004h,03dh,008h,061h,09eh,0cah,004h,062h,09fh	; bcbb  =...`...=.a...b.
	defb 0cfh,006h,03dh,00eh,067h,09fh,0cfh,004h,03dh,008h,067h,0a0h,0cch,002h,03dh,002h	; bccb  ..=.g...=.g...=.
	defb 067h,0a0h,0d6h,004h,03dh,008h,069h,0a5h,0cfh,008h,03dh,018h,018h,069h,0a5h,0cfh	; bcdb  g...=.i...=..i..
	defb 004h,0ffh,008h,07fh,0bfh,004h,068h,0a4h,0cah,004h,067h,0a4h,0d6h,004h,03dh,008h	; bceb  ......h...g...=.
	defb 065h,0a2h,0d0h,004h,03dh,008h,0d5h,004h,065h,0a2h,0cfh,004h,03dh,008h,062h,09fh	; bcfb  e...=...e...=.b.
	defb 004h,05fh,09bh,004h,07fh,0bfh,008h,062h,09fh,004h,07fh,0bfh,008h,065h,0a2h,004h	; bd0b  ._.....b.....e..
	defb 07fh,0bfh,008h,062h,09fh,0cdh,004h,03dh,008h,065h,09eh,0d5h,002h,03dh,002h,066h	; bd1b  ...b...=.e...=.f
	defb 09eh,0d5h,004h,03dh,008h,066h,09fh,0cfh,008h,03dh,008h,000h,027h,0b8h,028h,00fh	; bd2b  ...=.f...=..'.(.
	defb 029h,00fh,02ah,00fh,040h,080h,0c0h,003h,046h,086h,0c6h,003h,04bh,08bh,0cbh,003h	; bd3b  ).*.@...F...K...
	defb 04fh,08fh,0cfh,003h,053h,093h,0d3h,003h,056h,096h,0d6h,003h,05ah,09ah,0dah,003h	; bd4b  O...S...V...Z...
	defb 05dh,09dh,0ddh,003h,060h,0a0h,0e0h,003h,066h,0a6h,0e6h,003h,06ah,0aah,0eah,003h	; bd5b  ]...`...f...j...
	defb 06eh,0aeh,0eeh,003h,071h,0b1h,0f1h,003h,074h,0b4h,0f4h,003h,078h,0b8h,0f8h,003h	; bd6b  n...q...t...x...
	defb 07bh,0bbh,0fbh,003h,03dh,003h,000h,027h,0b8h,028h,00fh,029h,00fh,02ah,00fh,041h	; bd7b  {...=..'.(.).*.A
	defb 081h,0c1h,001h,042h,082h,0c2h,001h,041h,081h,0c1h,001h,040h,080h,0c0h,001h,03dh	; bd8b  ...B...A...@...=
	defb 001h,056h,096h,0d6h,001h,057h,097h,0d7h,001h,056h,096h,0d6h,001h,055h,080h,04bh	; bd9b  .V...W...V...U.K
	defb 08bh,0cbh,001h,04ch,08ch,0cch,001h,04bh,08bh,0cbh,001h,04ah,08ah,0cah,001h,03dh	; bdab  ...L...K...J...=
	defb 001h,000h,027h,0b8h,028h,00fh,029h,00ch,02ah,00dh,06dh,0a8h,0e5h,008h,0ffh,002h	; bdbb  ..'.(.).*.m.....
	defb 06eh,0a8h,0e5h,005h,06dh,0bfh,0ffh,00ah,06ch,0a7h,0e4h,005h,06bh,0a6h,0e3h,008h	; bdcb  n...m...l...k...
	defb 0ffh,002h,06ch,0a6h,0e3h,005h,06bh,0bfh,0ffh,00ah,06ah,0a5h,0e2h,005h,069h,0a4h	; bddb  ..l...k...j...i.
	defb 0e0h,00ah,03dh,005h,067h,0a3h,0d9h,00ah,03dh,005h,06ah,0a4h,0dah,008h,03dh,002h	; bdeb  ..=.g...=.j...=.
	defb 068h,09eh,0ceh,005h,03dh,00ah,06eh,0a3h,0d3h,00fh,0ffh,005h,0ceh,00ah,0ffh,005h	; bdfb  h...=.n.........
	defb 0a4h,0d6h,008h,0ffh,002h,0cfh,005h,0ffh,00ah,0aah,0d7h,01eh,01eh,004h,03dh,005h	; be0b  ..............=.
	defb 000h,027h,0b8h,028h,00fh,029h,00ch,02ah,00dh,069h,0a5h,0e0h,003h,03dh,002h,067h	; be1b  .'.(.).*.i...=.g
	defb 0a5h,0e2h,003h,03dh,002h,068h,0a4h,0dfh,003h,03dh,002h,06ah,0a9h,0e5h,003h,03dh	; be2b  ...=.h...=.j...=
	defb 002h,06bh,0a7h,0e2h,003h,03dh,002h,06eh,0ach,0eah,003h,03dh,002h,06fh,0ach,0e8h	; be3b  .k...=.n...=.o..
	defb 003h,03dh,007h,06eh,0aah,0eah,003h,06fh,0ach,0e8h,010h,03dh,003h,000h,027h,0b8h	; be4b  .=.n...o...=..'.
	defb 028h,00eh,029h,00dh,02ah,00dh,05fh,09ch,0d8h,004h,03dh,001h,065h,0a2h,0deh,004h	; be5b  (.).*._...=.e...
	defb 03dh,001h,063h,0a0h,0dch,004h,03dh,001h,06ah,0a7h,0e3h,004h,03dh,001h,066h,0a3h	; be6b  =.c...=.j...=.f.
	defb 0dfh,004h,03dh,001h,06ch,0a9h,0e5h,004h,03dh,001h,06bh,0a8h,0e4h,010h,010h,03dh	; be7b  ..=.l...=.k....=
	defb 001h,000h,027h,0b8h,028h,00fh,029h,00bh,02ah,00dh,05ch,09ch,0d8h,006h,03dh,006h	; be8b  ..'.(.).*.\...=.
	defb 066h,09ch,0d8h,004h,03dh,002h,066h,09ch,0d8h,00ch,03dh,006h,061h,0a1h,0ddh,006h	; be9b  f...=.f...=.a...
	defb 03dh,006h,06bh,0a1h,0ddh,004h,03dh,002h,06bh,0a1h,0ddh,00ch,03dh,006h,05fh,09ch	; beab  =.k...=.k...=._.
	defb 0d8h,006h,03dh,006h,068h,0a3h,0e0h,004h,03dh,002h,066h,0a3h,0ddh,006h,03dh,006h	; bebb  ..=.h...=.f...=.
	defb 06ch,0a7h,0e4h,004h,03dh,002h,069h,0a5h,0e0h,012h,03dh,002h,000h,027h,0b8h,028h	; becb  l...=.i...=..'.(
	defb 00fh,029h,00fh,02ah,00fh,075h,0b1h,0e8h,034h,02fh,0bfh,068h,0b5h,0f1h,034h,01bh	; bedb  .).*.u..4/.h..4.
	defb 0bfh,071h,0a8h,0f5h,034h,01bh,0bfh,075h,0b1h,0e8h,034h,01bh,0bfh,068h,0b5h,0f1h	; beeb  .q..4..u..4..h..
	defb 034h,01bh,0bfh,071h,0a8h,0f5h,034h,011h,0bfh,075h,0b1h,0e8h,034h,025h,0bfh,068h	; befb  4..q..4..u..4%.h
	defb 0b5h,0f1h,002h,03dh,002h,000h,002h,03dh,002h,030h,0ffh,031h,0ffh,032h,0ffh,035h	; bf0b  ...=...=.0.1.2.5
	defb 002h,03dh,002h,030h,0feh,031h,0feh,032h,0feh,035h,002h,03dh,002h,030h,002h,031h	; bf1b  .=.0.1.2.5.=.0.1
	defb 002h,032h,002h,035h,004h,03dh,002h,030h,0feh,031h,0feh,032h,0feh,035h,027h,0b8h	; bf2b  .2.5.=.0.1.2.5'.
	defb 028h,00fh,029h,00bh,02ah,00eh,063h,0bfh,0d3h,034h,090h,0bfh,09fh,0dah,034h,096h	; bf3b  (.).*.c..4....4.
	defb 0bfh,09fh,0dah,034h,096h,0bfh,063h,0d3h,034h,090h,0bfh,065h,0d5h,034h,090h,0bfh	; bf4b  ...4..c.4..e.4..
	defb 0a1h,0dch,034h,096h,0bfh,0a1h,0dch,034h,096h,0bfh,065h,0d5h,034h,090h,0bfh,066h	; bf5b  ..4....4..e.4..f
	defb 0ceh,034h,090h,0bfh,061h,09eh,0ceh,034h,096h,0bfh,06ah,09ah,0cdh,034h,096h,0bfh	; bf6b  .4..a..4..j..4..
	defb 066h,09eh,0dah,034h,096h,0bfh,03dh,008h,03dh,034h,096h,0bfh,03dh,034h,096h,0bfh	; bf7b  f..4..=.=4..=4..
	defb 03dh,034h,096h,0bfh,000h,027h,0b8h,003h,03dh,004h,035h,027h,098h,026h,00ah,003h	; bf8b  =4...'..=.5'.&..
	defb 03dh,004h,035h	; bf9b

; ======================================================================
; CODIGO 0xbf9e..0xbfd6  (56 bytes)
; ======================================================================


escribe_psg:		; Registro A = E: al PSG o, con 0xDD75, a la copia de la musica
	push hl			;bf9e
	push bc			;bf9f
	push af			;bfa0
	ld a,(0dd75h)		;bfa1   ; 0xDD75 a 0: directo al PSG
	and a			;bfa4
	jr nz,L_BFAE		;bfa5
	pop af			;bfa7
	call 00093h		;bfa8   ; BIOS WRTPSG - Writes data to PSG-register
	pop bc			;bfab
	pop hl			;bfac
	ret			;bfad
L_BFAE:
	pop af			;bfae   ; si no, a la copia (0xDD7C + registro)
	ld hl,0dd7ch		;bfaf   ; 0xDD7C: la copia de los registros del PSG
	ld c,a			;bfb2
	ld b,000h		;bfb3
	add hl,bc			;bfb5
	ld (hl),e			;bfb6
	pop bc			;bfb7
	pop hl			;bfb8
	ret			;bfb9
lee_psg:		; Lee el registro A del PSG o de la copia
	push hl			;bfba
	push bc			;bfbb
	push af			;bfbc
	ld a,(0dd75h)		;bfbd   ; 0xDD75 a 0: del PSG
	and a			;bfc0
	jr nz,L_BFCA		;bfc1
	pop af			;bfc3
	call 00096h		;bfc4   ; BIOS RDPSG - Reads value from PSG-register
	pop bc			;bfc7
	pop hl			;bfc8
	ret			;bfc9
L_BFCA:
	pop af			;bfca   ; si no, de la copia
	ld hl,0dd7ch		;bfcb   ; 0xDD7C: la copia de los registros del PSG
	ld c,a			;bfce
	ld b,000h		;bfcf
	add hl,bc			;bfd1
	ld a,(hl)			;bfd2
	pop bc			;bfd3
	pop hl			;bfd4
	ret			;bfd5

; ----------------------------------------------------------------------
; DATOS relleno: 0xFF hasta el final
;   0xbfd6..0xc000  (42 bytes)
DATA_relleno:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfd6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bfe6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bff6  ..........
