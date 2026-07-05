//
//  APIRequest.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/5.
//

/**
 解释：

 baseURL.appendingPathComponent(path)
 baseURL 通常是一个基础地址，例如 https://api.example.com。
 appendingPathComponent(path) 在基础 URL 后面拼接路径（自动处理 /）。
 示例：baseURL = "https://api.example.com"，path = "users" → 结果是 https://api.example.com/users。


 URLComponents(url: ..., resolvingAgainstBaseURL: true)
 把拼接后的 URL 转换为 URLComponents 对象。
 resolvingAgainstBaseURL: true 表示如果传入的是相对路径，会尝试基于 baseURL 来解析（通常设为 true 更安全）。

 guard var ... else { throw ... }
 如果 URLComponents 初始化失败（比如 baseURL 格式不合法），就立即抛出 URLError(.badURL) 错误。
 使用 var 是为了后面可以修改这个 urlComponents（添加 query 参数）。
 
 
 
 解释：

 queryItems 是一个 [URLQueryItem] 数组，代表 URL 中的查询参数（?key=value&key2=value2）。
 如果数组不为空，就把这些查询参数赋值给 urlComponents。
 URLComponents 会自动帮你正确编码参数（处理中文、特殊字符等）。
 
 
 解释：

 最后把 URLComponents 转回真正的 URL 对象。
 再次使用 guard 确保转换成功（理论上很少失败，但保持防御性编程是好习惯）。
 如果失败同样抛出 badURL 错误。
 
 
 逐行拆解

 var mergedHeaders = defaultHeaders
 把 defaultHeaders 复制一份给 mergedHeaders。
 因为后面要修改，所以必须用 var 声明（可变）。

 mergedHeaders.merge(self.headers) { oldValue, newValue in newValue }
 调用字典的 merge 方法，将 self.headers 中的键值对合并到 mergedHeaders 中。
 { oldValue, newValue in newValue } 是关键的合并策略（uniquingKeysWith 闭包）：
 当两个字典出现相同的 key 时：
 oldValue：原来 mergedHeaders（即 defaultHeaders）中的值
 newValue：来自 self.headers 中的值

 这里直接返回 newValue，意味着 后者优先（self.headers 会覆盖 defaultHeaders 中相同的键）。
 */

import Foundation

struct APIRequest<Response: Decodable> {
	let method: HTTPMethod
	let path: APIRoute
	var queryItems: [URLQueryItem]
	var headers: [String: String]
	var body: Data?
	
	// for GET or DELETE
	init(
		method: HTTPMethod,
		path: APIRoute,
		queryItems: [URLQueryItem] = [],
		headers: [String : String],
		body: Data? = nil
	) {
		self.method = method
		self.path = path
		self.queryItems = queryItems
		self.headers = headers
		self.body = body
	}
	
	// for UPDATE or CREATE
	init<Body: Encodable>(
		method: HTTPMethod,
		path: APIRoute,
		queryItems: [URLQueryItem] = [],
		headers: [String : String],
		encoder: JSONEncoder = JSONEncoder(),
		body: Body
	) throws {
		self.method = method
		self.path = path
		self.queryItems = queryItems
		self.headers = headers
		self.body = try encoder.encode(body)
		
		if self.headers["Content-Type"] == nil {
			self.headers["Content-Type"] = "application/json"
		}
	}
	
	/// //
	
	/// 构建URLRequest，defaultHeaders把额外的数据中存放在headers中，例如token、APIKey...
	func makeURLRequest(baseURL: URL, defaultHeaders: [String: String] = [:]) throws -> URLRequest {
		// 创建可以修改的URLComponents: 根据URL进行解析，
		guard var urlComponents = URLComponents(
			url: baseURL.appendingPathComponent(self.path.path),
			resolvingAgainstBaseURL: true
		) else {
			throw URLError(.badURL)
		}
		
		if !self.queryItems.isEmpty {
			urlComponents.queryItems = self.queryItems
		}
		
		guard let url = urlComponents.url else {
			throw URLError(.badURL)
		}
		
		/// //
		
		var request = URLRequest(url: url)
		request.httpMethod = self.method.rawValue
		
		var mergedHeaders = defaultHeaders
		// 将 self.headers 中的键值对合并到 mergedHeaders 中
		mergedHeaders.merge(self.headers) { oldValue, newValue in
			// 如果有重复的话，将self.headers中的值作为最终值
			newValue
		}
		request.allHTTPHeaderFields = mergedHeaders
		
		request.httpBody = self.body
		
		return request
	}
}
