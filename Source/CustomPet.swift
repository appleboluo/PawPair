import AppKit
import UniformTypeIdentifiers

enum CustomPet {
    static var file: URL {
        FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0]
            .appendingPathComponent("PawPair/custom.png")
    }

    static func load(_ url: URL) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL,nil),
              CGImageSourceGetType(source) as String? == UTType.png.identifier else { return nil }
        let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
            kCGImageSourceCreateThumbnailWithTransform:true, kCGImageSourceThumbnailMaxPixelSize:1280]
        return CGImageSourceCreateThumbnailAtIndex(source,0,options as CFDictionary)
    }

    static func save(_ image: CGImage, to url: URL) throws {
        try FileManager.default.createDirectory(at:url.deletingLastPathComponent(),withIntermediateDirectories:true)
        guard let data = NSBitmapImageRep(cgImage:image).representation(using:.png,properties:[:]) else {
            throw CocoaError(.fileWriteUnknown)
        }
        try data.write(to:url,options:.atomic)
    }

    static func frame(_ image: CGImage, in size: CGSize) -> Rect {
        let scale = min(size.width/Double(image.width),size.height/Double(image.height))
        let w = Double(image.width)*scale, h = Double(image.height)*scale
        return Rect(x:(size.width-w)/2,y:size.height-h,width:w,height:h)
    }
}

extension Desktop {
    func displayPet(_ image: CGImage?) {
        if chasing { stopRun() }
        view.custom = image
        view.setAccessibilityLabel(image == nil ? "猫狗同事，左边是高地猫，右边是金色边牧" : "自定义桌宠")
        behavior = Behavior(.current(),now:now)
        view.pose = Pose(time:now)
        view.needsDisplay = true
        if !panel.isVisible { show() }
    }

    @objc func importPet() {
        let picker = NSOpenPanel()
        picker.allowedContentTypes = [.png]
        picker.message = "建议选择透明背景的全身 PNG。自定义桌宠可拖动、缩放和上抛。"
        picker.prompt = "导入"
        NSApp.activate(ignoringOtherApps:true)
        guard picker.runModal() == .OK, let url = picker.url else { return }
        guard let image = CustomPet.load(url) else {
            let alert = NSAlert()
            alert.messageText = "无法读取这张图片，请换一张 PNG。"
            alert.runModal()
            return
        }
        do {
            try CustomPet.save(image,to:CustomPet.file)
            displayPet(image)
        } catch { NSAlert(error:error).runModal() }
    }

    @objc func restorePair() {
        do {
            if FileManager.default.fileExists(atPath:CustomPet.file.path) {
                try FileManager.default.removeItem(at:CustomPet.file)
            }
            displayPet(nil)
        } catch { NSAlert(error:error).runModal() }
    }
}
