import SwiftUI

struct SettingsView: View {

    @AppStorage("apiURL")             private var apiURL: String = ""
    @AppStorage("apiToken")           private var apiToken: String = ""
    @AppStorage("autoIncrementHands") private var autoIncrementHands: Bool = false
    @AppStorage("keepScreenAwake")    private var keepScreenAwake: Bool = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("API")) {
                    TextField("Upload URL", text: $apiURL)
                        .keyboardType(.URL)
                        .autocapitalization(.none)

                    SecureField("Bearer Token", text: $apiToken)
                        .autocapitalization(.none)
                }

                Section(header: Text("Behaviour")) {
                    Toggle("Keep Screen Awake", isOn: $keepScreenAwake)
                    Toggle("Auto increment played hands", isOn: $autoIncrementHands)
                }
            }
            .navigationTitle("Settings")
        }
    }
}
