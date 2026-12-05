# A che punto siamo — Newsreader (ramo carta-newsreader)

Aggiornato il 5 dicembre 2026 in serata: si riprende da qui.

**Fermo in un punto sicuro il 5 dicembre alle 20:10:** niente a metà. Backup fatto e verificato, Lucy con Newsreader
installata in `/Applications/Lucy.app` e aperta senza errori, nessuna compilazione o simulatore in corso, tutto
salvato e mandato su GitHub (ramo `carta-newsreader`). Nulla unito in main. Si riprende quando l'utente ha provato
Newsreader nell'app e dà il sì (vedi «Cosa resta», punto 3).

## In breve

- Il ramo `carta-newsreader` porta Newsreader su titoli, numeri grandi e frasi di Lucy (stile Carta, Mac e iPad).
  Le modifiche A-F sono fatte e provate (commit `0d3a664`). Il 5 dicembre l'utente ha visto la pagina provvisoria:
  «**Newsreader mi piace**».
- **I 4 difetti sono corretti** (commit `2721259`, sotto): build e prove sul Mac verdi, `--prova-fluidita` verde con
  il limite di sempre.
- Il 5 dicembre schermate rifatte con le correzioni (Mac, iPhone e iPad), confrontate e guardate: **nessun difetto
  nuovo** (sotto, «Schermate e controlli del 5 dicembre»). **Pagina definitiva pubblicata** allo stesso indirizzo:
  https://claude.ai/artifact/56p4Aia7oSJ9rA4MKpnf6h (versione `1796496000-dee2`, i file in `Schermate/pagina/`).
- Il commit `2721259` non compilava per iPhone e iPad (una prova nuova usa «Mostra al cliente», che c'è solo sul
  Mac): corretto mettendo quella prova solo sul Mac (`ProvaTemaCarta.swift`), iPhone e iPad compilati e prove
  verdi, commit successivo.
- **5 dicembre sera: Newsreader installato sul Mac dell'utente per provarlo** prima di unire. Prima un backup
  completo, verificato file per file (30 su 30 identici): `~/Backup Lucy/Lucy prima di Newsreader 2026-12-05 19.59/`
  con `Dati di Lucy.zip` (tutta `~/Library/Application Support/Prisma`), le preferenze `local.prisma.plist` e un
  LEGGIMI per tornare indietro (le chiavi restano nel Portachiavi). In Applicazioni non c'era nessuna Lucy; ora c'è
  `/Applications/Lucy.app` con la build delle 19:55 del ramo (nell'app il commit risulta `2721259`, ma il codice è
  quello di `f84d2da`: la correzione della prova era già nella copia di lavoro). Vecchie copie di Prisma.app restano
  in `~/Documents/Prisma` e `~/Documents/GitHub/Prisma` (non toccate).
- **Newsreader non entra in main senza il sì dell'utente**, che lo dà dopo averlo provato.
- La copia per il «prima» (`.claude/worktrees/prima`) è stata tolta il 5 dicembre con il sì dell'utente: spostata nel
  Cestino (`copia-prima-lucy-5dic`, 2,9 GB) e tolta dall'elenco di git (`git worktree prune`).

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

- **Barre di scorrimento.** Con un mouse collegato (il 4 dicembre un Logitech G402) il Mac mostra le barre fisse e
  le aree che scorrono si stringono di circa 15 punti. Dal 5 dicembre le schermate si fanno con
  `-AppleShowScrollBars WhenScrolling` dopo `Prisma --istantanee <cartella>`: barre nascoste, confronti alla pari.
- **Ora vera nelle schermate.** Il saluto della scrivania (`ScrivaniaCarta.saluto`, dentro un `TimelineView`) e di
  Lucy, l'edizione del Foglio di Lucy, l'avviso dell'incontro delle 11, l'ora nelle note, al tavolo, nella mini Lucy
  e nel titolo degli scatti leggono l'ora del Mac e non le 10:24 fisse: due giri fatti prima e dopo le 18 (o le 19)
  differiscono anche senza modifiche. Difetto vecchio delle istantanee, non di Newsreader: da sistemare a parte, con
  il sì dell'utente. Intanto si confrontano schermate fatte alla stessa ora.
- **Nel lettore dei documenti** i pulsanti che galleggiano in basso («Controlla i 2 dati in arancione», «Chiedi a
  Lucy») coprono «Apri il confronto completo» e la riga sotto (scene 1304-1307). Uguale in main: da valutare con
  l'utente.

## I 4 difetti: corretti il 5 dicembre (commit `2721259`)

Prima le prove, viste rosse (5 errori attesi in `--prova-calcoli`, nessun altro), poi le correzioni, prove verdi
(`Schermate/log/verde-d1-d4-build.log`, `verde-d1-d4-prova-fluidita.log`; build buona copiata in
`Schermate/app/Prisma-corretta.app`). Revisione del codice dell'agente `ecc:swift-reviewer`: nessun errore certo;
due punti piccoli corretti subito (sotto, difetto 1), gli altri valutati e lasciati (in fondo a questa sezione).

1. **Il titolo dei documenti saliva di circa 10 punti, anche sullo schermo vero** (non solo nelle istantanee: visto
   con una cattura della finestra vera, `Schermate/strumenti/indagine-titolo/campo8.swift`). Causa: su macOS il
   campo di testo fermo (non in modifica) è disegnato da un pezzo di AppKit (`NSTextFieldSimpleLabel`) che mette
   più in alto i caratteri che non sono di sistema; riquadro e misure sono giusti, e mentre si scrive il testo torna
   al suo posto. Correzione: `DesignSystem/CampoFermoAlPosto.swift` (`.campoFermoAlPosto`): da fermo il testo del
   campo è trasparente e sopra si legge lo stesso testo, al posto giusto; il clic va al campo e mentre si scrive si
   vede il campo. In sola lettura si attenua come il campo disattivato (misurato: circa il 70%), e senza titolo
   «Titolo» resta finché non si scrive. Usato in `LettoreDocumento.swift` e `DettaglioDocumento.swift` (su
   iPhone e iPad il campo è giusto e resta com'è). Prova: `ProvaTemaCarta` «Titolo modificabile» (spazio sopra il
   titolo misurato a pixel: 1 punto prima della correzione, 12 dopo, come il testo).
2. **«Note di Lucy» non va più a capo**: `lineLimit(1)` e `fixedSize`, e nella riga stretta solo la matita, come gli
   altri pulsanti (`PennaVera.swift`, `FinestraInterna.swift`). Nessuna prova automatica: si controlla nella scena 55.
3. **Serif o SF si sceglie di nuovo sulla misura ingrandita, come in main** (`TemaApple.swift`, `disegnoScelto`, su
   `misura`): in «Mostra al cliente» la barra dei capitoli e le cifre degli obiettivi tornano serif, e con il testo
   grande i titoli del quadro del cliente. Le frasi di Lucy restano serif a ogni misura. Effetto da sapere: con
   «Dimensione del testo» grande (1,12) o molto grande (1,25) anche i testi da 15-17 punti diventano serif, come
   in main. Prove in `ProvaTemaCarta`.
4. **Riga in testa del dossier**: prima sparisce il sottotitolo, poi «Modifica» passa in «Altro»
   (`RigaTestaDossier.swift`, versioni in un elenco in ordine). Prova: `ProvaRigaTestaDossier`.

Punti della revisione lasciati com'erano, con il perché:
- `ViewThatFits` con dentro un `ForEach` (riga del dossier): provato che ne sceglie una sola (`vtf.swift`); il
  Mac dell'utente ha macOS 27, il controllo su GitHub gira su macOS 26: non c'è un Mac con macOS 14 per riprovare.
- La prova della riga del dossier controlla l'ordine delle versioni, non le larghezze vere: la scena 1037 delle
  istantanee fa da prova a vista.
- Un caso raro da provare a mano sul Mac: un clic sul titolo mentre la finestra di Lucy non è in primo piano
  (se il campo prendesse il cursore senza segnarlo, il testo scritto non si vedrebbe fino al clic dopo).

Altri campi di testo guardati il 5 dicembre: la ricerca di ⌘K è in SF (non può avere il difetto 1); il titolo delle
note del dossier è in Newsreader ma sta alla stessa altezza di main (scena 61).

## Schermate e controlli del 5 dicembre

Tutte con le barre di scorrimento nascoste. Registri in `Schermate/log/` (`*-5dic-*`), confronti in
`Schermate/confronto/` (`prima5-vs-dopo5-*`, `correzioni-mac.json`, `dopo5-vs-dopo4-*`, `prima5-vs-prima4-ipad.json`),
ritagli in `Schermate/confronto/correzioni-5dic/` e `difetti-5dic/`.

- **Mac**, tre giri: `Schermate/prima-5dic/mac` (main, dalla copia in `.claude/worktrees/prima`),
  `Schermate/senza-correzioni-5dic/mac` (Newsreader senza le correzioni, `Schermate/app/Prisma-dopo.app`) e
  `Schermate/dopo/mac` (con le correzioni), 1.186 ciascuno compreso il testo grande.
  - Prima e dopo: 1.166 cambiate, 20 identiche (i PDF, giusto così).
  - **Effetto delle sole correzioni** (senza correzioni e dopo): 205 scene cambiate, tutte guardate. I 4 difetti sono
    corretti (26, 1304, 55, 70, 1013, 1014, 1037, testo-grande/5); con il difetto 2 corretto anche nelle testate
    strette i titoli si leggono interi; nessun difetto nuovo. Il resto è l'ora vera (il giro senza correzioni è
    stato fatto dopo le 18).
  - **1306-uso-lettore-certi-aperti:** nel giro completo «dopo» le righe arancioni con il campo del valore erano più
    alte. Rifatta con la stessa build da sola (due volte), nella serie 1304-1307 e con le 40 scene che la precedono:
    sempre uguale a main, a parte il titolo (difetto 1 corretto). Non si ripete e non dipende dalle correzioni; da
    tenere d'occhio nei prossimi giri.
- **iPhone e iPad** (`bash Supporto/iOS/locale.sh Schermate/dopo/ios --prove`): compilazione (dopo la correzione
  sopra), tutte le prove dell'iPhone verdi, risorse e realtà aumentata dell'iPad verdi; schermate iPhone 76, iPad 118.
  Prima di oggi dell'iPad in `Schermate/prima-5dic/ios` (main, `--solo-ipad --senza-build`).
  - Dalle schermate del 4 dicembre a quelle di oggi cambiano solo data e saluto, allo stesso modo in main e in
    Newsreader (96 cambiate e 22 identiche in tutti e due): sull'iPad le correzioni non cambiano niente. Sull'iPhone
    (che resta con il suo tema) cambiano data e saluto; nella scena scura dei sinistri
    (836) il 4 dicembre le schede stavano più in basso con uno spazio vuoto sopra, il 5 al posto giusto: l'iPhone non
    usa Newsreader, quindi è un'instabilità della scena, da tenere d'occhio.
- **Pagina definitiva** pubblicata il 5 dicembre alle 19:40 (64 immagini, tutte di oggi): i 4 difetti con il
  cursore «Con il difetto / Corretto» (dal giro senza correzioni e da quello dopo), 22 coppie del Mac e 6
  dell'iPad da prima e dopo di oggi, la tabella delle prove e cosa resta.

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

1. ~~Schermate, confronto, revisione~~ e ~~pagina definitiva~~: fatti il 5 dicembre.
2. ~~Cancellare `.claude/worktrees/prima`~~ (fatto il 5 dicembre); resta da togliere
   `Schermate/log/build-xcodebuild-interrotta`.
3. Solo con il sì dell'utente, dopo che ha provato Newsreader nell'app: **controllo finale sul Mac dell'utente, con
   una copia pulita del ramo e solo per il Mac, non sui Mac di GitHub** (decisione dell'utente del 5 dicembre 2026,
   per questo ramo al posto del controllo su GitHub Actions del CLAUDE.md). In pratica: una copia nuova del ramo in
   `.claude/worktrees/` (`git worktree add`, all'ultimo commit di `carta-newsreader`), lì
   `bash Supporto/costruisci-mac.sh --prove`, e se è verde l'unione di Newsreader in main.
4. **Lavoro separato, dopo Newsreader** (chiesto dall'utente il 5 dicembre 2026, su un ramo suo):
   - le etichette tagliate nella ciambella «Ripartizione per area» («In…», «Ris…», «Li…»; in
     `Shell/AppPosizioni.swift` e `Shell/PortafoglioPosizioni.swift`);
   - i testi tagliati nella colonna sinistra del cliente.
   Prima trovare le scene dove si vedono (in `Schermate/dopo/mac` e tra le segnalazioni «già prima» di
   `Schermate/confronto/giro1.json` e `giro2.json`), poi correggere con le prove e rifare quelle schermate.
5. Poi il punto 3 (pulizia): README e RIPRENDI-IN-CLOUD con i nomi Lucy, workflow «Build Lucy», rami vecchi, nuova
   release con il sì dell'utente.
6. Per ultimo il punto 2: il video (ramo `video-presentazione`).
