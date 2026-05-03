import SwiftUI

struct CarDetailView: View {
    let listing: Listing
    let selectedNiche: Niche

    @State private var detailedListing: Listing?
    @State private var contact: PublicContact?
    @State private var seller: PublicSeller?
    @State private var offers: OfferSummary?
    @State private var comments: [ChatMessage] = []
    @State private var offerAmount = ""
    @State private var offerVisibility = "public"
    @State private var commentDraft = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var selectedPhotoIndex = 0

    private var currentListing: Listing {
        detailedListing ?? listing
    }

    private var orderedPhotos: [ListingPhoto] {
        currentListing.photos.sorted(by: sortPhotos)
    }

    private var isLoggedIn: Bool {
        AuthStore.shared.token != nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                photoGallery

                VStack(alignment: .leading, spacing: 8) {
                    Text((currentListing.title?.nilIfEmpty) ?? "\(String(currentListing.year)) \(currentListing.make) \(currentListing.model)")
                        .font(.title2.weight(.bold))
                    Text(currentListing.price.map { "$\($0.formatted())" } ?? "Price on request")
                        .font(.title3.weight(.semibold))
                    if let nicheLabel = currentListing.nicheScores?[selectedNiche.rawValue]?.label {
                        Text(nicheLabel)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white)
                            .clipShape(Capsule())
                    }
                }

                specGrid
                contactSection
                offersSection
                commentsSection

                if let description = currentListing.description, !description.isEmpty {
                    sectionCard(title: "Description") {
                        Text(description)
                            .foregroundStyle(.secondary)
                    }
                }

                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }

                Link(destination: URL(string: "https://nicherides.com/cars/\(currentListing.id)")!) {
                    Text("Open Full Listing")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.brand)
            }
            .padding(16)
        }
        .background(Theme.background)
        .navigationTitle("Car Details")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if detailedListing == nil {
                await loadDetail()
            }
        }
        .refreshable {
            await loadDetail()
        }
    }

    @ViewBuilder
    private var photoGallery: some View {
        if orderedPhotos.isEmpty {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(LinearGradient(colors: [Theme.brand.opacity(0.78), Theme.brandDeep.opacity(0.72)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(height: 240)
        } else {
            TabView(selection: $selectedPhotoIndex) {
                ForEach(Array(orderedPhotos.enumerated()), id: \.offset) { index, photo in
                    if let url = URL(string: photo.publicURL) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            LinearGradient(colors: [Theme.brand.opacity(0.35), Theme.brandDeep.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        }
                        .tag(index)
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .automatic))
            .frame(height: 260)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var specGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Specifications")
                .font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                specCell("Make", currentListing.make)
                specCell("Model", currentListing.model)
                specCell("Year", String(currentListing.year))
                specCell("Mileage", currentListing.mileage.map { "\($0.formatted()) mi" } ?? "—")
                specCell("City", currentListing.city)
                specCell("District", currentListing.district ?? "—")
                specCell("Transmission", currentListing.transmission ?? "—")
                specCell("Fuel", currentListing.fuelType ?? "—")
                specCell("Drivetrain", currentListing.drivetrain ?? "—")
                specCell("Engine Cylinders", currentListing.engineCylinders.map(String.init) ?? "—")
                specCell("Engine Volume", currentListing.engineVolume.map { "\($0) L" } ?? "—")
                specCell("Body Type", currentListing.bodyType ?? "—")
                specCell("Condition", currentListing.condition ?? "—")
                specCell("Color", currentListing.color ?? "—")
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var contactSection: some View {
        sectionCard(title: "Contact Seller") {
            VStack(alignment: .leading, spacing: 10) {
                if let userID = seller?.userID {
                    Text("@\(userID)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else if let name = seller?.name {
                    Text(name)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 10) {
                    if let smsURL = contact?.smsURL, let url = URL(string: smsURL) {
                        Link(destination: url) {
                            Text("Text Seller")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }

                    if let whatsappURL = contact?.whatsappURL, let url = URL(string: whatsappURL) {
                        Link(destination: url) {
                            Text("WhatsApp")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }

                if contact?.smsURL == nil, contact?.whatsappURL == nil {
                    Text("Seller has not enabled direct messaging.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var offersSection: some View {
        sectionCard(title: "Offers & Bids") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Highest offer: \(offers?.highestOffer.map { "$\($0.formatted())" } ?? "None")")
                    .font(.subheadline.weight(.semibold))
                Text("\(offers?.offerCount ?? 0) bids")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let accepted = offers?.acceptedOffer {
                    Text("Accepted offer: $\(accepted.amount.formatted())")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if isLoggedIn {
                    TextField("Your offer", text: $offerAmount)
                        .keyboardType(.numberPad)
                        .padding(11)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Picker("Offer Type", selection: $offerVisibility) {
                        Text("Public Bid").tag("public")
                        Text("Private Offer").tag("private")
                    }
                    .pickerStyle(.segmented)

                    Button("Place Offer") {
                        Task { await placeOffer() }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.brand)
                    .disabled(!(offers?.biddingOpen ?? true))
                } else {
                    Text("Sign in to bid or send an offer.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let entries = offers?.offers, !entries.isEmpty {
                    ForEach(entries.prefix(5)) { offer in
                        HStack {
                            Text(offer.visibility.capitalized)
                            Spacer()
                            Text("$\(offer.amount.formatted())")
                        }
                        .font(.caption)
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    private var commentsSection: some View {
        sectionCard(title: "Comments") {
            VStack(alignment: .leading, spacing: 10) {
                if comments.isEmpty {
                    Text(isLoggedIn ? "No comments yet." : "Sign in to view and add comments.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(comments) { comment in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(comment.message)
                            Text("\(comment.senderPublicUserID.map { "@\($0)" } ?? "User")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(10)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }

                if isLoggedIn {
                    TextField("Write your comment...", text: $commentDraft)
                        .padding(11)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    Button("Add Comment") {
                        Task { await addComment() }
                    }
                    .buttonStyle(.bordered)
                    .disabled(commentDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func specCell(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.medium))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
            content()
        }
        .padding(14)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func sortPhotos(_ lhs: ListingPhoto, _ rhs: ListingPhoto) -> Bool {
        if (lhs.isCover ?? false) != (rhs.isCover ?? false) {
            return (lhs.isCover ?? false) && !(rhs.isCover ?? false)
        }
        return (lhs.sortOrder ?? 0) < (rhs.sortOrder ?? 0)
    }

    private func loadDetail() async {
        isLoading = true
        defer { isLoading = false }
        do {
            async let detailTask = APIClient.shared.publicCarDetail(id: listing.id)
            async let offersTask = APIClient.shared.offers(carID: listing.id)
            let detail = try await detailTask
            detailedListing = detail.listing
            seller = detail.seller
            contact = detail.contact
            offers = try? await offersTask
            if isLoggedIn {
                comments = (try? await APIClient.shared.comments(carID: listing.id)) ?? []
            }
            errorMessage = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func placeOffer() async {
        guard let amount = Int(offerAmount), amount > 0 else {
            errorMessage = "Enter a valid offer amount."
            return
        }
        do {
            _ = try await APIClient.shared.submitOffer(carID: listing.id, amount: amount, visibility: offerVisibility)
            offerAmount = ""
            offers = try await APIClient.shared.offers(carID: listing.id)
            errorMessage = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func addComment() async {
        let text = commentDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        do {
            let comment = try await APIClient.shared.addComment(carID: listing.id, message: text)
            comments.append(comment)
            commentDraft = ""
            errorMessage = ""
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
