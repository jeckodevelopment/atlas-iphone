# App Review — risposta alla richiesta Guideline 2.1

Bozza da completare per il build effettivamente inviato. Copiare la risposta in App Store Connect e nelle Notes di App Review.

## Prima dell'invio

- [ ] Allegare una registrazione realizzata su iPhone fisico con la versione corrente di iOS. Deve partire dall'avvio dell'app e mostrare il flusso principale della stessa build sottoposta a review.
- [ ] Preparare l'elenco dei media effettivamente mostrati dalla build e allegare per ciascuno la licenza o l'autorizzazione applicabile. La pagina pubblica dei crediti è un indice di fonti e attribuzioni, ma non sostituisce le prove di riutilizzo.
- [ ] Verificare su App Store Connect numero build e disponibilità territoriale.

## Testo inglese per App Review

**1. Screen recording**

[Attach the requested screen recording, captured on a physical iPhone running the latest available iOS version. It starts by launching this submitted build and shows the main user flow.]

The recording shows the upcoming performances list, opening a performance detail, exploring opera/theatre/composer information, saving an item to Favorites and viewing it there. The app has no registration, login, user-generated content or paid-content flow.

**2. Purpose and target audience**

Opera+ Atlas is a free cultural guide for people interested in opera, including opera audiences, students and visitors planning to attend performances. It brings upcoming opera performances in Italy together with information about works, productions, theatres, composers and festivals. It helps users discover where and when performances take place and follow links to official information when available. It does not sell tickets.

**3. Setup and access**

No account, credentials or sample files are required. Install and launch the app. The catalog is loaded from Opera+ Atlas; the main sections are **In scena**, **Esplora** and **Preferiti**. Users can filter the performance list by city and date range, open a performance or catalog entry, save entries to Favorites and change the preferred city in Settings. Favorites and the preferred city are stored locally on the device.

**4. External services**

The app retrieves its public catalog and editorial feeds from raw.githubusercontent.com in the jeckodevelopment/opera-atlas repository. It also contacts opera.plus for Atlas-hosted resources and media-resolution data. Image URLs are supplied by the Atlas feeds and may point to Opera+ Atlas, Wikimedia Commons, or the official websites and media hosts of theatres, festivals and cultural institutions. When the user follows a link, the app may open an official theatre/festival page, a ticketing page or Apple Maps. These destination services handle their own subsequent requests.

The app does not use a separate authentication, payment, advertising, analytics or AI service.

**5. Regional availability and differences**

The app has the same features in every region where it is available. The interface is in Italian and its catalog focuses on opera performances in Italy; the catalog's subject matter does not vary by storefront region.

**6. Regulated industry and third-party material**

Opera+ Atlas is not a service in a regulated industry and does not provide audio or video recordings of performances.

The app displays third-party images published through Opera+ Atlas. The public credits page lists image attributions and source records: https://opera.plus/atlas/credits.html. **Before sending this reply, attach a rights schedule for every image displayed in the submitted build, with its source and the applicable public-domain status, license or written permission. Do not state that all images are cleared until that schedule has been verified.**

**7. In-App Purchase**

The app has no In-App Purchases, subscriptions, paid features or in-app ticket purchases. The app is free.

## Stato della bozza

I punti 2–5 e 7 sono pronti, subordinati alla verifica dei metadati del build inviato. Il punto 1 diventa pronto quando il video fisico viene allegato. Il punto 6 resta da completare con la documentazione puntuale dei diritti per i media effettivamente mostrati.
