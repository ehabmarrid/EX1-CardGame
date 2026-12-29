import XCTest
@testable import EX1

final class CardGameTests: XCTestCase {
    func testDividerUsesLongitude() {
        XCTAssertEqual(Side(longitude: 34.7818), .west)
        XCTAssertEqual(Side(longitude: 34.817549168324334), .west)
        XCTAssertEqual(Side(longitude: 34.81754916832434), .east)
        XCTAssertEqual(Side(longitude: 34.8878), .east)
    }

    @MainActor
    func testNameValidation() {
        XCTAssertNil(MenuViewController.validName(nil))
        XCTAssertNil(MenuViewController.validName("  \n "))
        XCTAssertEqual(MenuViewController.validName("  אגם לוי  "), "אגם לוי")
    }

    func testDeckContainsAll52DifferentCardImages() {
        XCTAssertEqual(Set(Card.deck.map(\.imageName)).count, 52)
        for card in Card.deck {
            XCTAssertNotNil(UIImage(named: card.imageName), card.imageName)
        }
    }

    func testRevealsEveryFiveSecondsForThreeSecondsAndScoresOnce() {
        var game = makeGame(westWins: 10, eastWins: 0)
        for second in 0..<53 {
            let showing = second >= 5 && second % 5 < 3
            XCTAssertEqual(game.phase, showing ? .faceUp : .faceDown, "second \(second)")
            XCTAssertEqual(game.westScore, second / 5)
            XCTAssertEqual(game.eastScore, 0)
            XCTAssertNil(game.result)
            game.tick()
        }
        XCTAssertEqual(game.phase, .finished)
        XCTAssertEqual(game.round, 10)
        XCTAssertEqual(game.result?.winner, "Gabi")
        XCTAssertEqual(game.result?.score, 10)
        game.tick()
        XCTAssertEqual(game.secondsLeft, 0)
        XCTAssertEqual(game.westScore, 10)
    }

    func testSuitsDoNotBreakTies() {
        var game = makeGame(westWins: 0, eastWins: 0)
        for _ in 1...53 { game.tick() }
        XCTAssertEqual(game.westScore, 0)
        XCTAssertEqual(game.eastScore, 0)
        XCTAssertEqual(game.result?.winner, "PC")
        XCTAssertEqual(game.result?.score, 0)
    }

    func testHouseWinsTiedMatchFromEitherSide() {
        for side: Side in [.west, .east] {
            var game = makeGame(westWins: 4, eastWins: 4, playerSide: side)
            for _ in 1...53 { game.tick() }
            XCTAssertEqual(game.result?.winner, "PC")
            XCTAssertEqual(game.result?.score, 4)
            XCTAssertEqual(game.result?.isTie, true)
        }
    }

    func testWinnerAndScoreFollowPlayersSide() {
        for side: Side in [.west, .east] {
            var game = makeGame(westWins: 2, eastWins: 6, playerSide: side)
            XCTAssertEqual(game.name(on: side), "Gabi")
            for _ in 1...53 { game.tick() }
            XCTAssertEqual(game.result?.winner, side == .east ? "Gabi" : "PC")
            XCTAssertEqual(game.result?.score, 6)
            XCTAssertEqual(game.result?.isTie, false)
        }
    }

    private func makeGame(westWins: Int, eastWins: Int, playerSide: Side = .west) -> CardGame {
        var cards: [Card] = []
        for round in 0..<10 {
            let westRank = round < westWins ? 14 : 4
            let eastRank = round < westWins + eastWins ? 10 : 4
            cards.append(Card(suit: .hearts, rank: westRank))
            cards.append(Card(suit: .clubs, rank: eastRank))
        }
        return CardGame(playerName: "Gabi", playerSide: playerSide, deck: cards)
    }
}
