//
//  Processing.swift
//  MySkinApp
//
//  Created by Cintia Raquel on 04/12/26.
//

import Foundation
import CoreImage
import CoreGraphics
import UIKit
import Vision

enum ModoRegioes: String, CaseIterable, Identifiable {
    case caixa = "Caixa do rosto"
    case landmarks = "Landmarks"
    var id: String { rawValue }
}

let pesosPadrao: [String: Double] = [
    "bochecha-esq": 1.0, "bochecha-dir": 1.0, "queixo": 1.0, "testa": 0.5,
]
let variacaoAlta: Double = 2.0     // ΔE entre quadros acima disso = instável

struct QuadroMedido {
    let caixa: CGRect
    let regioes: [RegiaoNomeada]
    let pontos: [CGPoint]
    let labCombinado: Lab
    let dispersao: Double
    let descartadas: [String]
}


func detectarRostosNoQuadro(_ image: CIImage, comLandmarks: Bool) -> [VNFaceObservation] {
    let request: VNImageBasedRequest = comLandmarks ? VNDetectFaceLandmarksRequest()
                                                    : VNDetectFaceRectanglesRequest()

    let handler = VNImageRequestHandler(ciImage: image, orientation: .up, options: [:])
    do {
        try handler.perform([request])
    } catch {
        print("Erro no Vision:", error)
        return []
    }
    return (request.results as? [VNFaceObservation]) ?? []
}


func medirQuadro(_ img: CIImage, modo: ModoRegioes) -> QuadroMedido? {
    let rostos = detectarRostosNoQuadro(img, comLandmarks: modo == .landmarks)
    guard rostos.count == 1, let obs = rostos.first else { return nil }

    let caixa = VNImageRectForNormalizedRect(obs.boundingBox,
                                             Int(img.extent.width), Int(img.extent.height))
    let regioes: [RegiaoNomeada]
    var pontos: [CGPoint] = []
    switch modo {
    case .caixa:
        regioes = regioesPelaCaixa(caixa, dentroDe: img.extent)
    case .landmarks:
        guard let a = analisar(obs, em: img) else { return nil }
        regioes = a.regioes
        pontos = a.pontos
    }

    var amostras: [AmostraRegiao] = []
    for r in regioes {
        if let lab = labDaRegiao(img, r.rect) {
            amostras.append(AmostraRegiao(nome: r.nome, lab: lab, peso: pesosPadrao[r.nome] ?? 1.0))
        }
    }
    guard let comb = combinar(amostras) else { return nil }

    return QuadroMedido(caixa: caixa, regioes: regioes, pontos: pontos,
                        labCombinado: comb.lab, dispersao: comb.dispersao,
                        descartadas: comb.descartadas)
}

func linhasTop(_ skin: Lab, n: Int = 3) -> [String] {
    ranking(skin).prefix(n).map { item in
        String(format: "%@ %@  ΔE=%.1f  (ΔL=%+.1f Δa=%+.1f Δb=%+.1f)",
               item.shade.brand, item.shade.name, item.d,
               item.shade.lab.l - skin.l, item.shade.lab.a - skin.a, item.shade.lab.b - skin.b)
    }
}

func linhasMelhorPorMarca(_ skin: Lab) -> [String] {
    var vistas = Set<String>()
    var linhas: [String] = []
    for item in ranking(skin) where !vistas.contains(item.shade.brand) {
        vistas.insert(item.shade.brand)
        linhas.append(String(format: "%@ %@  ΔE=%.1f", item.shade.brand, item.shade.name, item.d))
    }
    return linhas
}


func uiImage(de image: CIImage) -> UIImage? {
    guard let cg = ciContext.createCGImage(image, from: image.extent,
                                           format: .RGBA8, colorSpace: srgb) else { return nil }
    return UIImage(cgImage: cg)
}


func imagemDeDepuracao(_ image: CIImage, _ q: QuadroMedido) -> UIImage? {
    guard let cg = ciContext.createCGImage(image, from: image.extent,
                                           format: .RGBA8, colorSpace: srgb) else { return nil }
    let w = cg.width, h = cg.height
    guard let ctx = CGContext(data: nil, width: w, height: h,
                              bitsPerComponent: 8, bytesPerRow: 0, space: srgb,
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { return nil }

    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
    let espessura = CGFloat(max(w, h)) / 300
    ctx.setLineWidth(espessura)

    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 0, alpha: 1))
    ctx.stroke(q.caixa)

    for r in q.regioes {
        let descartada = q.descartadas.contains(r.nome)
        ctx.setStrokeColor(descartada ? CGColor(red: 1, green: 0.5, blue: 0, alpha: 1)
                                      : CGColor(red: 0, green: 1, blue: 0, alpha: 1))
        ctx.stroke(r.rect)
    }

    ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 1))
    let d = espessura * 1.5
    for p in q.pontos {
        ctx.fill(CGRect(x: p.x - d / 2, y: p.y - d / 2, width: d, height: d))
    }

    guard let saida = ctx.makeImage() else { return nil }
    return UIImage(cgImage: saida)
}

func processarQuadros(_ quadros: [CIImage], modo: ModoRegioes) -> (texto: String, imagem: UIImage?) {
    let inicio = Date()

    var medidos: [(img: CIImage, m: QuadroMedido)] = []
    for q in quadros {
        if let m = medirQuadro(q, modo: modo) { medidos.append((img: q, m: m)) }
    }

    guard let ultimo = medidos.last else {
        let aviso = "Nenhum rosto único detectado em \(quadros.count) quadros.\n"
                  + "Confira a luz, a distância e se o quadro está em pé (veja a imagem)."
        return (aviso, quadros.first.flatMap { uiImage(de: $0) })
    }

   
    let labs = medidos.map { $0.m.labCombinado }
    let final = labMediano(labs)
    let variacao = labs.map { deltaE($0, final) }.reduce(0, +) / Double(labs.count)
    let dispRegioes = medidos.map { $0.m.dispersao }.reduce(0, +) / Double(medidos.count)

    var l: [String] = []
    l.append("Modo: \(modo.rawValue)")
    l.append("Quadros com rosto: \(medidos.count)/\(quadros.count)")
    l.append(String(format: "Cor final: L=%.1f a=%.1f b=%.1f", final.l, final.a, final.b))
    l.append(String(format: "Variação entre quadros (ΔE): %.1f", variacao))
    if variacao > variacaoAlta { l.append("  ⚠️ Instável entre quadros (luz piscando ou rosto se mexendo).") }
    l.append(String(format: "Dispersão entre regiões (ΔE): %.1f", dispRegioes))
    if dispRegioes > dispersaoAlta { l.append("  ⚠️ Luz desigual ou região fora da pele.") }
    if !ultimo.m.descartadas.isEmpty {
        l.append("Descartadas (último quadro): " + ultimo.m.descartadas.joined(separator: ", "))
    }
    l.append("")
    l.append("Top 3 bases:")
    l += linhasTop(final).map { "  " + $0 }
    l.append("")
    l.append("Melhor de cada marca:")
    l += linhasMelhorPorMarca(final).map { "  " + $0 }
    l.append(String(format: "\nTempo: %.1f s", Date().timeIntervalSince(inicio)))

    let texto = l.joined(separator: "\n")
    print(texto)
    return (texto, imagemDeDepuracao(ultimo.img, ultimo.m))
}
