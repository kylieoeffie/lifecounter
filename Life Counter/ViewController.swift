//
//  ViewController.swift
//  Life Counter
//
//  Created by Kylie Uffie on 1/29/26.
//

import UIKit

struct Player {
    var name: String
    var life: Int
}

final class ViewController: UIViewController, UITextFieldDelegate {

    // MARK: - Outlets
    @IBOutlet weak var playersStack: UIStackView?
    @IBOutlet weak var addPlayerButton: UIButton?

    // MARK: - State
    private var players: [Player] = []
    private var history: [String] = []
    private var gameStarted = false

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()

        guard playersStack != nil else {
            fatalError("playersStack outlet is not connected")
        }

        print("addPlayerButton =", addPlayerButton as Any)

        resetGame()
    }


    // MARK: - Actions

    @IBAction func addPlayerTapped(_ sender: UIButton) {
        guard !gameStarted else { return }
        guard players.count < 8 else { return }

        let newIndex = players.count + 1
        players.append(Player(name: "Player \(newIndex)", life: 20))
        rebuildPlayersUI()
    }

    @IBAction func historyTapped(_ sender: UIButton) {
        let vc = HistoryViewController(history: history)
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true)
    }

    // MARK: - Game Logic

    private func resetGame() {
        players = (1...4).map { Player(name: "Player \($0)", life: 20) }
        history.removeAll()
        gameStarted = false
        rebuildPlayersUI()
    }

    private func applyChange(playerIndex: Int, delta: Int) {
        let oldLife = players[playerIndex].life
        players[playerIndex].life += delta

        if !gameStarted && players[playerIndex].life != oldLife {
            gameStarted = true
            addPlayerButton?.isEnabled = false
        }

        let name = players[playerIndex].name
        let absVal = abs(delta)
        history.append(
            delta > 0
            ? "\(name) gained \(absVal) life."
            : "\(name) lost \(absVal) life."
        )

        rebuildPlayersUI()
        checkGameOver()
    }

    private func checkGameOver() {
        let alive = players.filter { $0.life > 0 }
        if alive.count == 1 && players.count > 1 {
            let alert = UIAlertController(title: "Game over!", message: nil, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.resetGame()
            })
            present(alert, animated: true)
        }
    }

    // MARK: - UI

    private func rebuildPlayersUI() {
        playersStack?.arrangedSubviews.forEach {
            playersStack?.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        for (index, player) in players.enumerated() {
            playersStack?.addArrangedSubview(makePlayerCard(index: index, player: player))
        }
    }

    private func makePlayerCard(index: Int, player: Player) -> UIView {
        let card = UIStackView()
        card.axis = .vertical
        card.spacing = 10
        card.layoutMargins = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        card.isLayoutMarginsRelativeArrangement = true
        card.backgroundColor = .secondarySystemBackground
        card.layer.cornerRadius = 12

        let nameLabel = UILabel()
        nameLabel.text = player.name
        nameLabel.font = .boldSystemFont(ofSize: 20)
        nameLabel.textAlignment = .center
        nameLabel.isUserInteractionEnabled = true
        nameLabel.tag = index
        nameLabel.addGestureRecognizer(
            UITapGestureRecognizer(target: self, action: #selector(renameTapped(_:)))
        )

        let lifeLabel = UILabel()
        lifeLabel.text = "\(player.life)"
        lifeLabel.font = .systemFont(ofSize: 40, weight: .bold)
        lifeLabel.textAlignment = .center

        let plusMinusRow = makeButtonRow(
            left: "+1", right: "-1",
            leftAction: { self.applyChange(playerIndex: index, delta: 1) },
            rightAction: { self.applyChange(playerIndex: index, delta: -1) }
        )

        let chunkRow = makeChunkRow(playerIndex: index)

        card.addArrangedSubview(nameLabel)
        card.addArrangedSubview(lifeLabel)
        card.addArrangedSubview(plusMinusRow)
        card.addArrangedSubview(chunkRow)
        

        return card
    }

    private func makeButtonRow(
        left: String, right: String,
        leftAction: @escaping () -> Void,
        rightAction: @escaping () -> Void
    ) -> UIStackView {

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        stack.distribution = .fillEqually

        let l = makeButton(title: left, action: leftAction)
        let r = makeButton(title: right, action: rightAction)

        stack.addArrangedSubview(l)
        stack.addArrangedSubview(r)
        return stack
    }

    private func makeChunkRow(playerIndex: Int) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12

        let field = UITextField()
        field.text = "5"
        field.keyboardType = .numberPad
        field.borderStyle = .roundedRect
        field.delegate = self
        field.tag = 1000 + playerIndex

        let plus = makeButton(title: "+Δ") {
            let step = self.stepValue(playerIndex)
            self.applyChange(playerIndex: playerIndex, delta: step)
        }

        let minus = makeButton(title: "-Δ") {
            let step = self.stepValue(playerIndex)
            self.applyChange(playerIndex: playerIndex, delta: -step)
        }

        plus.widthAnchor.constraint(equalToConstant: 70).isActive = true
        minus.widthAnchor.constraint(equalToConstant: 70).isActive = true

        stack.addArrangedSubview(field)
        stack.addArrangedSubview(plus)
        stack.addArrangedSubview(minus)

        return stack
    }

    private func makeButton(title: String, action: @escaping () -> Void) -> UIButton {
        let b = UIButton(type: .system)
        b.setTitle(title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        b.backgroundColor = .systemBlue
        b.tintColor = .white
        b.layer.cornerRadius = 10
        b.heightAnchor.constraint(equalToConstant: 44).isActive = true
        b.addAction(UIAction { _ in action() }, for: .touchUpInside)
        return b
    }

    private func stepValue(_ index: Int) -> Int {
        let field = playersStack?.viewWithTag(1000 + index) as? UITextField
        return max(1, Int(field?.text ?? "5") ?? 5)
    }

    // MARK: - Rename (bonus)

    @objc private func renameTapped(_ gr: UITapGestureRecognizer) {
        guard let label = gr.view as? UILabel else { return }
        let idx = label.tag

        let alert = UIAlertController(title: "Rename Player", message: nil, preferredStyle: .alert)
        alert.addTextField { $0.text = self.players[idx].name }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            let newName = alert.textFields?.first?.text ?? ""
            if !newName.isEmpty {
                self.players[idx].name = newName
                self.rebuildPlayersUI()
            }
        })
        present(alert, animated: true)
    }

    // MARK: - Numeric input only
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        string.isEmpty || string.allSatisfy { $0.isNumber }
    }
}
