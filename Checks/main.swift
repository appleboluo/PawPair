import AppKit
import ImageIO
import UniformTypeIdentifiers

var b = Behavior(Input(),now:0)
precondition(b.pose(at:5.99).phase == -1 && b.pose(at:6).phase == 0)
b.update(Input(keys:1),now:8)
precondition(b.pose(at:8.13).keyboard == 1 && b.pose(at:8).pad == 0 && b.pose(at:8).phase == -1)
b.update(Input(keys:2,mouse:3),now:8.4)
precondition(b.side == 1 && b.pose(at:8.53).pad == 1 && b.pose(at:8.4).keyboard == 1)
b.update(Input(keys:2,mouse:4),now:10)
precondition(b.pose(at:10).keyboard == 0 && b.pose(at:10.13).pad == 1)
precondition(b.pose(at:16).phase == 0 && b.pose(at:18).phase == 2)
b.update(Input(keys:2,mouse:5),now:19.5)
precondition(b.pose(at:19.5).phase == -1)
b.update(Input(keys:6,mouse:5),now:20.5)
precondition(b.pose(at:20.6).tap < 0 && b.pose(at:20.74).tap > 0)
b.update(Input(keys:6,mouse:5,pointer:Point(x:1,y:1)),now:28)
precondition(b.pose(at:28.2).pad == 1 && b.pose(at:28.2).phase == -1)
let art = Art(directory: URL(fileURLWithPath:"Assets"))!
func canvas(_ w: Int, _ h: Int, _ draw: (Painter) -> Void) -> CGImage {
    let g = CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:0,
        space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
    g.translateBy(x:0,y:Double(h))
    g.scaleBy(x:1,y:-1)
    draw(Painter(g:g,art:art))
    return g.makeImage()!
}
func save(_ image: CGImage, _ file: String) {
    let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath:file) as CFURL,UTType.png.identifier as CFString,1,nil)!
    CGImageDestinationAddImage(dest,image,nil)
    precondition(CGImageDestinationFinalize(dest))
}

let origin = Point(x:10,y:10)
var dragTest = PetDrag(at:origin,origin:origin,time:0)
_ = dragTest.track(Point(x:10,y:110),time:0.8)
precondition(dragTest.launchVelocity(at:0.81) == nil)
_ = dragTest.track(Point(x:15,y:200),time:0.9)
_ = dragTest.track(Point(x:23,y:260),time:0.94)
precondition(dragTest.launchVelocity(at:0.95) != nil)
precondition(dragTest.launchVelocity(at:1.3) == nil)
for hz in [30.0,60.0,120.0] {
    let ground = Rect(x:-1440,y:78,width:1440,height:810)
    var flight = Toss(frame:Rect(x:-340,y:490,width:210,height:147),area:ground,velocity:Point(x:680,y:1400))
    var peak = 0.0, rebound = 0.0
    for _ in 0..<Int(hz*3) {
        flight.advance(1/hz)
        precondition(ground.contains(Rect(origin:flight.origin,size:flight.size)))
        peak = max(peak,flight.origin.y)
        if flight.landings == 1 { rebound = max(rebound,flight.origin.y-ground.minY) }
    }
    precondition(peak > 700 && rebound > 5 && rebound < 60)
    precondition(flight.settled && flight.origin.y == ground.minY && flight.landings == 2)
}
let area = Rect(x:-1680,y:32,width:1680,height:954)
let chase = Chase(area:area,home:Rect(x:-314,y:44,width:304,height:212))
let idle = Behavior(Input(),now:0)
precondition(chase.actors(idle.pose(at:Behavior.idleDelay)).count == 2)
precondition(b.pose(at:28.2,chaseEnabled:false).pad == 1)
precondition(b.pose(at:20.6,chaseEnabled:false).keyboard == 1)
var left = false, right = false
for i in 0..<1140 {
    let t = Double(i)/30
    precondition(chase.actors(idle.pose(at:t+Behavior.idleDelay,chaseEnabled:false)).isEmpty)
    let actors = chase.actors(Pose(time:t,idle:t))
    if actors.count == 2 {
        let dx = abs(actors[1].center.x - actors[0].center.x)
        let dy = abs(actors[1].center.y - actors[0].center.y)
        precondition(dx > chase.width*0.54 || dy >= chase.height*0.88)
    }
    for runner in actors {
        let frame = Rect(x:runner.center.x-chase.width/2,y:runner.center.y-chase.height/2,width:chase.width,height:chase.height)
        precondition(area.insetBy(dx:-0.01,dy:-0.01).contains(frame))
        if frame.minX < -1600 { left = true }
        if frame.maxX > -100 { right = true }
    }
}
precondition(left && right)
for i in 0..<118 {
    let t = Double(i)/10
    let pair = chase.actors(Pose(time:t,idle:t))
    let dash = HomeRun(start:t,pair:pair,chase:chase)
    precondition(dash.actors(at:t+0.05).allSatisfy { $0.stride == Runner.braking })
    precondition(dash.actors(at:t+0.26).allSatisfy { $0.stride == Runner.staring })
    precondition(dash.actors(at:t+0.36).map(\.center) == pair.map(\.center))
    precondition(dash.actors(at:t+0.53).allSatisfy { $0.stride < 8 })
    precondition(dash.actors(at:t).map(\.center)==pair.map(\.center))
    precondition(dash.actors(at:t+1.01).isEmpty)
    for n in 0...60 {
        for pet in dash.actors(at:t+Double(n)/60) {
            precondition(area.insetBy(dx:chase.width/2,dy:chase.height/2).contains(pet.center)
                         || area.insetBy(dx:chase.width/2-0.1,dy:chase.height/2-0.1).contains(pet.center))
        }
    }
}
let frames = [Pose(time:1),Pose(time:1,key:0,mouse:0),Pose(time:2,key:0,side:-1),Pose(time:2,mouse:0),
              Pose(time:0,fall:.air),Pose(time:0,fall:.landed)]
save(canvas(1536,1608) { pen in
    for (i,p) in frames.enumerated() {
        pen.g.saveGState()
        pen.g.translateBy(x:Double(i%2)*768,y:Double(i/2)*536)
        pen.g.setFillColor(color(i%2 == 0 ? 0xf0f3f7 : 0x273349))
        pen.g.fill(Rect(origin:.zero,size:Painter.size))
        pen.draw(p)
        pen.g.restoreGState()
    }
},"Build/Review.png")
save(canvas(1320,8*230) { pen in
    pen.g.setFillColor(color(0x254059))
    pen.g.fill(Rect(x:0,y:0,width:1320,height:8*230))
    for i in 0..<24 {
        pen.g.saveGState()
        pen.g.translateBy(x:Double(i%4)*330,y:Double(i/4)*230)
        pen.g.scaleBy(x:0.5,y:0.5)
        pen.runner(Runner(pet:i%2,stride:i/2,left:false,center:.zero))
        pen.g.restoreGState()
    }
    for (i,pose) in frames.suffix(2).enumerated() {
        pen.g.saveGState()
        pen.g.translateBy(x:Double(i%2)*660,y:Double(i/2)*460+1380)
        pen.g.scaleBy(x:0.85,y:0.85)
        pen.draw(pose)
        pen.g.restoreGState()
    }
},"Build/Moves.png")
save(canvas(1024,1024) { pen in
    let outline = CGPath(roundedRect:Rect(x:92,y:92,width:840,height:840),cornerWidth:188,cornerHeight:188,transform:nil)
    pen.g.addPath(outline)
    pen.g.clip()
    pen.g.drawLinearGradient(CGGradient(colorsSpace:nil,colors:[color(0x61cecf),color(0x194470)] as CFArray,locations:nil)!,start:Point(x:534,y:92),end:Point(x:534,y:932),options:[])
    pen.sprite(art.pair,-322,125,1620,1080)
},"Build/Icon.png")
if !CommandLine.arguments.contains("--preview") { print("Input, idle and chase checks passed") }

if CommandLine.arguments.contains("--preview") {
    let field = Rect(x:0,y:0,width:1280,height:720)
    let home = Rect(x:937,y:0,width:292,height:204)
    let run = Chase(area:field,home:home)
    var flight = Toss(frame:Rect(x:753,y:365,width:292,height:204),area:field,velocity:Point(x:230,y:680))
    let interrupt = CommandLine.arguments.contains("--return")
    let moment = 1.95
    let chaseStart = 2.9
    let reaction = HomeRun(start:moment,pair:run.actors(Pose(time:moment,idle:chaseStart+moment)),chase:run)
    for i in 0..<(interrupt ? 260 : 1080) {
        autoreleasepool {
            let t = Double(i)/60
            var pose = Pose(time:t,idle:t-2.85)
            var location = home
            if t < 0.8 {
                location.origin = Point(x:627+126*pow(t/0.8,4), y:12+353*pow(t/0.8,4))
            } else {
                flight.advance(1.0/60)
                location.origin = flight.origin
                if !flight.settled { pose.fall = flight.pose }
            }
            var actors = Chase(area:field,home:location).actors(pose)
            if interrupt {
                location = home
                pose = t < moment ? Pose(time:t,idle:chaseStart+t) : Pose(time:t,mouse:max(0,t-moment-1))
                actors = t < moment ? run.actors(pose) : reaction.actors(at:t)
            }
            let image = canvas(1280,720) { pen in
                let g = pen.g
                g.drawLinearGradient(CGGradient(colorsSpace:nil,colors:[color(0x172f48),color(0x537c99)] as CFArray,locations:nil)!,start:.zero,end:Point(x:1280,y:720),options:[])
                if actors.isEmpty {
                    g.saveGState()
                    g.translateBy(x:location.minX,y:720-location.maxY)
                    g.scaleBy(x:home.width/768,y:home.height/536)
                    pen.draw(pose)
                    g.restoreGState()
                }
                for a in actors {
                    g.saveGState()
                    g.translateBy(x:a.center.x-run.width/2,y:720-a.center.y-run.height/2)
                    g.scaleBy(x:run.width/660,y:run.height/460)
                    pen.runner(a)
                    g.restoreGState()
                }
            }
            FileHandle.standardOutput.write(image.dataProvider!.data! as Data)
        }
    }
}

// Drive the AppKit handlers without requiring a physical trackpad on the build host.
final class ZoomEvent: NSEvent {
    var amount = -0.5
    var inertia = false
    override var magnification: CGFloat { amount }
    override var scrollingDeltaY: CGFloat { amount }
    override var momentumPhase: NSEvent.Phase { inertia ? .changed : [] }
    override var isDirectionInvertedFromDevice: Bool { false }
    override var hasPreciseScrollingDeltas: Bool { false }
}
let zoomView = PetView()
let event = ZoomEvent()
var zoom = PetZoom()
var frame = Rect(x:100,y:100,width:304,height:212)
let focus = Point(x:290,y:206)
zoomView.onZoom = { factor in
    let local = Point(x:focus.x-frame.minX,y:focus.y-frame.minY)
    if let next = zoom.apply(factor,to:frame,at:local) {
        frame.origin = next.origin
        frame.size = CGSize(width:Double(next.width),height:212.0 * Double(next.width) / 304)
    }
}
zoomView.magnify(with:event)
precondition(frame.width == 152 && frame.minX == 195 && frame.minY == 153)
event.amount = 1
zoomView.magnify(with:event)
precondition(frame == Rect(x:100,y:100,width:304,height:212))
event.amount = -1
zoomView.scrollWheel(with:event)
precondition(frame.width < 304 && frame.width > 250)
let afterScroll = frame
event.inertia = true
zoomView.scrollWheel(with:event)
precondition(frame == afterScroll)
event.inertia = false
for _ in 0..<30 { zoomView.scrollWheel(with:event) }
precondition(frame.width == 96)
event.amount = 1
for _ in 0..<30 { zoomView.scrollWheel(with:event) }
precondition(frame.width == 544)

// Verify PNG import, aspect fit and the persisted copy outside the user's library.
do {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? FileManager.default.removeItem(at:url) }
    let image = CustomPet.load(URL(fileURLWithPath:"Assets/Pair.png"))!
    try CustomPet.save(image,to:url)
    let copy = CustomPet.load(url)!
    precondition(copy.width == image.width && copy.height == image.height && image.width <= 1280)
    let box = CustomPet.frame(copy,in:CGSize(width:400,height:400))
    precondition(box.width == 400 && box.maxY == 400 && box.height < 300)
    precondition(CustomPet.load(URL(fileURLWithPath:"Info.plist")) == nil)
}
