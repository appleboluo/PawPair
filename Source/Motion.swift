import AppKit

/// Sample the cursor instead of the window, which stops moving at the menu bar.
struct PetDrag {
    let offset: Point
    let start: Point
    private var samples: [(time: Double, p: Point)]

    init(at point: Point, origin: Point, time: Double) {
        start = point
        offset = Point(x:point.x-origin.x, y:point.y-origin.y)
        samples = [(time,point)]
    }

    mutating func track(_ point: Point, time: Double) -> Point {
        samples.append((time,point))
        while samples.count > 2 && samples[1].time < time-0.13 { samples.removeFirst() }
        return Point(x:point.x-offset.x,y:point.y-offset.y)
    }

    func launchVelocity(at time: Double) -> Point? {
        guard let end = samples.last, let first = samples.first,
              time-end.time < 0.22, end.p.y-start.y > 36 else { return nil }
        let dt = max(0.025,end.time-first.time)
        let vy = (end.p.y-first.p.y)/dt
        guard vy > 460 else { return nil }
        return Point(x:max(-720,min(720,(end.p.x-first.p.x)/dt*0.45)), y:min(1520,vy*0.68))
    }
}

struct Toss {
    let area: Rect
    let size: CGSize
    var origin: Point
    var velocity: Point
    private(set) var landings = 0
    private var rest = 0.0
    var settled: Bool { rest >= 0.42 }
    var pose: FallPose { landings == 0 ? .air : .landed }

    init(frame: Rect, area: Rect, velocity: Point) {
        self.area = area
        size = frame.size
        origin = frame.origin
        self.velocity = velocity
    }

    mutating func advance(_ interval: Double) {
        // Small substeps keep the bounce height stable even if a display frame is late.
        var left = min(0.1,interval)
        while left > 0 {
            let dt = min(left,1.0/240)
            left -= dt
            if landings >= 2 { rest += dt; continue }
            let gravity = max(2300,area.height*3.8)
            origin.x += velocity.x*dt
            origin.y += velocity.y*dt - 0.5*gravity*dt*dt
            velocity.y -= gravity*dt
            let right = area.maxX-size.width, top = area.maxY-size.height
            if origin.x < area.minX || origin.x > right {
                origin.x = min(right,max(area.minX,origin.x))
                velocity.x *= -0.38
            }
            if origin.y > top {
                origin.y = top
                velocity.y = min(0,-velocity.y*0.12)
            }
            if origin.y <= area.minY && velocity.y < 0 {
                origin.y = area.minY
                landings += 1
                velocity.x *= 0.32
                velocity.y = landings == 1 ? -velocity.y*0.22 : 0
            }
        }
    }
}

enum FallPose { case air, landed }
