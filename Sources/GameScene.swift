import SpriteKit

enum GameState {
    case idle, growing, rotating, running, falling, gameOver
}

class GameScene: SKScene {

    // MARK: - Constants
    private let stickGrowSpeed: CGFloat = 4.0
    private let stickMaxLength: CGFloat = 400.0
    private let platformY: CGFloat = 250.0
    private let playerOffset: CGFloat = 5.0
    private let rewardWidth: CGFloat = 10.0
    private let minPlatformWidth: CGFloat = 30.0
    private let maxPlatformWidth: CGFloat = 100.0
    private let minGap: CGFloat = 40.0
    private let maxGap: CGFloat = 200.0

    // MARK: - State
    private var state: GameState = .idle
    private var score = 0

    // MARK: - Nodes
    private var player: PlayerNode!
    private var currentPillar: PillarNode!
    private var nextPillar: PillarNode!
    private var stick: StickNode?
    private var scoreLabel: SKLabelNode!
    private var bgNode: SKSpriteNode!

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        backgroundColor = .white
        setupBackground()
        setupScoreLabel()
        startGame()
    }

    private func setupBackground() {
        bgNode = SKSpriteNode(imageNamed: "bg1")
        bgNode.anchorPoint = .zero
        bgNode.position = .zero
        bgNode.size = size
        bgNode.zPosition = -1
        addChild(bgNode)
    }

    private func setupScoreLabel() {
        scoreLabel = SKLabelNode(fontNamed: "Arial-BoldMT")
        scoreLabel.fontSize = 60
        scoreLabel.fontColor = .white
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height - 100)
        scoreLabel.zPosition = 10
        scoreLabel.text = "0"
        addChild(scoreLabel)
    }

    private func startGame() {
        // Remove old nodes
        children.filter { $0 != bgNode && $0 != scoreLabel }.forEach { $0.removeFromParent() }
        score = 0
        scoreLabel.text = "0"

        // Create first pillar at left
        let firstWidth = CGFloat.random(in: 60...80)
        currentPillar = PillarNode(pillarWidth: firstWidth, pillarHeight: platformY, rewardWidth: rewardWidth)
        currentPillar.position = CGPoint(x: firstWidth / 2 + 20, y: 0)
        addChild(currentPillar)

        // Create next pillar
        nextPillar = generateNextPillar()
        addChild(nextPillar)

        // Create player
        player = PlayerNode()
        player.position = playerPositionOn(currentPillar)
        player.zPosition = 5
        addChild(player)

        state = .idle
    }

    // MARK: - Platform Generation

    private func generateNextPillar() -> PillarNode {
        let w = CGFloat.random(in: minPlatformWidth...maxPlatformWidth)
        let gap = CGFloat.random(in: minGap...maxGap)
        let pillar = PillarNode(pillarWidth: w, pillarHeight: platformY, rewardWidth: rewardWidth)
        let x = currentPillar.position.x + currentPillar.pillarWidth / 2 + gap + w / 2
        pillar.position = CGPoint(x: x, y: 0)
        return pillar
    }

    private func playerPositionOn(_ pillar: PillarNode) -> CGPoint {
        let x = pillar.position.x + pillar.pillarWidth / 2 - player.size.width / 2 - playerOffset
        return CGPoint(x: x, y: platformY)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        switch state {
        case .idle:
            state = .growing
            let stickX = currentPillar.position.x + currentPillar.pillarWidth / 2
            stick = StickNode(maxLength: stickMaxLength)
            stick!.position = CGPoint(x: stickX, y: platformY)
            stick!.zPosition = 3
            addChild(stick!)
        case .gameOver:
            startGame()
        default:
            break
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard state == .growing, let stick = stick else { return }
        state = .rotating
        stick.stopGrowing()
        stick.rotate {
            self.checkStickLanding()
        }
    }

    // MARK: - Game Update

    override func update(_ currentTime: TimeInterval) {
        if state == .growing {
            stick?.grow(by: stickGrowSpeed)
        }
    }

    // MARK: - Logic

    private func checkStickLanding() {
        guard let stick = stick else { return }
        let stickEnd = stick.position.x + stick.length

        let nextLeft = nextPillar.position.x - nextPillar.pillarWidth / 2
        let nextRight = nextPillar.position.x + nextPillar.pillarWidth / 2

        if stickEnd >= nextLeft && stickEnd <= nextRight {
            // Success - check perfect
            let center = nextPillar.position.x
            let isPerfect = abs(stickEnd - center) <= rewardWidth / 2
            let points = isPerfect ? 2 : 1
            score += points
            scoreLabel.text = "\(score)"

            // Show score indicator
            showScoreIndicator(points: points, at: CGPoint(x: player.position.x, y: player.position.y + 40))

            // Run player to next pillar
            state = .running
            let targetX = nextPillar.position.x + nextPillar.pillarWidth / 2 - player.size.width / 2 - playerOffset
            player.run(to: targetX) {
                self.moveToNextPillar()
            }
        } else {
            // Fail - run player to stick end then fall
            state = .running
            let runTarget = stickEnd - player.size.width / 2
            player.run(to: runTarget) {
                self.playerFall()
            }
        }
    }

    private func showScoreIndicator(points: Int, at pos: CGPoint) {
        let texName = points == 2 ? "perfect" : "plus1"
        let indicator = SKSpriteNode(imageNamed: texName)
        indicator.position = pos
        indicator.zPosition = 20
        indicator.setScale(0.5)
        addChild(indicator)
        let moveUp = SKAction.moveBy(x: 0, y: 80, duration: 0.6)
        let fade = SKAction.fadeOut(withDuration: 0.6)
        indicator.run(SKAction.group([moveUp, fade])) {
            indicator.removeFromParent()
        }
    }

    private func moveToNextPillar() {
        // Shift everything left so next pillar becomes current position
        let shiftX = nextPillar.position.x - currentPillar.position.x
        let moveAction = SKAction.moveBy(x: -shiftX, y: 0, duration: 0.3)

        currentPillar.run(moveAction)
        nextPillar.run(moveAction)
        player.run(moveAction)
        stick?.run(moveAction) {
            self.stick?.removeFromParent()
            self.stick = nil
            self.currentPillar.removeFromParent()
            self.currentPillar = self.nextPillar
            self.nextPillar = self.generateNextPillar()
            self.addChild(self.nextPillar)
            self.state = .idle
        }
    }

    private func playerFall() {
        state = .falling
        // Rotate stick further down
        stick?.run(SKAction.rotate(byAngle: -.pi / 2, duration: 0.3))

        player.fall {
            self.showGameOver()
        }
    }

    private func showGameOver() {
        state = .gameOver

        let overlay = SKSpriteNode(color: UIColor.black.withAlphaComponent(0.6), size: size)
        overlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.zPosition = 50
        overlay.name = "overlay"
        addChild(overlay)

        let gameOverImg = SKSpriteNode(imageNamed: "gameover_01")
        gameOverImg.position = CGPoint(x: size.width / 2, y: size.height / 2 + 50)
        gameOverImg.zPosition = 51
        gameOverImg.setScale(0.8)
        addChild(gameOverImg)

        let finalScore = SKLabelNode(fontNamed: "Arial-BoldMT")
        finalScore.fontSize = 40
        finalScore.fontColor = .white
        finalScore.text = "\(score)"
        finalScore.position = CGPoint(x: size.width / 2, y: size.height / 2 - 60)
        finalScore.zPosition = 51
        finalScore.name = "overlay"
        addChild(finalScore)

        let tapLabel = SKLabelNode(fontNamed: "Arial")
        tapLabel.fontSize = 20
        tapLabel.fontColor = .white
        tapLabel.text = "Tap to Restart"
        tapLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 120)
        tapLabel.zPosition = 51
        tapLabel.name = "overlay"
        addChild(tapLabel)
    }
}
