# Lotto iOS — UI editoriale e collegamenti ufficiali

## Scopo
Rifinire la prima guida iPhone senza introdurre nuovi backend né modificare la repository `opera-atlas`. Il linguaggio visuale segue l’alternativa B: intestazione bordeaux con logo ufficiale, palette avorio e oro, home più immersiva, card compatte e titoli serif. Le immagini provenienti da Atlas restano proporzionate e senza tagli arbitrari.

## Implementazioni
- Intestazione «Scopri l’opera in scena» con riepilogo dinamico della ricerca.
- Card compatte per produzione, tournée e programma composto: foto, compositore, sede, prima data utile.
- Date delle recite in elementi leggibili; orari sconosciuti marcati «Orario da confermare».
- I **programmi composti** associano la sede canonica solo quando nome e città corrispondono a un teatro univoco. Nessuna deduzione da sola città.
- Sulle singole repliche: `source_url` è presentato come **programma sul sito ufficiale**; il pulsante «Biglietteria ufficiale» appare solo se il feed fornisce un campo distinto ed esplicito `ticket_url` HTTPS. Non si presume che qualunque sito di teatro sia una pagina di acquisto.
- Preferiti e catalogo restano locali/senza account, nessuna nuova raccolta di dati.
- Preparazione di campi optional `ticket_url` nei modelli client per eventuale futura esposizione additiva da Atlas. Non esiste una PR Atlas né una richiesta implicita di modificarne l'ingestione.

## Collaudi automatici
- Ripristino associazione venue esatta per programma composto.
- Non confondere pagina programma con biglietteria.
- Rifiuto URL non HTTPS e URL con credenziali.
- Decodifica del campo opzionale `ticket_url` quando dichiarato dal feed.

## Ancora fuori perimetro di questa PR
Test manuali visuali su dispositivo, revisione finale di tutte le fonti fotografiche per distribuzione App Store, icona e screenshot ufficiali, privacy iOS, configurazione firma e TestFlight.
