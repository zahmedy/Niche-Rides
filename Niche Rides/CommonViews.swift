import SwiftUI
import WebKit

struct ListingCard: View {
    let listing: Listing

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(LinearGradient(colors: [Theme.brand.opacity(0.78), Theme.brandDeep.opacity(0.72)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(height: 132)

            Text(listing.price.map { "$\($0.formatted())" } ?? "Price on request")
                .font(.title3.weight(.bold))
            Text("\(listing.year) \(listing.make) \(listing.model)")
                .font(.headline)
            Text("\(listing.mileage ?? 0) mi • \(listing.city) • \(listing.drivetrain ?? "")")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
    }
}

struct GoogleMark: View {
    var body: some View {
        ZStack {
            Circle().trim(from: 0.0, to: 0.25).stroke(Color(red: 0.92, green: 0.26, blue: 0.21), style: StrokeStyle(lineWidth: 3, lineCap: .round)).rotationEffect(.degrees(-35))
            Circle().trim(from: 0.25, to: 0.5).stroke(Color(red: 0.98, green: 0.74, blue: 0.01), style: StrokeStyle(lineWidth: 3, lineCap: .round)).rotationEffect(.degrees(-35))
            Circle().trim(from: 0.5, to: 0.75).stroke(Color(red: 0.2, green: 0.66, blue: 0.33), style: StrokeStyle(lineWidth: 3, lineCap: .round)).rotationEffect(.degrees(-35))
            Circle().trim(from: 0.75, to: 1.0).stroke(Color(red: 0.26, green: 0.52, blue: 0.96), style: StrokeStyle(lineWidth: 3, lineCap: .round)).rotationEffect(.degrees(-35))
            Rectangle().fill(Color(red: 0.26, green: 0.52, blue: 0.96)).frame(width: 6, height: 3).offset(x: 3)
        }
    }
}

struct LogoMarkView: View {
    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 0) {
            Text("Niche")
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .italic()
                .foregroundStyle(Color(red: 0.06, green: 0.46, blue: 0.43))
            Text("Rides")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.06, green: 0.09, blue: 0.16))
        }
        .overlay(alignment: .bottomLeading) {
            Capsule()
                .fill(Color(red: 0.06, green: 0.46, blue: 0.43))
                .frame(width: 28, height: 3)
                .offset(y: 7)
        }
    }
}

struct LoginWebSheet: UIViewRepresentable {
    let onToken: (String) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onToken: onToken)
    }

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView(frame: .zero)
        view.navigationDelegate = context.coordinator
        view.load(URLRequest(url: URL(string: "https://nicherides.com/login")!))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        private let onToken: (String) -> Void

        init(onToken: @escaping (String) -> Void) {
            self.onToken = onToken
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            webView.evaluateJavaScript("window.localStorage.getItem('nicherides_access_token')") { value, _ in
                guard let token = value as? String, !token.isEmpty else { return }
                self.onToken(token)
            }
        }
    }
}
