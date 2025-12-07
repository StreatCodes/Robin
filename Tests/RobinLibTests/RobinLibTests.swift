import Foundation
import Testing

@testable import RobinLib

@Test func generatesValidKeyPair() throws {
    let key = try generateKeyPair()

    #expect(key.rawRepresentation.count == 32, "Private key is 32 bytes in length")
    #expect(key.publicKey.rawRepresentation.count == 32, "Public key is 32 bytes in length")
}

@Test(arguments: [
    "The moon sighs alone.",
    "Rain whispers forgotten names.",
    "Shadows dance, then fade.",
]) func canSignAndVerifyMessage(message: String) throws {
    let key = try generateKeyPair()

    let message = try Message(content: message, privateKey: key)
    let valid = try message.verify(publicKey: key.publicKey)

    #expect(valid, "Message is signed with a valid signature")
}

@Test func signingMessageProducesValidSignature() throws {
    let privateKey = Data(base64Encoded: "HTXXT8NwbY8oJt4pvaMF4QfsBtXqOP9qnElgwXJTJVw=")!
    let publicKey = Data(base64Encoded: "+S1ZPqli8IR21hZKQw27Dm1+muRFW3jAc1dUyiQzrfg=")!

    let privKey = try Ed25519.PrivateKey(rawRepresentation: privateKey)
    let message = try Message(content: "Hello, world!", privateKey: privKey)

    let pubKey = try Ed25519.PublicKey(rawRepresentation: publicKey)
    let valid = try message.verify(publicKey: pubKey)

    #expect(valid, "Message is signed with a valid signature")
}

@Test func nonMatchingPublicKeyInvalidSignature() throws {
    let privateKey = Data(base64Encoded: "HTXXT8NwbY8oJt4pvaMF4QfsBtXqOP9qnElgwXJTJVw=")!
    let incorrectPublicKey = Data(base64Encoded: "+S1ZPqli8IR21hZKQw27Dm1+muRFW3jAc1dUyiQzrfx=")!

    let privKey = try Ed25519.PrivateKey(rawRepresentation: privateKey)
    let message = try Message(content: "Hello, world!", privateKey: privKey)

    let incorrectPubKey = try Ed25519.PublicKey(
        rawRepresentation: incorrectPublicKey)
    let valid = try message.verify(publicKey: incorrectPubKey)

    #expect(!valid, "Message is signed non matching signature")
}

@Test func signedMessageProducesExactSignature() throws {
    let messageString = """
        {
            "content" : "Hello, world!",
            "created" : "2025-12-07T07:44:19Z",
            "signature" : {
                "algorithm" : "ed25519",
                "data" : "yPxy6+m05vPKvAOaXGuVQu2np4Fp9WkcBntfpjY1anYseFVdUylKUMztAAqBaM5aCjJjJxgQXE0LNCZH5TK6BA=="
            }
        }
        """

    let publicKey = Data(base64Encoded: "+S1ZPqli8IR21hZKQw27Dm1+muRFW3jAc1dUyiQzrfg=")!
    let pubKey = try Ed25519.PublicKey(rawRepresentation: publicKey)
    let message = try Message(jsonData: messageString.data(using: .utf8)!, publicKey: pubKey)

    let sig = Data(
        base64Encoded:
            "yPxy6+m05vPKvAOaXGuVQu2np4Fp9WkcBntfpjY1anYseFVdUylKUMztAAqBaM5aCjJjJxgQXE0LNCZH5TK6BA=="
    )!

    let isoFormatter = ISO8601DateFormatter()
    let date = isoFormatter.date(from: "2025-12-07T07:44:19Z")!

    #expect(message.content == "Hello, world!")
    #expect(message.created == date)
    #expect(message.signature!.algorithm == "ed25519", "Algorithm is ed25519")
    #expect(message.signature!.data == sig, "Signature matches exactly")
}
