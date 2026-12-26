import Foundation

/// The two /32 addresses used by the on-device developer-service route.
public struct TunnelConfiguration: Equatable, Sendable {
    public let interfaceAddress: String
    public let deviceAddress: String

    public static let standard = try! TunnelConfiguration(
        interfaceAddress: "10.7.1.1", deviceAddress: "10.7.0.1")

    public init(interfaceAddress: String, deviceAddress: String) throws {
        guard let local = Self.octets(interfaceAddress),
              let peer = Self.octets(deviceAddress),
              Self.isPrivate(local), Self.isPrivate(peer), local != peer else {
            throw TunnelError.invalidAddresses
        }
        self.interfaceAddress = interfaceAddress
        self.deviceAddress = deviceAddress
    }

    var providerValues: [String: String] {
        ["cellUseTunnelVersion": "1", "interfaceAddress": interfaceAddress,
         "deviceAddress": deviceAddress]
    }

    init(providerValues: [String: Any]?) throws {
        guard let values = providerValues,
              values["cellUseTunnelVersion"] as? String == "1",
              let local = values["interfaceAddress"] as? String,
              let peer = values["deviceAddress"] as? String else {
            throw TunnelError.invalidConfiguration
        }
        try self.init(interfaceAddress: local, deviceAddress: peer)
    }

    static func octets(_ address: String) -> [UInt8]? {
        let parts = address.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 4 else { return nil }
        let bytes = parts.compactMap { UInt8($0) }
        guard bytes.count == 4,
              zip(parts, bytes).allSatisfy({ String($0.0) == String($0.1) }) else { return nil }
        return bytes
    }

    private static func isPrivate(_ bytes: [UInt8]) -> Bool {
        bytes[0] == 10 || (bytes[0] == 172 && (16...31).contains(bytes[1]))
            || (bytes[0] == 192 && bytes[1] == 168)
    }
}

public enum TunnelError: Error, Equatable, Sendable, LocalizedError {
    case invalidAddresses
    case invalidConfiguration
    case operationInProgress
    case configurationInUse
    case connectionTimedOut
    case connectionStopped
    case packetWriteFailed

    public var errorDescription: String? {
        switch self {
        case .invalidAddresses: "请填两个不同的私有 IPv4 地址，不要带子网后缀。"
        case .invalidConfiguration: "cell-use 隧道配置缺失或不兼容。"
        case .operationInProgress: "已有隧道操作正在进行。"
        case .configurationInUse: "请先停止隧道再修改地址。"
        case .connectionTimedOut: "cell-use 隧道未能及时连接。"
        case .connectionStopped: "cell-use 隧道在连接成功前就停止了。"
        case .packetWriteFailed: "系统无法接收隧道数据包。"
        }
    }
}
