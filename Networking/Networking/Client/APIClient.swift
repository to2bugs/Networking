//
//  APIClient.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/6.
// 可能需要配置URLSession和JSONDecoder，所以独立出来

import Foundation

struct APIClient {
	let baseURL: URL
	// 因为可能需要配置URLSession和JSONDecoder，再将其传递给程序
	var session: URLSession = .shared
	var decoder: JSONDecoder = JSONDecoder()
	
	/// 请求的通用操作
	func execute<Response: Decodable>(_ apiRequest: APIRequest<Response>) async throws -> Response {
		do {
			let request = try apiRequest.makeURLRequest(baseURL: baseURL)
			let (data, response) = try await self.session.data(for: request)
			
			guard let httpResponse = response as? HTTPURLResponse else {
				throw NetworkError.invalidResponse
			}
			guard 200...299 ~= httpResponse.statusCode else {
				let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
				print("Update failed: \(httpResponse.statusCode) - \(bodyString)")
				throw NetworkError.httpStatus(code: httpResponse.statusCode)
			}
			
			return try self.decoder.decode(Response.self, from: data)
		} catch {
			let mapped = NetworkErrorMapper.map(error)
			throw mapped
		}
	}
}
