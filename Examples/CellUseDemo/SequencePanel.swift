import SwiftUI
import UIKit

struct SequencePanel: View {
    let model: ProbeModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("两步结果：0 → 7 → 77").font(.headline)
            Text("序列：\(ZhTerms.sequenceStage(model.sequence.status))").font(.callout)
            if let reason = model.sequence.stopReason {
                Text("已停止：\(ZhTerms.stopReason(reason))").foregroundStyle(.orange)
            }
            Text("两次固定点击，中间要求投递被确认并取到新画面。数字由你确认；这里不做 OCR，也不比对参考图。").font(.caption)
            ForEach(model.sequence.actions, id: \.step) { action in
                HStack {
                    Image(systemName: action.commandAccepted ? "checkmark.circle.fill" : "circle")
                    Text("第 \(action.step) 次点击：\(action.commandAccepted ? "已接受" : action.commandAttempted ? "已尝试" : "未尝试")")
                    if let seconds = action.commandBackgroundSeconds {
                        Text("\(seconds, specifier: "%.2f") 秒").monospacedDigit()
                    }
                }.font(.callout)
            }
            if let intermediate = model.sequenceIntermediate {
                Text("两次点击之间的截图 — 检查是否为 7").font(.subheadline.bold())
                Image(uiImage: UIImage(cgImage: intermediate.image))
                    .resizable().scaledToFit().frame(maxHeight: 240).privacySensitive()
            }
            if let result = model.sequenceResult {
                Text("第二次点击后 — 检查是否为 77").font(.subheadline.bold())
                Image(uiImage: UIImage(cgImage: result.image))
                    .resizable().scaledToFit().frame(maxHeight: 300).privacySensitive()
                Button("我看到的是 0，然后 7，然后 77", action: model.confirmSequenceResult)
                    .buttonStyle(.borderedProminent)
                Text(model.sequence.userConfirmedZeroSevenSeventySeven
                     ? "你的确认已记录，可打开「查看报告」。"
                     : "只有确实出现了这个序列才确认。画面变化本身不能证明到了 77。")
                    .font(.caption)
            }
        }
    }
}
