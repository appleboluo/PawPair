import AppKit

struct Input: Equatable {
    var keys: UInt32 = 0
    var mouse: UInt32 = 0

    var pointer: CGPoint = .zero

    static func current() -> Input {
        // Read aggregate keyboard activity only. No event tap or key codes.
        func count(_ type: CGEventType) -> UInt32 {
            CGEventSource.counterForEventType(.combinedSessionState, eventType: type)
        }
        let mouse: [CGEventType] = [.scrollWheel, .leftMouseDown, .rightMouseDown, .otherMouseDown]
        return Input(keys: count(.keyDown), mouse: mouse.reduce(0) { $0 &+ count($1) }, pointer: NSEvent.mouseLocation)
    }
}

func clamp(_ x: Double) -> Double { min(1, max(0, x)) }
func ease(_ x: Double) -> Double {
    let t = clamp(x)
    return t * t * (3 - 2 * t)
}

struct Behavior {
    static let idleDelay = 6.0
    static let cycle = 19.0
    var previous: Input
    var lastInput: Double
    var keyTime = -100.0
    var mouseTime = -100.0
    var side = 1.0
    var burst = false
    var keyStart = -100.0
    

    init(_ input: Input, now: Double) {
        previous = input
        lastInput = now
    }

    mutating func update(_ input: Input, now: Double) {
        if input != previous {
            lastInput = now
            if input.keys != previous.keys {
                if now - keyTime > 1.35 { keyStart = now }
                burst = input.keys &- previous.keys > 1 || now - keyTime < 0.56
                side = -side
                keyTime = now
            }
            if input.mouse != previous.mouse || input.pointer != previous.pointer {
                mouseTime = now
            }
            previous = input
        }
    }

    func pose(at now: Double, chaseEnabled: Bool = true) -> Pose {
        Pose(time: now, key: now - keyTime, mouse: now - mouseTime, side: side,
             idle: chaseEnabled ? now - (lastInput + Self.idleDelay) : -1, burst: burst,
             keyStart: now - keyStart)
    }
}

struct Pose {
    var time: Double
    var fall: FallPose?
    var key: Double = 100
    var mouse: Double = 100
    var side: Double = 1
    var idle: Double = -1
    var burst = false
    var keyStart: Double = 100
    var tap: Double {
        if burst { return cos(keyStart*25) * ease((0.68-key)/0.28) }
        return side * (key < 0.16 ? 1 : -1)
    }
    var keyboard: Double { key < 1.35 ? 1 : 0 }
    var pad: Double { mouse < 1.1 ? 1 : 0 }
    var phase: Double { idle < 0 ? -1 : idle.truncatingRemainder(dividingBy:Behavior.cycle) }
}
