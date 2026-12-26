import SwiftUI
import UIKit

struct AgentRunnerPanel: View {
    let run: OnDeviceAgentRun
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("智能体执行器：\(run.demo)").font(.headline)
            Text("状态：\(run.report.runner.status.displayName)")
            Text("执行方式：\(ZhTerms.executionMode(run.report.executionMode)) · 首次判定在 \(run.report.minimumBackgroundSeconds, specifier: "%.0f") 秒后")
                .font(.caption)
            Text("已提供画面：\(run.report.runner.observations.count) · 已接受输入：\(run.report.runner.acceptedInputCount) · 等待次数：\(run.report.runner.waitCount)")
                .font(.caption)
            if let reason = run.report.runner.stopReason { Text("已停止：\(ZhTerms.stopReason(reason))").foregroundStyle(.orange) }
            Text("脚本客户端只用来跑通运行时，结果需你自行查看；它不会解析截图。")
                .font(.caption)
            if run.demo == "calculator", let image = run.intermediateImage {
                Text("第一次点击后 — 检查是否为 7")
                Image(uiImage: UIImage(cgImage: image.image))
                    .resizable().scaledToFit().frame(maxHeight: 240).privacySensitive()
            }
            if let image = run.finalImage {
                Text(run.demo == "calculator" ? "第二次点击后 — 检查是否为 77" : "输入后 — 查看结果画面")
                Image(uiImage: UIImage(cgImage: image.image))
                    .resizable().scaledToFit().frame(maxHeight: 240).privacySensitive()
                if run.demo == "calculator" {
                    Button("我看到的是 0，然后 7，然后 77", action: run.confirmDemoResult)
                        .buttonStyle(.borderedProminent).disabled(run.report.runner.status != .completed)
                } else {
                    Button(run.demo == "swipe" ? "设置列表已经滚动" : "草稿里包含完全一致的测试文字", action: run.confirmControlResult)
                        .buttonStyle(.borderedProminent).disabled(run.report.runner.status != .completed)
                }
            }
            if run.report.userConfirmedZeroSevenSeventySeven || run.report.userConfirmedControlResult { Text("你的确认已记录，可打开「查看报告」。").font(.caption) }
        }
    }
}
