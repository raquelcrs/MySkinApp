//
//  FaceAnalysis.swift
//  MyApp
//
//  Created by Cintia Raquel on 02/12/26.
//
import Foundation
import CoreImage
import CoreGraphics
import ImageIO
import Vision

// ---------- Parâmetros para ajustar ----------
let ladoRelativo: CGFloat = 0.14      // lado do quadrado, como fração da largura do rosto
let bochechaDesce: CGFloat = 0.45     // 0 = base do olho, 1 = topo da boca
let testaSobe: CGFloat = 0.40         // 0 = topo da sobrancelha, 1 = topo da caixa do rosto
let queixoDesce: CGFloat = 0.55       // 0 = base da boca, 1 = ponto mais baixo do queixo

// ---------- Tipos ----------
struct RegiaoNomeada {
    let nome: String
    let rect: CGRect
}

struct AnaliseDoRosto {
    let caixa: CGRect              // caixa do rosto, em pixels
    let regioes: [RegiaoNomeada]   // regiões de pele, em pixels
    let pontos: [CGPoint]          // landmarks usados, em pixels (para depuração)
    let yawGraus: Double?
    let rollGraus: Double?
}

// ---------- Detecção ----------
func detectarRostos(em image: CIImage) -> [VNFaceObservation] {
    let request = VNDetectFaceLandmarksRequest()
//    request.usesCPUOnly = true   // força a CPU, sem GPU nem Neural Engine

    let handler = VNImageRequestHandler(ciImage: image, orientation: .up, options: [:])
    do {
        try handler.perform([request])
    } catch {
        print("Erro no Vision:", error)
        return []
    }
    return (request.results as? [VNFaceObservation]) ?? []
}

// ---------- Auxiliares ----------
/// Pontos de uma região de landmark, já convertidos para pixels da imagem.
func pontos(_ region: VNFaceLandmarkRegion2D?, _ tamanho: CGSize) -> [CGPoint] {
    region?.pointsInImage(imageSize: tamanho) ?? []
}

func centro(_ pts: [CGPoint]) -> CGPoint? {
    guard !pts.isEmpty else { return nil }
    let sx = pts.reduce(CGFloat(0)) { $0 + $1.x }
    let sy = pts.reduce(CGFloat(0)) { $0 + $1.y }
    return CGPoint(x: sx / CGFloat(pts.count), y: sy / CGFloat(pts.count))
}

func quadrado(centro c: CGPoint, lado: CGFloat) -> CGRect {
    CGRect(x: c.x - lado / 2, y: c.y - lado / 2, width: lado, height: lado)
}

// ---------- Cálculo das regiões ----------
func analisar(_ obs: VNFaceObservation, em image: CIImage) -> AnaliseDoRosto? {
    let tam = image.extent.size
    let caixa = VNImageRectForNormalizedRect(obs.boundingBox, Int(tam.width), Int(tam.height))
    guard let lm = obs.landmarks else { return nil }

    let olhoA = pontos(lm.leftEye, tam)
    let olhoB = pontos(lm.rightEye, tam)
    let sobrancelhas = pontos(lm.leftEyebrow, tam) + pontos(lm.rightEyebrow, tam)
    let labios = pontos(lm.outerLips, tam)
    let contorno = pontos(lm.faceContour, tam)

    guard let cA = centro(olhoA), let cB = centro(olhoB),
          !sobrancelhas.isEmpty, !labios.isEmpty, !contorno.isEmpty else { return nil }

    // Em vez de confiar em "esquerdo/direito" do Vision, ordenamos pela posição na imagem.
    let (olhoEsq, olhoDir) = cA.x < cB.x ? (olhoA, olhoB) : (olhoB, olhoA)
    let cEsq = cA.x < cB.x ? cA : cB
    let cDir = cA.x < cB.x ? cB : cA

    let lado = caixa.width * ladoRelativo

    let bocaTopo = labios.map(\.y).max()!
    let bocaBase = labios.map(\.y).min()!

    // Bochechas: abaixo do centro de cada olho, entre a base do olho e o topo da boca
    func bochecha(_ olho: [CGPoint], _ c: CGPoint) -> CGRect {
        let baseOlho = olho.map(\.y).min()!
        let y = baseOlho - bochechaDesce * (baseOlho - bocaTopo)
        return quadrado(centro: CGPoint(x: c.x, y: y), lado: lado)
    }

    // Testa: entre o topo das sobrancelhas e o topo da caixa do rosto
    let topoSobrancelha = sobrancelhas.map(\.y).max()!
    let espaco = caixa.maxY > topoSobrancelha ? (caixa.maxY - topoSobrancelha)
                                              : caixa.height * 0.1
    let testaY = topoSobrancelha + testaSobe * espaco
    let testaX = (cEsq.x + cDir.x) / 2

    // Queixo: entre a base da boca e o ponto mais baixo do contorno
    let pontoQueixo = contorno.min(by: { $0.y < $1.y })!
    let queixoY = bocaBase - queixoDesce * (bocaBase - pontoQueixo.y)

    let candidatas: [RegiaoNomeada] = [
        RegiaoNomeada(nome: "bochecha-esq", rect: bochecha(olhoEsq, cEsq)),
        RegiaoNomeada(nome: "bochecha-dir", rect: bochecha(olhoDir, cDir)),
        RegiaoNomeada(nome: "testa",
                      rect: quadrado(centro: CGPoint(x: testaX, y: testaY), lado: lado)),
        RegiaoNomeada(nome: "queixo",
                      rect: quadrado(centro: CGPoint(x: pontoQueixo.x, y: queixoY), lado: lado)),
    ]

    // Mantém só o que cabe dentro da imagem
    let regioes = candidatas.compactMap { r -> RegiaoNomeada? in
        let dentro = r.rect.intersection(image.extent)
        return dentro.isNull ? nil : RegiaoNomeada(nome: r.nome, rect: dentro)
    }

    return AnaliseDoRosto(
        caixa: caixa,
        regioes: regioes,
        pontos: olhoA + olhoB + sobrancelhas + labios + contorno,
        yawGraus: obs.yaw.map { $0.doubleValue * 180 / .pi },
        rollGraus: obs.roll.map { $0.doubleValue * 180 / .pi }
    )
}

// ---------- Medição ----------
func labDaRegiao(_ img: CIImage, _ rect: CGRect) -> Lab? {
    guard let avg = averageRGB(of: img, in: rect) else { return nil }
    return toLab(r: avg.r, g: avg.g, b: avg.b)
}

// ---------- Imagem de depuração ----------
/// Foto com a caixa do rosto (amarelo), as regiões de pele (verde) e os landmarks (vermelho).
/// O Core Graphics também tem a origem embaixo à esquerda, então não precisa inverter o Y.
func salvarDepuracao(image: CIImage, analise: AnaliseDoRosto, para path: String) {
    guard let cg = ciContext.createCGImage(image, from: image.extent) else { return }
    let w = cg.width, h = cg.height
    guard let ctx = CGContext(data: nil, width: w, height: h,
                              bitsPerComponent: 8, bytesPerRow: 0, space: srgb,
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { return }

    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
    let espessura = CGFloat(max(w, h)) / 300
    ctx.setLineWidth(espessura)

    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 0, alpha: 1))
    ctx.stroke(analise.caixa)

    ctx.setStrokeColor(CGColor(red: 0, green: 1, blue: 0, alpha: 1))
    for r in analise.regioes { ctx.stroke(r.rect) }

    ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
    let d = espessura * 1.5
    for p in analise.pontos {
        ctx.fill(CGRect(x: p.x - d / 2, y: p.y - d / 2, width: d, height: d))
    }

    guard let out = ctx.makeImage(),
          let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: path) as CFURL,
                                                     "public.png" as CFString, 1, nil)
    else { return }
    CGImageDestinationAddImage(dest, out, nil)
    CGImageDestinationFinalize(dest)
}

