import Foundation
import SwiftUI

@MainActor
final class TranslationServiceProvider: ObservableObject {
    static let shared = TranslationServiceProvider()

    @Published private(set) var currentService: TranslationService = MockTranslationService()
    private let settingsStore = AISettingsStore.shared

    init() {
        reload()
    }

    func reload() {
        let s = settingsStore.settings
        if s.enabledCustom, let url = URL(string: s.baseURL) {
            var headers: [String: String] = [:]
            if let data = s.headersJSON.data(using: .utf8),
               let decoded = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                for (k, v) in decoded {
                    headers[k] = String(describing: v)
                }
            }
            let template = s.requestTemplate.replacingOccurrences(of: "{model}", with: s.modelName)
            currentService = CustomAITranslationService(baseURL: url,
                                                        headers: headers,
                                                        requestTemplate: template,
                                                        responsePath: s.responsePath)
        } else {
            currentService = MockTranslationService()
        }
    }
}
