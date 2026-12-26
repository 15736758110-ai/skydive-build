import SwiftUI
import CellUseTunnel

@main
struct TunnelHostApp: App {
    var body: some Scene {
        WindowGroup { TunnelHostView() }
    }
}

@MainActor
private struct TunnelHostView: View {
    @State private var tunnel = CellUseTunnelController(
        providerBundleIdentifier: Bundle.main.bundleIdentifier! + ".tunnel")
    @State private var message = "可以连接"
    @State private var connecting = false
    @State private var operation: Task<Void, Never>?

    var body: some View {
        Form {
            Section("内嵌 cell-use 连接") {
                Text("这个 App 自带本地隧道扩展。")
                Text(message)
                Button("连接") {
                    connecting = true
                    message = "正在连接…"
                    operation = Task { @MainActor in
                        defer { connecting = false }
                        do {
                            try await tunnel.connect()
                            message = "隧道已连接。开发者服务对端：10.7.0.1"
                        } catch is CancellationError {
                            message = "连接已取消"
                        } catch {
                            message = error.localizedDescription
                        }
                    }
                }
                .disabled(connecting)
                Button("断开") {
                    operation?.cancel()
                    tunnel.disconnect()
                    message = "已请求断开"
                }
            }
            Section("接入你自己的智能体") {
                Text("隧道连上后，用 10.7.0.1 配对并打开原生 cell-use 会话。本示例只演示隧道打包，完整手机运行时需另行集成。")
            }
        }
    }
}
