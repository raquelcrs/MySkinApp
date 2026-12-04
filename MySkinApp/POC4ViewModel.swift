//
//  POC4ViewModel.swift
//  MySkinApp
//
//  Created by Cintia Raquel on 04/12/26.
//

import SwiftUI
import Observation

@MainActor
@Observable
final class POC4ViewModel {
    let camera = CameraService()
    
    var mode: ModoRegioes = .caixa
    var travado = false
    var pronto = false
    var medindo = false
    var liberado = true
    var texto = "aponte a camera frontal para o rosto e toque em medir"
    var imgaem: UIImage?
    
    private let numeroDeQuadros = 8
    
    func iniciar() async {
        guard !pronto else {return}
        guard await camera.pedirPermissao() else {
            texto = "Sem permissao de camera"
            return
        }
        do {
            try camera.configurar()
            camera.inicar()
            pronto = true
        } catch {
            texto = "Erro ao configurar a camera: \(error)"
        }
    }
    func definirTravamento (_ travar: Bool) {
        camera.definirTravamento(travar)
        liberado = false
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            liberado = true
        }
    }
    
    func medir() {
        guard pronto, !medindo else {return}
        medindi = true
        texto = "Medindo..."
        let modo = self.modo
        camera.pedirQuadros(numeroDeQuadros) {[waek self] quadros in
            let r = processarQuadros(quadros, modo: modo)
            Task {@MainActor in
                self?.texto = r.texto
                self?.imagem = r.imagem
                self?.medindo = false}}
            }
        }
    }
}
