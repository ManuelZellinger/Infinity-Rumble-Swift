import Foundation

/// Shared wire format with Android (see Docs/CROSSPLAY.md).
enum CPMessageType: String, Codable {
    case hello, join, input, ready, leave
    case welcome, roster, state, event, results, error
}

struct CPEnvelope: Codable {
    var type: String
    var payload: [String: CPValue]
}

/// Lightweight JSON-compatible value
enum CPValue: Codable {
    case string(String), int(Int), double(Double), bool(Bool), array([CPValue]), object([String: CPValue]), null

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .null; return }
        if let v = try? c.decode(Bool.self) { self = .bool(v); return }
        if let v = try? c.decode(Int.self) { self = .int(v); return }
        if let v = try? c.decode(Double.self) { self = .double(v); return }
        if let v = try? c.decode(String.self) { self = .string(v); return }
        if let v = try? c.decode([CPValue].self) { self = .array(v); return }
        if let v = try? c.decode([String: CPValue].self) { self = .object(v); return }
        self = .null
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .string(let v): try c.encode(v)
        case .int(let v): try c.encode(v)
        case .double(let v): try c.encode(v)
        case .bool(let v): try c.encode(v)
        case .array(let v): try c.encode(v)
        case .object(let v): try c.encode(v)
        case .null: try c.encodeNil()
        }
    }

    var string: String? { if case .string(let v) = self { return v }; return nil }
    var int: Int? { if case .int(let v) = self { return v }; return nil }
    var double: Double? {
        switch self {
        case .double(let v): return v
        case .int(let v): return Double(v)
        default: return nil
        }
    }
}

enum CrossPlayCodec {
    static func encode(type: CPMessageType, _ fields: [String: CPValue]) -> Data? {
        let env = CPEnvelope(type: type.rawValue, payload: fields)
        return try? JSONEncoder().encode(env)
    }

    static func decode(_ data: Data) -> CPEnvelope? {
        try? JSONDecoder().decode(CPEnvelope.self, from: data)
    }

    static func hello(playerId: String, name: String, buckets: Int) -> Data? {
        encode(type: .hello, [
            "platform": .string("ios"),
            "playerId": .string(playerId),
            "name": .string(name),
            "buckets": .int(buckets),
            "version": .string("1.0")
        ])
    }

    static func join(mode: String, lobby: String, teamCount: Int, perTeam: Int, room: String?) -> Data? {
        var f: [String: CPValue] = [
            "mode": .string(mode),
            "lobby": .string(lobby),
            "teamCount": .int(teamCount),
            "perTeam": .int(perTeam)
        ]
        if let room { f["room"] = .string(room) }
        return encode(type: .join, f)
    }

    static func input(turn: Double, throttle: Double, action: String, seq: Int) -> Data? {
        encode(type: .input, [
            "turn": .double(turn),
            "throttle": .double(throttle),
            "action": .string(action),
            "seq": .int(seq)
        ])
    }
}
