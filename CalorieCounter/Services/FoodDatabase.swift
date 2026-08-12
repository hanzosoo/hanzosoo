import Foundation

/// The built-in catalogue of common foods, with energy and macros per 100 g
/// (or per 100 ml for drinks). Values are rounded reference figures.
enum FoodDatabase {

    static let all: [FoodItem] = fruitsVegetables
        + grains
        + meatFish
        + dairy
        + fats
        + sweetsSnacks
        + drinks
        + dishes

    /// Case- and diacritic-insensitive search over name and brand.
    static func search(_ query: String, in items: [FoodItem] = all) -> [FoodItem] {
        let needle = query.folded
        guard !needle.isEmpty else { return items }
        return items
            .filter { item in
                item.name.folded.contains(needle)
                    || (item.brand?.folded.contains(needle) ?? false)
            }
            .sorted { lhs, rhs in
                // Prefix matches first, then alphabetically.
                let lhsPrefix = lhs.name.folded.hasPrefix(needle)
                let rhsPrefix = rhs.name.folded.hasPrefix(needle)
                if lhsPrefix != rhsPrefix { return lhsPrefix }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
    }

    static func item(withID id: String) -> FoodItem? {
        all.first { $0.id == id }
    }

    // MARK: - Owoce i warzywa

    private static let fruitsVegetables: [FoodItem] = [
        FoodItem(id: "apple", name: "Jabłko", category: .fruitsVegetables,
                 calories: 52, protein: 0.3, carbs: 14, fat: 0.2,
                 servings: [Serving(name: "sztuka", grams: 180), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "banana", name: "Banan", category: .fruitsVegetables,
                 calories: 89, protein: 1.1, carbs: 23, fat: 0.3,
                 servings: [Serving(name: "sztuka", grams: 120), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "orange", name: "Pomarańcza", category: .fruitsVegetables,
                 calories: 47, protein: 0.9, carbs: 12, fat: 0.1,
                 servings: [Serving(name: "sztuka", grams: 150), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "strawberry", name: "Truskawki", category: .fruitsVegetables,
                 calories: 32, protein: 0.7, carbs: 7.7, fat: 0.3,
                 servings: [Serving(name: "garść", grams: 100), Serving(name: "miska", grams: 250)]),
        FoodItem(id: "blueberry", name: "Borówki", category: .fruitsVegetables,
                 calories: 57, protein: 0.7, carbs: 14, fat: 0.3,
                 servings: [Serving(name: "garść", grams: 80), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "grapes", name: "Winogrona", category: .fruitsVegetables,
                 calories: 69, protein: 0.7, carbs: 18, fat: 0.2,
                 servings: [Serving(name: "garść", grams: 100)]),
        FoodItem(id: "tomato", name: "Pomidor", category: .fruitsVegetables,
                 calories: 18, protein: 0.9, carbs: 3.9, fat: 0.2,
                 servings: [Serving(name: "sztuka", grams: 120), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "cucumber", name: "Ogórek", category: .fruitsVegetables,
                 calories: 15, protein: 0.7, carbs: 3.6, fat: 0.1,
                 servings: [Serving(name: "sztuka", grams: 150), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "carrot", name: "Marchew", category: .fruitsVegetables,
                 calories: 41, protein: 0.9, carbs: 9.6, fat: 0.2,
                 servings: [Serving(name: "sztuka", grams: 80), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "potato", name: "Ziemniaki gotowane", category: .fruitsVegetables,
                 calories: 87, protein: 2, carbs: 20, fat: 0.1,
                 servings: [Serving(name: "porcja", grams: 200), Serving(name: "sztuka", grams: 100)]),
        FoodItem(id: "broccoli", name: "Brokuł gotowany", category: .fruitsVegetables,
                 calories: 35, protein: 2.4, carbs: 7.2, fat: 0.4,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "pepper", name: "Papryka czerwona", category: .fruitsVegetables,
                 calories: 31, protein: 1, carbs: 6, fat: 0.3,
                 servings: [Serving(name: "sztuka", grams: 150), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "onion", name: "Cebula", category: .fruitsVegetables,
                 calories: 40, protein: 1.1, carbs: 9.3, fat: 0.1,
                 servings: [Serving(name: "sztuka", grams: 100)]),
        FoodItem(id: "avocado", name: "Awokado", category: .fruitsVegetables,
                 calories: 160, protein: 2, carbs: 8.5, fat: 15,
                 servings: [Serving(name: "sztuka", grams: 150), Serving(name: "połówka", grams: 75)])
    ]

    // MARK: - Produkty zbożowe

    private static let grains: [FoodItem] = [
        FoodItem(id: "bread-wheat", name: "Chleb pszenny", category: .grains,
                 calories: 265, protein: 9, carbs: 49, fat: 3.2,
                 servings: [Serving(name: "kromka", grams: 35), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "bread-rye", name: "Chleb żytni razowy", category: .grains,
                 calories: 250, protein: 8.5, carbs: 45, fat: 1.7,
                 servings: [Serving(name: "kromka", grams: 40), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "roll", name: "Bułka pszenna", category: .grains,
                 calories: 290, protein: 9.5, carbs: 57, fat: 2.5,
                 servings: [Serving(name: "sztuka", grams: 60)]),
        FoodItem(id: "oats", name: "Płatki owsiane", category: .grains,
                 calories: 379, protein: 13, carbs: 62, fat: 7,
                 servings: [Serving(name: "porcja", grams: 50), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "rice-white", name: "Ryż biały gotowany", category: .grains,
                 calories: 130, protein: 2.7, carbs: 28, fat: 0.3,
                 servings: [Serving(name: "porcja", grams: 150), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "rice-brown", name: "Ryż brązowy gotowany", category: .grains,
                 calories: 123, protein: 2.7, carbs: 26, fat: 1,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "pasta", name: "Makaron gotowany", category: .grains,
                 calories: 158, protein: 5.8, carbs: 31, fat: 0.9,
                 servings: [Serving(name: "porcja", grams: 200), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "buckwheat", name: "Kasza gryczana gotowana", category: .grains,
                 calories: 110, protein: 3.8, carbs: 21, fat: 1.1,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "couscous", name: "Kasza kuskus gotowana", category: .grains,
                 calories: 112, protein: 3.8, carbs: 23, fat: 0.2,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "tortilla", name: "Tortilla pszenna", category: .grains,
                 calories: 310, protein: 8, carbs: 52, fat: 7,
                 servings: [Serving(name: "sztuka", grams: 60)]),
        FoodItem(id: "crispbread", name: "Pieczywo chrupkie", category: .grains,
                 calories: 366, protein: 10, carbs: 70, fat: 2,
                 servings: [Serving(name: "sztuka", grams: 10)])
    ]

    // MARK: - Mięso i ryby

    private static let meatFish: [FoodItem] = [
        FoodItem(id: "chicken-breast", name: "Pierś z kurczaka", category: .meatFish,
                 calories: 165, protein: 31, carbs: 0, fat: 3.6,
                 servings: [Serving(name: "porcja", grams: 150), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "chicken-thigh", name: "Udko z kurczaka", category: .meatFish,
                 calories: 209, protein: 26, carbs: 0, fat: 11,
                 servings: [Serving(name: "sztuka", grams: 120)]),
        FoodItem(id: "turkey", name: "Pierś z indyka", category: .meatFish,
                 calories: 135, protein: 29, carbs: 0, fat: 1.7,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "beef", name: "Wołowina chuda", category: .meatFish,
                 calories: 187, protein: 26, carbs: 0, fat: 9,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "pork-chop", name: "Schab wieprzowy", category: .meatFish,
                 calories: 175, protein: 27, carbs: 0, fat: 7,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "minced-pork", name: "Mielone wieprzowe", category: .meatFish,
                 calories: 263, protein: 17, carbs: 0, fat: 21,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "salmon", name: "Łosoś", category: .meatFish,
                 calories: 208, protein: 20, carbs: 0, fat: 13,
                 servings: [Serving(name: "porcja", grams: 150), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "cod", name: "Dorsz", category: .meatFish,
                 calories: 82, protein: 18, carbs: 0, fat: 0.7,
                 servings: [Serving(name: "porcja", grams: 150)]),
        FoodItem(id: "tuna-can", name: "Tuńczyk w wodzie", category: .meatFish,
                 calories: 116, protein: 26, carbs: 0, fat: 1,
                 servings: [Serving(name: "puszka", grams: 120), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "ham", name: "Szynka drobiowa", category: .meatFish,
                 calories: 110, protein: 18, carbs: 1.5, fat: 3.5,
                 servings: [Serving(name: "plaster", grams: 20), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "sausage", name: "Kiełbasa śląska", category: .meatFish,
                 calories: 300, protein: 15, carbs: 1, fat: 26,
                 servings: [Serving(name: "sztuka", grams: 100)])
    ]

    // MARK: - Nabiał i jaja

    private static let dairy: [FoodItem] = [
        FoodItem(id: "milk-2", name: "Mleko 2%", category: .dairy, unit: .milliliters,
                 calories: 51, protein: 3.4, carbs: 4.8, fat: 2,
                 servings: [Serving(name: "szklanka", grams: 250), Serving(name: "100 ml", grams: 100)]),
        FoodItem(id: "yogurt-natural", name: "Jogurt naturalny", category: .dairy,
                 calories: 60, protein: 4.3, carbs: 6, fat: 1.9,
                 servings: [Serving(name: "kubek", grams: 150), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "skyr", name: "Skyr naturalny", category: .dairy,
                 calories: 63, protein: 11, carbs: 4, fat: 0.2,
                 servings: [Serving(name: "kubek", grams: 150)]),
        FoodItem(id: "cottage-cheese", name: "Twaróg półtłusty", category: .dairy,
                 calories: 133, protein: 18, carbs: 3.5, fat: 5,
                 servings: [Serving(name: "porcja", grams: 100), Serving(name: "kostka", grams: 250)]),
        FoodItem(id: "cheese-gouda", name: "Ser gouda", category: .dairy,
                 calories: 356, protein: 25, carbs: 2.2, fat: 27,
                 servings: [Serving(name: "plaster", grams: 20), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "mozzarella", name: "Mozzarella", category: .dairy,
                 calories: 280, protein: 22, carbs: 2.2, fat: 21,
                 servings: [Serving(name: "kulka", grams: 125)]),
        FoodItem(id: "egg", name: "Jajko kurze", category: .dairy,
                 calories: 143, protein: 13, carbs: 0.7, fat: 9.5,
                 servings: [Serving(name: "sztuka", grams: 55), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "butter", name: "Masło", category: .dairy,
                 calories: 735, protein: 0.7, carbs: 0.7, fat: 82,
                 servings: [Serving(name: "łyżeczka", grams: 5), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "kefir", name: "Kefir 2%", category: .dairy, unit: .milliliters,
                 calories: 51, protein: 3.3, carbs: 4.7, fat: 2,
                 servings: [Serving(name: "szklanka", grams: 250)])
    ]

    // MARK: - Tłuszcze i orzechy

    private static let fats: [FoodItem] = [
        FoodItem(id: "olive-oil", name: "Oliwa z oliwek", category: .fats, unit: .milliliters,
                 calories: 884, protein: 0, carbs: 0, fat: 100,
                 servings: [Serving(name: "łyżka", grams: 10), Serving(name: "łyżeczka", grams: 5)]),
        FoodItem(id: "rapeseed-oil", name: "Olej rzepakowy", category: .fats, unit: .milliliters,
                 calories: 884, protein: 0, carbs: 0, fat: 100,
                 servings: [Serving(name: "łyżka", grams: 10)]),
        FoodItem(id: "walnuts", name: "Orzechy włoskie", category: .fats,
                 calories: 654, protein: 15, carbs: 14, fat: 65,
                 servings: [Serving(name: "garść", grams: 30), Serving(name: "100 g", grams: 100)]),
        FoodItem(id: "almonds", name: "Migdały", category: .fats,
                 calories: 579, protein: 21, carbs: 22, fat: 50,
                 servings: [Serving(name: "garść", grams: 30)]),
        FoodItem(id: "peanut-butter", name: "Masło orzechowe", category: .fats,
                 calories: 588, protein: 25, carbs: 20, fat: 50,
                 servings: [Serving(name: "łyżka", grams: 20)]),
        FoodItem(id: "sunflower-seeds", name: "Pestki słonecznika", category: .fats,
                 calories: 584, protein: 21, carbs: 20, fat: 51,
                 servings: [Serving(name: "łyżka", grams: 15)])
    ]

    // MARK: - Słodycze i przekąski

    private static let sweetsSnacks: [FoodItem] = [
        FoodItem(id: "chocolate-milk", name: "Czekolada mleczna", category: .sweetsSnacks,
                 calories: 535, protein: 7.6, carbs: 59, fat: 30,
                 servings: [Serving(name: "kostka", grams: 10), Serving(name: "tabliczka", grams: 100)]),
        FoodItem(id: "chocolate-dark", name: "Czekolada gorzka 70%", category: .sweetsSnacks,
                 calories: 598, protein: 7.8, carbs: 46, fat: 43,
                 servings: [Serving(name: "kostka", grams: 10)]),
        FoodItem(id: "cookies", name: "Ciastka kruche", category: .sweetsSnacks,
                 calories: 480, protein: 6, carbs: 65, fat: 21,
                 servings: [Serving(name: "sztuka", grams: 15)]),
        FoodItem(id: "chips", name: "Chipsy ziemniaczane", category: .sweetsSnacks,
                 calories: 536, protein: 6.6, carbs: 53, fat: 34,
                 servings: [Serving(name: "paczka", grams: 130), Serving(name: "garść", grams: 30)]),
        FoodItem(id: "ice-cream", name: "Lody śmietankowe", category: .sweetsSnacks,
                 calories: 207, protein: 3.5, carbs: 24, fat: 11,
                 servings: [Serving(name: "gałka", grams: 60)]),
        FoodItem(id: "protein-bar", name: "Baton proteinowy", category: .sweetsSnacks,
                 calories: 350, protein: 30, carbs: 30, fat: 11,
                 servings: [Serving(name: "sztuka", grams: 60)]),
        FoodItem(id: "honey", name: "Miód", category: .sweetsSnacks,
                 calories: 304, protein: 0.3, carbs: 82, fat: 0,
                 servings: [Serving(name: "łyżeczka", grams: 12)])
    ]

    // MARK: - Napoje

    private static let drinks: [FoodItem] = [
        FoodItem(id: "water", name: "Woda", category: .drinks, unit: .milliliters,
                 calories: 0, protein: 0, carbs: 0, fat: 0,
                 servings: [Serving(name: "szklanka", grams: 250), Serving(name: "butelka", grams: 500)]),
        FoodItem(id: "coffee-black", name: "Kawa czarna", category: .drinks, unit: .milliliters,
                 calories: 2, protein: 0.1, carbs: 0, fat: 0,
                 servings: [Serving(name: "filiżanka", grams: 200)]),
        FoodItem(id: "latte", name: "Kawa latte", category: .drinks, unit: .milliliters,
                 calories: 55, protein: 3, carbs: 5, fat: 2.4,
                 servings: [Serving(name: "kubek", grams: 300)]),
        FoodItem(id: "orange-juice", name: "Sok pomarańczowy", category: .drinks, unit: .milliliters,
                 calories: 45, protein: 0.7, carbs: 10, fat: 0.2,
                 servings: [Serving(name: "szklanka", grams: 250)]),
        FoodItem(id: "cola", name: "Cola", category: .drinks, unit: .milliliters,
                 calories: 42, protein: 0, carbs: 10.6, fat: 0,
                 servings: [Serving(name: "puszka", grams: 330), Serving(name: "szklanka", grams: 250)]),
        FoodItem(id: "beer", name: "Piwo jasne", category: .drinks, unit: .milliliters,
                 calories: 43, protein: 0.5, carbs: 3.6, fat: 0,
                 servings: [Serving(name: "butelka", grams: 500)]),
        FoodItem(id: "wine-red", name: "Wino czerwone wytrawne", category: .drinks, unit: .milliliters,
                 calories: 85, protein: 0.1, carbs: 2.6, fat: 0,
                 servings: [Serving(name: "kieliszek", grams: 150)]),
        FoodItem(id: "whey", name: "Odżywka białkowa (proszek)", category: .drinks,
                 calories: 380, protein: 78, carbs: 6, fat: 5,
                 servings: [Serving(name: "miarka", grams: 30)])
    ]

    // MARK: - Dania gotowe

    private static let dishes: [FoodItem] = [
        FoodItem(id: "tomato-soup", name: "Zupa pomidorowa z ryżem", category: .dishes,
                 calories: 65, protein: 2, carbs: 10, fat: 1.8,
                 servings: [Serving(name: "talerz", grams: 350)]),
        FoodItem(id: "chicken-soup", name: "Rosół z makaronem", category: .dishes,
                 calories: 40, protein: 2.5, carbs: 4.5, fat: 1.3,
                 servings: [Serving(name: "talerz", grams: 350)]),
        FoodItem(id: "pierogi-ruskie", name: "Pierogi ruskie", category: .dishes,
                 calories: 200, protein: 6, carbs: 30, fat: 6,
                 servings: [Serving(name: "sztuka", grams: 40), Serving(name: "porcja", grams: 250)]),
        FoodItem(id: "bigos", name: "Bigos", category: .dishes,
                 calories: 120, protein: 7, carbs: 6, fat: 7,
                 servings: [Serving(name: "porcja", grams: 300)]),
        FoodItem(id: "schabowy", name: "Kotlet schabowy panierowany", category: .dishes,
                 calories: 290, protein: 20, carbs: 12, fat: 18,
                 servings: [Serving(name: "sztuka", grams: 150)]),
        FoodItem(id: "spaghetti-bolognese", name: "Spaghetti bolognese", category: .dishes,
                 calories: 150, protein: 8, carbs: 18, fat: 5,
                 servings: [Serving(name: "porcja", grams: 400)]),
        FoodItem(id: "pizza-margherita", name: "Pizza margherita", category: .dishes,
                 calories: 266, protein: 11, carbs: 33, fat: 10,
                 servings: [Serving(name: "kawałek", grams: 100), Serving(name: "cała (30 cm)", grams: 400)]),
        FoodItem(id: "burger", name: "Burger wołowy", category: .dishes,
                 calories: 250, protein: 13, carbs: 20, fat: 13,
                 servings: [Serving(name: "sztuka", grams: 220)]),
        FoodItem(id: "fries", name: "Frytki", category: .dishes,
                 calories: 312, protein: 3.4, carbs: 41, fat: 15,
                 servings: [Serving(name: "porcja mała", grams: 100), Serving(name: "porcja duża", grams: 180)]),
        FoodItem(id: "kebab", name: "Kebab w bułce", category: .dishes,
                 calories: 215, protein: 12, carbs: 18, fat: 11,
                 servings: [Serving(name: "sztuka", grams: 350)]),
        FoodItem(id: "sushi-set", name: "Sushi (zestaw)", category: .dishes,
                 calories: 145, protein: 6, carbs: 25, fat: 2,
                 servings: [Serving(name: "kawałek", grams: 30), Serving(name: "zestaw 8 szt.", grams: 240)]),
        FoodItem(id: "salad-chicken", name: "Sałatka z kurczakiem", category: .dishes,
                 calories: 110, protein: 9, carbs: 5, fat: 6,
                 servings: [Serving(name: "porcja", grams: 300)]),
        FoodItem(id: "naked-omelette", name: "Omlet z 3 jaj", category: .dishes,
                 calories: 154, protein: 11, carbs: 1, fat: 12,
                 servings: [Serving(name: "porcja", grams: 180)])
    ]
}

extension String {
    /// Lowercased and stripped of diacritics, so "zurek" matches "żurek".
    var folded: String {
        folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
