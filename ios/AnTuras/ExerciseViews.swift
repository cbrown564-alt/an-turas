import SwiftUI

struct FadaKeyRow: View {
    @Binding var text: String
    var disabled = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Síneadh fada · tap to insert")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 6) {
                ForEach(["á", "é", "í", "ó", "ú"], id: \.self) { fada in
                    Button(fada) {
                        Haptics.tap()
                        text.append(fada)
                    }
                    .font(.system(.body, design: .serif))
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 13)
                    .frame(minWidth: 44, minHeight: 44)
                    .background(Theme.raised)
                    .clipShape(RoundedRectangle(cornerRadius: 7))
                    .overlay(RoundedRectangle(cornerRadius: 7).stroke(Theme.line, lineWidth: 1))
                    .buttonStyle(CarvePress())
                    .disabled(disabled)
                    .accessibilityLabel("Insert \(fada) with fada")
                }
            }
        }
    }
}
