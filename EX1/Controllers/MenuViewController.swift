import UIKit
import LocationManager

final class MenuViewController: UIViewController, LocationManagerDelegate {
    @IBOutlet private weak var nameButton: UIButton!
    @IBOutlet private weak var greetingLabel: UILabel!
    @IBOutlet private weak var westGlobe: UIImageView!
    @IBOutlet private weak var eastGlobe: UIImageView!
    @IBOutlet private weak var westPin: UIImageView!
    @IBOutlet private weak var eastPin: UIImageView!
    @IBOutlet private weak var locationLabel: UILabel!
    @IBOutlet private weak var locationButton: UIButton!
    @IBOutlet private weak var startButton: UIButton!

    private let locationManager = LocationManager()
    private let nameKey = "playerName"
    private var playerName: String?
    private var playerSide: Side?
    private var needsSettings = false

    override func viewDidLoad() {
        super.viewDidLoad()
        playerName = Self.validName(UserDefaults.standard.string(forKey: nameKey))
        locationManager.delegate = self
        nameButton.layer.cornerRadius = 14
        nameButton.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        nameButton.layer.borderWidth = 1
        westPin.isAccessibilityElement = true
        eastPin.isAccessibilityElement = true
        updateMenu()
        NotificationCenter.default.addObserver(self, selector: #selector(refreshLocation),
                                               name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // A return from the results screen reuses this session's fix.
        if playerSide == nil { refreshLocation() }
    }

    @objc private func refreshLocation() {
        playerSide = nil
        locationLabel.text = "Finding your side…"
        locationButton.isHidden = true
        updateMenu()
        if view.window != nil { locationManager.requestLocation() }
    }

    func didReceiveLongitude(_ longitude: Double) {
        playerSide = Side(longitude: longitude)
        locationLabel.text = nil
        updateMenu()
    }

    func didFailToLocate(_ error: LocationError) {
        needsSettings = error == .denied
        switch error {
        case .denied: locationLabel.text = "Allow location to play"
        case .restricted: locationLabel.text = "Location access is restricted"
        case .unavailable: locationLabel.text = "Location unavailable"
        }
        locationButton.setTitle(needsSettings ? "OPEN SETTINGS" : "TRY AGAIN", for: .normal)
        locationButton.isHidden = false
    }

    @IBAction private func recoverLocation(_ sender: UIButton) {
        if needsSettings, let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        } else {
            refreshLocation()
        }
    }

    @IBAction private func insertName(_ sender: UIButton) {
        let alert = UIAlertController(title: "Insert name", message: nil, preferredStyle: .alert)
        alert.addTextField { field in
            field.placeholder = "Your name"
            field.autocapitalizationType = .words
            field.autocorrectionType = .no
            field.returnKeyType = .done
        }
        guard let field = alert.textFields?.first else { return }
        let save = UIAlertAction(title: "Save", style: .default) { [weak self, weak field] _ in
            guard let self, let name = Self.validName(field?.text) else { return }
            UserDefaults.standard.set(name, forKey: self.nameKey)
            self.playerName = name
            self.updateMenu()
        }
        save.isEnabled = false
        field.addAction(UIAction { [weak field, weak save] _ in
            save?.isEnabled = Self.validName(field?.text) != nil
        }, for: .editingChanged)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(save)
        alert.preferredAction = save
        present(alert, animated: true)
    }

    static func validName(_ input: String?) -> String? {
        guard let name = input?.trimmingCharacters(in: .whitespacesAndNewlines),
              !name.isEmpty else { return nil }
        return name
    }

    private func updateMenu() {
        nameButton.isHidden = playerName != nil
        greetingLabel.isHidden = playerName == nil
        greetingLabel.text = playerName.map { "Hi \($0)" }
        westPin.isHidden = playerSide != .west
        eastPin.isHidden = playerSide != .east
        westGlobe.alpha = playerSide == .east ? 0.42 : 1
        eastGlobe.alpha = playerSide == .west ? 0.42 : 1
        startButton.isHidden = playerSide == nil
        startButton.isEnabled = playerName != nil && playerSide != nil
        startButton.alpha = startButton.isEnabled ? 1 : 0.4
    }

    @IBAction private func start(_ sender: UIButton) {
        guard let playerName, let playerSide else { return }
        let game = CardGame(playerName: playerName, playerSide: playerSide)
        performSegue(withIdentifier: "startGame", sender: game)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if let controller = segue.destination as? GameViewController {
            controller.game = sender as? CardGame
        }
    }

    @IBAction func unwindToMenu(_ segue: UIStoryboardSegue) {}
}
