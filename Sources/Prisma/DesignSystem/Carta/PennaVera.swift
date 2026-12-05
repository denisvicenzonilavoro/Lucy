import SwiftUI

// La penna di Vera nello stile Carta (NOVITÀ 4, template `.pen-note` e `.tbtn.pentg`): note in blu stilografica,
// Newsreader corsivo, con il pennino davanti, che compaiono a margine con una piccola dissolvenza. Il pulsante «Note di
// Vera» nella testa della finestra le accende e le spegne; davanti al cliente non ci sono mai (`StatoShell.notePenna`).

extension TemaCarta {
    enum Penna {
        static let testo = TestoCarta(dimensione: 14, peso: .regular, disegno: .serif, corsivo: true)
        static let pennino: CGFloat = 13
        static let spazio: CGFloat = 6
        static let pulsante = TestoCarta(dimensione: 12.5, peso: .medium)
        #if os(iOS)
        static let altezzaPulsante: CGFloat = 44
        #else
        static let altezzaPulsante: CGFloat = 30
        #endif
    }
}

/// Le note della penna: si vedono solo se la penna è accesa e non si è davanti al cliente.
struct NotePennaVista: View {
    @Environment(StatoShell.self) private var stato
    let note: [NotaPenna]

    var body: some View {
        if stato.notePenna && !note.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                ForEach(note) { NotaPennaVista(nota: $0) }
            }
            .transition(.opacity)
        }
    }
}

/// Una nota della penna, in blu stilografica con il pennino.
struct NotaPennaVista: View {
    let nota: NotaPenna
    @Environment(\.prismaStatoFinale) private var statoFinale
    @State private var visibile = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: TemaCarta.Penna.spazio) {
            Image(systemName: "pencil.tip")
                .fontCarta(TemaCarta.Penna.pennino, weight: .regular)
            Text(nota.testo)
                .fontCarta(TemaCarta.Penna.testo)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundColor(TemaCarta.Colore.pennaD)
        .opacity(statoFinale || visibile ? 1 : 0)
        .offset(y: statoFinale || visibile ? 0 : 5)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Nota di Lucy: \(nota.testo)")
        .onAppear {
            guard !statoFinale else { return }
            withAnimation(Tema.Apple.Moto.Curva.uscita.animazione(0.6).ritardoPrisma(0.4)) { visibile = true }
        }
    }
}

/// Il pulsante «Note di Vera» della testa della finestra: pieno di blu penna quando le note sono accese.
/// Non c'è in modalità cliente (le note lì non si vedono comunque).
struct PulsanteNoteVera: View {
    @Environment(StatoShell.self) private var stato
    /// Nelle righe strette, come gli altri pulsanti, solo la matita (la scritta resta nell'aiuto e per VoiceOver).
    @Environment(\.pulsantiSoloIcona) private var soloIcona

    var body: some View {
        if Tema.Stile.usaCarta && !stato.inModoCliente {
            let acceso = stato.noteVeraAccese
            Button {
                stato.noteVeraAccese.toggle()
            } label: {
                etichetta
                    .fontCarta(TemaCarta.Penna.pulsante)
                    // Mai su due righe: se non c'è posto la riga in testa sceglie la versione con le sole icone
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.horizontal, 13)
                    .frame(height: TemaCarta.Penna.altezzaPulsante)
                    .foregroundColor(acceso ? TemaCarta.Colore.schedaD : TemaCarta.Colore.inchiostroD)
                    .background {
                        Capsule().fill(acceso ? TemaCarta.Colore.pennaD : TemaCarta.Colore.schedaD)
                    }
                    .overlay { Capsule().strokeBorder(acceso ? Color.clear : TemaCarta.Colore.filo2D, lineWidth: 1) }
            }
            .buttonStyle(.plain)
            .help(acceso ? "Spegni le note di Lucy a margine" : "Accendi le note di Lucy a margine")
            .accessibilityValue(acceso ? "accese" : "spente")
            .accessibilityAddTraits(.isToggle)
            .accessibilityHint("Mostra o nasconde le note di Lucy a margine")
        }
    }

    @ViewBuilder private var etichetta: some View {
        if soloIcona {
            Label("Note di Lucy", systemImage: "pencil").labelStyle(.iconOnly)
        } else {
            Label("Note di Lucy", systemImage: "pencil").labelStyle(.titleAndIcon)
        }
    }
}
