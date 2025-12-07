import CryptoKit
import Foundation

@available(macOS 10.15, *)
typealias Ed25519 = Curve25519.Signing

enum MessageError: Error {
    case invalidSignature
}

struct Signature: Codable {
    let algorithm: String
    var data: Data

    init(_ data: Data) {
        algorithm = "ed25519"
        self.data = data
    }
}

@available(macOS 10.15, *)
struct Message: Codable {
    var content: String
    var created: Date
    var signature: Signature?

    init(content: String, created: Date) {
        self.content = content
        self.created = created
    }

    init(content: String, privateKey: Ed25519.PrivateKey) throws {
        self.content = content
        created = Date()
        try sign(privateKey: privateKey)
    }

    init(jsonData: Data, publicKey: Ed25519.PublicKey) throws {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self = try decoder.decode(Message.self, from: jsonData)

        guard try self.verify(publicKey: publicKey) else {
            throw MessageError.invalidSignature
        }
    }

    mutating func sign(privateKey: Ed25519.PrivateKey) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .sortedKeys
        let jsonData = try encoder.encode(self)
        let sig = try privateKey.signature(for: jsonData)
        signature = Signature(sig)
    }

    func verify(publicKey: Ed25519.PublicKey) throws -> Bool {
        guard let sig = signature else {
            return false
        }
        let message = Message(content: content, created: created)

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .sortedKeys
        let jsonData = try encoder.encode(message)

        return publicKey.isValidSignature(sig.data, for: jsonData)
    }
}

@available(macOS 10.15, *)
func generateKeyPair() throws -> Ed25519.PrivateKey {
    let privateKey = Data((0..<32).map { _ in UInt8.random(in: UInt8.min...UInt8.max) })
    let key = try Ed25519.PrivateKey.init(rawRepresentation: privateKey)

    return key
}
