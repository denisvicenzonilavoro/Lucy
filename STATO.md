# A che punto siamo — Newsreader (ramo carta-newsreader)

Aggiornato il 4 dicembre 2026 alle 15:45. L'utente è uscito: si riprende da qui.

## In breve

- Il ramo `carta-newsreader` porta Newsreader su titoli, numeri grandi e frasi di Lucy (stile Carta, Mac e iPad).
  Le modifiche A-F sono fatte e provate (commit `0d3a664`).
- **Restano 3 difetti da correggere** (sotto, con la causa e la correzione proposta). Nessuna modifica al codice è
  a metà: il lavoro sul codice riparte dalle correzioni.
- Pagina provvisoria con le schermate prima e dopo e i 3 difetti segnati:
  https://claude.ai/artifact/56p4Aia7oSJ9rA4MKpnf6h (va aggiornata con la versione definitiva, stesso indirizzo;
  i file della pagina sono in `Schermate/pagina/`).
- **Newsreader non entra in main senza il sì dell'utente.** Il controllo finale su GitHub si lancia solo prima di
  unire in main.
- La copia del ramo di partenza per il «prima» (`.claude/worktrees/prima`, main al commit `5af4605`) si cancella solo
  dopo che l'utente ha visto la pagina definitiva.

## Fatto il 4 dicembre (tutto sul Mac dell'utente)

- Nuova regola nel CLAUDE.md: build, prove e schermate sul Mac dell'utente, GitHub solo come controllo finale
  (commit `33f368c`, poi `d0076be` con i tempi veri: in release ogni build ricompila tutto, circa 12 minuti).
- `Supporto/iOS/locale.sh`: iPhone e iPad sul Mac, un simulatore alla volta (compilazione circa 14 minuti, iPhone e
  iPad con prove e schermate in tutto circa 49 minuti).
- Schermate «prima» (main, senza Newsreader): Mac 1.186 + 10 con il testo grande, iPad 118, in `Schermate/prima/`.
- **Modifiche A-F** (commit `0d3a664`):
  - A: Newsreader riconosciuto dal file (`CaratteriCarta.vieneDalFile`). Prova rossa con il controllo di prima
    (7 errori) e verde con la correzione, su Mac e iPhone.
  - B: `.kerning` sui testi in Newsreader (`spaziaturaLettere`); la «fi» resta legata (verificato nelle schermate).
  - C: «Lavoro / Conversazione» non si stringe più (`fixedSize`) e nelle testate lo spazio vuoto prende solo ciò che
    avanza (`layoutPriority(-1)`). Ora si legge intero.
  - D: presa visione al tavolo in semibold. E: niente da fare. F: 5 giri pesanti e la riga «stile misurato».
- **Prove sul Mac, tutte verdi:** `costruisci-mac.sh --prove`, `--prova-tavolo`, `--prova-realta`,
  `--prova-carico`, `--prova-prospetti`, `--prova-fluidita` (limite di 3 s non toccato; «stile misurato: Carta
  (Newsreader)»; 200 clienti, apri Incontri 908 ms). **iPhone:** tutte le prove verdi, compresi i 18 punti.
  **iPad:** risorse e realtà aumentata verdi.
- Schermate «dopo» (commit `0d3a664`): Mac 1.186 + 10 (testo grande), iPhone 76, iPad 118, in `Schermate/dopo/`.
  La build buona del Mac è copiata in `Schermate/app/Prisma-dopo.app`.
- Confronto del Mac: 20 schermate identiche (i PDF, giusto così), 1.166 cambiate.
- Revisione a una a una (workflow di revisori più verifica avversaria):
  - giro 1, scene 1-400 (gruppi 1-4): 20 dei 23 problemi di ieri risolti; i 3 non risolti sono il difetto 1;
    A, B, C e il testo grande a posto; trovati i difetti 2 e 3.
  - giro 2, scene 401-796 (gruppi 5-8): vedi «Giro 2» qui sotto.
  - L'iPad non è ancora stato rivisto a una a una.
- Strumenti (fuori da git, in `Schermate/strumenti/`): `confronta` (differenze, immagini affiancate e impilate,
  riduzioni), `prepara.py` (gruppi per i revisori), `indagine-titolo/` (i programmi della ricerca sul difetto 1).
  Elenchi e risultati in `Schermate/confronto/`, i registri in `Schermate/log/`.

## Due cose che non dipendono dal carattere

- **Barre di scorrimento.** Nel pomeriggio era collegato un mouse (Logitech G402) e il Mac mostra le barre fisse:
  nelle schermate «dopo» le aree che scorrono sono più strette di circa 15 punti. Al prossimo giro di schermate
  lanciare l'app con le barre nascoste: aggiungere `-AppleShowScrollBars WhenScrolling` agli argomenti di
  `Prisma --istantanee` (prima provarlo su una scena con `--solo` e controllare che le barre spariscano; se l'app
  rifiuta l'argomento, staccare il mouse).
- **Ora vera nelle schermate.** Il saluto della scrivania (`ScrivaniaCarta.saluto`, dentro un `TimelineView`),
  l'avviso dell'incontro delle 11, l'ora nella mini Lucy e quella del tavolo leggono l'ora del Mac e non le 10:24
  fisse. Difetto vecchio delle istantanee, non di Newsreader: da sistemare a parte, con il sì dell'utente.

## I 3 difetti da correggere (prossimo lavoro)

1. **Il titolo nel lettore dei documenti sale di circa 10 punti** (`LettoreDocumento.swift`, `titolo`, e lo stesso
   campo in `DettaglioDocumento.swift`). Scene: 25, 26, 68, 161, 191, 280, 1304.
   - Causa trovata: il `TextField` di SwiftUI disegna Newsreader più in alto; lo spostamento cresce con la misura
     (nulla a 13 punti, 10 a 24, 19 a 40). Un `Text` in Newsreader no, il `TextField` in New York no, un
     `NSTextField` di AppKit no. Non dipendono dal kerning né dalle misure `usWin` del file. Neanche
     `TextField(axis: .vertical)` aiuta. Programmi di prova in `Schermate/strumenti/indagine-titolo/`
     (`xcrun swiftc -O campo3.swift -o campo3 && ./campo3 <progetto>/Sources/Prisma/Risorse/Caratteri`).
   - Correzione proposta: mostrare il titolo come `Text` (Newsreader, al posto giusto) e passare al `TextField` solo
     quando lo si modifica (doppio clic, come dice il commento), oppure trovare con il programma di prova un modo di
     dare il carattere al campo che non lo sposti. Una prova in `ProvaTemaCarta` se il rimedio si può misurare.
2. **«Note di Lucy» va a capo nella finestra di Lucy stretta** (scena 55; testata di `AzioniVera` in `AppVera.swift`).
   Effetto della correzione C. Correzione proposta: `lineLimit(1)` e `fixedSize` sui pulsanti della testata e, se
   non entrano, una versione più corta con `ViewThatFits` (per esempio solo le icone), senza tornare a stringere
   «Lavoro / Conversazione».
3. **Alcuni testi hanno perso le grazie** in «Mostra al cliente» (barra dei capitoli a 15,5 punti, scene 70, 1012,
   1013…) e con il testo grande (titoli del quadro del cliente, testo-grande/5). Causa: il commit `10b9ca1`
   («Dimensione del testo non trasforma più il corpo in titolo») sceglie fra serif e SF sulla misura del tema e non
   su quella ingrandita; in main era su quella ingrandita (`VistaCliente` ingrandisce i testi con
   `prismaScalaTesto`). Correzione proposta, per non cambiare l'aspetto senza il sì dell'utente: in
   `Tema.Apple.Carattere.disegnoScelto` usare `misura` invece di `dimensione`, tenendo il disegno serif esplicito
   (le frasi di Lucy restano serif con il testo grande: questo era un difetto di main). Aggiornare le prove in
   `ProvaTemaCarta` (riga «con il testo molto grande il corpo resta in SF») e aggiungerne una per la barra dei
   capitoli ingrandita. Dirlo all'utente: è lui a scegliere se tenere la regola nuova.

Dopo le correzioni (TDD: prove prima, rosse, poi verdi):
`bash Supporto/costruisci-mac.sh --prove`, poi `--prova-fluidita`, le schermate del Mac con le barre nascoste
(`Schermate/dopo/mac`, sostituendo quelle di oggi), `bash Supporto/iOS/locale.sh Schermate/dopo/ios --prove`, il
confronto, una revisione delle scene cambiate (anche l'iPad, non ancora rivisto a una a una) e la pagina definitiva.

## Giro 2 della revisione

In corso alle 15:45 di oggi: i risultati, se arrivano, sono riportati qui sotto; altrimenti va rilanciato
(`Schermate/confronto/gruppo-mac-5.tsv` … `gruppo-mac-8.tsv`) dopo le nuove schermate.

## Cosa resta, in ordine

1. Le correzioni dei 3 difetti, con le prove.
2. Build e prove sul Mac, schermate «dopo» di Mac e iPad da rifare, confronto e revisione.
3. La pagina definitiva, allo stesso indirizzo; poi cancellare `.claude/worktrees/prima` e
   `Schermate/log/build-xcodebuild-interrotta`.
4. Solo con il sì dell'utente: controllo finale su GitHub
   (`gh workflow run build.yml --ref carta-newsreader -f completa=false`) e unione di Newsreader in main.
5. Poi il punto 3 (pulizia): README e RIPRENDI-IN-CLOUD con i nomi Lucy, workflow «Build Lucy», rami vecchi, nuova
   release con il sì dell'utente.
6. Per ultimo il punto 2: il video (ramo `video-presentazione`).
