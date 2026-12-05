import Foundation

/// La riga in testa del dossier (dentro `Prisma --prova-calcoli`, solo sul Mac). Quando lo spazio manca sparisce prima
/// il sottotitolo, poi «Modifica» e infine «Preferito» passano in «Altro ⌄» (migliorie d'uso 12, decisione 12.6).
/// Difetto 4 di Newsreader (5 dicembre 2026): con il titolo in Newsreader, più stretto, scattava la versione con il
/// sottotitolo e «Modifica» in «Altro», al contrario della regola.
enum ProvaRigaTestaDossier {
    static func esegui(_ verifica: VerificaCalcoli) {
        #if os(macOS)
        typealias V = RigaTestaDossier.Versione
        let versioni = RigaTestaDossier.versioni
        verifica.vero("Riga del dossier: la prima versione ha il sottotitolo e tutte le azioni",
                      versioni.first == V(sottotitolo: true, inAltro: 0))
        verifica.vero("Riga del dossier: il sottotitolo sparisce prima che un pulsante passi in «Altro»",
                      versioni.allSatisfy { !$0.sottotitolo || $0.inAltro == 0 })
        verifica.vero("Riga del dossier: ogni versione è più stretta della precedente",
                      zip(versioni, versioni.dropFirst()).allSatisfy { prima, dopo in
                          dopo.inAltro > prima.inAltro || (dopo.inAltro == prima.inAltro && prima.sottotitolo && !dopo.sottotitolo)
                      })
        verifica.vero("Riga del dossier: l'ultima versione mette in «Altro» anche «Preferito»",
                      versioni.last == V(sottotitolo: false, inAltro: 2))
        #endif
    }
}
