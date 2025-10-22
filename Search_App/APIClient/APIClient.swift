//
//  APIClient.swift
//  Search_App
//
//  Created by Dileep Jaiswal on 22/10/25.
//

import Foundation

final class APIClient {
    
    static let shared = APIClient()
    private init() {}
    
    // MARK: - Generic GET Request
    func get<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await URLSession.shared.data(from: url)
        try validate(response: response)
        return try decode(data: data)
    }
    
    // MARK: - Generic POST Request
    func post<T: Decodable, Body: Encodable>(url: URL, body: Body) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response: response)
        return try decode(data: data)
    }
    
    // MARK: - Generic Search Request (GET + query params)
    func search<T: Decodable>(baseURL: String, queryItems: [URLQueryItem]) async throws -> T {
        guard var components = URLComponents(string: baseURL) else {
            throw APIError.invalidURL
        }        
        guard let url = components.url else {
            throw APIError.invalidURL
        }
        return try await get(url: url)
    }
    
    // MARK: - Helpers
    
    private func decode<T: Decodable>(data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }
    
    private func validate(response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.httpError(status: httpResponse.statusCode)
        }
    }
}
