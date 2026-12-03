#!/usr/bin/env python3
"""Dà ai file di Newsreader la riga di New York (stile Carta, decisione del 3 dicembre 2026).

Newsreader, così come è pubblicato, ha una riga alta quanto il corpo (ascendente 1470 e discendente 530 su 2000
unità): le lettere stanno in cima al loro spazio, gli accenti sulle maiuscole ne escono e ogni titolo sale verso
ciò che ha sopra. New York, il serif di prima, ha ascendente 0,95215 e discendente 0,24121 del corpo. Questo script
scrive le stesse misure nelle tabelle `hhea` e `OS/2` (le usano macOS e iOS per l'altezza della riga), così
ogni testo in Newsreader occupa lo spazio che occupava in New York e le schermate restano impaginate come prima.
Le forme delle lettere non cambiano. La licenza SIL OFL 1.1 permette di modificare il carattere (Newsreader non ha
nomi riservati); OFL.txt resta accanto ai file.

Uso (dalla radice del repository, ogni volta che si aggiornano i file di Newsreader):
    python3 -I Supporto/caratteri/metriche-newsreader.py Sources/Prisma/Risorse/Caratteri
Rifarlo su file già corretti non cambia nulla. Solo la libreria standard di Python.
"""
import os
import struct
import sys

FILE = ("Newsreader.ttf", "Newsreader-Italic.ttf")
# Le misure di New York (CTFontGetAscent e CTFontGetDescent del serif di sistema, in frazioni del corpo)
ASCENDENTE_NEW_YORK = 0.95215
DISCENDENTE_NEW_YORK = 0.24121


def tabelle(dati):
    """Le tabelle del file: etichetta -> (posizione della voce nella directory, inizio, lunghezza)."""
    numero = struct.unpack(">H", dati[4:6])[0]
    elenco = {}
    for i in range(numero):
        voce = 12 + 16 * i
        etichetta, _, inizio, lunghezza = struct.unpack(">4sIII", dati[voce:voce + 16])
        elenco[etichetta.decode("latin-1")] = (voce, inizio, lunghezza)
    return elenco


def somma(dati):
    """La somma di controllo TrueType: parole di 32 bit, con gli ultimi byte completati da zeri."""
    completi = dati + b"\0" * (-len(dati) % 4)
    return sum(struct.unpack(">%dI" % (len(completi) // 4), completi)) & 0xFFFFFFFF


def correggi(percorso):
    dati = bytearray(open(percorso, "rb").read())
    t = tabelle(dati)
    for richiesta in ("head", "hhea", "OS/2"):
        if richiesta not in t:
            sys.exit("%s: manca la tabella %s" % (percorso, richiesta))
    _, head, _ = t["head"]
    unita = struct.unpack(">H", dati[head + 18:head + 20])[0]
    sopra = round(ASCENDENTE_NEW_YORK * unita)
    sotto = round(DISCENDENTE_NEW_YORK * unita)

    _, hhea, _ = t["hhea"]
    struct.pack_into(">hhh", dati, hhea + 4, sopra, -sotto, 0)
    _, os2, _ = t["OS/2"]
    struct.pack_into(">hhh", dati, os2 + 68, sopra, -sotto, 0)

    # Somme di controllo: ogni tabella cambiata, poi l'intero file con checkSumAdjustment a zero
    struct.pack_into(">I", dati, head + 8, 0)
    for etichetta in ("hhea", "OS/2", "head"):
        voce, inizio, lunghezza = t[etichetta]
        struct.pack_into(">I", dati, voce + 4, somma(bytes(dati[inizio:inizio + lunghezza])))
    struct.pack_into(">I", dati, head + 8, (0xB1B0AFBA - somma(bytes(dati))) & 0xFFFFFFFF)

    open(percorso, "wb").write(bytes(dati))
    print("%s: ascendente %d, discendente %d, interlinea 0 su %d unità (riga %.3f del corpo)"
          % (os.path.basename(percorso), sopra, sotto, unita, (sopra + sotto) / unita))


def main():
    if len(sys.argv) != 2:
        sys.exit("Uso: python3 -I Supporto/caratteri/metriche-newsreader.py <cartella dei caratteri>")
    for nome in FILE:
        correggi(os.path.join(sys.argv[1], nome))


if __name__ == "__main__":
    main()
