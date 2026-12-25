public protocol CommandSignature: Sendable {
    init()
}

extension CommandSignature {
    public init(from input: inout CommandInput) throws {
        self.init()
        for value in values {
            try value.load(from: &input)
        }
    }

    var values: [any AnySignatureValue] {
        Mirror(reflecting: self).children.compactMap { $0.value as? any AnySignatureValue }
    }

    var arguments: [any AnyArgument] {
        values.compactMap { $0 as? any AnyArgument }
    }

    var options: [any AnyOption] {
        values.compactMap { $0 as? any AnyOption }
    }

    var flags: [any AnyFlag] {
        values.compactMap { $0 as? any AnyFlag }
    }
}
