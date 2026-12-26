import AppKit
import UniformTypeIdentifiers

struct PetSheet {
    let frames: [CGImage]

    static func read(_ data: Data) throws -> CGImage {
        let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
            kCGImageSourceCreateThumbnailWithTransform:true, kCGImageSourceThumbnailMaxPixelSize:2048]
        guard data.count <= 32_000_000,
              let source = CGImageSourceCreateWithData(data as CFData,nil),
              let image = CGImageSourceCreateThumbnailAtIndex(source,0,options as CFDictionary)
        else { throw PetError("请选择 32 MB 以内的有效图片。") }
        return image
    }

    init(_ image: CGImage) throws {
        let w = image.width, h = image.height
        guard w >= 360, h >= 240, abs(Double(w)/Double(h)-1.5) <= 0.19,
              let g = CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,
                                space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue),
              let bytes = g.data?.assumingMemoryBound(to:UInt8.self)
        else { throw PetError("请选择横向 3 列 2 行的动作图。") }
        g.draw(image,in:CGRect(x:0,y:0,width:w,height:h))
        // Remove the green matte, retaining partially transparent fur at the edges.
        for p in stride(from:0,to:w*h*4,by:4) {
            let peak = Int(max(bytes[p],bytes[p+2]))
            let excess = Int(bytes[p+1])-peak
            if excess > 18 {
                let factor = max(0,105-excess)
                bytes[p+1] = UInt8(peak+8)
                for i in p...p+3 { bytes[i] = UInt8(Int(bytes[i])*factor/87) }
            }
        }
        guard let clear = g.makeImage() else { throw PetError("无法读取动作图。") }
        frames = try (0..<6).map { i in
            let x0 = i%3*w/3, x1 = (i%3+1)*w/3, y0 = i/3*h/2, y1 = (i/3+1)*h/2
            var l = x1, r = x0, t = y1, b = y0, count = 0
            for y in y0..<y1 {
                for x in x0..<x1 where bytes[(y*w+x)*4+3] >= 100 {
                    l = min(l,x); r = max(r,x); t = min(t,y); b = max(b,y)
                    count += 1
                }
            }
            l = max(l-2,x0); t = max(t-2,y0)
            let fill = Double(count)/Double((x1-x0)*(y1-y0))
            guard (0.04...0.88).contains(fill),
                  let frame = clear.cropping(to:CGRect(x:l,y:t,width:min(x1,r+3)-l,height:min(y1,b+3)-t))
            else { throw PetError("第 \(i+1) 格没有识别到完整宠物。请用纯绿底或透明底重新生成。") }
            return frame
        }
    }

}

struct PetError: LocalizedError {
    var errorDescription: String?
    init(_ message: String) { errorDescription = message }
}
