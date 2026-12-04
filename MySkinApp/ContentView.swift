import SwiftUI

struct ContentView: View {
    @State private var vm = POC4ViewModel()
    @State private var mostrarDepuracao = false

    var body: some View {
        ZStack {
            CameraPreview(session: vm.camera.session)
                .ignoresSafeArea()

            Ellipse()
                .stroke(Color.pink, style: StrokeStyle(lineWidth: 4, dash: [12, 8]))
                .frame(width: 250, height: 330)
                .offset(y: -150)

            VStack {
                Spacer()
                painel
            }
        }
        .task { await vm.iniciar() }
        .sheet(isPresented: $mostrarDepuracao) {
            if let img = vm.imagem {
                Image(uiImage: img).resizable().scaledToFit().padding()
            }
        }
    }

    private var painel: some View {
        VStack(spacing: 10) {
            Picker("Regiões", selection: Bindable(vm).modo) {
                ForEach(ModoRegioes.allCases) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)

            Toggle("Travar exposição e balanço de branco", isOn: Bindable(vm).travado)
                .onChange(of: vm.travado) { _, novo in vm.definirTravamento(novo) }

            HStack {
                Button(vm.medindo ? "Medindo…" : "Medir") { vm.medir() }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                    .disabled(!vm.pronto || vm.medindo || !vm.liberado)

                Button("Ver depuração") { mostrarDepuracao = true }
                    .buttonStyle(.bordered)
                    .disabled(vm.imagem == nil)

                Button("Copiar") { UIPasteboard.general.string = vm.texto }
                    .buttonStyle(.bordered)
            }

            ScrollView {
                Text(vm.texto)
                    .font(.system(.caption, design: .monospaced))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: 220)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding()
    }
}
