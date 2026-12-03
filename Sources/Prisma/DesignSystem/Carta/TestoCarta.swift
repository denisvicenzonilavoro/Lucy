import SwiftUI

// I caratteri delle viste dello stile Carta che seguono «Dimensione del testo» di Prisma (`\.prismaScalaTesto`, come
// `carattereApple`): ogni dimensione del template si moltiplica per la scala scelta in Impostazioni › Aspetto.
// Restano fisse solo le icone disegnate a misura (IconeCarta) e il logo.

/// Un carattere dello stile Carta: dimensione del template, peso, disegno (serif = Newsreader, SF Pro, SF Mono),
/// corsivo, cifre tabellari.
struct TestoCarta {
    var dimensione: CGFloat
    var peso: Font.Weight = .regular
    var disegno: Font.Design = .default
    var corsivo = false
    var cifre = false

    /// Il carattere alla scala data; `documento` (pagine su carta e PDF) tiene il serif in New York, `grassetto` segue
    /// «Testo in grassetto».
    func font(_ scala: CGFloat, documento: Bool = false, grassetto: Bool = false) -> Font {
        TemaCarta.font(dimensione: dimensione * scala, peso: peso, disegno: disegno, corsivo: corsivo, cifre: cifre,
                       documento: documento, grassetto: grassetto)
    }

    /// Lo stesso carattere con un altro peso.
    func conPeso(_ p: Font.Weight) -> TestoCarta { var t = self; t.peso = p; return t }
}

private struct ModificatoreTestoCarta: ViewModifier {
    let testo: TestoCarta
    @Environment(\.prismaScalaTesto) private var scala
    @Environment(\.paginaSuCarta) private var paginaSuCarta
    @Environment(\.legibilityWeight) private var leggibilita
    /// Lo spazio fra le righe chiesto da chi usa il carattere (`.lineSpacing` fuori da `.fontCarta`).
    @Environment(\.lineSpacing) private var spazioRighe

    func body(content: Content) -> some View {
        // In Newsreader la riga è più bassa di New York: il compenso tiene il ritmo di prima, anche sopra a un
        // `.lineSpacing` scritto nella vista (0 per ogni altro carattere, che resta com'era)
        let compenso = TemaCarta.compensoRighe(dimensione: testo.dimensione * scala, disegno: testo.disegno,
                                               documento: paginaSuCarta)
        return content
            .font(testo.font(scala, documento: paginaSuCarta, grassetto: leggibilita == .bold))
            .lineSpacing(spazioRighe + compenso)
    }
}

extension View {
    /// Un carattere Carta alla «Dimensione del testo» di Prisma.
    func fontCarta(_ t: TestoCarta) -> some View {
        modifier(ModificatoreTestoCarta(testo: t))
    }

    /// Un carattere Carta alla «Dimensione del testo» di Prisma, scritto per esteso.
    func fontCarta(_ dimensione: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default,
                   corsivo: Bool = false, cifre: Bool = false) -> some View {
        modifier(ModificatoreTestoCarta(testo: TestoCarta(dimensione: dimensione, peso: weight, disegno: design,
                                                          corsivo: corsivo, cifre: cifre)))
    }
}
