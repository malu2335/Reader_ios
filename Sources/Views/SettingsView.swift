import SwiftUI

struct SettingsView: View {
    @ObservedObject private var store = AISettingsStore.shared
    @ObservedObject private var provider = TranslationServiceProvider.shared

    @State private var testInput: String = "Hello world"
    @State private var testTarget: String = "zh-CN"
    @State private var testResult: String?
    @State private var testing: Bool = false
    @State private var testError: String?

    var body: some View {
        Form {
            Section(header: Text("自定义模型")) {
                Toggle("启用自定义模型", isOn: $store.settings.enabledCustom)
                TextField("Base URL", text: $store.settings.baseURL)
                    .keyboardType(.URL)
                TextField("模型名称（{model} 占位）", text: $store.settings.modelName)
                TextEditor(text: $store.settings.headersJSON)
                    .frame(minHeight: 80)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.2)))
                    .padding(.vertical, 4)
                Text("请求体模板（使用 {text}, {target}, {model}）")
                    .font(.caption)
                TextEditor(text: $store.settings.requestTemplate)
                    .frame(minHeight: 120)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.2)))
                TextField("响应提取路径（例如 choices.0.message.content）", text: $store.settings.responsePath)
            }

            Section(header: Text("测试翻译")) {
                TextField("测试文本", text: $testInput)
                TextField("目标语言（例如 zh-CN）", text: $testTarget)
                HStack {
                    Button(action: {
                        testTranslate()
                    }) {
                        if testing { ProgressView() } else { Text("测试翻译") }
                    }
                    Spacer()
                    Button("重载服务") {
                        store.persist()
                        provider.reload()
                    }
                }
                if let res = testResult {
                    Text("结果：\(res)").padding(.top, 4)
                }
                if let err = testError {
                    Text("错误：\(err)").foregroundColor(.red)
                }
            }
        }
        .navigationTitle("AI 设置")
        .onDisappear {
            store.persist()
        }
        .padding(.bottom, 10)
    }

    private func testTranslate() {
        testResult = nil
        testError = nil
        testing = true
        store.persist()
        provider.reload()
        let svc = provider.currentService
        Task {
            do {
                let r = try await svc.translate(testInput, to: testTarget)
                await MainActor.run {
                    testResult = r
                    testing = false
                }
            } catch {
                await MainActor.run {
                    testError = error.localizedDescription
                    testing = false
                }
            }
        }
    }
}
