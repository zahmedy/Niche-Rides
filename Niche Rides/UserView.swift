import SwiftUI

struct UserView: View {
    @State private var isLoggedIn = AuthStore.shared.token != nil
    @State private var me: MeResponse?
    @State private var myCars: [Listing] = []
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                if isLoggedIn {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            profileCard

                            Text("My Cars")
                                .font(.title3.weight(.bold))
                                .padding(.horizontal, 16)

                            if isLoading {
                                ProgressView()
                                    .padding(.horizontal, 16)
                            }

                            if !errorMessage.isEmpty {
                                Text(errorMessage)
                                    .foregroundStyle(.red)
                                    .padding(.horizontal, 16)
                            }

                            if myCars.isEmpty, !isLoading, errorMessage.isEmpty {
                                Text("No listings yet.")
                                    .foregroundStyle(.secondary)
                                    .padding(.horizontal, 16)
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(myCars) { listing in
                                        NavigationLink {
                                            CarDetailView(listing: listing, selectedNiche: .winter)
                                        } label: {
                                            ListingCard(listing: listing, selectedNiche: .winter)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 12)
                    }
                    .refreshable {
                        await loadUserData()
                    }
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(Theme.brand)

                        Text("You are not signed in")
                            .font(.headline)

                        Text("Use the Sell tab to sign in with Google.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.92))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(16)
                }
            }
            .navigationTitle("User")
            .toolbar {
                if isLoggedIn {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Sign out") {
                            AuthStore.shared.clear()
                            isLoggedIn = false
                            me = nil
                            myCars = []
                        }
                    }
                }
            }
        }
        .task {
            if isLoggedIn, myCars.isEmpty {
                await loadUserData()
            }
        }
    }

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(me?.name ?? me?.userID ?? "Account")
                .font(.headline)
            if let userID = me?.userID {
                Text("@\(userID)")
                    .foregroundStyle(.secondary)
            }
            if let email = me?.email {
                Text(email)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else if let phone = me?.phoneE164 {
                Text(phone)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Text("Role: \(me?.role.capitalized ?? "Seller")")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white.opacity(0.93))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 16)
    }

    private func loadUserData() async {
        isLoading = true
        defer { isLoading = false }

        do {
            async let meTask = APIClient.shared.me()
            async let carsTask = APIClient.shared.myCars()
            let (profile, cars) = try await (meTask, carsTask)
            me = profile
            myCars = cars
            errorMessage = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
