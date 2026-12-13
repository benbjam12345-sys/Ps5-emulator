import SwiftUI
import UIKit

@main
struct GTAVIPhoneApp: App {
    var body: some Scene {
        WindowGroup {
            GTALaunchView()
        }
    }
}

struct GTALaunchView: View {
    private let pink = Color(red: 1.0, green: 0.28, blue: 0.43)
    private let orange = Color(red: 1.0, green: 0.58, blue: 0.24)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.035, green: 0.045, blue: 0.09), Color(red: 0.16, green: 0.055, blue: 0.12), .black],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ).ignoresSafeArea()

            GeometryReader { proxy in
                Circle()
                    .fill(pink.opacity(0.12))
                    .frame(width: proxy.size.width * 0.9)
                    .blur(radius: 65)
                    .offset(x: proxy.size.width * 0.35, y: proxy.size.height * 0.04)
                Circle()
                    .fill(orange.opacity(0.10))
                    .frame(width: proxy.size.width * 0.7)
                    .blur(radius: 55)
                    .offset(x: -proxy.size.width * 0.35, y: proxy.size.height * 0.48)
            }
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    HStack {
                        Text("VICE CITY")
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .tracking(4)
                            .foregroundStyle(.white.opacity(0.72))
                        Spacer()
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(pink)
                    }

                    Spacer(minLength: 24)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("GRAND")
                        Text("THEFT")
                        Text("AUTO")
                    }
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .tracking(-1.8)
                    .foregroundStyle(.white)
                    .shadow(color: pink.opacity(0.35), radius: 18, y: 4)

                    Text("VI")
                        .font(.system(size: 112, weight: .black, design: .serif))
                        .italic()
                        .foregroundStyle(
                            LinearGradient(colors: [orange, pink, Color.purple], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .shadow(color: pink.opacity(0.35), radius: 24)

                    Text("YOUR PHONE. YOUR PS5. YOUR GAME.")
                        .font(.system(size: 10, weight: .heavy))
                        .tracking(2.2)
                        .foregroundStyle(.white.opacity(0.75))

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Real gameplay streamed from your PS5", systemImage: "play.tv.fill")
                        Label("Touch controls or a paired controller", systemImage: "gamecontroller")
                        Label("Your PlayStation account stays with Sony", systemImage: "lock.shield.fill")
                    }
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.86))
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.12), lineWidth: 1))

                    Button(action: openRemotePlayStore) {
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.down.app.fill")
                            Text("GET PS REMOTE PLAY")
                                .tracking(1.1)
                        }
                        .font(.system(size: 14, weight: .black))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(LinearGradient(colors: [orange, pink], startPoint: .leading, endPoint: .trailing), in: Capsule())
                    }

                    Button(action: openSetupGuide) {
                        Label("PS5 connection setup", systemImage: "link")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(.white.opacity(0.08), in: Capsule())
                    }

                    Text("IMPORTANT: This app is a launcher, not the GTA VI game itself. To play, you need GTA VI on your PS5, Remote Play enabled, and the official PS Remote Play app. This app does not unlock or download paid games.")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.58))
                        .lineSpacing(3)
                        .padding(.top, 4)
                }
                .padding(.horizontal, 24)
                .padding(.top, 28)
                .padding(.bottom, 36)
                .frame(maxWidth: 520, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func openRemotePlayStore() {
        guard let url = URL(string: "https://apps.apple.com/us/app/ps-remote-play/id1436192460") else { return }
        UIApplication.shared.open(url)
    }

    private func openSetupGuide() {
        guard let url = URL(string: "https://www.playstation.com/en-us/support/games/playstation-remote-play-on-mobile-devices/") else { return }
        UIApplication.shared.open(url)
    }
}
