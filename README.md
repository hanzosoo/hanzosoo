# Kalorie — licznik kalorii na iOS

Natywna aplikacja iOS (SwiftUI + SwiftData) do liczenia kalorii i makroskładników.
Wszystko działa offline, dane trzymane są lokalnie na urządzeniu.

## Funkcje

- **Dzień** — pierścień postępu (kcal zjedzone / cel / ile zostało), paski białka,
  węglowodanów i tłuszczu, posiłki podzielone na śniadanie, obiad, kolację i przekąski.
  Można przeglądać i uzupełniać także wcześniejsze dni.
- **Dodawanie produktów** — wyszukiwarka odporna na polskie znaki (`zurek` znajdzie
  „żurek”), przeglądanie po kategoriach, lista ostatnio jedzonych produktów,
  gotowe porcje („kromka”, „szklanka”, „garść”) i dowolna waga w gramach/ml.
- **Wbudowana baza** ok. 70 popularnych produktów i dań (wartości na 100 g / 100 ml).
- **Własne produkty** — dodawanie i edycja, z ostrzeżeniem gdy kalorie nie zgadzają
  się z makroskładnikami.
- **Szybkie dodanie** samych kalorii, gdy nie znasz dokładnego składu.
- **Historia** — wykresy kalorii i makro za 7 lub 30 dni (Swift Charts), średnia
  dzienna, seria kolejnych dni z wpisami, wykres wagi, lista dni ze szczegółami.
- **Profil** — cel wyliczany automatycznie (Mifflin–St Jeor → BMR → zapotrzebowanie
  → korekta pod redukcję/utrzymanie/masę) albo ustawiony ręcznie, zapis wagi,
  zarządzanie własnymi produktami, czyszczenie historii.
- **Onboarding** — czterokrokowe ustawienie celu przy pierwszym uruchomieniu.

## Jak policzony jest cel

1. **BMR** (Mifflin–St Jeor): `10 × kg + 6,25 × cm − 5 × wiek + 5` (mężczyźni)
   lub `− 161` (kobiety).
2. **Zapotrzebowanie** = BMR × współczynnik aktywności (1,2 – 1,9).
3. **Cel kaloryczny** = zapotrzebowanie × 0,80 (redukcja) / 1,0 (utrzymanie) /
   1,12 (masa), z dolnym limitem 1500 kcal (M) i 1200 kcal (K).
4. **Makro**: białko 1,6–2,0 g/kg masy ciała, tłuszcz 27–30% kalorii, reszta energii
   przypada na węglowodany.

Kod tych wyliczeń jest w `CalorieCounter/Services/NutritionCalculator.swift`.

## Uruchomienie

Wymagania: **Xcode 16** lub nowszy, iOS **17.0+**.

```bash
open CalorieCounter.xcodeproj
```

Wybierz symulator iPhone'a i uruchom (⌘R). Aplikacja nie ma zależności zewnętrznych.

Projekt korzysta z synchronizowanych grup plików Xcode 16 — nowe pliki w katalogu
`CalorieCounter/` trafiają do targetu automatycznie. Na starszym Xcode wygeneruj
projekt z dołączonego `project.yml`:

```bash
brew install xcodegen && xcodegen generate
```

## Struktura

```
CalorieCounter/
├── CalorieCounterApp.swift     # punkt wejścia, kontener SwiftData
├── Models/                     # FoodEntry, CustomFood, UserProfile, WeightEntry, FoodItem, Nutrients
├── Services/                   # NutritionCalculator, FoodDatabase, DaySummary, EntryStore
├── Support/                    # Format, Theme, PreviewData
└── Views/
    ├── Today/                  # ekran dnia, pierścień, sekcje posiłków, edycja wpisu
    ├── AddFood/                # wyszukiwarka, wybór porcji, edytor własnych produktów
    ├── History/                # wykresy i szczegóły dnia
    └── Profile/                # onboarding i ustawienia
```

## Uwagi

- Wartości odżywcze w bazie to zaokrąglone dane referencyjne — do celów orientacyjnych,
  nie medycznych.
- Wpis zapamiętuje wartości na 100 g z chwili dodania, więc późniejsza edycja własnego
  produktu nie zmienia historii.
