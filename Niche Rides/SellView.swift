import PhotosUI
import SwiftUI

struct SellView: View {
    @State private var isLoggedIn = AuthStore.shared.token != nil
    @State private var showLoginSheet = false
    @State private var authStatus = ""

    @State private var city = ""
    @State private var district = ""
    @State private var make = ""
    @State private var model = ""
    @State private var year = ""
    @State private var price = ""
    @State private var mileage = ""
    @State private var title = ""
    @State private var description = ""
    @State private var vin = ""

    @State private var bodyType = "SUV"
    @State private var transmission = "Automatic"
    @State private var fuelType = "Petrol"
    @State private var drivetrain = "AWD"
    @State private var engineCylinders = ""
    @State private var engineVolume = ""
    @State private var condition = "Used"
    @State private var color = ""

    @State private var selectedHighlights: Set<String> = []

    @State private var pickedImage: PhotosPickerItem?
    @State private var vinImageData: Data?

    @State private var isWorking = false
    @State private var statusText = ""

    private let highlights = [
        "winter tires", "heated seats", "remote start", "garage kept",
        "service records", "one owner", "clean title", "no accidents",
        "new tires", "recent maintenance"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 12) {
                        if isLoggedIn {
                            listingForm
                        } else {
                            signInCard
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Sell")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    UserToolbarButton()
                }
            }
        }
        .onChange(of: pickedImage) { _, newItem in
            guard let newItem else { return }
            Task {
                vinImageData = try? await newItem.loadTransferable(type: Data.self)
            }
        }
        .sheet(isPresented: $showLoginSheet) {
            LoginWebSheet { token in
                AuthStore.shared.save(token: token)
                isLoggedIn = true
                authStatus = "Signed in with Google"
                showLoginSheet = false
            }
        }
    }

    private var signInCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Secure seller access")
                .font(.headline)

            Text("Sign in to unlock VIN tools, AI pricing, drafts, and publishing.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button {
                showLoginSheet = true
            } label: {
                HStack(spacing: 10) {
                    GoogleMark()
                        .frame(width: 18, height: 18)
                    Text("Continue with Google")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.brand)

            if !authStatus.isEmpty {
                Text(authStatus)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.93))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var listingForm: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Create Listing")
                .font(.title3.weight(.bold))

            vinToolsSection
            basicsSection
            specificationSection
            highlightsSection
            descriptionSection
            actionsSection

            if !statusText.isEmpty {
                Text(statusText)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var vinToolsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("VIN Tools")
                .font(.headline)

            HStack {
                TextField("VIN", text: $vin)
                    .textFieldStyle(.roundedBorder)
                Button("Decode VIN") { Task { await decodeVIN() } }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
            }

            HStack {
                PhotosPicker(selection: $pickedImage, matching: .images) {
                    Label("Choose VIN Photo", systemImage: "camera")
                }
                .buttonStyle(.bordered)

                Button("Scan VIN") { Task { await scanVIN() } }
                    .buttonStyle(.bordered)
                    .disabled(vinImageData == nil)
            }
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var basicsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Basics")
                .font(.headline)

            field("City", text: $city)
            field("District", text: $district)
            field("Make", text: $make)
            field("Model", text: $model)
            field("Year", text: $year, number: true)
            field("Title", text: $title)

            field("Price", text: $price, number: true)
            Button("Predict Price") { Task { await predictPrice() } }
                .buttonStyle(.bordered)
            Text("Price estimate is not exact. Please confirm market pricing before publishing.")
                .font(.caption)
                .foregroundStyle(.secondary)

            field("Mileage", text: $mileage, number: true)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var specificationSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Specifications")
                .font(.headline)

            picker("Body Type", selection: $bodyType, options: ["SUV", "Hatchback", "Sedan", "Pickup", "Van", "Wagon", "Convertible"])
            picker("Transmission", selection: $transmission, options: ["Automatic", "Manual"])
            picker("Fuel", selection: $fuelType, options: ["Petrol", "Hybrid", "Diesel", "Electric"])
            picker("Drivetrain", selection: $drivetrain, options: ["AWD", "4WD", "FWD", "RWD"])
            picker("Condition", selection: $condition, options: ["Used", "New"])

            field("Engine Cylinders", text: $engineCylinders, number: true)
            field("Engine Volume (L)", text: $engineVolume, number: true)
            field("Color", text: $color)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var highlightsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Seller-confirmed highlights")
                .font(.headline)

            FlexibleTagList(items: highlights, selectedItems: $selectedHighlights)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
                .font(.headline)

            TextField("Describe condition, maintenance, and features", text: $description, axis: .vertical)
                .lineLimit(5, reservesSpace: true)
                .padding(11)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            Button("Draft Description") { Task { await fillDescription() } }
                .buttonStyle(.bordered)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var actionsSection: some View {
        VStack(spacing: 10) {
            Button(isWorking ? "Publishing..." : "Publish Listing") {
                Task { await publishListing() }
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.brand)
            .disabled(isWorking)
        }
    }

    private func field(_ label: String, text: Binding<String>, number: Bool = false) -> some View {
        TextField(label, text: text)
            .keyboardType(number ? .numberPad : .default)
            .padding(11)
            .background(Color(white: 0.98))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func picker(_ title: String, selection: Binding<String>, options: [String]) -> some View {
        HStack {
            Text(title)
                .font(.subheadline.weight(.semibold))
            Spacer()
            Picker(title, selection: selection) {
                ForEach(options, id: \.self) { option in
                    Text(option).tag(option)
                }
            }
            .pickerStyle(.menu)
        }
        .padding(10)
        .background(Color(white: 0.98))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func decodeVIN() async {
        guard isLoggedIn else { statusText = "Login required"; return }
        do {
            let result = try await APIClient.shared.decodeVIN(vin: vin)
            applyVin(result)
            statusText = "VIN decoded"
        } catch {
            statusText = error.localizedDescription
        }
    }

    private func scanVIN() async {
        guard isLoggedIn else { statusText = "Login required"; return }
        guard let data = vinImageData else { statusText = "Pick an image first"; return }
        do {
            let result = try await APIClient.shared.scanVIN(imageData: data, contentType: "image/jpeg")
            applyVin(result)
            statusText = "VIN scanned"
        } catch {
            statusText = error.localizedDescription
        }
    }

    private func fillDescription() async {
        guard let payload = assistPayload else { statusText = "Fill make, model, and year"; return }
        do {
            let result = try await APIClient.shared.fillDescription(payload: payload)
            description = result.description
            statusText = "Description drafted"
        } catch {
            statusText = error.localizedDescription
        }
    }

    private func predictPrice() async {
        guard let payload = assistPayload else { statusText = "Fill make, model, and year"; return }
        do {
            let result = try await APIClient.shared.predictPrice(payload: payload)
            price = String(result.price)
            statusText = "Price estimate applied"
        } catch {
            statusText = error.localizedDescription
        }
    }

    private func publishListing() async {
        guard let payload = carPayload else { statusText = "Fill required fields first"; return }
        isWorking = true
        defer { isWorking = false }

        do {
            _ = try await APIClient.shared.createCar(payload: payload)
            statusText = "Listing saved"
        } catch {
            statusText = error.localizedDescription
        }
    }

    private var assistPayload: SellAssistPayload? {
        guard let y = Int(year), !make.isEmpty, !model.isEmpty else { return nil }
        return SellAssistPayload(
            city: city.nilIfEmpty,
            make: make,
            model: model,
            year: y,
            price: Int(price),
            mileage: Int(mileage),
            bodyType: bodyType,
            transmission: transmission,
            fuelType: fuelType,
            drivetrain: drivetrain,
            engineCylinders: Int(engineCylinders),
            engineVolume: Double(engineVolume),
            condition: condition,
            color: color.nilIfEmpty,
            title: title.nilIfEmpty,
            description: description.nilIfEmpty
        )
    }

    private var carPayload: CreateCarPayload? {
        guard let y = Int(year), !city.isEmpty, !make.isEmpty, !model.isEmpty, !description.isEmpty else { return nil }
        return CreateCarPayload(
            city: city,
            make: make,
            model: model,
            year: y,
            price: Int(price),
            mileage: Int(mileage),
            bodyType: bodyType,
            transmission: transmission,
            fuelType: fuelType,
            drivetrain: drivetrain,
            engineCylinders: Int(engineCylinders),
            engineVolume: Double(engineVolume),
            condition: condition,
            color: color.nilIfEmpty,
            title: title.nilIfEmpty,
            description: description
        )
    }

    private func applyVin(_ vinResult: VinScanResponse) {
        vin = vinResult.vin
        make = vinResult.make ?? make
        model = vinResult.model ?? model
        if let y = vinResult.year { year = String(y) }
        bodyType = vinResult.bodyType ?? bodyType
        transmission = vinResult.transmission ?? transmission
        fuelType = vinResult.fuelType ?? fuelType
        drivetrain = vinResult.drivetrain ?? drivetrain
        if let c = vinResult.engineCylinders { engineCylinders = String(c) }
        if let v = vinResult.engineVolume { engineVolume = String(v) }
    }
}

private struct FlexibleTagList: View {
    let items: [String]
    @Binding var selectedItems: Set<String>

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), spacing: 8)], spacing: 8) {
            ForEach(items, id: \.self) { item in
                Button {
                    if selectedItems.contains(item) {
                        selectedItems.remove(item)
                    } else {
                        selectedItems.insert(item)
                    }
                } label: {
                    Text(item)
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 10)
                        .background(selectedItems.contains(item) ? Theme.brand.opacity(0.15) : Color(white: 0.97))
                        .foregroundStyle(selectedItems.contains(item) ? Theme.brand : .primary)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
