# Bacheca annunci di lavoro — Design

## Intento

Realizzare un MVP locale, persistente e completo per una bacheca di offerte di lavoro. Le aziende si registrano, accedono, pubblicano annunci e consultano le candidature ricevute; i candidati navigano gli annunci pubblici e inviano una candidatura con curriculum senza creare un account.

## Obiettivi

- Completare gli scenari S1, S2 e S3 descritti in `requisiti.md`.
- Fornire un backend Python con FastAPI e Pydantic, e un client mobile Flutter.
- Conservare account, annunci, candidature e PDF in SQLite, così i dati sopravvivono al riavvio.
- Usare i widget Flutter del materiale `flutter.txt` nei layout, nei form, nella navigazione e negli stati di caricamento.
- Documentare nel README i comandi di avvio in sviluppo del backend e dell'app su smartphone Android con Android Studio.

## Fuori ambito

- Registrazione o login dei candidati.
- Servizi gestiti esterni, notifiche, chat, ricerca avanzata, pagamenti o moderazione.
- Pubblicazione in store o hosting remoto: il server viene eseguito su un computer locale.

## Vincoli e decisioni di prodotto

- API HTTP JSON; curriculum inviato come multipart upload e restituito come PDF scaricabile.
- Aziende identificate da email univoca; password memorizzate solo come hash.
- Token bearer JWT per proteggere le operazioni aziendali; logout sul client elimina il token locale.
- Limite iniziale PDF: 10 MB; accettare solo file PDF, verificando estensione, MIME e intestazione `%PDF-`.
- Il file PDF è memorizzato come BLOB SQLite insieme al nome originale e al tipo MIME.
- Annuncio: titolo e descrizione obbligatori, proprietario azienda e data di creazione.
- Candidatura: nome, cognome, email e curriculum obbligatori, associati a un annuncio.
- L’accesso alle candidature e ai PDF è limitato all’azienda proprietaria dell’annuncio.
- URL base dell’API configurabile nel client, per supportare emulatore e telefono sulla rete locale.
- La guida README spiega l'avvio del server raggiungibile sulla LAN (`0.0.0.0`), il recupero dell'indirizzo IP del computer e la configurazione del telefono Android e di Android Studio.

## Approcci considerati

1. **MVP semplice (scelta proposta):** un servizio FastAPI con moduli piccoli per autenticazione, annunci e candidature; schema SQLite essenziale; Flutter con schermate e client HTTP separati. Riduce il tempo iniziale e rende facile l’avvio locale mantenendo confini chiari.
2. **Servizi separati e livelli estesi:** suddivisione in più processi e maggiore infrastruttura. Offre isolamento, ma complica l’esecuzione e la persistenza per un MVP locale.
3. **Backend gestito esternamente:** ridurrebbe codice server, ma contraddice il requisito di realizzare backend e persistenza da zero senza Firebase/Supabase.

La proposta è l’approccio 1, coerente con la scala e con i vincoli espliciti. Autenticazione JWT e limite di 10 MB sono scelte implementative iniziali, non valori imposti dai documenti.

## Architettura

### Backend

- FastAPI espone endpoint pubblici per registrazione aziendale, login, elenco e dettaglio annunci e invio candidatura.
- Endpoint protetti consentono all’azienda autenticata di creare annunci, elencare i propri annunci, leggere le candidature di un proprio annuncio e scaricare un curriculum relativo.
- Pydantic valida i payload JSON; upload e download usano multipart e streaming/risposta binaria.
- SQLite viene inizializzato all’avvio con tabelle `companies`, `jobs` e `applications`, chiavi esterne e vincoli d’integrità. Le operazioni DB sono racchiuse in un livello repository semplice.
- Password hashate con algoritmo adatto a password; JWT con scadenza configurabile e segreto da variabile d’ambiente.
- CORS configurabile per lo sviluppo Flutter locale. Credenziali e segreti non sono salvati nel repository.

### Flutter

- `MaterialApp` imposta tema e routing; `Scaffold`, `AppBar` e `NavigationBar` organizzano le aree pubblica e aziendale.
- La bacheca usa `FutureBuilder`, `ListView` e `Card`; il dettaglio mostra descrizione e avvia il form candidatura.
- Form aziendali e candidatura usano widget di testo e input, `Column`/`Row`, `Padding`, callback e pulsanti. `StatefulWidget`/`setState` gestiscono stati locali e feedback.
- L’area aziendale consente registrazione/login, pubblicazione annuncio, selezione dei propri annunci, consultazione candidati e apertura del PDF.
- `LayoutBuilder` e `Expanded` aiutano l’adattamento a larghezze diverse; i caricamenti, gli errori e le liste vuote hanno stati visibili.
- Un client API centralizza URL, JSON, multipart upload, download, token e gestione degli errori. Il selettore file sceglie un PDF e l’apertura usa il supporto della piattaforma.
- L'uso di HTTP in chiaro è limitato alla modalità di sviluppo sulla rete locale e viene descritto come tale nel README.

## Flussi e accessi

1. **S1:** registrazione → login → area aziendale → crea annuncio → annuncio visibile nella bacheca pubblica.
2. **S2:** elenco pubblico → dettaglio → selezione PDF e dati personali → invio → conferma; nessuna autenticazione richiesta.
3. **S3:** area autenticata → annunci dell’azienda → candidature → dati candidato → download/apertura PDF → logout e ritorno alla bacheca pubblica. Ogni richiesta protetta verifica identità e proprietà della risorsa.

## Criteri di accettazione

- I tre scenari sono percorribili end-to-end su server locale e app Flutter.
- Dopo riavvio del server, account, annunci, candidature e PDF persistono.
- Un’azienda non può leggere candidature o curriculum appartenenti a un’altra azienda.
- Il server rifiuta credenziali non valide, campi obbligatori mancanti, PDF non validi e file sopra il limite.
- Senza token, le API aziendali rispondono con errore di autenticazione; dopo logout il client mostra l’area pubblica.

## Lasciato all’implementazione

- Versioni puntuali delle dipendenze compatibili con l’ambiente installato.
- Dettagli visivi del tema, mantenendo i widget e le schermate previsti.
- Indirizzo predefinito dell’API per l’ambiente di sviluppo e istruzioni per configurarlo.

## Istruzioni per lo sviluppo

Il README alla radice documenta requisiti e comandi per creare l'ambiente Python e avviare FastAPI in modalità reload; avviare Flutter da Android Studio o CLI su un telefono Android; configurare l'URL del server dal telefono sulla stessa rete locale; e risolvere i problemi più comuni di connessione.
