import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appearanceStore: AppearanceStore

    private var themeSelection: Binding<Bool> {
        Binding(
            get: { appearanceStore.isDarkMode },
            set: { appearanceStore.setDarkMode($0) }
        )
    }

    var body: some View {
        Form {
            Section("Оформлення") {
                Picker("Тема інтерфейсу", selection: themeSelection) {
                    Text("Світла").tag(false)
                    Text("Темна").tag(true)
                }
                .pickerStyle(.segmented)
            }

            Section {
                Text("Вибрана тема зберігається на цьому пристрої та застосовується до всіх екранів.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Налаштування")
        .navigationBarTitleDisplayMode(.inline)
    }
}
