import AppKit

typealias Point = CGPoint
typealias Rect = CGRect


struct Runner {
    static let braking = 10
    static let staring = 11
    let pet: Int
    let stride: Int
    let left: Bool
    var center: Point
}

struct Chase {
    let area: Rect
    let home: Rect
    var width: Double { floor(min(home.width*0.79, area.width*0.32, area.height*0.44)) }
    var height: Double { floor(width*460/660) }
    static let duration = 11.8

    // One smooth traversal between two turns. Horizontal speed goes to zero at
    // each end, while a shared vertical tangent carries the pet through the bend.
    func route(_ progress: Double, pet: Int, alternate: Bool) -> Point {
        let inset = area.insetBy(dx:width/2+3,dy:height*1.03)
        let startX = home.midX
        let startY = home.minY + height*0.53
        let flip = home.midX < area.midX
        func point(_ x: Double,_ y: Double) -> Point {
            Point(x:inset.minX+(flip ? 1-x : x)*inset.width,y:inset.minY+y*inset.height)
        }
        let start = Point(x:min(inset.maxX,max(inset.minX,startX)),
                          y:min(inset.maxY,max(inset.minY,startY)))
        let path = [start,point(0,alternate ? 0.70 : 0.19),point(0.98,alternate ? 0.14 : 0.77),
                    point(0.03,alternate ? 0.44 : 0.88),point(0.94,alternate ? 0.89 : 0.22),
                    point(0.15,0.4),start]
        let u = clamp(progress)*6
        let k = min(5,Int(u))
        let a = path[k], b = path[k+1]
        let f = u-Double(k)
        let dx = 0.5-0.5*cos(.pi*f)
        let m0 = k == 0 ? 0 : (b.y-path[k-1].y)*0.55
        let m1 = k == 5 ? 0 : (path[k+2].y-a.y)*0.55
        let y = a.y + (b.y-a.y)*ease(f) + f*(1-f)*((1-f)*m0-f*m1)
        return Point(x:a.x+(b.x-a.x)*dx, y:y)
    }

    func actors(_ p: Pose) -> [Runner] {
        let t = p.phase
        guard t >= 0, t < Self.duration else { return [] }
        let alt = Int(p.idle/Behavior.cycle) % 2 != 0
        let course = Self.duration-0.8
        let pet = 0
        let u = clamp((t-0.21)/course)
        let segment = u*6
        let k = min(5,Int(segment))
        let f = segment-Double(k)
        let a = route(Double(k)/6,pet:pet,alternate:alt)
        let b = route(Double(k+1)/6,pet:pet,alternate:alt)
        let distance = hypot(b.x-a.x,b.y-a.y)
        // A shorter stride near a turn, with the same continuous phase at both ends.
        let cycles = min(7,max(2,(distance/(width*1.25)).rounded()))
        let phase = cycles*(0.38*f+0.62*(0.5-0.5*cos(.pi*f)))
        let stride: Int
        if u == 0 || u == 1 { stride = 9 }
        else if min(f,1-f)*course/6 < 0.115 { stride = 8 }
        else { stride = Int(phase*8+6)%8 }
        var pos = route(u,pet:pet,alternate:alt)
        let gallop = (1-cos(phase*2 * .pi))*0.5
        pos.y += height*0.067*gallop
        return [Runner(pet:pet,stride:stride,left:b.x<a.x,center:pos)]
    }
}

extension PetSheet {
    static func frame(_ image: CGImage, in size: CGSize) -> Rect {
        let scale = min(size.width/Double(image.width),size.height/Double(image.height))
        let w = Double(image.width)*scale, h = Double(image.height)*scale
        return Rect(x:(size.width-w)/2,y:size.height-h,width:w,height:h)
    }
    func sprite(_ pose: Pose, runner: Runner?) -> CGImage {
        if let runner { return frames[runner.stride >= 9 ? 0 : 4 + runner.stride/4%2] }
        return frames[pose.keyboard > 0 && pose.key <= pose.mouse ? (pose.tap > 0 ? 1 : 2) : pose.pad > 0 ? 3 : 0]
    }
}
