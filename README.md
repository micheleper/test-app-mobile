# test-app-mobile
Sorgenti per app Android e iOS

## Health AI Assistant - iOS App

Un'app iOS intelligente che si integra con l'app Salute di Apple per fornire suggerimenti personalizzati utilizzando l'intelligenza artificiale agentic di Claude.

### Caratteristiche Principali

- **Integrazione HealthKit**: Accesso completo ai dati dell'app Salute di iOS
- **AI Agentic**: Analisi intelligente tramite Claude 3.5 Sonnet
- **Suggerimenti Personalizzati**: Raccomandazioni su alimentazione, attività fisica e stile di vita
- **Interfaccia Intuitiva**: Design moderno con SwiftUI
- **Privacy First**: Dati gestiti in modo sicuro sul dispositivo

### Struttura del Progetto

```
iOS/HealthAIAssistant/
├── HealthAIAssistant/        # Codice sorgente principale
│   ├── Models/               # Modelli di dati
│   ├── Managers/             # HealthKit e AI Agent
│   └── Views/                # Interfacce SwiftUI
├── Assets.xcassets/          # Risorse grafiche
└── README.md                 # Documentazione dettagliata
```

### Quick Start

1. Apri il progetto in Xcode 15+
2. Configura la tua API key di Anthropic in `AIAgent.swift`
3. Abilita HealthKit capabilities
4. Build e Run su dispositivo iOS reale

Per istruzioni complete, consulta [iOS/README.md](iOS/README.md)

### Tecnologie

- **Swift 5.9+**
- **SwiftUI** - UI framework
- **HealthKit** - Integrazione dati salute
- **Claude API** - Intelligenza artificiale agentic
- **iOS 16.0+** - Target minimale

### Requisiti

- Xcode 15.0 o superiore
- Dispositivo iOS con HealthKit
- API key Anthropic (per funzionalità AI)

### Disclaimer

Questa app è fornita a scopo educativo. NON fornisce diagnosi mediche e NON sostituisce il parere di professionisti sanitari.
