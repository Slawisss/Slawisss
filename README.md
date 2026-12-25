# Poznámky

iOS aplikace (SwiftUI + SwiftData) inspirovaná Notion – poznámky s bloky, připomínky a denní kalendář v jedné appce.

## Funkce

- **Dnes** – přehled dnešních událostí, připomínek a připnutých poznámek na jednom místě.
- **Poznámky** – stránky organizované do složek, blokový editor (nadpis, text, odrážka, úkol/checklist, oddělovač), emoji ikony, připínání, fulltextové hledání.
- **Připomínky** – termín + čas, priorita, opakování (denně/týdně/měsíčně/ročně), řazení do sekcí Po termínu / Dnes / Nadcházející / Bez data / Dokončeno. V termínu přijde místní notifikace, u připomínek bez času v 9:00.
- **Kalendář** – měsíční přehled s barevně odlišenými událostmi a připomínkami, detail dne, vytváření událostí.

## Požadavky

- Xcode 15.2+
- iOS 17.0+ (kvůli SwiftData a `@Observable`/`@Bindable`)
- Žádné externí závislosti (SPM balíčky) – celé to běží na SwiftUI + SwiftData z Apple SDK.

## Spuštění

1. Otevři `Poznamky.xcodeproj` v Xcode.
2. Vyber simulátor (např. iPhone 15) nebo své zařízení.
3. `Cmd+R` pro spuštění.

Data se ukládají lokálně přes SwiftData (SQLite pod kapotou), žádný účet ani síť není potřeba.

## Testy

`Cmd+U` v Xcode spustí target `PoznamkyTests` (výpočet dalšího termínu a plnění opakovaných připomínek).

## Struktura projektu

```
Poznamky/
├── PoznamkyApp.swift          # vstupní bod, ModelContainer
├── Models/                    # Note, Folder, Reminder, CalendarEvent (SwiftData @Model)
├── Notifications/             # plánování místních notifikací k připomínkám
├── Views/
│   ├── RootTabView.swift      # hlavní TabView
│   ├── Today/                 # dashboard "Dnes"
│   ├── Notes/                 # seznam poznámek + blokový editor
│   ├── Reminders/             # seznam a editor připomínek
│   ├── Calendar/              # měsíční kalendář, detail dne, editor událostí
│   └── Components/            # sdílené UI prvky (výběr ikony, priorita, barvy)
└── Extensions/                 # Date/Color helpery
PoznamkyTests/                 # unit testy
```

Poznámka: tento projekt byl vytvořen a spravován v prostředí bez macOS/Xcode, takže nebyl ověřen skutečným buildem v Xcode – zdrojové soubory a `project.pbxproj` byly připraveny ručně podle standardní struktury Xcode 15 SwiftUI App šablony. Po otevření v Xcode doporučuji projekt jednou zkompilovat (Cmd+B) pro kontrolu.
