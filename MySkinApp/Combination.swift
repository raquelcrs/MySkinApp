//
//  Combination.swift
//  MyApp
//
//  Created by Cintia Raquel on 02/12/26.
//

import Foundation
import CoreGraphics
//adfadf
// controlam o comportamento do algoritmo
let limiteDescarte: Double = 6.0     // ΔE acima disso, em relação à mediana das outras, descarta a região
let minimoDeRegioes = 2              // regioes minimas que deve ser usado
let dispersaoAlta: Double = 4.0      // acima disso, o app deveria avisar "luz desigual"

//Representa uma medição de cor em uma região do rosto
struct AmostraRegiao {
    let nome: String //identificador da região
    let lab: Lab // a cor medida nesse ponto
    let peso: Double //quão importante essa região é na média final
}

struct ResultadoCombinado {
    let lab: Lab //média ponderada das regiões boas
    let usadas: [String] //nomes das regiões que entraram no cálculo final
    let descartadas: [String] //nomes das regiões rejeitadas como outlier
    let dispersao: Double     // ΔE médio entre cada região usada e a cor combinada
}

//"Usei bochecha esquerda, direita e testa.
//Descartei o queixo (estava muito diferente).
//A cor final é L=74.5.
//As regiões usadas concordam entre si com dispersão de apenas 1.2 (muito consistente)."


// estatística:
//ordena os valores e pega o do meio.
func mediana(_ v: [Double]) -> Double {
    let s = v.sorted()
    let n = s.count
    return n % 2 == 1 ? s[n / 2] : (s[n / 2 - 1] + s[n / 2]) / 2
}

// calcula a mediana de cada canal separadamente
func labMediano(_ labs: [Lab]) -> Lab {
    Lab(l: mediana(labs.map(\.l)), a: mediana(labs.map(\.a)), b: mediana(labs.map(\.b)))
}

//média aritmética ponderada.
//cada canal é multiplicado pelo seu peso, soma tudo, e divide pela soma dos pesos.
func media(_ labs: [Lab], pesos: [Double]) -> Lab {
    let soma = pesos.reduce(0, +)
    var l = 0.0, a = 0.0, b = 0.0
    for (lab, p) in zip(labs, pesos) {
        l += lab.l * p
        a += lab.a * p
        b += lab.b * p
    }
    return Lab(l: l / soma, a: a / soma, b: b / soma)
}

//implementa um filtro de outlier iterativo.
// outlier: um valor atípico que não representa o conjunto.
//iterativo: o filtro não remove todos os suspeitos de uma vez só. Ele faz isso um por vez, repetindo o processo enquanto necessário.
func combinar(_ amostras: [AmostraRegiao]) -> ResultadoCombinado? {
    guard !amostras.isEmpty else { return nil } // se nao houver amostras retorna nill

    var mantidas = amostras
    var descartadas: [String] = []

    // Remove, uma por vez, a região mais distante da mediana das outras,
    // enquanto ela passar do limite e sobrarem regiões suficientes.
    while mantidas.count > minimoDeRegioes {
        var pior: (indice: Int, d: Double)? = nil
        for i in mantidas.indices {
            let outras = mantidas.enumerated()
                .filter { $0.offset != i }
                .map { $0.element.lab }
            let d = deltaE(mantidas[i].lab, labMediano(outras))
            if pior == nil || d > pior!.d { pior = (i, d) }
        }
        guard let p = pior, p.d > limiteDescarte else { break }
        descartadas.append(mantidas[p.indice].nome)
        mantidas.remove(at: p.indice)
    }

    let combinado = media(mantidas.map(\.lab), pesos: mantidas.map(\.peso))
    let dispersao = mantidas
        .map { deltaE($0.lab, combinado) }
        .reduce(0, +) / Double(mantidas.count)

    return ResultadoCombinado(lab: combinado,
                              usadas: mantidas.map(\.nome),
                              descartadas: descartadas,
                              dispersao: dispersao)
}

// ---------- Ranking com decomposição ----------
func ranking(_ skin: Lab) -> [(shade: FoundationShade, d: Double)] {
    miniCatalog
        .map { (shade: $0, d: deltaE(skin, $0.lab)) }
        .sorted { $0.d < $1.d }
}

/// ΔL, Δa e Δb são "base menos pele": positivo em ΔL = base mais clara que a pele.
func imprimirTop(_ skin: Lab, n: Int = 3) {
    for (shade, d) in ranking(skin).prefix(n) {
        print(String(format: "  %@ %@  ΔE=%.1f  (ΔL=%+.1f Δa=%+.1f Δb=%+.1f)",
                     shade.brand, shade.name, d,
                     shade.lab.l - skin.l, shade.lab.a - skin.a, shade.lab.b - skin.b))
    }
}

/// Melhor base de cada marca (variação para não deixar uma marca dominar o ranking).
func imprimirMelhorPorMarca(_ skin: Lab) {
    var vistas = Set<String>()
    for (shade, d) in ranking(skin) where !vistas.contains(shade.brand) {
        vistas.insert(shade.brand)
        print(String(format: "  %@ %@  ΔE=%.1f", shade.brand, shade.name, d))
    }
}

func nomesDoTop(_ skin: Lab, n: Int = 3) -> String {
    ranking(skin).prefix(n).map { "\($0.shade.brand) \($0.shade.name)" }.joined(separator: " | ")
}

// ---------- Plano B: regiões como proporção da caixa do rosto ----------
// fx e fy vão de 0 a 1 dentro da caixa, com a origem no canto INFERIOR esquerdo dela.
// Pontos de partida estimados de UMA foto: confira na imagem de depuração e ajuste.
let proporcoes: [(nome: String, fx: CGFloat, fy: CGFloat)] = [
    ("bochecha-esq", 0.25, 0.57),
    ("bochecha-dir", 0.75, 0.57),
    ("queixo",       0.50, 0.13),
    ("testa",        0.50, 0.92),
]

func regioesPelaCaixa(_ caixa: CGRect, dentroDe extent: CGRect) -> [RegiaoNomeada] {
    let lado = caixa.width * ladoRelativo
    return proporcoes.compactMap { p in
        let c = CGPoint(x: caixa.minX + p.fx * caixa.width,
                        y: caixa.minY + p.fy * caixa.height)
        let rect = quadrado(centro: c, lado: lado).intersection(extent)
        return rect.isNull ? nil : RegiaoNomeada(nome: p.nome, rect: rect)
    }
}
