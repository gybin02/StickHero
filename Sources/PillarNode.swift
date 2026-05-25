import SpriteKit

class PillarNode: SKNode {
    let pillarWidth: CGFloat
    private let pillarHeight: CGFloat

    init(pillarWidth: CGFloat, pillarHeight: CGFloat, rewardWidth: CGFloat) {
        self.pillarWidth = pillarWidth
        self.pillarHeight = pillarHeight
        super.init()

        // Main pillar body - random texture from zhuzi1-3
        let texName = "zhuzi\(Int.random(in: 1...3))"
        let body = SKSpriteNode(imageNamed: texName)
        body.size = CGSize(width: pillarWidth, height: pillarHeight)
        body.anchorPoint = CGPoint(x: 0.5, y: 0)
        body.position = .zero
        addChild(body)

        // Reward zone (red center marker)
        let reward = SKSpriteNode(imageNamed: "red")
        reward.size = CGSize(width: rewardWidth, height: 4)
        reward.anchorPoint = CGPoint(x: 0.5, y: 0)
        reward.position = CGPoint(x: 0, y: pillarHeight - 4)
        reward.zPosition = 1
        addChild(reward)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
