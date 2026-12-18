# Registro privacy — Atlas iPhone (bozza tecnica)

## Funzionamento riscontrato nel codice

| Elemento | Comportamento |
| --- | --- |
| Preferiti e città | In `UserDefaults`, solo sul dispositivo, non inviati ai server Atlas |
| Catalogo scaricato | Copia temporanea per funzionamento offline, con controlli di integrità |
| Immagini | Richieste HTTPS verso `opera.plus` o host delle immagini effettivamente citati nei feed (es. Wikimedia Commons e fonti ufficiali) |
| Schede esterne | Apertura volontaria tramite `Link` iOS; navigazione e dati successivi gestiti dal sito di destinazione |
| Geolocalizzazione | Nessuna richiesta di permesso, località selezionata manualmente |
| Pubblicità e analytics | Nessun SDK dedicato integrato nel progetto attuale |
| Account | Non richiesto |

### Privacy manifest

Il file `Resources/PrivacyInfo.xcprivacy` dichiara `UserDefaults` con `CA92.1` per salvare dati leggibili solo dall'app. Non dichiara tracking né raccolta **diretta nel codice attuale**; questa conclusione necessita di verifica dei trattamenti lato hosting prima della dichiarazione App Store Connect.

### Da verificare per la pubblicazione

1. Eventuali log IP, user-agent e retention sul dominio `opera.plus`, sulle CDN e sui server dei soggetti che ospitano i media.
2. Necessità di informare l'utente sugli host contattati durante il caricamento automatico delle immagini; confronto con i termini dei media pubblicati.
3. Link a informativa **dell'app**, pubblica e specifica: la pagina generale di Atlas non va presentata come informativa iOS senza adeguamento.
4. App Privacy in App Store Connect: categoria dati eventualmente raccolti, scopi, collegamento identità e tracciamento, verificati sul traffico realmente generato dalla build.
5. Se l'app in futuro integra login, notifiche o geolocalizzazione, aggiornare codice, privacy manifest, informativa e consenso/permessi prima della distribuzione.

Riferimenti Apple:
- https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api
- https://developer.apple.com/app-store/app-privacy-details/
- https://developer.apple.com/app-store/review/guidelines/
