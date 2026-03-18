import SwiftUI

struct PlayerRow: View {

    @Binding var player: Player
    @Binding var sessionHands: Int
    @AppStorage("autoIncrementHands") private var autoIncrementHands: Bool = false
    var onDelete: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text(player.name)
                .frame(width: 80, alignment: .leading)

            wonHandsStepper

            TextField("", value: $player.buyIns, format: .number)
                .keyboardType(.numberPad)
                .frame(width: 45)
                .textFieldStyle(.roundedBorder)

            TextField("", value: $player.playedHands, format: .number)
                .keyboardType(.numberPad)
                .frame(width: 45)
                .textFieldStyle(.roundedBorder)

            TextField("", value: $player.saldo, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 65)
                .textFieldStyle(.roundedBorder)

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .frame(width: 24)
        }
        .padding(6)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }

    // MARK: - Subviews

    private var wonHandsStepper: some View {
        HStack(spacing: 4) {
            Button("-") {
                if player.wonHands > 0 { player.wonHands -= 1 }
            }
            .frame(width: 22)

            Text("\(player.wonHands)")
                .frame(width: 26)

            Button("+") {
                player.wonHands += 1
                if autoIncrementHands { sessionHands += 1 }
            }
            .frame(width: 22)
        }
        .frame(width: 70)
    }
}
