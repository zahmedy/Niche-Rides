import SwiftUI

struct BrowseView: View {
    @State private var listings: [Listing] = []
    @State private var query = ""
    @State private var maxPrice = ""
    @State private var maxMileage = ""
    @State private var selectedNiche: Niche = .all
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 10) {
                    VStack(spacing: 10) {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundStyle(Theme.brand)
                            TextField("Keyword", text: $query)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        .padding(12)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                        HStack(spacing: 8) {
                            TextField("Max Price", text: $maxPrice)
                                .keyboardType(.numberPad)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            TextField("Max Mileage", text: $maxMileage)
                                .keyboardType(.numberPad)
                                .padding(10)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }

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

                        NavigationLink {
                            AdvancedSearchView(selectedNiche: selectedNiche)
                        } label: {
                            HStack {
                                Text("Advanced Search")
                                Spacer()
                                Image(systemName: "chevron.right")
                            }
                            .font(.subheadline.weight(.semibold))
                            .padding(10)
                            .background(Color.white.opacity(0.85))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        .buttonStyle(.plain)

                        Button {
                            Task { await loadSearchResults() }
                        } label: {
                            Text(isLoading ? "Loading..." : "Search Listings")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Theme.brand)
                        .disabled(isLoading)
                    }
                    .padding(14)
                    .background(Color.white.opacity(0.9))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal, 16)

                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .foregroundStyle(.red)
                            .padding(.horizontal, 16)
                    }

                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(listings) { listing in
                                ListingCard(listing: listing)
                                    .padding(.horizontal, 16)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .refreshable {
                        await loadSearchResults()
                    }
                }
            }
            .navigationTitle("Browse")
        }
        .task {
            if listings.isEmpty {
                await loadSearchResults()
            }
        }
    }

    private func loadSearchResults() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let mergedQuery = [selectedNiche.searchHint, query.nilIfEmpty].compactMap { $0 }.joined(separator: " ").nilIfEmpty
            let response = try await APIClient.shared.searchCars(query: mergedQuery, priceMax: Int(maxPrice), mileageMax: Int(maxMileage))
            listings = response.items
            errorMessage = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
