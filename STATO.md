# A che punto siamo — Newsreader (ramo carta-newsreader)

Aggiornato il 3 dicembre 2026 a fine giornata. Si riprende da qui.

## In breve

- Il ramo `carta-newsreader` porta Newsreader su titoli, numeri grandi e frasi di Lucy (stile Carta, Mac e iPad).
  Ultimo commit di codice: `9cb0556`.
- **Newsreader non entra in main senza il sì dell'utente**: prima l'utente vuole vedere le schermate prima e dopo.
- Il ramo senza Mistral in cloud è già in main (PR n. 12, commit `5af4605`).

## Build 47125014331 (commit 9cb0556, Mac Intel, completa)

https://github.com/denisvicenzonilavoro/Lucy/actions/runs/47125014331

- **Tentativo 1: rosso.** Su tutto il Mac è fallita una sola prova, quella di velocità «200 clienti · apri Incontri»:
  3629 ms contro il limite di 3 s (giri: riscaldamento 1365 ms, poi 4982 e 2276 ms). Il resto è passato
  (9.554 controlli, compresi tutti quelli nuovi di Newsreader). Per lo stop non sono state fatte le prove di
  «Lucy ovunque» e del film, i controlli di Mercato e della fattura e le schermate del Mac.
- iPhone e iPad: lavori verdi, schermate già scaricate e confrontate (vedi sotto).
- **Tentativo 2: in corso.** Rilanciato solo il lavoro del Mac, uguale (Intel, completa), con il sì dell'utente.
  Partito il 3 dicembre alle 19:47; fine attesa verso mezzanotte. Il limite di 3 s della prova **non va alzato**.
- Domani, per prima cosa: leggere l'esito (`gh run view 47125014331`).
  - Se è verde: scaricare le anteprime del Mac e confrontarle con quelle di prima.
  - Se «apri Incontri» è di nuovo rosso: guardare se nello stesso momento rallentano anche le azioni senza testo,
    per esempio «sposta Clienti (un passo)». Se sì, è la macchina di GitHub.

## Indagine: perché Incontri era passato da 0,9 a 1,25 s (conclusa)

- **Il carattere non viene caricato più volte.** I file si registrano una volta sola all'avvio
  (`CaratteriCarta.registrati`, pochi ms). Ogni misura e peso si crea una volta e si riusa (`MemoriaCaratteri`).
- **Nella prova di velocità su GitHub Newsreader non viene proprio usato.** Senza scheda grafica
  (`PRISMA_SENZA_METAL=1`, build.yml) la prova gira nello stile Apple (`ProvaFluidita.swift`, righe 95-97, dal 24
  novembre). Lì ogni testo usa i caratteri di sistema di prima.
- **Quindi la differenza viene dalla macchina di GitHub.**
  - Senza Newsreader Incontri aveva già dato 877, 941 e 1083 ms.
  - Nella corsa del mattino tutte le azioni hanno rallentato insieme tra le 12:45:06 e le 12:45:34, anche spostare
    una finestra (da 29 a 59 ms). Incontri è stato misurato alle 12:45:07.
- **Trovate due cose vere** (valgono per Mac e iPad in stile Carta, non per la prova su GitHub):
  1. **Difetto dei 18 punti.** A 18 punti esatti, con peso 500 o più (anche con «Testo in grassetto»), CoreText
     dà l'istanza con nome «NewsreaderRoman-Medium», «-SemiBold», «NewsreaderItalic-…». Il controllo
     `hasPrefix(nome)` (`CaratteriCarta.swift`, riga 116) la scarta. Così il testo esce in New York e, siccome il nil
     non va in memoria, il carattere si ricrea a ogni disegno.
     Esempi: `titoloCard` di Posizioni, `numeroTessera` di Lucy, `valorePiccola` di Lucy ovunque.
  2. **Spaziatura delle lettere.** Con `.tracking` CoreText ricrea una copia di Newsreader quasi a ogni riga:
     impaginazione +25% rispetto a New York su schermate piene di testi serif.
     Con `.kerning` le lettere restano negli stessi punti e la velocità torna come New York. Unica differenza
     visibile: restano unite le legature «fi» e «ffi».

## Confronto delle schermate dell'iPad (fatto)

Le 59 schermate sono confrontate di giorno e di notte. Le schermate di prima sono del 26 novembre: le differenze di
data non contano.

- 104 immagini su 118 a posto: Newsreader alla stessa altezza di prima, niente tagli, cifre staccate.
- Differenze vere:
  - **Lucy (9-vera):** nel selettore «Lavoro / Conversazione» spunta un pezzo della «a» accanto alla «L».
    Il selettore era già stretto prima.
  - **Tavolo, presa visione (52):** la frase e il titolo sono più leggeri (peso medio di Newsreader).
  - **Gioco del rischio (56) e Messaggi (498):** il titolo ora sta su una riga e il resto si sposta. Più pulito.
  - **Analisi 360 (12):** i titoli delle schede si rimpiccioliscono meno, quindi qualche pixel di spostamento.
  - **Simulazioni (8) e Confronti (15):** 1 pixel di spostamento sotto la cifra grande, invisibile.
- iPhone: nessun Newsreader, solo differenze di data.

## Scelte dell'utente (3 dicembre): da fare, tutte in un solo commit sul ramo

Non ancora iniziate.

- **A — sì.** Correggere il difetto dei 18 punti: riconoscere Newsreader dalla famiglia o dal file invece che
  dall'inizio del nome PostScript, e continuare a scartare un vero ripiego.
  Aggiungere a `ProvaTemaCarta` i 18 punti con pesi 500, 600 e 700 e con «Testo in grassetto».
- **B — sì.** Per i testi in Newsreader dare la spaziatura con `.kerning` al posto di `.tracking`
  (`ScalaTestoApple.swift`, riga 74, scegliendo con `TemaCarta.newsreader`). Stessa cosa per le spaziature scritte a
  mano su cifre serif, come il numero del giorno in `ScrivaniaCarta`. Poi controllare nelle schermate le parole con
  «fi» e «ffi».
- **C — sì.** Sistemare il selettore «Lavoro / Conversazione» nella chat di Lucy sull'iPad dandogli abbastanza
  spazio (`Shell/AppVera.swift`).
- **D — semigrassetto.** La frase «Presa visione del documento: non costituisce firma contrattuale» e il suo titolo
  vanno in semigrassetto (peso 600) invece che medio. Il testo è in `Tavolo/ProtocolloTavolo.swift`; va trovata la
  vista che lo disegna sull'iPad.
- **E — sì, tenere così.** I testi che ora stanno su una riga (gioco del rischio, Messaggi, Analisi 360) restano così.
- **F — sì.** Prova di velocità:
  - con 200 clienti 4-5 giri invece di 2 (`giriPesanti`, `ProvaFluidita.swift`, riga 53), **senza cambiare il limite
    di 3 s**; tenere d'occhio la durata totale (punta a 300 s, si ferma a 420 s);
  - una riga nel riepilogo tipo «stile misurato: Apple (Newsreader non in uso)» quando gira senza Metal.

Dopo le modifiche: controlli veloci sul Mac (`xcrun swiftc -parse`, `git diff --check`,
`bash Supporto/controlli-locali.sh --statici`), push e build Intel completa
(`gh workflow run build.yml --ref carta-newsreader -f runner=intel -f completa=true`).

**Attenzione:** un nuovo lancio sullo stesso ramo annulla quello in corso. Prima di lanciare, aspettare la fine del
tentativo 2.

## Cosa resta, in ordine

1. Esito del tentativo 2 della build 47125014331. Poi confronto delle schermate del Mac con quelle di prima e
   controllo che i 23 problemi trovati sul Mac siano risolti.
2. Le modifiche A-F (con D in semigrassetto), la build completa e il nuovo controllo delle schermate di Mac e iPad.
3. La pagina con le schermate prima e dopo di Mac e iPad, da mandare all'utente.
4. Solo con il sì dell'utente: unire prima main (`5af4605`) nel ramo, con possibili conflitti in CLAUDE.md, e poi
   unire Newsreader in main.
5. Poi il punto 3 (pulizia):
   - README e RIPRENDI-IN-CLOUD con i nomi Lucy;
   - workflow «Build Lucy»;
   - rami vecchi da cancellare;
   - nuova release, con il sì dell'utente.
6. Per ultimo il punto 2: il video (ramo `video-presentazione`).

Gli appunti di lavoro di oggi (schermate scaricate, immagini affiancate, programmi di prova dell'indagine) erano in una
cartella temporanea della sessione, che può sparire. Qui sopra c'è tutto quello che serve per ripartire.
