//
//  Sampling.swift
//  MyApp
//
//  Created by Cintia Raquel on 02/12/26.
//

import Foundation
import CoreImage

let ciContext = CIContext()   // espaço de trabalho padrão: sRGB linear estendido
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!

/// Carrega a foto aplicando a orientação gravada nos metadados (EXIF).
func loadImage(path: String) -> CIImage? {
    CIImage(contentsOf: URL(fileURLWithPath: path),
            options: [.applyOrientationProperty: true])
}

/// Retângulo definido em frações da imagem (0 a 1).
/// ATENÇÃO: no Core Image a origem é o canto INFERIOR esquerdo, então y cresce para cima.
func region(of image: CIImage, x: Double, y: Double, w: Double, h: Double) -> CGRect {
    let e = image.extent
    return CGRect(x: e.minX + e.width * x,
                  y: e.minY + e.height * y,
                  width: e.width * w,
                  height: e.height * h)
}

/// Cor média da região, devolvida em sRGB codificado (0 a 1), pronta para o toLab.
func averageRGB(of image: CIImage, in rect: CGRect) -> (r: Double, g: Double, b: Double)? {
    guard let filter = CIFilter(name: "CIAreaAverage", parameters: [
            kCIInputImageKey: image,
            kCIInputExtentKey: CIVector(cgRect: rect)
          ]),
          let output = filter.outputImage else { return nil }

    var px = [UInt8](repeating: 0, count: 4)
    ciContext.render(output, toBitmap: &px, rowBytes: 4,
                     bounds: output.extent,
                     format: .RGBA8,
                     colorSpace: srgb)
    return (Double(px[0]) / 255, Double(px[1]) / 255, Double(px[2]) / 255)
}

/// Salva o recorte da região em PNG, para você ver o que foi medido.
func saveCrop(of image: CIImage, in rect: CGRect, to path: String) {
    let cropped = image.cropped(to: rect)
    try? ciContext.writePNGRepresentation(of: cropped,
                                          to: URL(fileURLWithPath: path),
                                          format: .RGBA8,
                                          colorSpace: srgb)
}

/// Imagem de uma cor só (100 x 100), a partir de um hex.
func solidImage(hex: UInt32) -> CIImage {
    let c = rgb(hex: hex)
    let color = CIColor(red: CGFloat(c.r), green: CGFloat(c.g), blue: CGFloat(c.b),
                        alpha: 1, colorSpace: srgb)!
    return CIImage(color: color).cropped(to: CGRect(x: 0, y: 0, width: 100, height: 100))
}

/// Imagem metade preta, metade branca (100 x 100), para o teste de gama.
func blackWhiteImage() -> CIImage {
    let black = CIImage(color: CIColor(red: 0, green: 0, blue: 0, alpha: 1, colorSpace: srgb)!)
        .cropped(to: CGRect(x: 0, y: 0, width: 50, height: 100))
    let white = CIImage(color: CIColor(red: 1, green: 1, blue: 1, alpha: 1, colorSpace: srgb)!)
        .cropped(to: CGRect(x: 50, y: 0, width: 50, height: 100))
    return white.composited(over: black)
}

/// Imprime RGB (0 a 255) e Lab de uma cor medida.
func report(_ label: String, _ rgb: (r: Double, g: Double, b: Double)) {
    let lab = toLab(r: rgb.r, g: rgb.g, b: rgb.b)
    print(label)
    print(String(format: "  RGB 0-255: %.0f %.0f %.0f", rgb.r * 255, rgb.g * 255, rgb.b * 255))
    print(String(format: "  Lab: L=%.1f a=%.1f b=%.1f", lab.l, lab.a, lab.b))
}

/// Ranking contra o mini catálogo do POC 1.
func rank(_ n: Int, _ rgb: (r: Double, g: Double, b: Double)) {
    let skin = toLab(r: rgb.r, g: rgb.g, b: rgb.b)
    let ranked = miniCatalog
        .map { ($0, deltaE(skin, $0.lab)) }
        .sorted { $0.1 < $1.1 }
        .prefix(n)
    for (shade, d) in ranked {
        print("  \(shade.brand) \(shade.name)  ΔE=\(String(format: "%.1f", d))")
    }
}
