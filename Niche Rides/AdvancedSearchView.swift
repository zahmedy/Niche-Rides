import SwiftUI

struct AdvancedSearchView: View {
    let selectedNiche: Niche

    @State private var city = ""
    @State private var make = ""
    @State private var model = ""
    @State private var bodyType = ""
    @State private var fuelType = ""
    @State private var drivetrain = ""
    @State private var sort = "newest"
    @State private var results: [Listing] = []
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 12) {
                VStack(spacing: 8) {
                    field("City", text: $city)
                    field("Make", text: $make)
                    field("Model", text: $model)

                    picker("Body Type", value: $bodyType, options: ["", "SUV", "Hatchback", "Sedan", "Pickup", "Van", "Wagon", "Convertible"])
                    picker("Fuel", value: $fuelType, options: ["", "Petrol", "Hybrid", "Diesel", "Electric"])
                    picker("Drivetrain", value: $drivetrain, options: ["", "AWD", "4WD", "FWD", "RWD"])
                    picker("Sort", value: $sort, options: ["newest", "price_asc", "price_desc", "mileage_asc"])

                    Button {
                        Task { await runSearch() }
                    } label: {
                        Text(isLoading ? "Searching..." : "Apply Filters")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
                    .disabled(isLoading)
                }
                .padding(14)
                .background(Color.white.opacity(0.92))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 16)

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .padding(.horizontal, 16)
                }

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(results) { listing in
                            ListingCard(listing: listing)
                                .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
        }
        .navigationTitle("Advanced Search")
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .padding(11)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func picker(_ title: String, value: Binding<String>, options: [String]) -> some View {
        HStack {
            Text(title)
                .font(.subheadline.weight(.semibold))
            Spacer()
            Picker(title, selection: value) {
                ForEach(options, id: \.self) { option in
                    Text(option.isEmpty ? "Any" : option).tag(option)
                }
            }
            .pickerStyle(.menu)
        }
        .padding(10)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func runSearch() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let response = try await APIClient.shared.searchCarsAdvanced(
                query: selectedNiche.searchHint,
                city: city.nilIfEmpty,
                make: make.nilIfEmpty,
                model: model.nilIfEmpty,
                fuelType: fuelType.nilIfEmpty,
                drivetrain: drivetrain.nilIfEmpty,
                bodyType: bodyType.nilIfEmpty,
                sort: sort
            )
            results = response.items
            errorMessage = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
