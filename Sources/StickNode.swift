import SpriteKit

class StickNode: SKSpriteNode {
    private let maxLength: CGFloat
    private(set) var length: CGFloat = 0
    private var isGrowing = true

    init(maxLength: CGFloat) {
        self.maxLength = maxLength
        super.init(texture: nil, color: .black, size: CGSize(width: 4, height: 0))
        anchorPoint = CGPoint(x: 0.5, y: 0)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func grow(by amount: CGFloat) {
        guard isGrowing, length < maxLength else { return }
        length = min(length + amount, maxLength)
        size.height = length
    }

    func stopGrowing() {
        isGrowing = false
    }

    func rotate(completion: @escaping () -> Void) {
        let rotate = SKAction.rotate(byAngle: -.pi / 2, duration: 0.3)
        rotate.timingMode = .easeIn
        run(rotate) { completion() }
    }
}
