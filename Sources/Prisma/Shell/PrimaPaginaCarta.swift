import SwiftUI

// La Prima Pagina sulla scrivania (NOVITÀ 1 dello stile Carta, template `.w-paper`): «Il Foglio di Prisma» con il numero,
// l'edizione (06:00 o 18:00), il titolo della giornata con l'evidenziatore, chi chiamare e la nota di Vera, e i pulsanti
// «Ascolta» (la voce del Mac) e «Ristampa» (ricompone e rifà l'entrata). Le frasi le scrive MotorePrimaPagina. Mai in
// modalità cliente: porta i nomi di tutti i clienti.

/// La striscia della Prima Pagina nella testata della scrivania: «Il Foglio · N.», il titolo della giornata con
/// l'evidenziatore e «Leggi», che apre il Foglio intero con il turno di notte e le lettere da Prisma AI.
struct StrisciaPrimaPagina: View {
    @Environment(StatoShell.self) private var stato
    @State private var aperta = false

    var body: some View {
        let p = stato.primaPagina(ristampa: 0)
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("IL FOGLIO · N. \(p.numero)")
                .fontCarta(11, design: .monospaced).tracking(1.5)
                .foregroundColor(TemaCarta.Colore.matitaD)
                .fixedSize()
            Text(p.titolo)
                .fontCarta(17, weight: .medium, design: .serif)
                .foregroundColor(TemaCarta.Colore.inchiostroD)
                .lineLimit(1)
                .truncationMode(.tail)
                .segnoCarta(.evidenzia, chiave: "prima-pagina.\(p.numero).\(p.edizione.rawValue)")
            Button { aperta = true } label: {
                Label("Leggi", systemImage: "newspaper")
            }
            .buttonStyle(.plain)
            .fontCarta(12, weight: .medium)
            .foregroundColor(TemaCarta.Colore.inchiostro2D)
            .fixedSize()
            #if os(iOS)
            .frame(minHeight: 44)
            #endif
            .accessibilityHint("Apre la Prima Pagina di oggi")
            .popover(isPresented: $aperta, arrowEdge: .bottom) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        PrimaPaginaWidget()
                        TurnoNotteWidget()
                        LetteraPrismaAIWidget()
                    }
                    .padding(16)
                }
                .frame(width: 540)
                .frame(maxHeight: 640)
                .environment(stato)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: 640, alignment: .leading)
        .vetro(.spesso, forma: .arrotondata(TemaCarta.Raggio.riquadro))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("La Prima Pagina di oggi")
    }
}

struct PrimaPaginaWidget: View {
    @Environment(StatoShell.self) private var stato
    @Environment(\.prismaStatoFinale) private var statoFinale
    @State private var ristampa = 0
    @State private var visibile = true

    var body: some View {
        let p = stato.primaPagina(ristampa: ristampa)
        let mono = TestoCarta(dimensione: 11, disegno: .monospaced)
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("N. \(p.numero)")
                Spacer()
                Text(p.edizione.nome.uppercased())
                Spacer()
                Text(Formati.dataBreve.string(from: p.data))
            }
            .fontCarta(mono).tracking(1.5)
            .foregroundColor(TemaCarta.Colore.matitaD)
            .padding(.bottom, 6)
            .overlay(alignment: .bottom) { Rectangle().fill(TemaCarta.Colore.filo2D).frame(height: 1) }

            Text("Il Foglio di Lucy")
                .accessibilityAddTraits(.isHeader)
                .fontCarta(34, weight: .medium, design: .serif)
                .spaziaturaLettere(-1, disegno: .serif)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
                .overlay(alignment: .bottom) {
                    VStack(spacing: 2) {
                        Rectangle().frame(height: 1)
                        Rectangle().frame(height: 1)
                    }
                    .foregroundColor(TemaCarta.Colore.inchiostroD.opacity(0.55))
                }

            Text(p.titolo)
                .fontCarta(23, weight: .medium, design: .serif)
                .spaziaturaLettere(-0.4, disegno: .serif)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
                .segnoCarta(.evidenzia, chiave: "prima-pagina.\(p.numero).\(p.edizione.rawValue)")

            HStack(alignment: .top, spacing: 16) {
                colonna("Da chiamare", p.daChiamare.first.map { "\($0.chi): \($0.perche)" }
                        ?? (p.incontri.first.map { "Alle \(Formati.ora.string(from: $0.ora)): \($0.chi)" } ?? "Nessuno oggi."),
                        penna: false)
                colonna("La nota di Lucy", p.notaVera ?? notaDaScadenze(p), penna: true)
            }
            .padding(.top, 10)

            HStack(spacing: 14) {
                Button { stato.ascoltaPrimaPagina(p) } label: { Label("Ascolta", systemImage: "speaker.wave.2") }
                Button { ristampaPagina() } label: { Label("Ristampa", systemImage: "arrow.clockwise") }
                Spacer()
                Text("\(p.numeroDelGiorno) \(p.didascaliaNumero)")
                    .fontCarta(11, design: .monospaced)
                    .foregroundColor(TemaCarta.Colore.matitaD)
                    .lineLimit(1)
            }
            .buttonStyle(.plain)
            #if os(iOS)
            .frame(minHeight: 44)
            #endif
            .contentShape(Rectangle())
            .fontCarta(12, weight: .medium)
            .foregroundColor(TemaCarta.Colore.inchiostro2D)
            .padding(.top, 12)
        }
        .foregroundColor(TemaCarta.Colore.inchiostroD)
        .padding(EdgeInsets(top: 20, leading: 24, bottom: 18, trailing: 24))
        .frame(maxWidth: 520, alignment: .leading)
        .vetro(.spesso, forma: .arrotondata(TemaCarta.Raggio.riquadro))
        .opacity(statoFinale || visibile ? 1 : 0)
        .offset(y: statoFinale || visibile ? 0 : 10)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("La Prima Pagina di oggi")
    }

    private func colonna(_ titolo: String, _ testo: String, penna: Bool) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(titolo.uppercased())
                .fontCarta(11, design: .monospaced).tracking(1.5)
                .foregroundColor(TemaCarta.Colore.matitaD)
            Text(testo)
                .fontCarta(penna ? TemaCarta.Penna.testo : TestoCarta(dimensione: 12))
                .foregroundColor(penna ? TemaCarta.Colore.pennaD : TemaCarta.Colore.inchiostro2D)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Senza una nota scritta, Vera ricorda la scadenza più vicina (con la data, cifre di Prisma).
    private func notaDaScadenze(_ p: PrimaPagina) -> String {
        guard let s = p.scadenze.first else { return "Niente in scadenza nei prossimi 45 giorni." }
        return "\(s.posizione) di \(s.cliente): scade il \(Formati.dataBreve.string(from: s.data))."
    }

    /// Ricompone la pagina e la fa rientrare.
    private func ristampaPagina() {
        guard !statoFinale else { ristampa += 1; return }
        withAnimation(Tema.Apple.Moto.Curva.easeIn.animazione(0.2)) { visibile = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + Tema.Apple.Moto.tempo(0.2)) {
            ristampa += 1
            withAnimation(Tema.Apple.Moto.Curva.uscita.animazione(0.5)) { visibile = true }
        }
    }
}
