import AppKit

/// Capture the exact interruption point once, even if the mouse keeps moving.
struct HomeRun {
    let start: Double
    let pair: [Runner]
    let chase: Chase
    let duration: Double
    static let brake = 0.11
    static let pause = 0.43

    init(start: Double, pair: [Runner], chase: Chase) {
        self.start = start
        self.pair = pair
        self.chase = chase
        let farthest = pair.map { hypot($0.center.x-chase.home.midX,$0.center.y-chase.home.midY) }.max() ?? 0
        duration = min(0.57,max(0.28,0.21+farthest/3800))
    }

    func actors(at t: Double) -> [Runner] {
        let elapsed = t-start
        if elapsed >= Self.pause+duration { return [] }
        let home = chase.home
        let pad = chase.area.insetBy(dx:chase.width/2,dy:chase.height/2)
        return pair.map { actor in
            let cat = actor.pet == 0
            let delay = cat ? 0.0 : 0.033
            let beat = elapsed - delay
            if beat < Self.pause {
                // Brace, then look straight out of the screen. Hold still before bolting.
                let hop = sin(.pi*clamp(beat/0.18))
                let y = min(pad.maxY,actor.center.y + hop*min(14,chase.height*0.09))
                return Runner(pet:actor.pet,stride:beat < Self.brake ? Runner.braking : Runner.staring,
                              left:actor.left,center:Point(x:actor.center.x,y:y))
            }
            let dest = Point(x:min(pad.maxX,max(pad.minX,home.midX+(cat ? -0.21 : 0.21)*home.width)),
                             y:min(pad.maxY,max(pad.minY,home.minY+chase.height*(cat ? 0.51 : 0.91))))
            let dx = dest.x-actor.center.x, dy = dest.y-actor.center.y
            let running = beat-Self.pause
            let u = clamp(running/(duration-delay))
            let progress = 0.42*u+0.58*ease(u)
            let stride = running < 0.04 ? 8 : (u > 0.95 ? 9 : Int(running*40+6)%8)
            let arc = sin(.pi*progress) * chase.height * (cat ? -0.20 : 0.52)
            let y = actor.center.y + dy*progress + arc
            return Runner(pet:actor.pet,stride:stride,left:dx < 0,
                          center:Point(x:actor.center.x+dx*progress,y:min(pad.maxY,max(pad.minY,y))))
        }
    }
}
