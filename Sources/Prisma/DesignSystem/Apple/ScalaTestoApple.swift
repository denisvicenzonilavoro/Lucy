import SwiftUI

// «Dimensione del testo» per il tema Apple (Design/template-apple-specifica.md §4.6): Normale, Grande, Molto grande
// (1,0 / 1,12 / 1,25, l'impostazione `DimensioneTesto` di sempre). La radice delle viste (ShellView sul Mac, la
// radice su iPhone e iPad) mette la scala nell'ambiente con `.prismaScalaTesto(_:)`; `.carattereApple(_:)` la
// applica alla dimensione e alla spaziatura delle lettere di ogni gradino della scala tipografica (§1.7), subito,
// senza riaprire Prisma. I caratteri di sempre (`Tipo`) seguono `Tipo.fattore`, fissato all'avvio.
// La carta (prospetti, report, PDF) resta come sulla carta: fuori dall'albero delle viste (PDF e stampa) la scala
// vale 1, e un'anteprima su carta a schermo la riporta a 1 con `.paginaSuCarta()`, che tiene anche i serif in
// New York come nel PDF (a schermo, con lo stile Carta, sono in Newsreader).

private struct ChiaveScalaTestoApple: EnvironmentKey {
    static let defaultValue: CGFloat = 1
}

extension EnvironmentValues {
    /// Quanto si ingrandiscono i caratteri del tema Apple (1 = come nel template).
    var prismaScalaTesto: CGFloat {
        get { self[ChiaveScalaTestoApple.self] }
        set { self[ChiaveScalaTestoApple.self] = newValue }
    }
}

private struct ChiavePaginaSuCarta: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// true dentro una pagina su carta (PDF, stampa e le loro anteprime a schermo): i serif restano New York, come
    /// nei prospetti, e non diventano Newsreader (`TemaCarta.newsreader`). Così anteprima e PDF sono uguali.
    var paginaSuCarta: Bool {
        get { self[ChiavePaginaSuCarta.self] }
        set { self[ChiavePaginaSuCarta.self] = newValue }
    }
}

extension View {
    /// Imposta la scala dei caratteri del tema Apple per questa vista e le sue figlie.
    func prismaScalaTesto(_ scala: CGFloat) -> some View {
        environment(\.prismaScalaTesto, scala)
    }

    /// Una pagina su carta (PDF, stampa, anteprime dei documenti): i caratteri come sulla carta, alla scala 1 e con
    /// i serif in New York, a schermo come nel PDF.
    func paginaSuCarta() -> some View {
        prismaScalaTesto(1).environment(\.paginaSuCarta, true)
    }
}

extension Tema.Apple.Carattere {
    /// Lo stesso gradino ingrandito: dimensione e spaziatura delle lettere per la scala. Disegno, interlinea,
    /// maiuscolo e cifre restano come sono, e titolo o testo si sceglie sempre sulla dimensione del tema: con
    /// «Dimensione del testo» grande il corpo non diventa un titolo.
    func scalato(_ scala: CGFloat) -> Tema.Apple.Carattere {
        guard scala != 1 else { return self }
        var c = self
        c.scala = self.scala * scala
        c.tracking = tracking * scala
        return c
    }
}

/// `.carattereApple(_:)`: il gradino alla scala dell'ambiente.
struct ModificatoreCarattereApple: ViewModifier {
    let carattere: Tema.Apple.Carattere
    @Environment(\.prismaScalaTesto) private var scala
    @Environment(\.paginaSuCarta) private var paginaSuCarta
    @Environment(\.legibilityWeight) private var leggibilita

    func body(content: Content) -> some View {
        let c = carattere.scalato(scala)
        return content
            .font(c.font(documento: paginaSuCarta, grassetto: leggibilita == .bold))
            .tracking(c.spaziatura(documento: paginaSuCarta))
            .lineSpacing(c.spazioRighe)
            .textCase(c.maiuscolo ? .uppercase : nil)
    }
}
