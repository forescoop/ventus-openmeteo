import Foundation
import Ventus

public enum ModelSummaryLanguage {
    public static var current: String {
        String((AppLanguageStore.currentLocale.language.languageCode?.identifier ?? "en").prefix(2))
    }
}
