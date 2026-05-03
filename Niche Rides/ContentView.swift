import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            BrowseView()
                .tabItem {
                    Label("Browse", systemImage: "magnifyingglass")
                }

            SellView()
                .tabItem {
                    Label("Sell", systemImage: "plus.circle.fill")
                }

            UserView()
                .tabItem {
                    Label("User", systemImage: "person.crop.circle")
                }
        }
        .tint(Theme.brand)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarBackground(Color.white, for: .tabBar)
    }
}

#Preview {
    ContentView()
}
