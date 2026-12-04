//
//  CameraService.swift
//  MyApp
//
//  Created by Cintia Raquel on 02/12/26.
//

import AVFoundation
import CoreImage
import UIKit

enum ErroCamera: Error {
    case semCamera, semEntrada, semSaida
}

final class CameraService: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    let session = AVCaptureSession()

    
    static let forcarSRGB = false

    private let saida = AVCaptureVideoDataOutput()// entrega quadro de video em tempo real
    private let filaSessao = DispatchQueue(label: "camera.sessao")
    private let filaVideo = DispatchQueue(label: "camera.video") // onde o processamento de imagem ocorre
    private var dispositivo: AVCaptureDevice?

    // Estado da coleta de quadros (acessado só na filaVideo)
    private var restantes = 0
    private var coletados: [CIImage] = []
    private var concluir: (([CIImage]) -> Void)?

    // permissao
    func pedirPermissao() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return true
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .video)
        default: return false
        }
    }

    // configuracao
    func configurar() throws {
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .hd1920x1080

        guard let d = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
        else { throw ErroCamera.semCamera }
        dispositivo = d

        let entrada = try AVCaptureDeviceInput(device: d)
        guard session.canAddInput(entrada) else { throw ErroCamera.semEntrada }
        session.addInput(entrada)

        saida.alwaysDiscardsLateVideoFrames = true
        saida.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        saida.setSampleBufferDelegate(self, queue: filaVideo)
        guard session.canAddOutput(saida) else { throw ErroCamera.semSaida }
        session.addOutput(saida)

        // Entrega os quadros já "em pé" (retrato), para o Vision receber orientação .up
        if let c = saida.connection(with: .video), c.isVideoRotationAngleSupported(90) {
            c.videoRotationAngle = 90
        }

        if Self.forcarSRGB {
            session.automaticallyConfiguresCaptureDeviceForWideColor = false
            try d.lockForConfiguration()
            if d.activeFormat.supportedColorSpaces.contains(.sRGB) {
                d.activeColorSpace = .sRGB
            }
            d.unlockForConfiguration()
        }
    }

    func iniciar() {
        filaSessao.async {
            if !self.session.isRunning { self.session.startRunning() }
        }
    }

    func parar() {
        filaSessao.async {
            if self.session.isRunning { self.session.stopRunning() }
        }
    }

   
    func definirTravamento(_ travar: Bool) {
        guard let d = dispositivo else { return }
        do {
            try d.lockForConfiguration()
            defer { d.unlockForConfiguration() }
            if travar {
                if d.isExposureModeSupported(.locked) { d.exposureMode = .locked }
                if d.isWhiteBalanceModeSupported(.locked) {
                    d.setWhiteBalanceModeLocked(with: AVCaptureDevice.currentWhiteBalanceGains,
                                                completionHandler: nil)
                }
            } else {
                if d.isExposureModeSupported(.continuousAutoExposure) {
                    d.exposureMode = .continuousAutoExposure
                }
                if d.isWhiteBalanceModeSupported(.continuousAutoWhiteBalance) {
                    d.whiteBalanceMode = .continuousAutoWhiteBalance
                }
            }
        } catch {
            print("Erro ao travar/destravar:", error)
        }
    }

   
    func pedirQuadros(_ n: Int, aoTerminar: @escaping ([CIImage]) -> Void) {
        filaVideo.async {
            self.restantes = n
            self.coletados = []
            self.concluir = aoTerminar
        }
    }

    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard restantes > 0,
              let pb = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        // Copia o quadro para uma imagem independente em sRGB. Segurar o buffer da câmera
        // por muito tempo trava o fluxo de quadros.
        let ci = CIImage(cvPixelBuffer: pb)
        guard let cg = ciContext.createCGImage(ci, from: ci.extent,
                                               format: .RGBA8, colorSpace: srgb) else { return }
        coletados.append(CIImage(cgImage: cg))
        restantes -= 1

        if restantes == 0 {
            let quadros = coletados
            let bloco = concluir
            coletados = []
            concluir = nil
            bloco?(quadros)
        }
    }
}
