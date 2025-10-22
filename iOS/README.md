# Health AI Assistant - App iOS

Un'app iOS che si integra con l'app Salute di Apple per fornire suggerimenti personalizzati su alimentazione, attività fisica e stile di vita utilizzando l'intelligenza artificiale agentic di Claude.

## Caratteristiche Principali

### Integrazione con HealthKit
L'app accede ai seguenti dati dall'app Salute di iOS:
- **Attività Fisica**: Passi, calorie bruciate, VO2 Max
- **Parametri Vitali**: Frequenza cardiaca, pressione sanguigna, glicemia
- **Sonno**: Ore di sonno e qualità
- **Nutrizione**: Calorie consumate, peso corporeo

### Sistema AI Agentic
Utilizza Claude 3.5 Sonnet di Anthropic per:
- Analizzare i dati di salute raccolti
- Generare suggerimenti personalizzati
- Fornire consigli su alimentazione, attività fisica e stile di vita
- Identificare potenziali aree di miglioramento per prevenire malattie

### Interfaccia Utente Intuitiva
- **Dashboard**: Visualizzazione chiara di tutte le metriche di salute
- **Suggerimenti AI**: Lista categorizzata di raccomandazioni personalizzate
- **Filtri**: Possibilità di filtrare i suggerimenti per categoria
- **Priorità**: I suggerimenti sono classificati per importanza (Alta, Media, Bassa)

## Struttura del Progetto

```
iOS/HealthAIAssistant/
├── HealthAIAssistant/
│   ├── HealthAIAssistantApp.swift      # Entry point dell'app
│   ├── Models/
│   │   └── HealthData.swift            # Modelli di dati per metriche e suggerimenti
│   ├── Managers/
│   │   ├── HealthKitManager.swift      # Gestione dell'integrazione con HealthKit
│   │   └── AIAgent.swift               # Sistema di AI agentic con Claude
│   ├── Views/
│   │   ├── ContentView.swift           # View principale con TabView
│   │   ├── HealthDashboardView.swift   # Dashboard con metriche di salute
│   │   ├── SuggestionsView.swift       # Visualizzazione suggerimenti AI
│   │   ├── SettingsView.swift          # Impostazioni app
│   │   └── Components/
│   │       └── HealthMetricCard.swift  # Componente riutilizzabile per metriche
│   ├── Info.plist                      # Configurazioni e permessi
│   └── Assets.xcassets/                # Risorse grafiche
├── HealthAIAssistant.entitlements      # Capabilities (HealthKit)
└── README.md                           # Questa documentazione
```

## Requisiti

### Ambiente di Sviluppo
- **Xcode**: 15.0 o superiore
- **iOS**: 16.0 o superiore
- **Swift**: 5.9 o superiore
- **Dispositivo**: iPhone o iPad con HealthKit

### API
- **Anthropic API Key**: Necessaria per utilizzare Claude AI
  - Ottieni una chiave da: https://console.anthropic.com/

## Installazione e Setup

### 1. Aprire il Progetto in Xcode
```bash
cd iOS/HealthAIAssistant
open HealthAIAssistant.xcodeproj
```

### 2. Configurare l'API Key di Anthropic
Nel file `Managers/AIAgent.swift`, sostituisci:
```swift
private let apiKey = "YOUR_ANTHROPIC_API_KEY"
```
con la tua chiave API reale.

**⚠️ IMPORTANTE**: In produzione, NON includere mai l'API key nel codice sorgente. Implementa invece:
- Un backend server che gestisce le chiamate API
- Variabili d'ambiente o configurazioni sicure
- Key management services (come AWS Secrets Manager o Azure Key Vault)

### 3. Configurare il Team e il Bundle Identifier
In Xcode:
1. Seleziona il progetto nella barra laterale
2. Vai su "Signing & Capabilities"
3. Seleziona il tuo Team
4. Modifica il Bundle Identifier se necessario

### 4. Verificare le Capabilities
Assicurati che la capability "HealthKit" sia abilitata:
1. Vai su "Signing & Capabilities"
2. Verifica che "HealthKit" sia presente
3. Se non presente, clicca su "+ Capability" e aggiungi "HealthKit"

### 5. Build e Run
1. Seleziona un dispositivo iOS reale (HealthKit non funziona su simulatore)
2. Premi ⌘+R per compilare ed eseguire l'app

## Utilizzo

### Primo Avvio
1. Al primo avvio, l'app richiederà l'autorizzazione per accedere a HealthKit
2. Seleziona i dati che desideri condividere con l'app
3. Conferma le autorizzazioni

### Dashboard Salute
- Visualizza le tue metriche di salute in tempo reale
- Aggiorna i dati trascinando verso il basso (pull-to-refresh)
- Premi "Analizza con AI" per ottenere suggerimenti personalizzati

### Suggerimenti AI
- Visualizza i suggerimenti generati dall'AI
- Filtra per categoria: Alimentazione, Attività Fisica, Stile di Vita, Salute
- I suggerimenti sono ordinati per priorità

### Impostazioni
- Verifica lo stato dell'autorizzazione HealthKit
- Aggiorna manualmente i dati
- Consulta informazioni su privacy e sicurezza

## Architettura

### HealthKitManager
Responsabile di:
- Richiedere autorizzazioni HealthKit
- Leggere dati dall'app Salute
- Aggregare e processare le metriche
- Pubblicare aggiornamenti tramite `@Published` properties

### AIAgent
Responsabile di:
- Generare riassunti dei dati di salute
- Chiamare l'API di Claude
- Parsare le risposte AI
- Gestire errori e stati di caricamento

### SwiftUI Views
Utilizzano:
- `@EnvironmentObject` per accedere ai manager condivisi
- `@StateObject` per gestire lo stato locale
- Componenti riutilizzabili per UI consistente

## Categorie di Suggerimenti

### Alimentazione
Consigli su:
- Bilancio calorico
- Nutrienti essenziali
- Timing dei pasti
- Idratazione

### Attività Fisica
Suggerimenti su:
- Livello di attività giornaliera
- Esercizio cardiovascolare
- Allenamento di forza
- Recupero e riposo

### Stile di Vita
Raccomandazioni su:
- Qualità del sonno
- Gestione dello stress
- Routine giornaliere
- Work-life balance

### Salute
Indicazioni su:
- Parametri vitali
- Prevenzione malattie
- Check-up consigliati
- Monitoraggio lungo termine

## Privacy e Sicurezza

### Dati Locali
- Tutti i dati HealthKit rimangono sul dispositivo
- L'app non memorizza dati di salute localmente
- Nessun database o cache permanente

### Trasmissione Dati
- I dati vengono inviati solo all'API Claude per l'analisi
- Connessione HTTPS sicura
- Anthropic non memorizza i dati inviati (secondo la loro privacy policy)

### Controllo Utente
- L'utente controlla completamente quali dati condividere
- Autorizzazioni HealthKit modificabili in qualsiasi momento
- Analisi AI eseguita solo su richiesta esplicita

### Limitazioni
- **L'app NON fornisce diagnosi mediche**
- I suggerimenti sono di natura generale
- NON sostituisce il parere di un medico professionista
- Consultare sempre un medico per questioni di salute

## Miglioramenti Futuri

### Backend Server
Implementare un backend per:
- Gestire API keys in modo sicuro
- Mantenere storico dei suggerimenti
- Analisi trends a lungo termine
- Notifiche push per reminder

### Machine Learning Locale
- Implementare Core ML per analisi on-device
- Ridurre dipendenza da API esterne
- Migliorare privacy dei dati

### Funzionalità Aggiuntive
- Grafici e visualizzazioni trends
- Obiettivi personalizzati
- Integrazione con Apple Watch
- Esportazione dati e report

### Localizzazione
- Supporto multilingua
- Unità di misura locali
- Formati data/ora regionali

## Troubleshooting

### L'app non richiede autorizzazioni HealthKit
- Verifica che HealthKit capability sia abilitata
- Controlla che Info.plist contenga le chiavi NSHealthShareUsageDescription
- Assicurati di testare su dispositivo fisico, non simulatore

### Errori API Claude
- Verifica che l'API key sia corretta
- Controlla di avere crediti disponibili nel tuo account Anthropic
- Verifica la connessione internet

### Dati non visualizzati
- Assicurati di aver concesso le autorizzazioni HealthKit
- Verifica che l'app Salute contenga dati per le metriche richieste
- Prova a premere "Aggiorna Dati" nelle Impostazioni

## Licenza

Questo progetto è fornito come esempio educativo. Consulta le licenze dei servizi utilizzati:
- Apple HealthKit: https://developer.apple.com/health-fitness/
- Anthropic Claude API: https://www.anthropic.com/legal

## Disclaimer

⚠️ **IMPORTANTE**: Questa app è fornita a scopo educativo e dimostrativo.

- NON è un dispositivo medico
- NON fornisce diagnosi o trattamenti medici
- NON sostituisce il parere di professionisti sanitari
- I suggerimenti AI sono di natura generale e potrebbero non essere appropriati per tutti

Consultare sempre un medico qualificato per questioni di salute.

## Supporto

Per domande o problemi:
- Consulta la documentazione Apple HealthKit: https://developer.apple.com/documentation/healthkit
- Consulta la documentazione Anthropic Claude: https://docs.anthropic.com/

## Autore

Creato da Claude (Anthropic AI Assistant)

---

**Ultima revisione**: Ottobre 2024
