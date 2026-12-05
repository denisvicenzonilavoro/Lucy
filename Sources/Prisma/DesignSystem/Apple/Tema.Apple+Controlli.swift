import SwiftUI

// Gettoni dei controlli del tema Apple: segmentato a pillola, interruttore, cursore, toast, pulsanti ed
// etichetta del canale (Design/template-apple-specifica.md §2.8-§2.10, §2.15-§2.17).
// I componenti stanno in ControlliApple.swift e PulsantiApple.swift. I tempi sono in TemaAppleMoto.swift
// (`Segmentato`, `Interruttore`, `PulsantePremuto`, `Toast`); qui solo ciò che lì manca.

extension Tema.Apple {
    /// Gettoni propri dei controlli (raccolti qui per non scontrarsi con gli altri gruppi del tema).
    enum Controlli {
        /// Manopole dell'interruttore e del cursore: bianche anche nell'aspetto scuro.
        static let manopola = Color.white
        /// Controllo disattivato: opacità dell'insieme (il template non ne ha; scelta del porting).
        static let opacitaDisattivato: Double = 0.4
        /// Il testo di un campo fermo disattivato (`campoFermoAlPosto`, sola lettura): come il campo di testo
        /// disattivato di macOS, che porta l'inchiostro a circa il 70% (misurato il 5 dicembre 2026).
        static let opacitaCampoFermoDisattivato: Double = 0.7

        /// `.seg` (§2.8).
        enum Segmentato {
            /// Voce con l'avatar (clienti di Analisi 360): `padding: 4px 12px 4px 4px`.
            static let paddingVoceIcona = EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 12)
            /// Spazio fra l'avatar e il nome (`gap: 6px`).
            static let spazioIcona: CGFloat = 6
            /// Lato dell'avatar nella voce (`avatar(c, 24)`).
            static let latoIcona: CGFloat = Misura.Avatar.minimo
            /// Il numerino dopo il titolo (`.bN2`, Migliorie d'uso 33): 11 grassetto, capsula 1×7, 2 dopo il titolo.
            static let numero = Carattere(dimensione: 11, peso: .bold, tabellare: true)
            static let paddingNumero = Misura.padding(1, 7)
            static let spazioNumero: CGFloat = 2
            /// La variante piccola (`.segP`, migliorie d'uso 45: le ipotesi dei simulatori): voci 4×11, testo 12,5.
            static let paddingVoceCompatta = Misura.padding(4, 11)
            static let testoCompatto = Carattere(dimensione: 12.5, peso: .semibold)
            /// Il filo fra due gruppi di voci (`.seg .sgS`, Migliorie d'uso 52): largo 1, 6 di margine sopra, sotto e
            /// ai lati, `--ink3` all'opacità 0,5. Non si sceglie e non ha pillola.
            static let filo: CGFloat = 1
            static let marginiFilo: CGFloat = 6
            static let opacitaFilo: Double = 0.5
            /// L'altezza del filo: quella di una voce (riga del carattere della barra più il padding) meno i margini.
            /// Esplicita perché il segmentato sta spesso in `.fixedSize()`, dove un `Rectangle` prenderebbe 10 punti.
            static var altezzaFilo: CGFloat {
                let voce = Tema.Apple.Carattere.barra.dimensione * Tema.Apple.Carattere.interlineaSistema
                    + Tema.Apple.Misura.Padding.voceSegmentato.top + Tema.Apple.Misura.Padding.voceSegmentato.bottom
                return max(0, voce - 2 * marginiFilo)
            }
        }

        /// I filtri a chip (`.fch`, Migliorie d'uso 54): capsula alta 30, padding 0×11, 12,5 semibold; spenta fondo
        /// `chip` con il testo `inchiostro2`, accesa fondo `cardPiena` con il testo `inchiostro` e l'ombra della pillola.
        enum ChipFiltro {
            static let altezza: CGFloat = 30
            static let paddingOrizzontale: CGFloat = 11
            static let carattere = Carattere(dimensione: 12.5, peso: .semibold)
            static let testo = Colore.inchiostro2
            static let testoAcceso = Colore.inchiostro
            static let fondo = Colore.chip
            static let fondoAcceso = Colore.cardPiena
            /// Fondo e colore cambiano in 0,2 s.
            static let durata = 0.2
            static var animazione: Animation { Moto.Curva.ease.animazione(durata) }
        }

        /// `.sw` (§2.9).
        enum Interruttore {
            /// Spazio minimo fra l'etichetta e l'interruttore spinto a destra.
            static let spazioEtichetta: CGFloat = 12
        }

        /// `input[type=range]` (§2.10).
        enum Cursore {
            /// Spazio fra il valore mostrato e il binario (`margin: 10px 0 6px`).
            static let spazioValore: CGFloat = 10
        }

        /// `#toast` (§2.15).
        enum Toast {
            /// Dall'alto della scena: 10 sotto la barra superiore da 34.
            static let dallAlto: CGFloat = 44
            static let padding = Misura.padding(9, 16)
            /// `font-size: 13px`, peso del corpo (normale).
            static let carattere = Carattere(dimensione: 13, peso: .regular)
        }

        /// `.btn` (§2.16).
        enum Pulsante {
            /// Spazio fra icona e testo (`gap: 6px`).
            static let spazio: CGFloat = 6
            /// Testo della variante principale.
            static let testoPrincipale = Color.white
        }

        /// `.chA` / `.chI` (§2.17).
        enum Etichetta {
            /// Altezza del simbolo Alleanza al posto del pallino (allineato al carattere 11,5).
            static let simboloAlleanza: CGFloat = 11
        }
    }
}

// MARK: - Superfici dei pulsanti

extension Tema.Apple.Superficie {
    /// `.btn.glass`: pulsanti della scrivania (Nuovo cliente, Cerca ovunque). È il vetro del tema con il bordo
    /// `separatore` del pulsante (nel CSS `.btn` viene dopo `.glass` e ne sostituisce il bordo).
    /// Il raggio va dato a metà dell'altezza del pulsante (capsula).
    static let pulsanteVetro = Tema.Apple.Superficie(
        riempimento: vetro.riempimento, sfocatura: vetro.sfocatura, saturazione: vetro.saturazione,
        bordo: Tema.Apple.Colore.separatore, spessoreBordo: Tema.Apple.Misura.bordo, ombra: .vetro,
        raggio: Tema.Apple.Raggio.pillola, filoInterno: true)
}
