//
//  SupabaseClientProvider.swift
//  SpeakFlow-iOS
//
//  Created by Dhairya bhardwaj on 22/11/26.
//

import Foundation
import Supabase

struct SupabaseConfiguration {
    let url: URL
    let anonKey: String

    static func load(from bundle: Bundle = .main) -> SupabaseConfiguration? {
        guard let fileURL = bundle.url(forResource: "Supabase", withExtension: "plist"),
              let data = try? Data(contentsOf: fileURL),
              let values = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: String],
              let urlString = values["SUPABASE_URL"]?.trimmingCharacters(in: .whitespacesAndNewlines),
              let anonKey = values["SUPABASE_ANON_KEY"]?.trimmingCharacters(in: .whitespacesAndNewlines),
              !urlString.contains("YOUR_"), !anonKey.contains("YOUR_"), !anonKey.isEmpty,
              let url = URL(string: urlString), url.scheme == "https" else {
            return nil
        }
        return SupabaseConfiguration(url: url, anonKey: anonKey)
    }
}

enum SupabaseClientProvider {
    static let shared: SupabaseClient? = {
        guard let configuration = SupabaseConfiguration.load() else { return nil }
        return SupabaseClient(
            supabaseURL: configuration.url,
            supabaseKey: configuration.anonKey,
            options: SupabaseClientOptions(
                auth: .init(emitLocalSessionAsInitialSession: true)
            )
        )
    }()
}
