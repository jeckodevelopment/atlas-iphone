import SwiftUI

/// Informazioni sui trattamenti effettuati dall'app stessa.
/// Non sostituisce la pagina privacy pubblica e la dichiarazione App Store Connect.
struct AtlasAppPrivacyView: View {
    var body: some View {
        List {
            Section("Dati salvati sul dispositivo") {
                Label("I preferiti e la città selezionata sono conservati nelle preferenze locali dell'app.", systemImage: "iphone")
                Label("Il catalogo consultato viene memorizzato temporaneamente per l'uso senza connessione.", systemImage: "externaldrive")
            }
            Section("Connessioni alla rete") {
                Text("L'app scarica dati e immagini pubblicati da Opera+ Atlas. Alcune immagini possono provenire dai siti ufficiali delle fonti o da Wikimedia Commons.")
                Text("Le richieste di rete possono rendere visibili ai gestori dei server l'indirizzo IP e altri dati tecnici ordinari della connessione.")
            }
            Section("Crediti delle immagini") {
                Text("L’app è gratuita e senza pubblicità. Le immagini sono fornite dai cataloghi pubblici di Opera+ Atlas. Per quelle con condizioni specifiche, il credito e il link alla fonte compaiono anche nelle schede che le usano; gli altri crediti e le fonti sono raccolti nella pagina completa.")
                Link(
                    "Crediti e fonti su Opera+ Atlas",
                    destination: URL(string: "https://opera.plus/atlas/credits.html")!
                )
            }
            Section("Funzioni non utilizzate") {
                Label("Nessuna registrazione o account richiesto.", systemImage: "person.crop.circle.badge.checkmark")
                Label("Nessun servizio pubblicitario o di analisi comportamentale integrato nell'app.", systemImage: "hand.raised")
                Label("Nessuna autorizzazione alla posizione richiesta; la città viene scelta manualmente.", systemImage: "location.slash")
            }
            Section("Collegamenti esterni") {
                Text("Aprire una scheda di Opera+ Atlas, Mappe o un sito ufficiale può trasferire la navigazione a un servizio esterno, soggetto alle proprie condizioni e politiche privacy.")
            }
            Section {
                Text("Queste informazioni descrivono i dati gestiti dall'app e le connessioni ai servizi esterni.")
                    .foregroundStyle(.secondary)
                    .font(.footnote)
            }
        }
        .navigationTitle("Privacy dell’app")
        .navigationBarTitleDisplayMode(.inline)
    }
}
