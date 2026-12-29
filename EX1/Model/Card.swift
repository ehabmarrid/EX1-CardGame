struct Card: Equatable, CustomStringConvertible {
    enum Suit: String, CaseIterable {
        case clubs, diamonds, hearts, spades
    }

    let suit: Suit
    let rank: Int

    // Ranks 11 through 14 are Jack, Queen, King and Ace.
    var imageName: String { "\(suit.rawValue)_\(rank)" }

    var description: String {
        let faceNames = [11: "Jack", 12: "Queen", 13: "King", 14: "Ace"]
        return "\(faceNames[rank] ?? String(rank)) of \(suit.rawValue)"
    }

    static let deck = Suit.allCases.flatMap { suit in
        (2...14).map { Card(suit: suit, rank: $0) }
    }
}
