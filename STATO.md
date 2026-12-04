# A che punto siamo — Newsreader (ramo carta-newsreader)

Aggiornato il 4 dicembre 2026 verso le 15, prima della pausa delle 16: si riprende da qui.

## In breve

- Il ramo `carta-newsreader` porta Newsreader su titoli, numeri grandi e frasi di Lucy (stile Carta, Mac e iPad).
  Le modifiche A-F sono fatte e provate (commit `0d3a664`).
- **Restano 4 difetti** (sotto, con la causa e la correzione proposta; il primo forse è solo delle istantanee).
  Nessuna modifica al codice è a metà: il lavoro sul codice riparte dalle correzioni.
- Pagina provvisoria con le schermate prima e dopo, i 4 difetti segnati e l'esito delle revisioni:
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
  - giro 2, scene 401-796 (gruppi 5-8): trovato il 4° difetto, vedi «Giro 2» qui sotto.
  - iPad: vedi «Revisione dell'iPad» qui sotto.
- Strumenti (fuori da git, in `Schermate/strumenti/`): `confronta` (differenze, immagini affiancate e impilate,
  riduzioni), `prepara.py` (gruppi per i revisori), `indagine-titolo/` (i programmi della ricerca sul difetto 1).
  Elenchi e risultati in `Schermate/confronto/`, i registri in `Schermate/log/`.

## Due cose che non dipendono dal carattere

- **Barre di scorrimento.** Nel pomeriggio era collegato un mouse (Logitech G402) e il Mac mostra le barre fisse:
  nelle schermate «dopo» le aree che scorrono sono più strette di circa 15 punti. Al prossimo giro di schermate
  lanciare l'app con le barre nascoste: aggiungere `-AppleShowScrollBars WhenScrolling` agli argomenti di
  `Prisma --istantanee` (provato il 4 dicembre su `3-impostazioni-archivio`: la barra sparisce e il resto non
  cambia).
- **Ora vera nelle schermate.** Il saluto della scrivania (`ScrivaniaCarta.saluto`, dentro un `TimelineView`),
  l'avviso dell'incontro delle 11, l'ora nella mini Lucy e quella del tavolo leggono l'ora del Mac e non le 10:24
  fisse. Difetto vecchio delle istantanee, non di Newsreader: da sistemare a parte, con il sì dell'utente.

## I difetti da correggere (prossimo lavoro; il 4° è nel «Giro 2» qui sotto)

1. **Il titolo nel lettore dei documenti sale di circa 10 punti** (`LettoreDocumento.swift`, `titolo`, e lo stesso
   campo in `DettaglioDocumento.swift`). Scene: 25, 26, 68, 161, 191, 280, 1304.
   - Cosa si sa (programmi di prova in `Schermate/strumenti/indagine-titolo/`, per esempio
     `xcrun swiftc -O campo7.swift -o campo7 && ./campo7 <progetto>/Sources/Prisma/Risorse/Caratteri`):
     - nelle istantanee (finestra fuori schermo e `cacheDisplay`, il metodo «finestra») un campo di testo dentro
       SwiftUI disegna più in alto **ogni carattere che non è di sistema**: Newsreader, ma anche Georgia,
       Baskerville e Hoefler. Lo spostamento cresce con la misura (nulla a 13 punti, 10 a 24, 19 a 40). Un `Text`
       no, il campo in New York (carattere di sistema) no;
     - succede anche con un `NSTextField` di AppKit messo in SwiftUI, ma non con un `NSTextField` da solo;
     - con un altro metodo di cattura (`CALayer.render`, il metodo «livello») è fuori posto anche il campo in New
       York, che sullo schermo è giusto: **quindi può essere solo un effetto delle istantanee**;
     - non c'entrano il kerning, la dimensione ottica, le misure `usWin` del file; `.baselineOffset` sul campo non
       ha effetto; `TextField(axis: .vertical)` è uguale.
   - **Primo passo: guardare il titolo sullo schermo vero** con `Schermate/app/Lucy Demo dopo.app` (la build «dopo»
     in edizione Demo, fatta come `costruisci-mac.sh --demo`: solo clienti di prova, dati in «Prisma Demo» e
     Portachiavi suo, l'archivio vero non si tocca): Clienti › Marco Bianchi › Documenti › «Polizza Infortuni
     famiglia». Se lì il titolo sta al suo posto, il difetto
     1 non è dell'app: basta dirlo nella pagina (e, se si vuole, migliorare la cattura dei campi nelle istantanee).
     Se è spostato anche lì: mostrare il titolo come `Text` e passare al campo solo durante la modifica (doppio
     clic, come dice il commento), con una prova.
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
confronto, una revisione delle scene cambiate (Mac e iPad) e la pagina definitiva.

## Giro 2 della revisione (Mac, scene 401-796: fatto)

396 scene guardate, 21 segnalazioni: 17 c'erano già prima uguali, 2 non erano problemi, 2 confermate:

- **1014-mostra-obiettivi:** in «Mostra al cliente» le righe con cifre e date delle schede degli obiettivi
  («24.000 € di 60.000 €», «Traguardo a dicembre 2029») passano da serif a SF. È il difetto 3, in un posto nuovo:
  ricontrollarlo dopo la correzione.
- **4° difetto, piccolo — 1037-uso-dossier-riga-in-testa-stretta:** nella riga in testa del dossier in finestra
  stretta sparisce «Modifica» (finisce in «Altro») e compare «37 ANNI · ARCHITETTA». Il titolo in Newsreader è più
  stretto (133 punti invece di 150) e `ViewThatFits` in `RigaTestaDossier.swift` (righe 42-48) prova
  `riga(sottotitolo: true, inAltro: 1)` prima di `riga(sottotitolo: false, inAltro: 0)`, al contrario del commento
  («prima sparisce il sottotitolo, poi Modifica»). Errore vecchio che ora si vede. Correzione: scambiare le righe 44
  e 45, poi ricontrollare la scena.

Le segnalazioni «già prima» (non dipendono da Newsreader, da valutare un'altra volta con l'utente) sono in
`Schermate/confronto/giro2.json`; quelle del giro 1 in `Schermate/confronto/giro1.json`.

## Revisione dell'iPad

112 schermate cambiate su 118 (identiche: tavolo pagina e neutro, apertura di notte), tutte guardate da due
revisori con la verifica avversaria: **nessun difetto nuovo**. Le 10 segnalazioni c'erano già prima, uguali (la
sottolineatura dorata del saluto che tocca la riga sotto, la scheda di Messaggi senza margine a destra, il microfono
quasi invisibile in «Nota veloce» e simili): da valutare un'altra volta con l'utente, non dipendono da Newsreader.
Sull'iPad funzionano D (presa visione), B (le «fi» unite) ed E (titoli su una riga); i PDF restano in New York;
D1, D2 e D3 non compaiono. Esito completo in `Schermate/confronto/ipad-revisione.json`. Dopo le correzioni basta
rivedere le scene che cambiano.

## Cosa resta, in ordine

1. Le correzioni dei difetti (1 solo se si vede sullo schermo vero; 2, 3 e 4), con le prove.
2. Build e prove sul Mac, schermate «dopo» di Mac e iPad da rifare, confronto e revisione.
3. La pagina definitiva, allo stesso indirizzo; poi cancellare `.claude/worktrees/prima` e
   `Schermate/log/build-xcodebuild-interrotta`.
4. Solo con il sì dell'utente: controllo finale su GitHub
   (`gh workflow run build.yml --ref carta-newsreader -f completa=false`) e unione di Newsreader in main.
5. Poi il punto 3 (pulizia): README e RIPRENDI-IN-CLOUD con i nomi Lucy, workflow «Build Lucy», rami vecchi, nuova
   release con il sì dell'utente.
6. Per ultimo il punto 2: il video (ramo `video-presentazione`).
