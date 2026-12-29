import UIKit

final class ResultViewController: UIViewController {
    @IBOutlet private weak var winnerLabel: UILabel!
    @IBOutlet private weak var scoreLabel: UILabel!
    @IBOutlet private weak var tieLabel: UILabel!

    var result: GameResult!

    override func viewDidLoad() {
        super.viewDidLoad()
        winnerLabel.text = "Winner: \(result.winner)"
        scoreLabel.text = "Score: \(result.score)"
        tieLabel.isHidden = !result.isTie
    }
}
