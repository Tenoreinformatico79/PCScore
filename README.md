# PCScore — Punteggio Hardware del PC

![Windows 10/11](https://img.shields.io/badge/Windows-10%20%2F%2011-blue)
![License: MIT](https://img.shields.io/badge/License-MIT-green)
![Portable](https://img.shields.io/badge/Portable-s%C3%AC-success)

**Di [Tenoreinformatico](https://www.youtube.com/@tenoreinformatico79)** — prima applicazione
sviluppata dall'autore con **AI locale, sotto supervisione e controllo umano**.

PCScore è ispirato al vecchio **indice di esperienza di Windows 7** — ma funziona su
**Windows 10 e Windows 11**: mostra i punteggi hardware **ufficiali di Windows (WinSAT)**
del PC in uso (WinSAT è ancora presente in Windows 10/11, anche se Microsoft ha tolto
la sua interfaccia),
legge `Get-CimInstance Win32_WinSAT` e indica anche la scheda video *reale*
(modello, integrata/dedicata, memoria video, driver), perché il punteggio 3D di
WinSAT è un test DirectX di base e può risultare ottimistico sulle schede integrate.

## Come si usa

1. Scarica lo ZIP e estrailo (o copia la cartella su chiavetta/USB):
   - 📥 **[Scarica PCScore (ZIP)](https://github.com/Tenoreinformatico79/PCScore/archive/refs/heads/main.zip)**
   - oppure pulsante verde **Code** in alto → **Download ZIP**
   - oppure dalla sezione [Releases](https://github.com/Tenoreinformatico79/PCScore/releases)
2. Doppio clic su **`AvviaPCTools.vbs`** — nessuna installazione, solo Windows 10/11
   (usa PowerShell e WPF integrati).
3. Premi **“Esegui test WinSAT”**.
   Se il PC non ha mai fatto una valutazione, apri Terminale (amministratore) ed
   esegui `winsat formal` (5–15 minuti), poi ripremi il pulsante.

Dettagli: vedi `Come_si_usa.txt` nella cartella.

## Contenuto

| File | Descrizione |
|---|---|
| `PCScore.ps1` | L'applicazione (interfaccia in italiano/inglese) |
| `AvviaPCTools.vbs` | Launcher senza finestra di console |
| `PCScore.ico` | Icona dell'app |
| `Come_si_usa.txt` | Guida rapida in italiano |

## Cosa significa “open source” qui

© 2026 Tenoreinformatico. Il codice è distribuito con licenza **MIT** (`LICENSE`):
puoi usarlo, copiarlo, modificarlo e ridistribuirlo, **a condizione di mantenere
l'avviso di copyright e l'attribuzione a Tenoreinformatico** in ogni copia o parte
sostanziale del software. La proprietà dell'opera resta dell'autore: la licenza
concede diritti d'uso, non cede la proprietà.

## Note tecniche / trasparenza

- Nessun benchmark interno, nessun download, nessun dato inventato: i punteggi
  provengono da WinSAT, calcolati da Windows su quel PC.
- Il launcher usa `-ExecutionPolicy Bypass` solo per avviare lo script locale;
  il pulsante “Esegui come amministratore” usa UAC e salva temporaneamente il
  risultato in `C:\Users\Public\pcscore_winsat_admin.json` (cancellato a fine
  operazione) perché sia leggibile anche da un processo elevato.
- Nessun account, nessun server, nessun dato inviato in rete.

## Stato

v1.0.0 — prima release. Segnalazioni e suggerimenti: apri una Issue in questa repository.
