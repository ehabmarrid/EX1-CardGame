import UIKit

final class GameViewController: UIViewController {
    @IBOutlet private weak var westName: UILabel!
    @IBOutlet private weak var eastName: UILabel!
    @IBOutlet private weak var westScore: UILabel!
    @IBOutlet private weak var eastScore: UILabel!
    @IBOutlet private weak var westCard: UIImageView!
    @IBOutlet private weak var eastCard: UIImageView!
    @IBOutlet private weak var roundLabel: UILabel!
    @IBOutlet private weak var timerLabel: UILabel!
    @IBOutlet private weak var countdown: CountdownView!
    @IBOutlet private weak var messageLabel: UILabel!

    var game: CardGame!
    private var timer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        westName.text = game.name(on: .west)
        eastName.text = game.name(on: .east)
        updateClock()
        updateTable(animated: false)
        NotificationCenter.default.addObserver(self, selector: #selector(stopTimer),
                                               name: UIApplication.willResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(startTimer),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startTimer()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopTimer()
    }

    @objc private func startTimer() {
        guard view.window != nil, timer == nil, game.phase != .finished else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            self?.tick()
        }
    }

    @objc private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func tick() {
        let previousPhase = game.phase
        game.tick()
        if let result = game.result {
            stopTimer()
            performSegue(withIdentifier: "showResult", sender: result)
            return
        }
        updateClock()
        if previousPhase != game.phase {
            updateTable(animated: !UIAccessibility.isReduceMotionEnabled)
        }
    }

    private func updateClock() {
        timerLabel.text = String(game.secondsLeft)
        countdown.fraction = CGFloat(game.secondsLeft) / CGFloat(game.phaseDuration)
    }

    private func updateTable(animated: Bool) {
        let revealed = game.phase == .faceUp
        let winner = game.roundWinner
        roundLabel.text = "ROUND  \(game.round) / \(CardGame.rounds)"
        westScore.text = String(game.westScore)
        eastScore.text = String(game.eastScore)
        if let winner {
            messageLabel.text = "\(game.name(on: winner))  +1"
        } else {
            messageLabel.text = revealed ? "Draw" : "Next deal"
        }
        show(revealed ? game.westCard : nil, on: .west, animated: animated)
        show(revealed ? game.eastCard : nil, on: .east, animated: animated)
    }

    private func show(_ card: Card?, on side: Side, animated: Bool) {
        let imageView: UIImageView = side == .west ? westCard : eastCard
        let back = side == .west ? "WestBack" : "EastBack"
        let dimmed = game.roundWinner != nil && game.roundWinner != side
        imageView.isAccessibilityElement = true
        imageView.accessibilityLabel = card?.description ?? "Face down"
        let update = {
            imageView.image = UIImage(named: card?.imageName ?? back)
            imageView.alpha = dimmed ? 0.68 : 1
        }
        if animated {
            let flip: UIView.AnimationOptions = side == .west ? .transitionFlipFromRight : .transitionFlipFromLeft
            UIView.transition(with: imageView, duration: 0.35, options: flip, animations: update)
        } else {
            update()
        }
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let controller = segue.destination as? ResultViewController {
            controller.result = sender as? GameResult
        }
    }
}
