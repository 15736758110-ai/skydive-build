import Foundation
import CellUse

/// 枚举/协议原始值的中文展示层：原始值参与协议与持久化，不能改，只在这里翻译。
enum ZhTerms {
    static func sequenceStage(_ raw: String) -> String {
        switch raw {
        case "idle": "空闲"
        case "waitingForZero": "等待画面归零"
        case "waitingForInitialFrames": "等待首帧画面"
        case "sendingFirst": "正在发送第一次点击"
        case "waitingForSeven": "等待出现 7"
        case "waitingForPostTapFrames": "等待点击后的画面"
        case "sendingSecond": "正在发送第二次点击"
        case "waitingForFinalImage": "等待最终画面"
        case "complete": "已完成"
        case "stopped": "已停止"
        case "notArmed": "未启用"
        case "captureCalculatorFirst": "请先采集计算器画面"
        case "userConfirmedZeroSevenSeventySeven": "已确认 0→7→77"
        default: raw
        }
    }

    static func stopReason(_ raw: String) -> String {
        switch raw {
        case "deliveryUncertainNoRetry": "投递结果不确定，不再重试"
        case "invalidFrameTiming": "画面时间戳异常"
        case "invalidConfiguration": "配置无效"
        case "decisionTimedOut": "判定超时"
        case "freshFrameTimedOut": "新画面超时"
        case "notRead": "未读取"
        default: raw
        }
    }

    static func executionMode(_ raw: String) -> String {
        switch raw {
        case "continuedProcessing": "持续后台处理"
        case "ordinaryBackground": "普通后台执行"
        default: raw
        }
    }
}

extension PhoneActionRunner.Status {
    var displayName: String {
        switch self {
        case .idle: "空闲"
        case .observing: "观察中"
        case .deciding: "判定中"
        case .delivering: "投递中"
        case .waiting: "等待中"
        case .completed: "已完成"
        case .stopped: "已停止"
        }
    }
}
