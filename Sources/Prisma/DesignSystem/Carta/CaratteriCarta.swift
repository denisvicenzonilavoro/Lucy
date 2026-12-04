import CoreText
import Foundation
import SwiftUI

/// Newsreader, il serif dello stile Carta per titoli, numeri grandi e frasi di Lucy (scelta dell'utente del
/// 3 dicembre 2026, al posto di New York). È il carattere del marchio e di Lucy AI: Production Type per Google Fonts,
/// SIL Open Font License 1.1 (testo in Risorse/Caratteri/OFL.txt, che viaggia con l'app come chiede la licenza).
/// I due file variabili (assi peso e dimensione ottica) stanno in Risorse/Caratteri come sono stati pubblicati, con una
/// sola modifica: la riga ha le misure di New York (ascendente 0,952 e discendente 0,241 del corpo, al posto di 0,735 e
/// 0,265), così ogni testo occupa lo spazio di prima e le schermate restano impaginate come prima. Le lettere non
/// cambiano. La scrive `Supporto/caratteri/metriche-newsreader.py`, da rilanciare se si aggiornano i file.
///
/// Si registrano da codice, solo per Lucy (`.process`), all'avvio (`PrismaApp.init`, `PrismaAppMobile.init`) o al
/// primo carattere chiesto: la cartella delle risorse cambia fra Mac, iPhone e iPad, quindi niente Info.plist.
/// Se il file manca o non si registra non si ferma nulla: chi chiede il carattere riceve nil e resta su New York.
/// Le viste non lo usano direttamente: passano da `TemaCarta.font`, che sceglie fra Newsreader e i caratteri di sistema.
enum CaratteriCarta {
    static let cartella = "Caratteri"
    static let fileTondo = "Newsreader.ttf"
    static let fileCorsivo = "Newsreader-Italic.ttf"
    /// I nomi PostScript dei due file (l'istanza di base: peso 400 e dimensione ottica 18, anche se il nome dice 16).
    /// Si usano per chiedere il carattere a CoreText; il carattere ottenuto può portare un altro nome (`vieneDalFile`).
    static let nomeTondo = "Newsreader16pt-Regular"
    static let nomeCorsivo = "Newsreader16pt-Italic"

    /// Gli assi del carattere variabile: peso (`wght`, 200-800) e dimensione ottica (`opsz`, 6-72).
    static let asseSpessore: UInt32 = 0x7767_6874
    static let asseOttica: UInt32 = 0x6F70_737A
    static let otticaMinima: CGFloat = 6
    static let otticaMassima: CGFloat = 72

    /// Quanto si possono stringere le cifre, in frazioni del corpo: la spaziatura negativa del tema era pensata per
    /// New York, e in Newsreader la coda del 2 toccava il 4 («10:24», «1.124.350 €»). A −0,01 il 2 e il 4 restano
    /// staccati di 2-5 punti (misurati con SwiftUI da 36 a 128 punti) e i numeri restano compatti come nel template;
    /// le cifre strette meno di così non cambiano.
    static let spaziaturaMinimaCifre: CGFloat = -0.01

    /// Quanti caratteri già pronti si tengono in memoria: dimensioni del tema per tre scale del testo e pochi pesi
    /// ne fanno qualche centinaio; oltre il tetto si ricomincia da zero.
    static let massimoInMemoria = 600

    /// La cartella dei due file nelle risorse dell'app; nil se le risorse non si trovano.
    static let cartellaFile: URL? = Risorse.cartella?.appendingPathComponent(cartella, isDirectory: true)

    /// true se i due file sono registrati (una volta sola per tutto il processo, al primo accesso).
    static let registrati: Bool = registra(in: cartellaFile)

    /// Registra i due file della cartella per questo processo. Un file già registrato (codice 105) va bene così.
    @discardableResult
    static func registra(in cartella: URL?) -> Bool {
        guard let cartella else {
            print("Newsreader: cartella delle risorse non trovata, resto su New York")
            return false
        }
        return [fileTondo, fileCorsivo].allSatisfy { nome in
            let url = cartella.appendingPathComponent(nome)
            var errore: Unmanaged<CFError>?
            if CTFontManagerRegisterFontsForURL(url as CFURL, .process, &errore) { return true }
            let codice = errore.map { CFErrorGetCode($0.takeRetainedValue()) } ?? 0
            if codice == CTFontManagerError.alreadyRegistered.rawValue { return true }
            print("Newsreader: \(nome) non registrato (codice \(codice)), resto su New York")
            return false
        }
    }

    /// Il peso del carattere variabile per un peso di SwiftUI (Newsreader va da 200 a 800).
    static func valorePeso(_ peso: Font.Weight) -> CGFloat {
        switch peso {
        case .ultraLight, .thin: return 200
        case .light: return 300
        case .medium: return 500
        case .semibold: return 600
        case .bold: return 700
        case .heavy, .black: return 800
        default: return 400
        }
    }

    /// «Testo in grassetto» (Accessibilità dell'iPad): `Font.system` ingrossa da solo, Newsreader no, quindi il peso
    /// sale di due gradini (400 → 600), fino al massimo del carattere.
    static let aumentoGrassetto: CGFloat = 200
    static let spessoreMassimo: CGFloat = 800

    /// Il valore dell'asse del peso: quello del peso chiesto, più forte con «Testo in grassetto».
    static func spessore(_ peso: Font.Weight, forte: Bool) -> CGFloat {
        min(valorePeso(peso) + (forte ? aumentoGrassetto : 0), spessoreMassimo)
    }

    /// Newsreader alla dimensione data (già moltiplicata per la scala del testo), con il peso e la dimensione ottica
    /// giusti; `forte` con «Testo in grassetto»; nil se il carattere non è registrato.
    static func ctFont(dimensione: CGFloat, peso: Font.Weight, corsivo: Bool, cifre: Bool, forte: Bool = false) -> CTFont? {
        guard registrati else { return nil }
        return ctFont(nome: corsivo ? nomeCorsivo : nomeTondo, dimensione: dimensione,
                      spessore: spessore(peso, forte: forte), cifre: cifre)
    }

    /// Il carattere con quel nome PostScript (`nomeTondo` o `nomeCorsivo`); nil se CoreText dà un ripiego (un altro
    /// carattere) al suo posto o per un nome che non è dei due file.
    static func ctFont(nome: String, dimensione: CGFloat, peso: Font.Weight, cifre: Bool) -> CTFont? {
        ctFont(nome: nome, dimensione: dimensione, spessore: valorePeso(peso), cifre: cifre)
    }

    private static func ctFont(nome: String, dimensione: CGFloat, spessore: CGFloat, cifre: Bool) -> CTFont? {
        let ottica = min(max(dimensione, otticaMinima), otticaMassima)
        var attributi: [CFString: Any] = [
            kCTFontNameAttribute: nome,
            kCTFontVariationAttribute: [
                NSNumber(value: asseSpessore): spessore,
                NSNumber(value: asseOttica): ottica,
            ],
        ]
        if cifre {
            // Cifre tabellari (i numeri del contachilometri non ballano): nel tondo sono già tutte larghe uguali
            attributi[kCTFontFeatureSettingsAttribute] = [[
                kCTFontFeatureTypeIdentifierKey: kNumberSpacingType,
                kCTFontFeatureSelectorIdentifierKey: kMonospacedNumbersSelector,
            ]]
        }
        let font = CTFontCreateWithFontDescriptor(CTFontDescriptorCreateWithAttributes(attributi as CFDictionary),
                                                  dimensione, nil)
        return vieneDalFile(font, nome: nome) ? font : nil
    }

    /// true se il carattere viene dal file registrato con quel nome PostScript (`nomeTondo` o `nomeCorsivo`); false
    /// per un ripiego di CoreText (un altro carattere, l'altro file) e per ogni altro nome.
    /// Il nome PostScript del carattere ottenuto non basta: i due file hanno sette istanze con nome (pesi da 200 a 800)
    /// alla dimensione ottica 18, e a 18 punti CoreText risponde con l'istanza del peso chiesto
    /// («NewsreaderRoman-SemiBold», «NewsreaderItalic-Medium»…) al posto di «Newsreader16pt-…»; il file da cui viene
    /// il carattere è invece sempre quello registrato (prova in `ProvaTemaCarta`, `--prova-calcoli`).
    static func vieneDalFile(_ font: CTFont, nome: String) -> Bool {
        guard let file = file(nome),
              let atteso = cartellaFile?.appendingPathComponent(file),
              let url = CTFontCopyAttribute(font, kCTFontURLAttribute) as? URL else { return false }
        return percorso(url) == percorso(atteso)
    }

    /// Il file con quel nome PostScript; nil per un nome che non è dei due file.
    private static func file(_ nome: String) -> String? {
        switch nome {
        case nomeTondo: return fileTondo
        case nomeCorsivo: return fileCorsivo
        default: return nil
        }
    }

    /// Il percorso di un file con i collegamenti risolti, per confrontare due indirizzi dello stesso file
    /// (`/tmp` e `/private/tmp`, `/var` e `/private/var`).
    private static func percorso(_ url: URL) -> String { url.standardizedFileURL.resolvingSymlinksInPath().path }

    /// Il carattere per SwiftUI, tenuto in memoria: lo stesso valore a ogni disegno, così SwiftUI non rifà
    /// l'impaginazione e ogni corpo non crea un carattere nuovo. nil se Newsreader non è registrato.
    static func font(dimensione: CGFloat, peso: Font.Weight, corsivo: Bool, cifre: Bool, forte: Bool = false) -> Font? {
        let chiave = ChiaveCarattere(dimensione: dimensione, peso: spessore(peso, forte: forte), corsivo: corsivo, cifre: cifre)
        return memoria.font(chiave) {
            ctFont(dimensione: dimensione, peso: peso, corsivo: corsivo, cifre: cifre, forte: forte).map { Font($0) }
        }
    }

    private static let memoria = MemoriaCaratteri()
}

private struct ChiaveCarattere: Hashable {
    let dimensione: CGFloat
    let peso: CGFloat
    let corsivo: Bool
    let cifre: Bool
}

/// I caratteri già creati: si leggono da ogni `body`, anche fuori dal thread principale (istantanee, PDF).
private final class MemoriaCaratteri: @unchecked Sendable {
    private var voci: [ChiaveCarattere: Font] = [:]
    private let lucchetto = NSLock()

    func font(_ chiave: ChiaveCarattere, crea: () -> Font?) -> Font? {
        lucchetto.lock()
        defer { lucchetto.unlock() }
        if let font = voci[chiave] { return font }
        guard let font = crea() else { return nil }
        if voci.count >= CaratteriCarta.massimoInMemoria { voci.removeAll() }
        voci[chiave] = font
        return font
    }
}
