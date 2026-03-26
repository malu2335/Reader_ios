import Foundation

struct CustomAITranslationService: TranslationService {
    let baseURL: URL
    let headers: [String: String]
    let requestTemplate: String
    let responsePath: String

    enum Error: Swift.Error {
        case invalidResponse
        case extractionFailed
        case serverError(String)
    }

    func translate(_ text: String, to targetLanguage: String) async throws -> String {
        var req = URLRequest(url: baseURL)
        req.httpMethod = "POST"
        // 设置 headers
        for (k, v) in headers {
            req.setValue(v, forHTTPHeaderField: k)
        }
        // Ensure Content-Type
        if req.value(forHTTPHeaderField: "Content-Type") == nil {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        // 构造请求体（简单替换）
        let bodyStr = requestTemplate
            .replacingOccurrences(of: "{text}", with: text)
            .replacingOccurrences(of: "{target}", with: targetLanguage)

        req.httpBody = bodyStr.data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw Error.invalidResponse }
        if !(200...299).contains(http.statusCode) {
            let msg = String(data: data, encoding: .utf8) ?? "statusCode=\(http.statusCode)"
            throw Error.serverError(msg)
        }

        let json = try JSONSerialization.jsonObject(with: data, options: [])
        if let extracted = extract(from: json, path: responsePath) as? String {
            return extracted.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            throw Error.extractionFailed
        }
    }

    private func extract(from json: Any, path: String) -> Any? {
        var current: Any? = json
        let keys = path.split(separator: ".").map { String($0) }
        for key in keys {
            guard let cur = current else { return nil }
            if let idx = Int(key) {
                if let arr = cur as? [Any], arr.indices.contains(idx) {
                    current = arr[idx]
                } else {
                    return nil
                }
            } else {
                if let dict = cur as? [String: Any] {
                    current = dict[key]
                } else {
                    return nil
                }
            }
        }
        return current
    }
}
