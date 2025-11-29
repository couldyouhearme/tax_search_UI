//
//  ContentView.swift
//  tax_search
//
//  Created by Vivian Dev on 11/27/25.
//

import SwiftUI

struct QueryResponse: Codable {
    let request_id: String
    let answer: String
    let faqs: [Faq]
    let latency_ms: Int
}

struct Faq: Codable, Identifiable {
    let id: Int
    let title: String
    let snippet: String
}

struct ContentView: View {
    @State private var query: String = ""
    @State private var answer: String = ""
    @State private var faqs: [Faq] = []
    @State private var isLoading = false

    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                TextField("Enter you tax questions…", text: $query, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...6)

                Button {
                    Task { await runSearch() }
                } label: {
                    Text(isLoading ? "Searching…" : "Search")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(query.trimmingCharacters(in: .whitespaces).isEmpty || isLoading)

                if !answer.isEmpty {
                    Text("Answer:")
                        .font(.headline)
                    ScrollView {
                        Text(answer)
                            .font(.body)
                    }
                    .frame(maxHeight: 200)
                }

                if !faqs.isEmpty {
                    Text("Matched FAQ:")
                        .font(.headline)
                    List(faqs) { faq in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(faq.title).font(.subheadline).bold()
                            Text(faq.snippet).font(.caption)
                        }
                    }
                }

                Spacer()
            }
            .padding()
            .navigationTitle("CA Tax Search")
        }
    }

    func runSearch() async {
        guard let url = URL(string: "http://localhost:8080/api/search") else { return }
        isLoading = true
        defer { isLoading = false }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: String] = ["query": query]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let res = try JSONDecoder().decode(QueryResponse.self, from: data)
            answer = res.answer
            faqs = res.faqs
        } catch {
            print("search failed: \(error)")
        }
    }
}


#Preview {
    ContentView()
}
