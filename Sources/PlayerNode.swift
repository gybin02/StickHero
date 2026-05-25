import SpriteKit

class PlayerNode: SKSpriteNode {
    private let runFrames: [SKTexture] = (1...6).map { SKTexture(imageNamed: "player\($0)") }

    init() {
        let tex = SKTexture(imageNamed: "player1")
        super.init(texture: tex, color: .clear, size: CGSize(width: 30, height: 40))
        anchorPoint = CGPoint(x: 0.5, y: 0)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func run(to targetX: CGFloat, completion: @escaping () -> Void) {
        let distance = abs(targetX - position.x)
        let duration = TimeInterval(distance / 300)

        let move = SKAction.moveTo(x: targetX, duration: duration)
        let animate = SKAction.repeatForever(SKAction.animate(with: runFrames, timePerFrame: 0.05))

        run(animate, withKey: "run")
        run(move) {
            self.removeAction(forKey: "run")
            self.texture = self.runFrames[0]
            completion()
        }
    }

    func fall(completion: @escaping () -> Void) {
        let fallDistance: CGFloat = 600
        let fall = SKAction.moveBy(x: 0, y: -fallDistance, duration: 0.5)
        fall.timingMode = .easeIn
        run(fall) { completion() }
    }
}
