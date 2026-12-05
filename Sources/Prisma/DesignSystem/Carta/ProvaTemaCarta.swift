#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif
import CoreText
import SwiftUI

/// Prova dello stile Carta dentro `Prisma --prova-calcoli` (chiamata da `ProvaCalcoli.esegui()`): i colori sono quelli
/// del template (giorno e notte), i testi si leggono sulla carta (contrasto almeno 4,5), lo stile giusto per ogni
/// dispositivo (Carta su Mac e iPad, Apple sull'iPhone), i caratteri (Newsreader, SF Mono), la memoria dei segni a mano
/// (la prima volta del giorno si disegna, poi no, il giorno dopo di nuovo) e la grana della carta sempre uguale.
enum ProvaTemaCarta {
    private typealias C = TemaCarta.Colore

    static func esegui(_ verifica: VerificaCalcoli) {
        colori(verifica)
        contrasti(verifica)
        stile(verifica)
        newsreader(verifica)
        istanzeConNome(verifica)
        sceltaNewsreader(verifica)
        #if os(macOS)
        titoloModificabile(verifica)
        #endif
        memoriaSegni(verifica)
        grana(verifica)
    }

    // MARK: Colori del template

    private static func colori(_ verifica: VerificaCalcoli) {
        let attesi: [(String, (Color, Color), String, String)] = [
            ("inchiostro", C.ink, "#15181F", "#EDE6D8"),
            ("inchiostro 2", C.ink2, "#4E5462", "#B3AC9D"),
            ("matita", C.matita, "#6F685B", "#8C8679"),
            ("carta", C.carta, "#F3EEE4", "#111215"),
            ("scheda", C.scheda, "#FBF8F2", "#1A1B20"),
            ("foglio", C.foglio, "#F6F2EA", "#141519"),
            ("oro", C.oro, "#DDA918", "#E9B93A"),
            ("rosso", C.rosso, "#AE3D2B", "#E4826B"),
            ("verde", C.verde, "#2C6A4D", "#7CC6A0"),
            ("penna", C.penna, "#2A4A80", "#9FB8EA"),
        ]
        for (nome, coppia, giorno, notte) in attesi {
            verifica.vero("Carta: \(nome) di giorno come il template (\(giorno))", esadecimale(coppia.0) == giorno)
            verifica.vero("Carta: \(nome) di notte come il template (\(notte))", esadecimale(coppia.1) == notte)
        }
    }

    // MARK: Contrasti (WCAG, almeno 4,5 per il testo)

    private static func contrasti(_ verifica: VerificaCalcoli) {
        let coppie: [(String, (Color, Color), (Color, Color))] = [
            ("inchiostro sulla carta", C.ink, C.carta),
            ("inchiostro sulla scheda", C.ink, C.scheda),
            ("inchiostro 2 sulla scheda", C.ink2, C.scheda),
            ("inchiostro 2 sul foglio", C.ink2, C.foglio),
            ("matita sulla scheda", C.matita, C.scheda),
            ("matita sul foglio", C.matita, C.foglio),
            ("rosso sulla scheda", C.rosso, C.scheda),
            ("verde sulla scheda", C.verde, C.scheda),
            ("oro delle scritte sulla scheda", C.oroTesto, C.scheda),
            ("oro delle scritte sul foglio", C.oroTesto, C.foglio),
        ]
        for (nome, testo, fondo) in coppie {
            let g = contrasto(testo.0, fondo.0), n = contrasto(testo.1, fondo.1)
            verifica.vero("Carta: \(nome) leggibile di giorno (\(String(format: "%.2f", g)))", g >= 4.5)
            verifica.vero("Carta: \(nome) leggibile di notte (\(String(format: "%.2f", n)))", n >= 4.5)
        }
    }

    // MARK: Stile per dispositivo e caratteri

    private static func stile(_ verifica: VerificaCalcoli) {
        let senzaForzatura = ProcessInfo.processInfo.environment["PRISMA_TEMA"] == nil
        if senzaForzatura {
            verifica.vero("Carta: l'iPhone resta sul tema Apple", Tema.Stile.perDispositivo(iPad: false) == .apple)
            verifica.vero("Carta: l'iPad passa allo stile Carta", Tema.Stile.perDispositivo(iPad: true) == .carta)
            #if os(macOS)
            verifica.vero("Carta: il Mac è in stile Carta", Tema.Stile.attivo == .carta)
            #endif
        }
        let prima = Tema.Stile.attivo
        defer { Tema.Stile.attivo = prima }

        Tema.Stile.attivo = .carta
        let titolo = TemaCarta.disegno(dimensione: 21, peso: .bold, maiuscolo: false, disegno: .default)
        verifica.vero("Carta: i titoli in serif a peso medio", titolo.0 == .serif && titolo.1 == .medium)
        let etichetta = TemaCarta.disegno(dimensione: 12, peso: .semibold, maiuscolo: true, disegno: .default)
        verifica.vero("Carta: le etichette in maiuscolo in SF Mono", etichetta.0 == .monospaced)
        let corpo = TemaCarta.disegno(dimensione: 14, peso: .regular, maiuscolo: false, disegno: .default)
        verifica.vero("Carta: il testo in SF Pro", corpo.0 == .default && corpo.1 == .regular)
        let arrotondato = TemaCarta.disegno(dimensione: 26, peso: .bold, maiuscolo: false, disegno: .rounded)
        verifica.vero("Carta: un disegno scelto apposta non cambia", arrotondato.0 == .rounded)
        verifica("Carta: raggio della finestra", Double(Tema.Apple.Raggio.finestra), 14, tolleranza: 0)
        verifica("Carta: raggio dei riquadri", Double(Tema.Apple.Raggio.riquadro), 22, tolleranza: 0)

        Tema.Stile.attivo = .apple
        let titoloApple = TemaCarta.disegno(dimensione: 21, peso: .bold, maiuscolo: false, disegno: .default)
        verifica.vero("Carta: con il tema Apple i titoli restano in SF", titoloApple.0 == .default && titoloApple.1 == .bold)
        verifica("Carta: con il tema Apple il raggio della finestra resta 24", Double(Tema.Apple.Raggio.finestra), 24, tolleranza: 0)
    }

    // MARK: Newsreader (Risorse/Caratteri, SIL Open Font License 1.1)

    /// Il file del carattere si registra, dà il tondo e il corsivo veri (non un ripiego), con il peso, la dimensione
    /// ottica e le cifre chieste; l'interlinea naturale è quella del file.
    private static func newsreader(_ verifica: VerificaCalcoli) {
        verifica.vero("Newsreader: registrato dalle risorse dell'app", CaratteriCarta.registrati)
        guard let tondo = CaratteriCarta.ctFont(dimensione: 46, peso: .medium, corsivo: false, cifre: true),
              let corsivo = CaratteriCarta.ctFont(dimensione: 19, peso: .regular, corsivo: true, cifre: false),
              let enorme = CaratteriCarta.ctFont(dimensione: 128, peso: .light, corsivo: false, cifre: true) else {
            verifica.vero("Newsreader: tondo e corsivo si creano", false)
            return
        }
        verifica.vero("Newsreader: il tondo è il file tondo",
                      CaratteriCarta.vieneDalFile(tondo, nome: CaratteriCarta.nomeTondo))
        verifica.vero("Newsreader: il corsivo è il file corsivo",
                      CaratteriCarta.vieneDalFile(corsivo, nome: CaratteriCarta.nomeCorsivo)
                          && CTFontGetSymbolicTraits(corsivo).contains(.traitItalic))
        verifica("Newsreader: peso medio a 500", variazione(tondo, CaratteriCarta.asseSpessore), 500, tolleranza: 0.5)
        verifica("Newsreader: peso leggero a 300", variazione(enorme, CaratteriCarta.asseSpessore), 300, tolleranza: 0.5)
        verifica("Newsreader: dimensione ottica uguale al corpo", variazione(tondo, CaratteriCarta.asseOttica), 46, tolleranza: 0.5)
        verifica("Newsreader: dimensione ottica al massimo 72", variazione(enorme, CaratteriCarta.asseOttica), 72, tolleranza: 0.5)
        verifica.vero("Newsreader: cifre tutte larghe uguali (contachilometri)",
                      abs(larghezza("1.111", tondo) - larghezza("8.888", tondo)) < 0.01)
        // La riga è quella di New York (Supporto/caratteri/metriche-newsreader.py): ogni testo in Newsreader occupa
        // lo spazio che occupava in New York, sopra la prima riga e fra una riga e l'altra
        for (nome, font) in [("tondo", tondo), ("corsivo", corsivo), ("tondo enorme", enorme)] {
            let corpo = CTFontGetSize(font)
            guard let serif = newYork(corpo) else {
                verifica.vero("Newsreader: New York per il confronto della riga", false)
                continue
            }
            verifica("Newsreader: ascendente del \(nome) come New York", Double(CTFontGetAscent(font) / corpo),
                     Double(CTFontGetAscent(serif) / corpo), tolleranza: 0.002)
            verifica("Newsreader: discendente del \(nome) come New York", Double(CTFontGetDescent(font) / corpo),
                     Double(CTFontGetDescent(serif) / corpo), tolleranza: 0.002)
            verifica.vero("Newsreader: nessuno spazio in più fra le righe del \(nome)", CTFontGetLeading(font) == 0)
        }
        // «Testo in grassetto» (iPad): due gradini di peso in più, al massimo 800
        let forte = CaratteriCarta.ctFont(dimensione: 20, peso: .regular, corsivo: false, cifre: false, forte: true)
        let fortissimo = CaratteriCarta.ctFont(dimensione: 20, peso: .heavy, corsivo: false, cifre: false, forte: true)
        verifica("Newsreader: con «Testo in grassetto» il normale sale a 600",
                 forte.map { variazione($0, CaratteriCarta.asseSpessore) } ?? -1, 600, tolleranza: 0.5)
        verifica("Newsreader: con «Testo in grassetto» al massimo 800",
                 fortissimo.map { variazione($0, CaratteriCarta.asseSpessore) } ?? -1, 800, tolleranza: 0.5)
        verifica.vero("Newsreader: nomi sconosciuti non danno un ripiego",
                      CaratteriCarta.ctFont(nome: "NonEsiste-Regular", dimensione: 17, peso: .regular, cifre: false) == nil)
    }

    /// La dimensione ottica delle sette istanze con nome dei due file (pesi da 200 a 800).
    private static let otticaIstanze: CGFloat = 18

    /// A 18 punti CoreText dà l'istanza con nome («NewsreaderRoman-SemiBold», «NewsreaderItalic-Medium»…) e non il
    /// nome di base, e prima il carattere diventava New York (e si rifaceva a ogni disegno). Deve restare Newsreader,
    /// dal file giusto e con il peso chiesto, con le cifre tabellari, con «Testo in grassetto» e a ogni dimensione
    /// ottica; un ripiego vero (un nome che non c'è, New York, l'altro file) no.
    private static func istanzeConNome(_ verifica: VerificaCalcoli) {
        let corpo = otticaIstanze
        let pesi: [Font.Weight] = [.ultraLight, .light, .regular, .medium, .semibold, .bold, .heavy]
        var mancanti: [String] = []
        for corsivo in [false, true] {
            for peso in pesi {
                for cifre in [false, true] {
                    let font = CaratteriCarta.ctFont(dimensione: corpo, peso: peso, corsivo: corsivo, cifre: cifre)
                    if !newsreaderVero(font, corsivo: corsivo, peso: CaratteriCarta.valorePeso(peso)) {
                        mancanti.append(descrizione(corsivo, peso) + (cifre ? " con le cifre" : ""))
                    }
                }
            }
        }
        verifica.vero("Newsreader: a 18 punti tondo e corsivo a ogni peso" + mancano(mancanti), mancanti.isEmpty)

        // «Testo in grassetto» (iPad) a 18 punti: due gradini di peso in più, al massimo 800
        let grassetti: [(Font.Weight, CGFloat)] = [(.regular, 600), (.medium, 700), (.semibold, 800), (.bold, 800)]
        var deboli: [String] = []
        for corsivo in [false, true] {
            for (peso, atteso) in grassetti {
                let font = CaratteriCarta.ctFont(dimensione: corpo, peso: peso, corsivo: corsivo, cifre: false,
                                                 forte: true)
                if !newsreaderVero(font, corsivo: corsivo, peso: atteso) {
                    deboli.append(descrizione(corsivo, peso) + " → \(Int(atteso))")
                }
            }
        }
        verifica.vero("Newsreader: a 18 punti con «Testo in grassetto» il peso sale" + mancano(deboli), deboli.isEmpty)

        // Ogni dimensione ottica intera e il corpo dell'orologio, a ogni peso: sempre Newsreader, mai un ripiego
        let dimensioni = Array(stride(from: CaratteriCarta.otticaMinima, through: CaratteriCarta.otticaMassima, by: 1))
            + [Tema.Apple.Carattere.oraBlocco.dimensione]
        var fuori: [String] = []
        for corsivo in [false, true] {
            for dimensione in dimensioni {
                for peso in pesi {
                    let font = CaratteriCarta.ctFont(dimensione: dimensione, peso: peso, corsivo: corsivo, cifre: false)
                    if !newsreaderVero(font, corsivo: corsivo, peso: CaratteriCarta.valorePeso(peso)) {
                        fuori.append(descrizione(corsivo, peso) + " a \(Int(dimensione))")
                    }
                }
            }
        }
        verifica.vero("Newsreader: a ogni dimensione ottica e a ogni peso" + mancano(fuori), fuori.isEmpty)

        // Un ripiego vero si scarta: un nome che non c'è (CoreText dà Helvetica), New York, l'altro file
        verifica.vero("Newsreader: un nome di Newsreader che non c'è non dà un ripiego",
                      CaratteriCarta.ctFont(nome: "Newsreader16pt-Inesistente", dimensione: corpo, peso: .semibold,
                                            cifre: false) == nil)
        verifica.vero("Newsreader: New York non passa per Newsreader",
                      newYork(corpo).map { !CaratteriCarta.vieneDalFile($0, nome: CaratteriCarta.nomeTondo) } ?? false)
        if let tondo = CaratteriCarta.ctFont(dimensione: corpo, peso: .semibold, corsivo: false, cifre: false),
           let corsivo = CaratteriCarta.ctFont(dimensione: corpo, peso: .semibold, corsivo: true, cifre: false) {
            verifica.vero("Newsreader: il tondo non passa per il corsivo, né il corsivo per il tondo",
                          !CaratteriCarta.vieneDalFile(tondo, nome: CaratteriCarta.nomeCorsivo)
                              && !CaratteriCarta.vieneDalFile(corsivo, nome: CaratteriCarta.nomeTondo))
        } else {
            verifica.vero("Newsreader: tondo e corsivo a 18 punti per il confronto dei file", false)
        }

        // I casi che si vedono, dal carattere tenuto in memoria per SwiftUI (la memoria non tiene i nil: prima il
        // carattere si rifaceva a ogni disegno)
        let prima = Tema.Stile.attivo
        defer { Tema.Stile.attivo = prima }
        Tema.Stile.attivo = .carta
        let casi: [(String, Tema.Apple.Carattere)] = [
            ("il titolo della card «Le posizioni»", Tema.Apple.Posizioni.Quadro.titoloCard),
            ("i numeri delle tessere nella colonna di Lucy", Tema.Apple.Vera.Colonna.numeroTessera),
            ("i valori delle tessere piccole di Lucy ovunque", Tema.Apple.Ovunque.Telefono.valorePiccola),
        ]
        for (nome, carattere) in casi {
            let (disegno, peso) = TemaCarta.disegno(dimensione: carattere.dimensione, peso: carattere.peso,
                                                    maiuscolo: carattere.maiuscolo, disegno: carattere.disegno)
            verifica.vero("Newsreader: \(nome) a 18 punti in Newsreader (non New York)",
                          carattere.misura == corpo && disegno == .serif
                              && CaratteriCarta.font(dimensione: carattere.misura, peso: peso, corsivo: false,
                                                     cifre: carattere.tabellare) != nil)
        }
    }

    /// true se il carattere c'è, viene dal file di Newsreader chiesto (tondo o corsivo) e ha il peso chiesto. CoreText
    /// non elenca il peso quando è quello di base del file (il normale, 400).
    private static func newsreaderVero(_ font: CTFont?, corsivo: Bool, peso: CGFloat) -> Bool {
        guard let font else { return false }
        let nome = corsivo ? CaratteriCarta.nomeCorsivo : CaratteriCarta.nomeTondo
        let valori = CTFontCopyVariation(font) as? [NSNumber: NSNumber] ?? [:]
        let spessore = valori[NSNumber(value: CaratteriCarta.asseSpessore)]?.doubleValue
            ?? Double(CaratteriCarta.valorePeso(.regular))
        return CaratteriCarta.vieneDalFile(font, nome: nome) && abs(spessore - Double(peso)) < 0.5
    }

    private static func descrizione(_ corsivo: Bool, _ peso: Font.Weight) -> String {
        "\(corsivo ? "corsivo" : "tondo") \(Int(CaratteriCarta.valorePeso(peso)))"
    }

    private static func mancano(_ elenco: [String]) -> String {
        elenco.isEmpty ? "" : " (mancano: \(elenco.joined(separator: ", ")))"
    }

    /// Dove va Newsreader: con lo stile Carta i serif (titoli, numeri grandi, frasi di Lucy) fuori dai documenti;
    /// con il tema Apple (iPhone) mai. Titolo o testo si sceglie sulla misura disegnata (con la scala), come in main.
    private static func sceltaNewsreader(_ verifica: VerificaCalcoli) {
        typealias Car = Tema.Apple.Carattere
        let prima = Tema.Stile.attivo
        defer { Tema.Stile.attivo = prima }

        Tema.Stile.attivo = .carta
        verifica.vero("Newsreader: il serif dello stile Carta", TemaCarta.newsreader(.serif))
        verifica.vero("Newsreader: SF Pro resta SF Pro", !TemaCarta.newsreader(.default))
        verifica.vero("Newsreader: le pagine su carta e i PDF restano in New York", !TemaCarta.newsreader(.serif, documento: true))
        verifica.vero("Newsreader: il titolo della finestra", Car.titoloFinestra.inNewsreader())
        verifica.vero("Newsreader: il numero grande", Car.numeroGrande.inNewsreader())
        verifica.vero("Newsreader: le frasi di Lucy nelle bolle", Tema.Apple.Vera.Bolla.messaggioLucy.inNewsreader())
        verifica.vero("Newsreader: i messaggi dell'utente restano in SF", !Tema.Apple.Vera.Bolla.messaggio.inNewsreader())
        // Titolo o testo si sceglie sulla misura disegnata, come in main (difetto 3 di Newsreader, decisione dell'utente
        // del 5 dicembre 2026): ingrandito il corpo diventa serif, e le frasi di Lucy restano serif a ogni scala
        verifica.vero("Newsreader: il corpo alla sua misura resta in SF", !Car.corpo.inNewsreader())
        verifica.vero("Newsreader: con il testo molto grande il corpo diventa serif, come in main",
                      Car.corpo.scalato(1.25).inNewsreader())
        #if os(macOS)
        // «Mostra al cliente» c'è solo sul Mac (i suoi gettoni non esistono su iPhone e iPad)
        verifica.vero("Newsreader: in «Mostra al cliente» la barra dei capitoli è serif",
                      Tema.Apple.MostraAlCliente.Capitoli.voce.scalato(Tema.Apple.MostraAlCliente.Vista.scalaMinima)
                          .inNewsreader())
        #endif
        verifica.vero("Newsreader: con il testo grande la lettera resta serif",
                      Car(dimensione: 17, peso: .regular, disegno: .serif).scalato(1.12).inNewsreader())
        verifica.vero("Newsreader: con il testo piccolo la lettera resta serif",
                      Car(dimensione: 17, peso: .regular, disegno: .serif).scalato(0.85).inNewsreader())
        verifica("Newsreader: la scala ingrandisce la misura", Double(Car.corpo.scalato(1.25).misura), 17.5, tolleranza: 0.001)
        // Con la riga di New York le righe in Newsreader vanno a capo con il ritmo di prima, senza spazio aggiunto
        verifica.vero("Newsreader: un titolo su più righe senza spazio aggiunto fra le righe",
                      Car.titoloFinestra.spazioRighe == 0)
        verifica("Newsreader: interlinea della frase di Lucy come in New York",
                 Double(Car.fraseVera.spazioRighe), 19 * (1.3 - Double(Car.interlineaSistema)), tolleranza: 0.001)
        // Le cifre non si stringono oltre il limite: con la spaziatura del tema la coda del 2 toccava il 4
        let limite = Double(CaratteriCarta.spaziaturaMinimaCifre)
        verifica("Newsreader: le cifre dell'orologio si stringono al più fino al limite",
                 Double(Car.oraBlocco.spaziatura()), 128 * limite, tolleranza: 0.001)
        verifica("Newsreader: il numero grande ingrandito si stringe al più fino al limite",
                 Double(Car.numeroGrande.scalato(1.12).spaziatura()), 62 * 1.12 * limite, tolleranza: 0.001)
        verifica.vero("Newsreader: le cifre poco strette tengono la spaziatura del tema",
                      Car(dimensione: 22, peso: .bold, tracking: -0.2, tabellare: true).spaziatura() == -0.2)
        verifica("Newsreader: il limite delle cifre è −0,01 del corpo", limite, -0.01, tolleranza: 0.000_1)
        verifica("Newsreader: anche il numero del giorno del Foglio si stringe al più fino al limite",
                 Double(TemaCarta.spaziaturaCifre(-2, dimensione: 64, disegno: .serif)), 64 * limite, tolleranza: 0.001)
        verifica.vero("Newsreader: le cifre in SF e sulla carta tengono la spaziatura chiesta",
                      TemaCarta.spaziaturaCifre(-2, dimensione: 64, disegno: .default) == -2
                          && TemaCarta.spaziaturaCifre(-2, dimensione: 64, disegno: .serif, documento: true) == -2)
        verifica.vero("Newsreader: i titoli senza cifre tengono la spaziatura del tema",
                      Car(dimensione: 40, peso: .bold, tracking: -2).spaziatura() == -2)
        verifica.vero("Newsreader: sulla carta le cifre restano strette come in New York",
                      Car.oraBlocco.spaziatura(documento: true) == Car.oraBlocco.tracking)

        Tema.Stile.attivo = .apple
        verifica.vero("Newsreader: con il tema Apple mai", !TemaCarta.newsreader(.serif))
        verifica.vero("Newsreader: sull'iPhone le bolle di Lucy restano come i messaggi",
                      !Tema.Apple.Vera.Bolla.messaggioLucy.inNewsreader()
                          && Tema.Apple.Vera.Bolla.messaggioLucy.dimensione == Tema.Apple.Vera.Bolla.messaggio.dimensione)
        verifica.vero("Newsreader: con il tema Apple le cifre si stringono come prima",
                      Car.oraBlocco.spaziatura() == Car.oraBlocco.tracking
                          && TemaCarta.spaziaturaCifre(-2, dimensione: 64, disegno: .serif) == -2)
        verifica("Newsreader: con il tema Apple l'interlinea resta quella di SF",
                 Double(Car.fraseVera.spazioRighe), 19 * (1.3 - Double(Car.interlineaSistema)), tolleranza: 0.001)
    }

    #if os(macOS)
    // MARK: Il titolo modificabile (difetto 1 di Newsreader)

    /// Il colore delle due barre e dell'inchiostro della misura: puri, per riconoscerli nei pixel.
    private static let barraSopra = Color(red: 0, green: 0, blue: 1)
    private static let barraSotto = Color(red: 1, green: 0, blue: 0)
    private static let inchiostro = Color.black
    private static let titoloDiProva = "Polizza Infortuni famiglia"

    /// Che cosa c'è in una riga di pixel della misura.
    private enum RigaMisura { case sopra, sotto, inchiostro, vuota }

    /// Il titolo dei documenti si corregge sul posto (`TextField`). Su macOS il campo fermo disegnava Newsreader circa
    /// 10 punti più su del suo posto (a 24 punti), sullo schermo come nelle istantanee. Con `campoFermoAlPosto` il
    /// titolo fermo deve stare dove sta lo stesso titolo scritto come testo. Si misura come le istantanee (finestra
    /// fuori schermo e `cacheDisplay`, che danno lo stesso spostamento dello schermo): lo spazio fra la barra sopra e il
    /// primo inchiostro.
    private static func titoloModificabile(_ verifica: VerificaCalcoli) {
        MainActor.assumeIsolated {
            let prima = Tema.Stile.attivo
            defer { Tema.Stile.attivo = prima }
            Tema.Stile.attivo = .carta
            let carattere = Tema.Apple.Lettore.titolo
            verifica.vero("Titolo modificabile: il titolo dei documenti è in Newsreader", carattere.inNewsreader())
            let comeTesto = spazioSopra(Text(titoloDiProva).carattereApple(carattere).foregroundColor(inchiostro))
            let fermo = spazioSopra(
                TextField(text: .constant(titoloDiProva), prompt: Text("")) { Text("Titolo") }
                    .textFieldStyle(.plain)
                    .campoFermoAlPosto(titoloDiProva, segnaposto: "Titolo", colore: inchiostro, coloreSegnaposto: inchiostro)
                    .carattereApple(carattere)
                    .lineLimit(1))
            guard let comeTesto, let fermo else {
                verifica.vero("Titolo modificabile: le misure si leggono", false)
                return
            }
            verifica("Titolo modificabile: fermo sta dove sta il testo (spazio sopra, in punti)",
                     Double(fermo), Double(comeTesto), tolleranza: 1)
        }
    }

    /// Punti fra la barra sopra e la prima riga d'inchiostro del titolo, disegnato come nelle istantanee.
    @MainActor private static func spazioSopra(_ titolo: some View) -> CGFloat? {
        let vista = VStack(alignment: .leading, spacing: 6) {
            Rectangle().fill(barraSopra).frame(width: 40, height: 4)
            titolo
            Rectangle().fill(barraSotto).frame(width: 40, height: 4)
        }
        .padding(20)
        .frame(width: 520, alignment: .leading)
        .background(Color.white)
        let host = NSHostingView(rootView: vista)
        host.frame = NSRect(origin: .zero, size: host.fittingSize)
        let finestra = NSWindow(contentRect: host.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        finestra.contentView = host
        host.layoutSubtreeIfNeeded()
        guard let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds), host.bounds.height > 0 else { return nil }
        host.cacheDisplay(in: host.bounds, to: rep)
        let scala = CGFloat(rep.pixelsHigh) / host.bounds.height
        func riga(_ y: Int) -> RigaMisura {
            var scritta = false
            for x in 0..<rep.pixelsWide {
                guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                let r = c.redComponent, g = c.greenComponent, b = c.blueComponent
                if b > 0.7 && r < 0.35 && g < 0.45 { return .sopra }
                if r > 0.7 && g < 0.35 && b < 0.35 { return .sotto }
                if r < 0.45 && g < 0.45 && b < 0.45 { scritta = true }
            }
            return scritta ? .inchiostro : .vuota
        }
        let righe = (0..<rep.pixelsHigh).map(riga)
        var y = 0
        while y < righe.count && righe[y] != .sopra { y += 1 }
        while y < righe.count && righe[y] == .sopra { y += 1 }
        let fineBarra = y
        while y < righe.count && righe[y] == .vuota { y += 1 }
        guard fineBarra > 0, y < righe.count, righe[y] == .inchiostro else { return nil }
        return CGFloat(y - fineBarra) / scala
    }
    #endif

    /// New York, il serif di sistema, al corpo dato: il confronto per la riga di Newsreader.
    private static func newYork(_ corpo: CGFloat) -> CTFont? {
        #if os(macOS)
        let base = NSFont.systemFont(ofSize: corpo).fontDescriptor
        guard let serif = base.withDesign(.serif) else { return nil }
        return NSFont(descriptor: serif, size: corpo).map { $0 as CTFont }
        #else
        let base = UIFont.systemFont(ofSize: corpo).fontDescriptor
        guard let serif = base.withDesign(.serif) else { return nil }
        return UIFont(descriptor: serif, size: corpo) as CTFont
        #endif
    }

    private static func variazione(_ font: CTFont, _ asse: UInt32) -> Double {
        let valori = CTFontCopyVariation(font) as? [NSNumber: NSNumber] ?? [:]
        return valori[NSNumber(value: asse)]?.doubleValue ?? -1
    }

    private static func larghezza(_ testo: String, _ font: CTFont) -> CGFloat {
        let attributi = [NSAttributedString.Key(kCTFontAttributeName as String): font]
        let riga = CTLineCreateWithAttributedString(NSAttributedString(string: testo, attributes: attributi))
        return CGFloat(CTLineGetTypographicBounds(riga, nil, nil, nil))
    }

    // MARK: Memoria dei segni a mano

    private static func memoriaSegni(_ verifica: VerificaCalcoli) {
        let memoria = MemoriaSegni()
        let oggi = Calendar.current.startOfDay(for: Date(timeIntervalSinceReferenceDate: 815_000_000))
        let domani = Calendar.current.date(byAdding: .day, value: 1, to: oggi)!
        verifica.vero("Carta: il segno si disegna alla prima apertura", memoria.daDisegnare("scrivania.saluto", giorno: oggi))
        verifica.vero("Carta: alla seconda apertura il segno è già al suo posto", !memoria.daDisegnare("scrivania.saluto", giorno: oggi))
        verifica.vero("Carta: un altro segno si disegna per conto suo", memoria.daDisegnare("scrivania.totale", giorno: oggi))
        verifica.vero("Carta: il giorno dopo il segno si disegna di nuovo", memoria.daDisegnare("scrivania.saluto", giorno: domani))
        memoria.svuota()
        verifica.vero("Carta: dopo «svuota» il segno si disegna di nuovo", memoria.daDisegnare("scrivania.saluto", giorno: oggi))
    }

    // MARK: Grana

    private static func grana(_ verifica: VerificaCalcoli) {
        let a = GranaCarta.generaTessera(lato: 32), b = GranaCarta.generaTessera(lato: 32)
        verifica.vero("Carta: la tessera della grana ha la misura chiesta", a.width == 32 && a.height == 32)
        verifica.vero("Carta: la grana è sempre la stessa", pixel(a) == pixel(b) && !pixel(a).isEmpty)
        verifica.vero("Carta: la tessera della scrivania è da 200", GranaCarta.tessera.width == TemaCarta.Grana.lato)
    }

    // MARK: Aiuti

    private static func pixel(_ immagine: CGImage) -> [UInt8] {
        guard let dati = immagine.dataProvider?.data as Data? else { return [] }
        return [UInt8](dati)
    }

    /// Le componenti sRGB (0-1) di un colore fisso.
    private static func rgb(_ colore: Color) -> (Double, Double, Double) {
        #if os(macOS)
        let c = NSColor(colore).usingColorSpace(.sRGB) ?? .black
        return (Double(c.redComponent), Double(c.greenComponent), Double(c.blueComponent))
        #else
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(colore).getRed(&r, green: &g, blue: &b, alpha: &a)
        return (Double(r), Double(g), Double(b))
        #endif
    }

    private static func esadecimale(_ colore: Color) -> String {
        let (r, g, b) = rgb(colore)
        func h(_ v: Double) -> String { String(format: "%02X", Int((v * 255).rounded())) }
        return "#" + h(r) + h(g) + h(b)
    }

    private static func luminanza(_ colore: Color) -> Double {
        let (r, g, b) = rgb(colore)
        func l(_ v: Double) -> Double { v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        return 0.2126 * l(r) + 0.7152 * l(g) + 0.0722 * l(b)
    }

    private static func contrasto(_ a: Color, _ b: Color) -> Double {
        let la = luminanza(a), lb = luminanza(b)
        return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
    }
}
