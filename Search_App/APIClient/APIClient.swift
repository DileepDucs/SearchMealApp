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
        guard let components = URLComponents(string: baseURL) else {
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

/*
 this is a very good place to deeply understand async/await, try/throw, encoding/decoding, and error handling in Swift.
 Let’s go through each and every part of your APIClient, line by line, in full clarity.
 🧩 1️⃣ Class Declaration
 final class APIClient {
 final means this class cannot be subclassed.
 👉 This is useful when you want to protect your networking layer from being overridden or extended incorrectly.
 🧩 2️⃣ Singleton Pattern
 static let shared = APIClient()
 private init() {}
 static let shared → creates a single, shared instance of APIClient for your whole app.
 private init() → makes sure no one else can create another instance.
 💡 Together, this is a Singleton Pattern — you access it using:
 APIClient.shared
 so you don’t have to create new instances everywhere.
 🧩 3️⃣ Generic GET Request
 func get<T: Decodable>(url: URL) async throws -> T {
     let (data, response) = try await URLSession.shared.data(from: url)
     try validate(response: response)
     return try decode(data: data)
 }
 Let’s break this down:
 ➜ T: Decodable
 T is a generic type parameter.
 It means this method can decode any data model that conforms to the Decodable protocol.
 Example:
 let meal: Meal = try await APIClient.shared.get(url: someURL)
 Here T becomes Meal.
 ➜ async throws
 async → this function runs asynchronously, meaning it can suspend while waiting for network responses.
 throws → it can throw errors when something goes wrong (e.g. invalid URL, decoding failure).
 ➜ try await URLSession.shared.data(from:)
 await waits for the network call to complete asynchronously.
 try because the call can throw an error (e.g. no internet, timeout, etc).
 It returns a tuple (data, response):
 data: raw bytes of the HTTP response.
 response: metadata like status code, headers, etc.
 ➜ try validate(response:)
 Calls a helper function to check the HTTP status code.
 If it’s not 200–299 → throws APIError.httpError.
 ➜ try decode(data:)
 Converts the Data into your model (T), using JSONDecoder.
 🧩 4️⃣ Generic POST Request
 func post<T: Decodable, Body: Encodable>(url: URL, body: Body) async throws -> T {
     var request = URLRequest(url: url)
     request.httpMethod = "POST"
     request.addValue("application/json", forHTTPHeaderField: "Content-Type")
     request.httpBody = try JSONEncoder().encode(body)
     
     let (data, response) = try await URLSession.shared.data(for: request)
     try validate(response: response)
     return try decode(data: data)
 }
 ➜ T: Decodable, Body: Encodable
 The response type T must be Decodable.
 The body type must be Encodable, meaning it can be converted to JSON.
 ➜ JSONEncoder().encode(body)
 Converts your Swift struct or class into JSON data.
 Example:
 struct LoginRequest: Encodable { let username: String; let password: String }
 → turns into JSON like {"username":"abc","password":"123"}
 ➜ URLSession.shared.data(for: request)
 Sends the HTTP POST request.
 Returns (data, response) when the server replies.
 ➜ Then same as GET: validate + decode.
 🧩 5️⃣ Search (GET with Query Params)
 func search<T: Decodable>(baseURL: String, queryItems: [URLQueryItem]) async throws -> T {
     guard let components = URLComponents(string: baseURL) else {
         throw APIError.invalidURL
     }
     guard let url = components.url else {
         throw APIError.invalidURL
     }
     return try await get(url: url)
 }
 Uses URLComponents to safely build a URL with query parameters.
 Checks if it forms a valid URL → else throws APIError.invalidURL.
 Then reuses the generic get method for fetching data.
 💡 You could also add:
 components.queryItems = queryItems
 to append queries like ?s=chicken.
 🧩 6️⃣ Helper: Decode
 private func decode<T: Decodable>(data: Data) throws -> T {
     do {
         return try JSONDecoder().decode(T.self, from: data)
     } catch {
         throw APIError.decodingError(error)
     }
 }
 ➜ JSONDecoder().decode(T.self, from: data)
 Converts JSON into your Swift model type T.
 Example:
 struct Meal: Decodable { let strMeal: String }
 If the JSON is {"strMeal": "Chicken Curry"}, it will decode into Meal(strMeal: "Chicken Curry").
 ➜ catch / throw
 If decoding fails, it throws your custom APIError.decodingError(error).
 🧩 7️⃣ Helper: Validate Response
 private func validate(response: URLResponse) throws {
     guard let httpResponse = response as? HTTPURLResponse else {
         throw APIError.invalidResponse
     }
     guard (200...299).contains(httpResponse.statusCode) else {
         throw APIError.httpError(status: httpResponse.statusCode)
     }
 }
 URLResponse is a generic type.
 So we first check if it’s actually an HTTPURLResponse (HTTP-based).
 Then we check status code:
 ✅ 200...299 → OK
 ❌ otherwise throw APIError.httpError
 ⚙️ 8️⃣ Understanding try, throws, catch, and async/await
 Keyword    Meaning
 throw    Raise an error when something fails
 throws    Function can throw errors
 try    You’re calling a throwing function
 do–catch    You handle thrown errors
 async    Function executes asynchronously
 await    Pause execution until async work finishes
 Example:
 do {
     let meals: Meals = try await APIClient.shared.get(url: someURL)
 } catch {
     print("Error: \(error)")
 }
 🧠 Summary in plain English
 This APIClient is a reusable networking layer:
 Handles both GET and POST generically.
 Uses Swift’s async/await for concurrency.
 Uses Codable (Encodable + Decodable) for safe JSON parsing.
 Uses throws and try for clean error propagation.
 Centralizes all network error checking (validate, decode).
 Built as a singleton for global usage.
 */
