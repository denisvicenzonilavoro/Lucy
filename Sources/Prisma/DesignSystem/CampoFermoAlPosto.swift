import SwiftUI

// Il titolo modificabile in Newsreader (difetto 1 di Newsreader, 5 dicembre 2026). Sul Mac un `TextField` fermo, cioè
// non in modifica, disegna un carattere che non è di sistema (Newsreader, ma anche Georgia o Baskerville) più in alto
// del suo posto: niente a 13 punti, circa 10 a 24. Riquadro e misure del carattere sono giusti; sbaglia il pezzo di macOS
// che disegna il campo fermo (`NSTextFieldSimpleLabel`), e mentre si scrive il testo torna al posto giusto. Visto sullo
// schermo vero e nelle istantanee (programmi di prova in Schermate/strumenti/indagine-titolo, fuori da git); la prova è
// in `ProvaTemaCarta` («Titolo modificabile»).

extension View {
    /// Per un `TextField` con un carattere che non è di sistema (Newsreader): sul Mac il campo fermo tiene il testo
    /// trasparente e sopra si legge lo stesso testo come `Text`, al posto giusto; il clic va al campo di sempre, e
    /// mentre si scrive si vede il campo. Senza testo si legge `segnaposto` finché non si scrive (al campo dare
    /// `prompt: Text("")`, così non scrive il suo, più in alto). In sola lettura si attenua come il campo. Il
    /// carattere viene dall'ambiente: `.carattereApple(…)` o `.font(…)` vanno messi dopo. Su iPhone e iPad il campo è
    /// giusto e resta com'è (sopra solo il segnaposto).
    func campoFermoAlPosto(_ testo: String, segnaposto: String, colore: Color, coloreSegnaposto: Color) -> some View {
        modifier(ModificatoreCampoFermoAlPosto(testo: testo, segnaposto: segnaposto, colore: colore,
                                               coloreSegnaposto: coloreSegnaposto))
    }
}

/// `.campoFermoAlPosto(_:segnaposto:colore:coloreSegnaposto:)`.
struct ModificatoreCampoFermoAlPosto: ViewModifier {
    let testo: String
    let segnaposto: String
    let colore: Color
    let coloreSegnaposto: Color
    @FocusState private var inModifica: Bool
    /// In sola lettura il campo disattivato di macOS si attenua: il testo sopra fa lo stesso.
    @Environment(\.isEnabled) private var attivo

    /// Solo sul Mac il campo fermo si copre con il testo.
    #if os(macOS)
    private static let copreIlCampo = true
    #else
    private static let copreIlCampo = false
    #endif

    func body(content: Content) -> some View {
        content
            .focused($inModifica)
            .foregroundColor(Self.copreIlCampo && !inModifica ? .clear : colore)
            .overlay(alignment: .leading) {
                if let scritta {
                    Text(scritta.testo)
                        .foregroundColor(scritta.segnaposto ? coloreSegnaposto : colore)
                        .lineLimit(1)
                        .opacity(attivo ? 1 : Tema.Apple.Controlli.opacitaCampoFermoDisattivato)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
    }

    /// Quello che si legge sopra il campo: senza testo il segnaposto, anche mentre si scrive (come quello del campo,
    /// che resta finché non si scrive); altrimenti, solo sul Mac e a campo fermo, il testo.
    private var scritta: (testo: String, segnaposto: Bool)? {
        if testo.isEmpty { return (segnaposto, true) }
        return Self.copreIlCampo && !inModifica ? (testo, false) : nil
    }
}
