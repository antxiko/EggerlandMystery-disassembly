#!/usr/bin/env python3
"""Anota lo que ya esta identificado, en todas las instrucciones donde aparece.

- RUTINAS: cada `call`/`jp`/`jr` a una rutina con nombre (directiva L de las notas) lleva lo que hace.
- BIOS: las llamadas con parametros a la vista (FILVRM, LDIRVM, WRTVRM, WRTPSG...) con la zona de la VRAM.
- PARAMETROS: el valor cargado antes de llamar a una rutina que lo espera (tabla PARAMETROS del juego).
- RAM: cada direccion de VARIABLES que aparece como operando.

Los datos del juego (variables, VRAM, parametros) estan en el modulo de datos (tools/egg_datos.py);
aqui no hay nombres de ningun juego.

Lo escrito a mano va en src/<juego>.mano; esto compone src/<juego>.notes = el .mano + una seccion con
los automaticos. Donde ya hay un comentario a mano (una C en el .mano) no pone nada.

Uso:  anota.py            cuenta los que pondria
      anota.py --escribe  y los escribe
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import egg_datos as DATOS  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANO = os.path.join(RAIZ, "src", DATOS.NOMBRE + ".mano")
NOTAS = os.path.join(RAIZ, "src", DATOS.NOMBRE + ".notes")
ASM = os.path.join(RAIZ, "src", DATOS.NOMBRE + ".asm")
datos = {}
INI = "# --- AUTO (tools/anota.py): no tocar a mano, se reescribe ---"

BIOS = {0x0024: "ENASLT", 0x0047: "WRTVDP", 0x004D: "WRTVRM", 0x0053: "SETWRT", 0x0056: "FILVRM",
        0x0059: "LDIRMV", 0x005C: "LDIRVM", 0x0093: "WRTPSG", 0x0096: "RDPSG", 0x0141: "SNSMAT"}


def lee_mano():
    lineas = open(MANO, encoding="utf-8").read().splitlines()
    nombres, hechos = {}, set()
    for ln in lineas:
        t = ln.split(None, 3)
        if len(t) >= 3 and t[0] == "L":
            nombres[t[2]] = (int(t[1], 16), t[3] if len(t) > 3 else "")
        elif len(t) >= 2 and t[0] == "C":
            hechos.add(int(t[1], 16))
        elif len(t) >= 4 and t[0] == "D":
            dd = ln.split(None, 4)
            datos["DATA_" + dd[3]] = dd[4] if len(dd) > 4 else dd[3]
    return lineas, nombres, hechos


def instrucciones():
    """(direccion, instruccion, hay etiqueta justo antes) del listado."""
    out, pend = [], False
    for ln in open(ASM, encoding="utf-8"):
        if re.match(r"^[A-Za-z_]\w*:", ln):
            pend = True
            continue
        m = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
        if m and not m.group(1).startswith("def"):
            t = re.sub(r"\s+", " ", m.group(1).replace("\t", " ")).strip()
            out.append((int(m.group(2), 16), t, pend))
            pend = False
    return out


PARTES = {"a": ["a"], "e": ["e", "de"], "d": ["d", "de"], "de": ["de", "d", "e"], "h": ["h", "hl"],
          "l": ["l", "hl"], "hl": ["hl", "h", "l"], "b": ["b", "bc"], "c": ["c", "bc"], "bc": ["bc", "b", "c"]}


def num(t):
    t = t.strip().lower()
    return int(t[:-1], 16) if t.endswith("h") else int(t)


def sigue_regs(regs, t, etiqueta):
    """Los registros con un valor conocido: solo lo cargado a la vista, sin nada que lo cambie por medio."""
    if etiqueta:
        regs = {}
    m = re.match(r"^ld (hl|de|bc|a|b|c|e),([0-9][0-9a-f]*h?)$", t)
    if m:
        r = dict(regs)
        for k in PARTES[m.group(1)]:
            r.pop(k, None)
        r[m.group(1)] = num(m.group(2))
        return r
    if t.startswith(("jp", "jr", "ret", "djnz", "pop", "exx", "ldir", "lddr", "ldi", "outi", "rst")):
        return {}
    if t.startswith("call "):
        m = re.match(r"^call 0?([0-9a-f]+)h$", t)
        return regs if m and int(m.group(1), 16) in BIOS else {}
    if t == "ex de,hl":
        r = {k: v for k, v in regs.items() if k in ("a", "b", "c", "bc")}
        if "de" in regs:
            r["hl"] = regs["de"]
        if "hl" in regs:
            r["de"] = regs["hl"]
        return r
    m = re.match(r"^(ld|add|adc|sbc|sub|and|or|xor|inc|dec|rl|rr|rlc|rrc|sla|sra|srl|neg|cpl|daa|res|set|in|ex) ?([a-z]+)?", t)
    if m:
        r = dict(regs)
        op, dst = m.group(1), m.group(2)
        if op in ("sub", "and", "or", "xor", "neg", "cpl", "daa"):
            dst = "a"
        if op in ("res", "set"):
            mm = re.match(r"^(?:res|set) \d,([a-z])$", t)
            dst = mm.group(1) if mm else None
        if dst in PARTES:
            for k in PARTES[dst]:
                r.pop(k, None)
        return r
    return regs


def corta(d, n=90):
    d = d.strip()
    if len(d) <= n:
        return d
    return d[:n].rsplit(" ", 1)[0].rstrip(",;:") + "..."


def bios(nom, r):
    vram = DATOS.vram
    hl, de, bc, a, e = (r.get(k) for k in ("hl", "de", "bc", "a", "e"))
    if nom == "FILVRM" and hl is not None and bc is not None:
        v = "0x%02X" % a if a is not None else "A"
        return "FILVRM: %d bytes de %s desde 0x%04X (%s)" % (bc, v, hl, vram(hl))
    if nom == "LDIRVM" and de is not None:
        src = "0x%04X" % hl if hl is not None else "HL"
        n = "%d bytes" % bc if bc is not None else "BC bytes"
        return "LDIRVM: %s de %s a 0x%04X (%s)" % (n, src, de, vram(de))
    if nom == "LDIRMV" and hl is not None:
        return "LDIRMV: de la VRAM 0x%04X (%s) a la RAM" % (hl, vram(hl))
    if nom == "WRTVRM" and hl is not None:
        v = "0x%02X" % a if a is not None else "A"
        return "WRTVRM: %s en 0x%04X (%s)" % (v, hl, vram(hl))
    if nom == "SETWRT" and hl is not None:
        return "SETWRT: escribir desde 0x%04X (%s)" % (hl, vram(hl))
    if nom == "WRTPSG" and a is not None and e is not None:
        return "WRTPSG: R%d = 0x%02X" % (a, e)
    if nom == "SNSMAT" and a is not None:
        return "SNSMAT: la fila %d del teclado" % a
    return None


def main(argv):
    lineas, nombres, hechos = lee_mano()
    ins = instrucciones()
    auto, regs = {}, {}
    for i, (a, t, etq) in enumerate(ins):
        if etq:
            regs = {}
        c = None
        # llamadas a la BIOS con sus parametros a la vista
        m = re.match(r"^call 0?([0-9a-f]+)h$", t)
        if m and int(m.group(1), 16) in BIOS:
            c = bios(BIOS[int(m.group(1), 16)], regs)
        # el valor que espera la rutina llamada justo despues
        m = re.match(r"^ld (a|b|c|hl|de),([0-9][0-9a-f]*h?)$", t)
        if m and c is None:
            for j in (1, 2):
                if i + j < len(ins) and ins[i + j][1].startswith("call "):
                    rut = ins[i + j][1][5:]
                    fmt = DATOS.PARAMETROS.get((m.group(1), rut))
                    if fmt:
                        c = fmt % num(m.group(2))
                    break
        # saltos y llamadas a rutinas con nombre
        if c is None:
            m = re.match(r"^(jp|jr|call) (?:(?:n?z|n?c|p|m|pe|po),)?(\w+)$", t)
            if m and m.group(2) in nombres and not m.group(2).startswith("L_"):
                c = ("-> " if m.group(1) != "call" else "") + corta(nombres[m.group(2)][1])
        # datos con nombre
        if c is None:
            m = re.search(r"(DATA_\w+)", t)
            if m and m.group(1) in datos:
                c = corta(datos[m.group(1)])
        # direcciones de la VRAM cargadas para usarlas
        if c is None:
            m = re.match(r"^ld (hl|de),0?([0-9a-f]{4})h$", t)
            if m and 0x1800 <= int(m.group(2), 16) < 0x1C00:
                c = "0x%s: %s" % (m.group(2).upper(), DATOS.vram(int(m.group(2), 16)))
        # variables
        if c is None:
            for mm in re.finditer(r"\b0?([0-9a-f]{4})h\b", t):
                d = int(mm.group(1), 16)
                if d in DATOS.VARIABLES:
                    c = "0x%04X: %s" % (d, DATOS.VARIABLES[d])
                    break
        regs = sigue_regs(regs, t, False)
        if c and a not in hechos:
            auto[a] = c
    print("automaticos: %d (a mano: %d)" % (len(auto), len(hechos)))
    if "--escribe" in argv:
        out = list(lineas) + [INI] + ["C 0x%04X %s" % (a, auto[a]) for a in sorted(auto)]
        open(NOTAS, "w", encoding="utf-8").write("\n".join(out) + "\n")


if __name__ == "__main__":
    main(sys.argv)
