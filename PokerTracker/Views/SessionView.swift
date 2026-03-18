import SwiftUI

struct SessionView: View {

    @StateObject private var viewModel = SessionViewModel()

    @AppStorage("apiURL")            private var apiURL: String = ""
    @AppStorage("apiToken")          private var apiToken: String = ""
    @AppStorage("keepScreenAwake")   private var keepScreenAwake: Bool = false
    @AppStorage("autoIncrementHands") private var autoIncrementHands: Bool = false

    @State private var showAddDialog      = false
    @State private var showClearAlert     = false
    @State private var showUploadConfirm  = false
    @State private var playerToDelete: Int? = nil
    @State private var selectedPlayer: AvailablePlayer?

    // MARK: - Body

    var body: some View {
        NavigationView {
            VStack(spacing: 12) {
                sessionHeader
                Divider()
                playerList
                totalFooter
                Spacer()
                actionButtons
            }
            .navigationTitle("Poker Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add Player") { showAddDialog = true }
                }
            }
        }
        .alert("Error", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("Clear all data?", isPresented: $showClearAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) { viewModel.clearAll() }
        }
        .alert("Delete Player?", isPresented: Binding(
            get:  { playerToDelete != nil },
            set:  { if !$0 { playerToDelete = nil } }
        )) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                if let index = playerToDelete { viewModel.removePlayer(at: index) }
                playerToDelete = nil
            }
        }
        .alert("Upload session to server?", isPresented: $showUploadConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Upload") {
                viewModel.uploadSession(apiURL: apiURL, apiToken: apiToken)
            }
        }
        .sheet(isPresented: $showAddDialog) {
            addPlayerSheet
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = keepScreenAwake
            viewModel.loadPlayers(apiURL: apiURL, apiToken: apiToken)
        }
    }

    // MARK: - Subviews

    private var sessionHeader: some View {
        VStack(spacing: 8) {
            HStack {
                TextField("Location", text: $viewModel.location)
                    .textFieldStyle(.roundedBorder)
                DatePicker("", selection: $viewModel.date, displayedComponents: .date)
                    .labelsHidden()
            }

            HStack {
                Text("Played Hands").font(.subheadline)
                Spacer()
                Button("-") { if viewModel.sessionHands > 0 { viewModel.sessionHands -= 1 } }
                Text("\(viewModel.sessionHands)").frame(width: 50)
                Button("+") { viewModel.sessionHands += 1 }
            }
        }
        .padding(.horizontal)
    }

    private var playerList: some View {
        VStack(spacing: 6) {
            playerListHeader
            ForEach(viewModel.players.indices, id: \.self) { index in
                PlayerRow(
                    player: $viewModel.players[index],
                    sessionHands: $viewModel.sessionHands,
                    onDelete: { playerToDelete = index }
                )
            }
        }
        .padding(.horizontal)
    }

    private var playerListHeader: some View {
        HStack(spacing: 8) {
            Text("Player").frame(width: 80, alignment: .leading)
            Text("Won").frame(width: 70)
            Text("Buy Ins").frame(width: 45)
            Text("Hands").frame(width: 45)
            Text("Saldo").frame(width: 65)
            Spacer().frame(width: 24)
        }
        .font(.caption)
        .foregroundColor(.gray)
    }

    private var totalFooter: some View {
        HStack(spacing: 8) {
            Text("Total").frame(width: 80, alignment: .leading)
            Spacer()
            Text(viewModel.totalSaldo.formatted(.number.precision(.fractionLength(2))))
                .frame(width: 65, alignment: .trailing)
                .foregroundColor(viewModel.totalSaldo == 0 ? .primary : .red)
            Spacer().frame(width: 24)
        }
        .font(.headline)
        .padding(.vertical, 6)
        .padding(.horizontal)
    }

    private var actionButtons: some View {
        HStack {
            Button("Clear") { showClearAlert = true }
                .foregroundColor(.red)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray5))
                .cornerRadius(10)

            Button {
                showUploadConfirm = true
            } label: {
                if viewModel.isUploading {
                    ProgressView().frame(maxWidth: .infinity).padding()
                } else {
                    Text("Upload").frame(maxWidth: .infinity).padding()
                }
            }
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .padding()
    }

    private var addPlayerSheet: some View {
        NavigationView {
            VStack {
                if viewModel.isLoadingPlayers {
                    ProgressView("Loading players...").padding()
                } else {
                    Picker("Select Player", selection: $selectedPlayer) {
                        ForEach(viewModel.availablePlayers, id: \.self) { player in
                            Text(player.name)
                                .font(player.status > 1 ? .headline : .body)
                                .tag(Optional(player))
                        }
                    }
                    .pickerStyle(.wheel)
                    .padding()
                }
                Spacer()
            }
            .navigationTitle("Add Player")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showAddDialog = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let selected = selectedPlayer {
                            viewModel.addPlayer(selected)
                            selectedPlayer = nil
                            showAddDialog = false
                        }
                    }
                    .disabled(selectedPlayer == nil)
                }
            }
        }
    }
}
