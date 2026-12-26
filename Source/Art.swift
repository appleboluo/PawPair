import AppKit

typealias Point = CGPoint
typealias Rect = CGRect

struct Art {
    let pair: CGImage
    let work: [CGImage]
    let run: [[CGImage]]
    let air, landed: CGImage

    init?(directory: URL) {
        func load(_ name: String, _ w: Int, _ h: Int) -> CGImage? {
            guard let source = CGImageSourceCreateWithURL(directory.appendingPathComponent(name+".png") as CFURL, nil),
                  let image = CGImageSourceCreateImageAtIndex(source,0,nil),
                  image.width == w, image.height == h else { return nil }
            return image
        }
        guard let portrait = load("Pair",1536,1024), let poses = load("Play",1536,1024),
              let gallop = load("Run",1254,1254),
              let stride = load("Stride",1254,1254),
              let startle = load("Startle",1254,1254),
              let motion = load("Motion",1254,1254) else { return nil }
        pair = portrait
        work = (0..<2).map { i in
            poses.cropping(to:Rect(x:i*768,y:0,width:768,height:512))!
        }
        func pose(_ x:Int, _ y:Int, _ w:Int, _ h:Int) -> CGImage {
            motion.cropping(to:Rect(x:x,y:y,width:w,height:h))!
        }
        air = pose(40,605,560,344)
        landed = pose(627,616,627,286)
        let edges = [0,290,625,901,1254]
        let extra = [0,309,612,906,1254]
        run = [0,1].map { i in
            var frames: [CGImage] = []
            for j in 0..<4 {
                for (sheet,rows) in [(gallop,edges),(stride,extra)] {
                    frames.append(sheet.cropping(to:Rect(x:i*604,y:rows[j],width:i==0 ? 604 : 650,height:rows[j+1]-rows[j]))!)
                }
            }
            frames.append(pose(i*627,0,627,309))
            frames.append(pose(i*627,309,627,294))
            let brake = Rect(x:i*627,y:0,width:i == 0 ? 665 : 627,height:540)
            frames.append(startle.cropping(to:brake)!)
            frames.append(startle.cropping(to:Rect(x:i*627,y:585,width:627,height:630))!)
            return frames
        }
    }
}

func color(_ hex: Int, _ alpha: Double = 1) -> CGColor {
    CGColor(srgbRed: Double(hex >> 16) / 255, green: Double((hex >> 8) & 255) / 255,
            blue: Double(hex & 255) / 255, alpha: alpha)
}

struct Painter {
    static let size = CGSize(width:768,height:536)
    let g: CGContext
    let art: Art

    func sprite(_ image: CGImage, _ x: Double, _ y: Double, _ w: Double, _ h: Double) {
        g.saveGState()
        g.translateBy(x:x,y:y+h)
        g.scaleBy(x:1,y:-1)
        g.draw(image,in:Rect(x:0,y:0,width:w,height:h))
        g.restoreGState()
    }

    func groundShadow() {
        g.saveGState()
        g.setShadow(offset:.zero,blur:14,color:color(0x1d1014,0.25))
        g.setFillColor(color(0x311922,0.19))
        g.fillEllipse(in:Rect(x:81,y:492,width:606,height:24))
        g.restoreGState()
    }

    func draw(_ p: Pose) {
        if let fall = p.fall {
            if fall == .air {
                g.addLines(between:[Point(x:0,y:0),Point(x:768,y:0),Point(x:768,y:461),
                                    Point(x:486,y:464),Point(x:464,y:477),Point(x:384,y:483),
                                    Point(x:343,y:536),Point(x:0,y:536)])
                g.clip()
                sprite(art.air,0,32,768,472)
            } else {
                sprite(art.landed,0,176,768,350)
            }
            return
        }
        let keyboard = p.keyboard > 0, mouse = p.pad > 0
        
        groundShadow()
        g.translateBy(x:0,y:13)
        if keyboard || mouse {
            // Keep the pair's faces together. Switch the two foreleg poses independently.
            let catFrame = p.tap > 0 ? 0 : 1
            let dogFrame = sin(12*p.time) > 0 ? 1 : 0
            let frame = keyboard ? catFrame : dogFrame
            let x = keyboard ? 421.0 : 0.0
            let span = keyboard ? 347.0 : 421.0
            if keyboard && mouse {
                sprite(art.work[catFrame],0,0,768,512)
                if catFrame != dogFrame {
                    g.saveGState()
                    g.clip(to:Rect(x:421,y:304,width:347,height:208))
                    g.setBlendMode(.copy)
                    sprite(art.work[dogFrame],0,0,768,512)
                    g.restoreGState()
                }
            } else {
                let feather = CGGradient(colorsSpace:nil,colors:[color(0),color(0,0)] as CFArray,locations:nil)!
                let center = Point(x:keyboard ? 548 : 275,y:610)
                func fadeToPaws() {
                    g.drawRadialGradient(feather,startCenter:center,startRadius:286,
                                         endCenter:center,endRadius:321,
                                         options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
                }
                g.saveGState()
                g.beginTransparencyLayer(auxiliaryInfo:nil)
                sprite(art.work[frame],0,0,768,512)
                g.saveGState()
                g.clip(to:Rect(x:x,y:287,width:span,height:225))
                g.setBlendMode(.destinationOut)
                fadeToPaws()
                g.restoreGState()
                g.saveGState()
                g.clip(to:Rect(x:x,y:287,width:span,height:225))
                g.setBlendMode(.plusLighter)
                g.beginTransparencyLayer(auxiliaryInfo:nil)
                sprite(art.pair,-9,-7,786,505)
                g.setBlendMode(.destinationIn)
                fadeToPaws()
                g.endTransparencyLayer()
                g.restoreGState()
                g.endTransparencyLayer()
                g.restoreGState()
            }
        } else {
            sprite(art.pair,-9,-4,786,510)
        }
    }

    func runner(_ r: Runner) {
        let image = art.run[r.pet][r.stride]
        // Match eye height, not the paws, as legs extend and tuck in each stride.
        let eye = [106.0,106,131,114,117,125,84,80][min(7,r.stride)]
        g.saveGState()
        if r.left { g.translateBy(x:660,y:0); g.scaleBy(x:-1,y:1) }
        if r.stride == Runner.braking {
            // The cat's forward paw extends a little past the center of the atlas.
            let split = r.pet == 0 ? 627.0 : 0
            let edge = r.pet == 0 ? 0.0 : 627
            let extra = 38.0
            g.translateBy(x:r.pet == 0 ? 64 : 79,y:4)
            g.scaleBy(x:0.8,y:0.8)
            g.addLines(between:[Point(x:edge,y:0),Point(x:split,y:0),Point(x:split,y:330),
                                Point(x:split+extra,y:418),Point(x:split+extra,y:540),Point(x:edge,y:540)])
            g.clip()
            sprite(image,0,0,Double(image.width),540)
        } else if r.stride == Runner.staring {
            sprite(image,103,-2,454,456)
        } else if r.stride >= 8 {
            sprite(image,16,r.stride == 8 ? 82 : 119,627,Double(image.height))
        } else {
            g.translateBy(x:r.pet == 0 ? 28 : 5,y:181-eye)
            // Follow the belly silhouette where a folded paw overlaps the legs.
            if r.stride == 7 || (r.stride == 1 && r.pet == 0) {
                let low = r.stride == 1 ? 255.0 : (r.pet == 0 ? 218.0 : 229.0)
                g.addLines(between:[Point(x:0,y:0),Point(x:660,y:0),Point(x:660,y:360),
                                    Point(x:526,y:360),Point(x:r.pet == 1 ? 518 : 490,y:low+3)])
                g.addCurve(to:Point(x:386,y:250),control1:Point(x:453,y:low-6),
                           control2:Point(x:425,y:251))
                g.addLine(to:Point(x:370,y:360))
                g.addLine(to:Point(x:0,y:360))
                g.clip()
            }
            sprite(image,0,0,Double(image.width),Double(image.height))
        }
        g.restoreGState()
    }
}
