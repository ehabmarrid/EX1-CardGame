enum Side {
    case west, east

    static let divider = 34.817549168324334

    init(longitude: Double) {
        self = longitude > Self.divider ? .east : .west
    }
}

struct GameResult {
    let winner: String
    let score: Int
    let isTie: Bool
}

struct CardGame {
    enum Phase { case faceDown, faceUp, finished }

    static let rounds = 10
    static let interval = 5
    static let visibleSeconds = 3

    let playerName: String
    let playerSide: Side
    private let deck: [Card]
    private(set) var round = 1
    private(set) var phase = Phase.faceDown
    private(set) var secondsLeft = interval
    private(set) var westScore = 0
    private(set) var eastScore = 0

    init(playerName: String, playerSide: Side, deck: [Card] = Card.deck.shuffled()) {
        precondition(deck.count >= Self.rounds * 2)
        self.playerName = playerName
        self.playerSide = playerSide
        self.deck = deck
    }

    func name(on side: Side) -> String {
        side == playerSide ? playerName : "PC"
    }

    var westCard: Card { deck[(round - 1) * 2] }
    var eastCard: Card { deck[(round - 1) * 2 + 1] }

    var phaseDuration: Int {
        switch phase {
        case .faceDown: return round == 1 ? Self.interval : Self.interval - Self.visibleSeconds
        case .faceUp: return Self.visibleSeconds
        case .finished: return 0
        }
    }

    var roundWinner: Side? {
        guard phase == .faceUp else { return nil }
        guard westCard.rank != eastCard.rank else { return nil }
        return westCard.rank > eastCard.rank ? .west : .east
    }

    var result: GameResult? {
        guard phase == .finished else { return nil }
        let tied = westScore == eastScore
        let leadingSide: Side = westScore > eastScore ? .west : .east
        return GameResult(winner: tied ? "PC" : name(on: leadingSide),
                          score: max(westScore, eastScore), isTie: tied)
    }

    mutating func tick() {
        guard phase != .finished else { return }
        secondsLeft -= 1
        guard secondsLeft == 0 else { return }

        switch phase {
        case .faceDown:
            phase = .faceUp
            switch roundWinner {
            case .west: westScore += 1
            case .east: eastScore += 1
            case nil: break
            }
        case .faceUp:
            if round == Self.rounds {
                phase = .finished
            } else {
                round += 1
                phase = .faceDown
            }
        case .finished:
            break
        }
        secondsLeft = phaseDuration
    }
}
