import Foundation

public enum ModelSummaryLanguage {
    public static var current: String {
        String((Bundle.main.preferredLocalizations.first ?? Locale.current.language.languageCode?.identifier ?? "en").prefix(2))
    }
}
