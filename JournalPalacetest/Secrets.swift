

import Foundation

struct Secrets {
    static var huggingFaceToken: String {
        let token = Bundle.main.object(forInfoDictionaryKey: "HF_TOKEN") as? String ?? ""
        print("🔑 DEBUG: Token is \(token.isEmpty ? "EMPTY" : "FOUND")")
        return token
    }}
