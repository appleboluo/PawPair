import AppKit

private let prefs = UserDefaults.standard

struct PetZoom {
    static let limits = 96...544
    private var fraction = 0.0

    mutating func apply(_ factor: Double, to frame: Rect, at pointer: Point) -> (width: Int, origin: Point)? {
        guard factor.isFinite, factor > 0, frame.width > 0 else { return nil }
        let target = min(Double(Self.limits.upperBound),
                         max(Double(Self.limits.lowerBound), (frame.width + fraction) * factor))
        let w = target.rounded()
        fraction = target - w
        guard w != frame.width else { return nil }
        let change = 1 - w/frame.width
        return (Int(w), Point(x:frame.minX + pointer.x*change, y:frame.minY + pointer.y*change))
    }
}

final class PetView: NSView {
    var art: Art?
    var custom: CGImage?
    var pose = Pose(time:0)
    var runner: Runner?
    var onMove: ((Point?) -> Void)?
    var onZoom: ((Double) -> Void)?
    var drag: PetDrag?
    var dragging: Bool { drag != nil }
    override var isFlipped: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        guard let art, let g = NSGraphicsContext.current?.cgContext else { return }
        g.clear(bounds)
        if let custom {
            let box = CustomPet.frame(custom,in:bounds.size)
            g.interpolationQuality = .high
            Painter(g:g,art:art).sprite(custom,box.minX,box.minY,box.width,box.height)
            return
        }
        if let runner {
            g.scaleBy(x:bounds.width/660,y:bounds.height/460)
            Painter(g:g,art:art).runner(runner)
            return
        }
        let scale = bounds.width / Painter.size.width
        g.scaleBy(x:scale,y:scale)
        Painter(g:g,art:art).draw(pose)
    }

    override func mouseDown(with event: NSEvent) {
        guard let window else { return }
        drag = PetDrag(at:window.convertPoint(toScreen:event.locationInWindow),origin:window.frame.origin,time:event.timestamp)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let window else { return }
        let cursor = window.convertPoint(toScreen:event.locationInWindow)
        if let pt = drag?.track(cursor,time:event.timestamp) { window.setFrameOrigin(pt) }
    }

    override func mouseUp(with event: NSEvent) {
        guard let drag else { return }
        self.drag = nil
        onMove?(drag.launchVelocity(at:event.timestamp))
    }

    override func scrollWheel(with event: NSEvent) {
        guard event.momentumPhase.isEmpty, event.scrollingDeltaY != 0 else { return }
        let delta = event.scrollingDeltaY * (event.isDirectionInvertedFromDevice ? -1 : 1)
        let step = event.hasPreciseScrollingDeltas ? 0.004 : 0.09
        onZoom?(exp(max(-0.25, min(0.25, delta * step))))
    }

    override func magnify(with event: NSEvent) {
        onZoom?(max(0.1, 1 + event.magnification))
    }

    func overPet(_ point: NSPoint) -> Bool {
        let p = convert(point,from:nil)
        if let custom { return CustomPet.frame(custom,in:bounds.size).contains(p) }
        let scale = bounds.width/Painter.size.width
        let x = p.x/scale, y = p.y/scale
        return (100...650).contains(x) && (144...505).contains(y)
            || (345...552).contains(x) && (70...150).contains(y)
    }
}

final class Desktop: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let panel = NSPanel(contentRect: .zero, styleMask:[.borderless,.nonactivatingPanel],
                        backing:.buffered, defer:false)
    let view = PetView()
    var runners: [(NSPanel,PetView)] = []
    var chaseEnabled = prefs.object(forKey:"chaseEnabled") as? Bool ?? true
    var chasing = false
    var dash: HomeRun?
    var toss: Toss?
    var lastPhysicsTime = 0.0
    let menu = NSMenu()
    var item: NSStatusItem!
    var timer: Timer?
    let start = ProcessInfo.processInfo.systemUptime
    var now: Double { ProcessInfo.processInfo.systemUptime - start }
    var behavior = Behavior(.current(),now:0)
    var lastDraw = -1.0
    var through: Bool {
        get { prefs.bool(forKey:"through") }
        set { prefs.set(newValue,forKey:"through") }
    }
    var zoom = PetZoom()
    let widths = [96,160,224,304,416,544]
    var width: Int {
        get { let w = prefs.integer(forKey:"width"); return PetZoom.limits.contains(w) ? w : 304 }
        set { prefs.set(newValue,forKey:"width") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let url = Bundle.main.resourceURL, let art = Art(directory:url) else {
            let alert = NSAlert()
            alert.messageText = "找不到猫狗素材，请重新安装「猫狗同事」。"
            alert.runModal()
            NSApp.terminate(nil)
            return
        }
        view.art = art
        view.setAccessibilityElement(true)
        view.setAccessibilityRole(.image)
        view.custom = CustomPet.load(CustomPet.file)
        view.setAccessibilityLabel(view.custom == nil ? "猫狗同事，左边是高地猫，右边是金色边牧" : "自定义桌宠")
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.isReleasedWhenClosed = false
        panel.hasShadow = false
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.ignoresCycle]
        panel.isMovableByWindowBackground = false
        panel.contentView = view
        for _ in 0..<2 {
            let w = NSPanel(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
            w.backgroundColor = .clear
            w.isOpaque = false
            w.hasShadow = false
            w.ignoresMouseEvents = true
            w.level = panel.level
            w.hidesOnDeactivate = false
            w.collectionBehavior = panel.collectionBehavior
            let pet = PetView()
            pet.art = art
            w.contentView = pet
            runners.append((w,pet))
        }
        view.onMove = { [weak self] velocity in self?.release(velocity) }
        view.onZoom = { [weak self] factor in
            guard let self, !self.through, !self.chasing, self.toss == nil, !self.view.dragging else { return }
            self.behavior.lastInput = self.now
            let pointer = self.panel.mouseLocationOutsideOfEventStream
            guard let size = self.zoom.apply(factor, to:self.panel.frame, at:pointer) else { return }
            self.width = size.width
            self.place(at:size.origin)
        }
        view.setAccessibilityHelp("鼠标滚轮或触控板双指捏合调整大小，也可以使用菜单栏的爪印菜单。")
        item = NSStatusBar.system.statusItem(withLength:NSStatusItem.squareLength)
        let icon = NSImage(systemSymbolName:"pawprint.fill",accessibilityDescription:"猫狗同事")
        icon?.isTemplate = true
        item.button?.image = icon
        item.button?.toolTip = "猫狗同事"
        menu.delegate = self
        item.menu = menu
        view.menu = menu
        let saved = prefs.string(forKey:"position").map(NSPointFromString)
        place(at:saved)
        show()
    }

    func release(_ velocity: Point?) {
        behavior = Behavior(.current(),now:now)
        place(at:panel.frame.origin)
        if let velocity, let screen = panel.screen {
            toss = Toss(frame:panel.frame,area:screen.visibleFrame,velocity:velocity)
            lastPhysicsTime = now
        }
        tick()
    }

    func place(at origin: NSPoint?) {
        toss = nil
        if chasing { stopRun() }
        guard let main = NSScreen.main else { return }
        let w = CGFloat(width)
        let h = w * Painter.size.height / Painter.size.width
        let screen = origin.flatMap { pt in
            NSScreen.screens.first { $0.frame.contains(NSPoint(x:pt.x+w/2,y:pt.y+h/2)) }
        }
        let area = (screen ?? main).visibleFrame
        let x = screen == nil ? area.maxX - w - 8 : origin!.x
        let y = screen == nil ? area.minY + 4 : origin!.y
        let frame = NSRect(x:max(area.minX,min(area.maxX-w,x)), y:max(area.minY,min(area.maxY-h,y)),width:w,height:h)
        panel.setFrame(frame,display:true)
        view.needsDisplay = true
        prefs.set(NSStringFromPoint(frame.origin),forKey:"position")
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        place(at:panel.frame.origin)
    }

    func show() {
        behavior = Behavior(.current(),now:now)
        lastDraw = -1
        panel.orderFrontRegardless()
        tick()
        let timer = Timer(timeInterval:1.0/60,repeats:true) { [weak self] _ in self?.tick() }
        timer.tolerance = 0.001
        RunLoop.main.add(timer,forMode:.common)
        self.timer = timer
    }

    func tick() {
        let t = now
        if view.custom == nil { behavior.update(.current(),now:t) }
        if var motion = toss {
            motion.advance(t-lastPhysicsTime)
            lastPhysicsTime = t
            panel.setFrameOrigin(motion.origin)
            panel.ignoresMouseEvents = true
            if !motion.settled {
                toss = motion
                if view.pose.fall != motion.pose {
                    view.pose = Pose(time:t,fall:motion.pose)
                    view.needsDisplay = true
                }
                return
            }
            place(at:motion.origin)
            behavior = Behavior(.current(),now:t)
        }
        if view.custom != nil {
            if !view.dragging {
                let ignore = through || !view.overPet(panel.mouseLocationOutsideOfEventStream)
                if panel.ignoresMouseEvents != ignore { panel.ignoresMouseEvents = ignore }
            }
            return
        }
        if view.dragging { behavior.lastInput = t }
        var pose = behavior.pose(at:t,chaseEnabled:chaseEnabled)
        if !view.dragging, let area = panel.screen?.visibleFrame ?? NSScreen.main?.visibleFrame {
            let chase = Chase(area:area,home:panel.frame)
            if chasing && dash == nil && behavior.mouseTime == t {
                let current = runners.compactMap { $0.1.runner }
                if current.count == 2 { dash = HomeRun(start:t,pair:current,chase:chase) }
            }
            let actors = dash?.actors(at:t) ?? chase.actors(pose)
            if !actors.isEmpty {
                if !chasing {
                    panel.ignoresMouseEvents = true
                    panel.alphaValue = 0
                    chasing = true
                }
                for actor in actors {
                    let (w,pet) = runners[actor.pet]
                    let bounds = Rect(x:actor.center.x-chase.width/2,y:actor.center.y-chase.height/2,
                                      width:chase.width,height:chase.height)
                    let previous = pet.runner
                    pet.runner = actor
                    if w.frame.size != bounds.size { w.setFrame(bounds,display:true) }
                    else { w.setFrameOrigin(bounds.origin) }
                    if !w.isVisible { w.orderFrontRegardless() }
                    if previous?.stride != actor.stride || previous?.left != actor.left { pet.needsDisplay = true }
                }
                return
            }
            if chasing {
                if dash != nil {
                    behavior.mouseTime = t
                    behavior.lastInput = t
                    pose = behavior.pose(at:t,chaseEnabled:chaseEnabled)
                }
                stopRun()
                lastDraw = -1
            }
            let ignore = through || !view.overPet(panel.mouseLocationOutsideOfEventStream)
            if panel.ignoresMouseEvents != ignore { panel.ignoresMouseEvents = ignore }
        }
        let old = view.pose
        let changed = old.fall != nil ||
            pose.keyboard != old.keyboard || pose.pad != old.pad ||
            (pose.keyboard > 0 && (pose.tap > 0) != (old.tap > 0)) ||
            (pose.pad > 0 && (sin(pose.time*12) > 0) != (sin(old.time*12) > 0))
        guard changed || lastDraw < 0 else { return }
        view.pose = pose
        view.needsDisplay = true
        lastDraw = t
    }

    func stopRun() {
        dash = nil
        for (w,_) in runners { w.orderOut(nil) }
        panel.alphaValue = 1
        chasing = false
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        @discardableResult
        func add(_ title: String, _ action: Selector, checked: Bool = false) -> NSMenuItem {
            let entry = menu.addItem(withTitle:title,action:action,keyEquivalent:"")
            entry.target = self
            entry.state = checked ? .on : .off
            return entry
        }
        menu.addItem(withTitle:"猫狗同事",action:nil,keyEquivalent:"")
        add(panel.isVisible ? "隐藏桌宠" : "显示桌宠",#selector(toggle))
        add("导入宠物图片…",#selector(importPet))
        if view.custom != nil {
            add("恢复内置猫狗",#selector(restorePair))
        } else {
            add("空闲时跑酷",#selector(toggleChase),checked:chaseEnabled).toolTip = "关闭后，猫狗会留在原位，仍会响应键盘和鼠标。"
        }
        add("鼠标穿透",#selector(pass),checked:through).toolTip = "开启后可以点击桌宠背后的窗口，关闭后可拖动和缩放桌宠。"
        add("回到右下角",#selector(reset))
        menu.addItem(.separator())
        menu.addItem(withTitle:through ? "关闭鼠标穿透后可直接缩放" : "指向猫狗，滚轮或双指捏合缩放",action:nil,keyEquivalent:"")
        for (w,title) in zip(widths,["极小","迷你","小号","标准","大号","特大"]) {
            add(title,#selector(resize(_:)),checked:width == w).tag = w
        }
        menu.addItem(.separator())
        add("退出猫狗同事",#selector(quit))
    }

    @objc func toggle() {
        if panel.isVisible {
            stopRun()
            if let motion = toss { place(at:motion.origin) }
            timer?.invalidate()
            timer = nil
            panel.orderOut(nil)
        } else { show() }
    }
    @objc func toggleChase() {
        chaseEnabled.toggle()
        prefs.set(chaseEnabled,forKey:"chaseEnabled")
        behavior.lastInput = now
        if chasing { stopRun() }
        if timer != nil { tick() }
    }
    @objc func pass() { through.toggle() }
    @objc func reset() { place(at:nil); if !panel.isVisible { show() } }
    @objc func resize(_ sender:NSMenuItem) {
        let old = panel.frame
        zoom = PetZoom()
        width = sender.tag
        place(at:Point(x:old.maxX-CGFloat(width),y:old.minY))
        if !panel.isVisible { show() }
    }
    @objc func quit() { NSApp.terminate(nil) }
}
