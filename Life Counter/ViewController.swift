//
//  ViewController.swift
//  Life Counter
//
//  Created by Kylie Uffie on 1/29/26.
//

import UIKit

class ViewController: UIViewController {

    @IBOutlet weak var player1LifeLabel: UILabel!
    @IBOutlet weak var player2LifeLabel: UILabel!
    @IBOutlet weak var resultLabel: UILabel!

    var player1Life = 20
    var player2Life = 20

    override func viewDidLoad() {
        super.viewDidLoad()
        updateUI()
    }

    func updateUI() {
        player1LifeLabel.text = "\(player1Life)"
        player2LifeLabel.text = "\(player2Life)"

        if player1Life <= 0 {
            resultLabel.text = "Player 1 LOSES!"
        } else if player2Life <= 0 {
            resultLabel.text = "Player 2 LOSES!"
        } else {
            resultLabel.text = ""
        }
    }

    // MARK: - Player 1
    @IBAction func p1Plus(_ sender: UIButton) {
        player1Life += 1
        updateUI()
    }

    @IBAction func p1Minus(_ sender: UIButton) {
        player1Life -= 1
        updateUI()
    }

    @IBAction func p1Plus5(_ sender: UIButton) {
        player1Life += 5
        updateUI()
    }

    @IBAction func p1Minus5(_ sender: UIButton) {
        player1Life -= 5
        updateUI()
    }

    // MARK: - Player 2
    @IBAction func p2Plus(_ sender: UIButton) {
        player2Life += 1
        updateUI()
    }

    @IBAction func p2Minus(_ sender: UIButton) {
        player2Life -= 1
        updateUI()
    }

    @IBAction func p2Plus5(_ sender: UIButton) {
        player2Life += 5
        updateUI()
    }

    @IBAction func p2Minus5(_ sender: UIButton) {
        player2Life -= 5
        updateUI()
    }
}


