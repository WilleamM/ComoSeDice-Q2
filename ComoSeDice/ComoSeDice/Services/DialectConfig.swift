import Foundation

// holds all the info about each dialect so the prompt actually knows what its talking about
struct DialectConfig {

    let name: String
    let profile: String

    // each dialect gets a real description so gpt gives us way more authentic results
    static let all: [String: DialectConfig] = [

        "Mexico": DialectConfig(
            name: "Mexico",
            profile: """
            Mexican Spanish is expressive and very casual among friends. Common slang includes \
            "güey" or "wey" (dude), "chido" (cool), "órale" (okay/let's go), "¿qué onda?" (what's up), \
            "neta" (truth/for real), "chafa" (bad quality), and "feria" (money). \
            Speakers often use "¿mande?" instead of "¿qué?" when they didn't hear something. \
            Tone is warm and expressive. Slang varies a lot between Mexico City and northern Mexico.
            """
        ),

        "Argentina": DialectConfig(
            name: "Argentina",
            profile: """
            Argentine Spanish uses "vos" instead of "tú" with different verb conjugations (e.g. "vos tenés" not "tú tienes"). \
            Heavy Italian influence on rhythm and intonation. Common slang includes \
            "che" (hey/buddy), "boludo" (idiot, but used affectionately between friends), \
            "re-" as a prefix for emphasis (e.g. "re-bueno" means really good), \
            "copado" (cool), "posta" (for real/truth), and "laburo" (work). \
            People from Buenos Aires are called "porteños" and have a very distinct accent.
            """
        ),

        "Spain": DialectConfig(
            name: "Spain",
            profile: """
            Spanish from Spain uses "vosotros" for the plural you (unlike Latin America which uses "ustedes"). \
            The letters c and z are pronounced with a "th" sound. Common slang includes \
            "tío/tía" (dude/girl), "guay" (cool), "mola" (that's cool), "tronco" (buddy), \
            "flipar" (to be amazed), "currar" (to work), and "mogollón" (a lot). \
            Spaniards tend to speak more directly and use profanity more casually than Latin Americans.
            """
        ),

        "Colombia": DialectConfig(
            name: "Colombia",
            profile: """
            Colombian Spanish is often considered the clearest and most neutral in Latin America. \
            Colombians are generally more formal and polite in tone. Common slang includes \
            "parce" or "parcero" (buddy/friend), "bacano" (cool/awesome), "¿qué más?" (what's up), \
            "chimba" (awesome, used in Medellín), "toche" (dumb/silly), and "llave" (close friend). \
            Bogotá Spanish is considered very standard while Medellín (paisa) has a very distinct sing-song accent.
            """
        ),

        "General": DialectConfig(
            name: "General",
            profile: """
            General Latin American Spanish avoids heavy regionalism and is widely understood across all Spanish-speaking countries. \
            Uses "tú" and "ustedes". Slang is neutral and common across multiple countries such as \
            "chevere" (cool), "buena onda" (good vibes), "bacán" (cool), and "¿cómo vas?" (how's it going). \
            Good for learners who want to be understood everywhere without sounding too regional.
            """
        )
    ]

    // just returns the profile string for a given dialect name
    static func profile(for dialect: String) -> String {
        return all[dialect]?.profile ?? "Translate into standard neutral Spanish."
    }
}
