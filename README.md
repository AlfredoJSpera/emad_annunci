# Bacheca Lavoro

MVP per pubblicare offerte di lavoro e ricevere candidature con curriculum PDF. Le aziende usano l’area riservata; i candidati consultano gli annunci e si candidano senza registrarsi.

## Struttura

- `backend/` — API Python FastAPI, autenticazione aziendale e database SQLite.
- `flutter_app/` — app Flutter per Android.
- `docs/superpowers/` — design e piano di implementazione.

## Prerequisiti per lo sviluppo

- Python 3.11 o successivo.
- Flutter SDK e Dart, verificabili con `flutter doctor -v`.
- Android Studio con Android SDK, Android SDK Platform-Tools e Android SDK Build-Tools installati.
- Uno smartphone Android con Opzioni sviluppatore e Debug USB attivati.
- Telefono e computer di sviluppo connessi alla stessa rete Wi-Fi. La rete non deve isolare i dispositivi tra loro.

In Android Studio apri **Tools → SDK Manager** e installa gli strumenti Android richiesti se Flutter segnala componenti mancanti. Accetta le licenze con `flutter doctor --android-licenses`.

## Avviare il backend

Apri un terminale nella cartella del repository ed esegui:

```bash
cd backend
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Su Windows, crea e attiva l’ambiente con:

```powershell
cd backend
py -m venv .venv
.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

Facoltativamente, crea `backend/.env` a partire dal modello:

```bash
cp .env.example .env
```

In PowerShell usa `Copy-Item .env.example .env`. Puoi modificare `JWT_SECRET_KEY`, `DATABASE_PATH`, `ACCESS_TOKEN_MINUTES`, `MAX_CV_SIZE_MB` e `CORS_ORIGINS` nel file. Per lo sviluppo locale puoi anche usare il segreto predefinito. Se imposti un segreto dalla shell, fallo prima di avviare il server:

```bash
export JWT_SECRET_KEY="inserisci-una-stringa-lunga-e-casuale"
```

In PowerShell:

```powershell
$env:JWT_SECRET_KEY = "inserisci-una-stringa-lunga-e-casuale"
```

Avvia il backend dalla cartella `backend/`:

```bash
uvicorn app.main:app --reload --reload-dir app --host 0.0.0.0 --port 8000
```

`--reload` riavvia il server quando modifichi il codice Python in `app/`. `--host 0.0.0.0` permette al telefono di raggiungere il computer tramite la rete locale. La prima esecuzione crea automaticamente `backend/data/jobs.sqlite3`; annunci, account, candidature e PDF restano in quel file anche dopo il riavvio.

Sul computer puoi controllare il servizio da <http://127.0.0.1:8000/health> e usare la documentazione interattiva delle API su <http://127.0.0.1:8000/docs>.

### Trovare l’indirizzo del computer

Il telefono deve usare l’indirizzo IPv4 locale del computer, non `localhost` o `127.0.0.1`.

- Linux: `hostname -I` oppure `ip -4 addr`.
- macOS: `ipconfig getifaddr en0` (per la Wi-Fi).
- Windows: `ipconfig`, poi cerca l’indirizzo IPv4 della scheda Wi-Fi.

Per esempio, se il computer ha indirizzo `192.168.1.42`, l’indirizzo dell’API per il telefono è `http://192.168.1.42:8000`. Se il firewall del computer blocca la connessione, consenti TCP sulla porta `8000` per la rete locale fidata e lascia il backend in esecuzione.

## Avviare Flutter su uno smartphone Android

1. Collega il telefono via USB, sbloccalo e accetta la richiesta di autorizzazione al Debug USB. In alternativa, configura **Wireless debugging** dalle Opzioni sviluppatore e abbina il dispositivo da Android Studio.
2. Apri un terminale nella cartella del client e installa le dipendenze Dart:

   ```bash
   cd flutter_app
   flutter pub get
   flutter devices
   ```

   Se il dispositivo non compare, in Android Studio apri **Device Manager** o **Pair Devices Using Wi-Fi** e controlla l’autorizzazione sul telefono. Su Linux, verifica che i Platform-Tools di Android Studio siano nel `PATH` e usa il loro `adb` (`$ANDROID_SDK_ROOT/platform-tools/adb devices`) per evitare di selezionare un’altra installazione di ADB.

3. Dalla directory `flutter_app/`, esegui l’app passando l’IP del computer:

   ```bash
   flutter run --dart-define=API_BASE_URL=http://192.168.1.42:8000
   ```

   Sostituisci `192.168.1.42` con l’indirizzo locale trovato nel passaggio precedente. Puoi omettere `--dart-define` solo se usi un emulatore Android: il valore predefinito `http://10.0.2.2:8000` raggiunge il computer host dall’emulatore.

### Usare Android Studio

1. Seleziona **File → Open** e apri la cartella `flutter_app/` (quella che contiene `pubspec.yaml`). Attendi il completamento della sincronizzazione Flutter.
2. Attiva il Debug USB sul telefono, collegalo e selezionalo nel menu dei dispositivi vicino al pulsante **Run**.
3. Apri **Run → Edit Configurations…** e aggiungi agli argomenti di esecuzione:

   ```text
   --dart-define=API_BASE_URL=http://192.168.1.42:8000
   ```

4. Avvia il backend come indicato sopra, poi premi **Run** in Android Studio. Per gli aggiornamenti successivi puoi usare Hot Reload.

### Connessione e HTTP in sviluppo

La configurazione Android consente HTTP in chiaro **solo nelle build debug**, per raggiungere il backend locale. È una scelta per lo sviluppo su rete fidata: non usare il segreto predefinito per esporre il server su Internet. Le build release non abilitano HTTP in chiaro; usa HTTPS e una configurazione di produzione prima di distribuire il servizio.

Se il telefono non si connette, verifica nell’ordine che:

1. il backend risponda su `http://127.0.0.1:8000/health` dal computer;
2. Uvicorn sia stato avviato con `--host 0.0.0.0`;
3. il telefono usi l’IP LAN corretto del computer e la porta `8000`;
4. telefono e computer siano sulla stessa rete e il firewall consenta il traffico locale;
5. l’URL `API_BASE_URL` sia stato passato sia al terminale sia alla configurazione Run di Android Studio.

## Flussi disponibili

- **Candidato:** bacheca pubblica → dettaglio annuncio → dati personali e PDF → conferma invio.
- **Azienda:** crea account → accesso → pubblica annuncio → consulta candidature → apre il PDF → esce.

I curriculum devono essere PDF e non superare 10 MB.
