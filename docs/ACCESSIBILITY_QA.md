# Collaudo accessibilità — Opera+ Atlas iPhone

## Criteri di accettazione

- [ ] Con **Dynamic Type al massimo** le card non sovrappongono immagini, testi e badge; la card deve impilare immagine e descrizione.
- [ ] VoiceOver legge ogni scheda In scena **una sola volta**, con natura dell'evento, titolo, compositore, sede e prima data; azione di apertura comprensibile.
- [ ] Ogni replica annuncia data, ora nota o sconosciuta, teatro e città; link a programma e biglietteria sono distinti.
- [ ] Il filtro Città non assume permessi di localizzazione; il filtro Periodo è raggiungibile da VoiceOver.
- [ ] Nessuna immagine essenziale priva di descrizione; immagini decorative nei risultati vengono escluse dall'annuncio per evitare duplicazioni.
- [ ] Preferiti: stato aggiunto/rimosso annunciato e cambiamento immediato.
- [ ] Light/Dark Mode e contrasto aumentato: categoria, accent color e link leggibili.
- [ ] Rete assente, errore feed e zero risultati mostrano messaggi distinti, senza schermi vuoti silenziosi.
- [ ] Reduce Motion non è disturbato da animazioni continue.
- [ ] iPhone piccolo e grande: pulsanti e righe raggiungibili, tab bar e safe area rispettate.

## Test automatici e limiti

Gli XCTest e la build su simulatore non sostituiscono un collaudo VoiceOver/visivo su dispositivo reale. Questa checklist resta **aperta** finché non vengono eseguite le prove manuali.
