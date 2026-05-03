import SwiftUI

struct HomeView: View {
    @State private var listings: [Listing] = []
    @State private var errorMessage = ""
    @State private var selectedNiche: Niche = .all

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        LogoMarkView()
                            .padding(.horizontal, 16)
                            .padding(.top, 4)

                        Text("Find nearby cars fast and create simple listings with VIN.")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 16)

                        nichePicker
                            .padding(.horizontal, 16)

                        Text("Nearby Cars")
                            .font(.title3.weight(.bold))
                            .padding(.horizontal, 16)

                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .foregroundStyle(.red)
                                .padding(.horizontal, 16)
                        }

                        VStack(spacing: 12) {
                            ForEach(listings.prefix(8)) { listing in
                                ListingCard(listing: listing)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 10)
                }
                .refreshable {
                    await loadListings(limit: 8)
                }
            }
            .navigationTitle("Niche Rides")
        }
        .task {
            if listings.isEmpty {
                await loadListings(limit: 8)
            }
        }
        .onChange(of: selectedNiche) { _, _ in
            Task { await loadListings(limit: 8) }
        }
    }

    private var nichePicker: some View {
        HStack {
            Text("Niche")
                .font(.subheadline.weight(.semibold))
            Spacer()
            Picker("Niche", selection: $selectedNiche) {
                ForEach(Niche.allCases, id: \.self) { niche in
                    Text(niche.title).tag(niche)
                }
            }
            .pickerStyle(.menu)
        }
        .padding(12)
        .background(Color.white.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func loadListings(limit: Int) async {
        do {
            let response = try await APIClient.shared.searchCars(query: selectedNiche.searchHint, pageSize: limit)
            await MainActor.run {
                listings = response.items
                errorMessage = ""
            }
        } catch {
            await MainActor.run {
                errorMessage = error.localizedDescription
            }
        }
    }
}
