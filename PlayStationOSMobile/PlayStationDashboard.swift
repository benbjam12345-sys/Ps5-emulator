import SwiftUI
import GameController
import UIKit

@main
struct PlayStationOSMobileApp: App {
    var body: some Scene {
        WindowGroup {
            PlayStationDashboard()
                .preferredColorScheme(.dark)
        }
    }
}

private enum PSTheme {
    static let background = Color(red: 0.025, green: 0.035, blue: 0.075)
    static let panel = Color(red: 0.075, green: 0.095, blue: 0.16)
    static let blue = Color(red: 0.12, green: 0.42, blue: 0.98)
    static let muted = Color.white.opacity(0.62)
}

private struct PSNavItem: Identifiable {\n    let title: String\n    let icon: String\n    var id: String { title }\n}\n\nprivate struct PSGame: Identifiable {
    let id = UUID()
    let name: String
    let subtitle: String
    let symbol: String
    let tint: Color
    let status: String
}

struct PlayStationDashboard: View {
    @State private var tab = "Home"
    @State private var selectedGame: PSGame?
    @State private var search = ""
    @State private var controllerConnected = GCController.controllers().isEmpty == false
    @State private var notificationsOn = true
    @State private var musicOn = false
    @State private var showProfile = false

    private let tabs = [
        ("Home", "house.fill"), ("Games", "square.grid.2x2.fill"),
        ("Store", "bag.fill"), ("Social", "person.2.fill"),
        ("Settings", "gearshape.fill")
    ]

    private let games = [
        PSGame(name: "Astro's Playroom", subtitle: "Adventure • Platformer", symbol: "sparkles", tint: .cyan, status: "Ready to play"),
        PSGame(name: "Fortnite", subtitle: "Battle Royale", symbol: "bolt.fill", tint: .purple, status: "Free-to-play"),
        PSGame(name: "Rocket League", subtitle: "Sports • Racing", symbol: " car.fill", tint: .orange, status: "Free-to-play"),
        PSGame(name: "Grand Theft Auto VI", subtitle: "Coming to your library", symbol: "city.fill", tint: .pink, status: "Not owned")
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [PSTheme.background, Color(red: 0.035, green: 0.08, blue: 0.18), .black], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 22) {
                        if tab == "Home" { homeContent }
                        else if tab == "Games" { gamesContent }
                        else if tab == "Store" { storeContent }
                        else if tab == "Social" { socialContent }
                        else { settingsContent }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 18)
                    .padding(.bottom, 30)
                }
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .onReceive(NotificationCenter.default.publisher(for: .GCControllerDidConnect)) { _ in controllerConnected = true }
        .onReceive(NotificationCenter.default.publisher(for: .GCControllerDidDisconnect)) { _ in controllerConnected = !GCController.controllers().isEmpty }
        .sheet(item: $selectedGame) { game in gameDetail(game) .presentationDetents([.medium, .large]) }
        .sheet(isPresented: $showProfile) { profileSheet.presentationDetents([.medium]) }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(PSTheme.blue).frame(width: 38, height: 38)
                Image(systemName: "playstation.logo").font(.system(size: 22, weight: .bold)).foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("PLAYSTATION").font(.system(size: 10, weight: .bold, design: .rounded)).tracking(2.1).foregroundStyle(PSTheme.muted)
                Text("OS").font(.system(size: 20, weight: .black, design: .rounded)).tracking(1.2)
            }
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(controllerConnected ? .green : .gray).frame(width: 7, height: 7)
                Text(controllerConnected ? "Controller" : "Touch").font(.system(size: 11, weight: .semibold)).foregroundStyle(PSTheme.muted)
            }
            Button { showProfile = true } label: {
                ZStack {
                    Circle().fill(LinearGradient(colors: [PSTheme.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 38, height: 38)
                    Image(systemName: "person.fill").foregroundStyle(.white)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 18).padding(.top, 10).padding(.bottom, 14)
    }

    private var homeContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Good evening").font(.system(size: 28, weight: .bold, design: .rounded))
                Text("Your gaming world, in one place.").font(.subheadline).foregroundStyle(PSTheme.muted)
            }
            featuredCard
            HStack {
                sectionTitle("Recently played")
                Spacer()
                Button("See all") { tab = "Games" }.font(.caption.weight(.semibold)).foregroundStyle(.cyan)
            }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(games.prefix(3)) { game in gameTile(game).frame(width: 150) }
                }
            }
            sectionTitle("Quick access")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                quickCard("Remote Play", detail: "Connect to your console", icon: "gamecontroller.fill", color: .blue) { openRemotePlay() }
                quickCard("Trophies", detail: "Your achievements", icon: "trophy.fill", color: .yellow) { tab = "Social" }
                quickCard("Friends", detail: "Your gaming circle", icon: "person.2.fill", color: .cyan) { tab = "Social" }
                quickCard("Settings", detail: "Customize your space", icon: "gearshape.fill", color: .gray) { tab = "Settings" }
            }
        }
    }

    private var featuredCard: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 24).fill(LinearGradient(colors: [Color(red: 0.08, green: 0.25, blue: 0.65), Color(red: 0.22, green: 0.12, blue: 0.48), Color(red: 0.05, green: 0.08, blue: 0.2)], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().fill(.white.opacity(0.08)).frame(width: 220).offset(x: 190, y: -35)
            Image(systemName: "gamecontroller.fill").font(.system(size: 92)).rotationEffect(.degrees(-18)).foregroundStyle(.white.opacity(0.18)).offset(x: 210, y: -42)
            VStack(alignment: .leading, spacing: 9) {
                Text("YOUR CONSOLE. YOUR WORLD.").font(.system(size: 9, weight: .heavy)).tracking(1.8).foregroundStyle(.cyan)
                Text("Ready when\nyou are.").font(.system(size: 30, weight: .black, design: .rounded))
                Text("Connect to your PlayStation with Remote Play.").font(.caption).foregroundStyle(.white.opacity(0.75))
                Button(action: openRemotePlay) {
                    Label("Set up Remote Play", systemImage: "arrow.up.right").font(.caption.weight(.bold)).padding(.horizontal, 14).padding(.vertical, 10).background(.white, in: Capsule()).foregroundStyle(.black)
                }.padding(.top, 4)
            }.padding(20)
        }.frame(height: 220).clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var gamesContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Game library")
            TextField("Search your games", text: $search).padding(12).background(PSTheme.panel, in: RoundedRectangle(cornerRadius: 13))
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                ForEach(games.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }) { game in gameTile(game) }
            }
            Text("Library tiles are a visual organizer. Playable titles must be installed on or streamed from a supported console, and owned titles require the matching account license.")
                .font(.caption2).foregroundStyle(PSTheme.muted)
        }
    }

    private var storeContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Discover")
            quickCard("PlayStation Store", detail: "Browse games and add-ons", icon: "bag.fill", color: .blue) { openURL("https://store.playstation.com/") }
            quickCard("Free-to-play", detail: "Find games with no purchase price", icon: "gift.fill", color: .green) { openURL("https://store.playstation.com/category/6b3f4f2e-7a3d-4d8c-9f7e-4f3b7b4a8f00") }
            quickCard("GTA VI", detail: "Not owned • Purchase required", icon: "car.fill", color: .pink) { openURL("https://www.playstation.com/games/grand-theft-auto-vi/") }
            Text("Purchases happen on the official PlayStation Store. This app never asks for your PSN password or payment details.").font(.caption).foregroundStyle(PSTheme.muted)
        }
    }

    private var socialContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Social & achievements")
            quickCard("Friends", detail: "Friend list is available through your console / PS App", icon: "person.2.fill", color: .cyan) { openURL("https://www.playstation.com/playstation-app/") }
            quickCard("Messages", detail: "Continue conversations in PlayStation App", icon: "message.fill", color: .blue) { openURL("https://www.playstation.com/playstation-app/") }
            quickCard("Trophies", detail: "Track achievements on your PlayStation profile", icon: "trophy.fill", color: .yellow) { openURL("https://www.playstation.com/playstation-app/") }
        }
    }

    private var settingsContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Settings")
            Toggle(isOn: $notificationsOn) { Label("Notifications", systemImage: "bell.fill") }.tint(PSTheme.blue).padding(14).background(PSTheme.panel, in: RoundedRectangle(cornerRadius: 14))
            Toggle(isOn: $musicOn) { Label("Background music", systemImage: "music.note") }.tint(PSTheme.blue).padding(14).background(PSTheme.panel, in: RoundedRectangle(cornerRadius: 14))
            quickCard("Controller support", detail: controllerConnected ? "Controller detected" : "Connect a Bluetooth controller in iOS Settings", icon: "gamecontroller.fill", color: .green) { }
            quickCard("Remote Play help", detail: "Official setup instructions", icon: "questionmark.circle.fill", color: .blue) { openURL("https://www.playstation.com/support/games/remote-play-connection-troubleshooting/") }
            Text("This is an independent companion interface, not official Sony system software.").font(.caption).foregroundStyle(PSTheme.muted)
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.0) { item in
                Button { withAnimation(.easeInOut(duration: 0.18)) { tab = item.0 } } label: {
                    VStack(spacing: 5) {
                        Image(systemName: item.1).font(.system(size: 17, weight: .semibold))
                        Text(item.0).font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(tab == item.title ? .white : PSTheme.muted)
                    .frame(maxWidth: .infinity).padding(.vertical, 11)
                    .background(tab == item.0 ? PSTheme.blue.opacity(0.25) : .clear, in: RoundedRectangle(cornerRadius: 12))
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10).padding(.top, 8).padding(.bottom, 4)
        .background(.ultraThinMaterial)
    }

    private func gameTile(_ game: PSGame) -> some View {
        Button { selectedGame = game } label: {
            VStack(alignment: .leading, spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16).fill(LinearGradient(colors: [game.tint.opacity(0.8), game.tint.opacity(0.2), PSTheme.panel], startPoint: .topLeading, endPoint: .bottomTrailing))
                    Image(systemName: game.symbol.trimmingCharacters(in: .whitespaces)).font(.system(size: 38, weight: .light)).foregroundStyle(.white).shadow(radius: 12)
                }.frame(height: 112)
                Text(game.name).font(.system(size: 13, weight: .bold)).lineLimit(1)
                Text(game.status).font(.system(size: 10, weight: .medium)).foregroundStyle(game.status == "Not owned" ? .orange : .green)
            }.padding(8).background(PSTheme.panel.opacity(0.85), in: RoundedRectangle(cornerRadius: 18))
        }.buttonStyle(.plain)
    }

    private func quickCard(_ title: String, detail: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 13) {
                Image(systemName: icon).font(.system(size: 19, weight: .semibold)).foregroundStyle(color).frame(width: 42, height: 42).background(color.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                    Text(detail).font(.system(size: 10)).foregroundStyle(PSTheme.muted).multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .bold)).foregroundStyle(PSTheme.muted)
            }.padding(13).background(PSTheme.panel, in: RoundedRectangle(cornerRadius: 16))
        }.buttonStyle(.plain)
    }

    private func gameDetail(_ game: PSGame) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Capsule().fill(.white.opacity(0.3)).frame(width: 38, height: 5).frame(maxWidth: .infinity).padding(.top, 8)
            Text(game.name).font(.system(size: 26, weight: .bold, design: .rounded))
            Text(game.subtitle).foregroundStyle(PSTheme.muted)
            Label(game.status, systemImage: game.status == "Not owned" ? "lock.fill" : "checkmark.circle.fill").foregroundStyle(game.status == "Not owned" ? .orange : .green)
            if game.name == "Grand Theft Auto VI" {
                Text("This title is not included or unlocked by this app. You need to purchase it for a supported console before you can play it through Remote Play.")
                    .font(.footnote).foregroundStyle(PSTheme.muted)
                Button("View official PlayStation page") { openURL("https://www.playstation.com/games/grand-theft-auto-vi/") }.buttonStyle(.borderedProminent)
            } else {
                Button("Open Remote Play") { openRemotePlay() }.buttonStyle(.borderedProminent)
            }
            Spacer()
        }.padding(22).frame(maxWidth: .infinity, alignment: .leading).background(PSTheme.background)
    }

    private var profileSheet: some View {
        VStack(spacing: 14) {
            Image(systemName: "person.crop.circle.fill").font(.system(size: 60)).foregroundStyle(.cyan)
            Text("Player profile").font(.title2.bold())
            Text("Connect through official PlayStation services to see your real account details.").font(.footnote).multilineTextAlignment(.center).foregroundStyle(PSTheme.muted)
            Button("Open PlayStation App") { openURL("https://www.playstation.com/playstation-app/") }.buttonStyle(.borderedProminent)
            Text("Never enter your PSN password into this app.").font(.caption2).foregroundStyle(.orange)
        }.padding(28).frame(maxWidth: .infinity, maxHeight: .infinity).background(PSTheme.background)
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.system(size: 20, weight: .bold, design: .rounded))
    }

    private func openRemotePlay() {
        openURL("https://apps.apple.com/app/ps-remote-play/id1436192460")
    }

    private func openURL(_ value: String) {
        guard let url = URL(string: value) else { return }
        UIApplication.shared.open(url)
    }
}
