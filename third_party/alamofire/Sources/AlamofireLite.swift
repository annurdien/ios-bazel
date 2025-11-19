import Foundation

public enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

public protocol URLConvertible {
    func asURL() throws -> URL
}

extension String: URLConvertible {
    public func asURL() throws -> URL {
        guard let url = URL(string: self) else {
            throw AFError.invalidURL(self)
        }
        return url
    }
}

extension URL: URLConvertible {
    public func asURL() throws -> URL {
        self
    }
}

public enum AFError: Error, LocalizedError {
    case invalidURL(String)
    case underlying(Error)
    case unexpectedStatus(Int)
    case noData
    case decoding(Error)

    public var errorDescription: String? {
        switch self {
        case let .invalidURL(raw):
            return "Invalid URL: \(raw)"
        case let .underlying(error):
            return error.localizedDescription
        case let .unexpectedStatus(code):
            return "Unexpected response status: \(code)"
        case .noData:
            return "The server responded with empty data."
        case let .decoding(error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}

public final class DataRequest {
    private let urlRequest: URLRequest
    private let session: URLSession
    private let initialError: AFError?

    init(
        urlRequest: URLRequest,
        session: URLSession = .shared,
        initialError: AFError? = nil
    ) {
        self.urlRequest = urlRequest
        self.session = session
        self.initialError = initialError
    }

    @discardableResult
    public func responseDecodable<T: Decodable>(
        decoder: JSONDecoder = JSONDecoder(),
        completionHandler: @escaping (Result<T, AFError>) -> Void
    ) -> Self {
        if let initialError {
            DispatchQueue.main.async {
                completionHandler(.failure(initialError))
            }
            return self
        }

        let task = session.dataTask(with: urlRequest) { data, response, error in
            let result: Result<T, AFError>

            if let error {
                result = .failure(.underlying(error))
            } else if let httpResponse = response as? HTTPURLResponse,
                      !(200..<300).contains(httpResponse.statusCode) {
                result = .failure(.unexpectedStatus(httpResponse.statusCode))
            } else if let data {
                do {
                    let decoded = try decoder.decode(T.self, from: data)
                    result = .success(decoded)
                } catch {
                    result = .failure(.decoding(error))
                }
            } else {
                result = .failure(.noData)
            }

            DispatchQueue.main.async {
                completionHandler(result)
            }
        }

        task.resume()
        return self
    }
}

public enum AF {
    @discardableResult
    public static func request(
        _ convertible: URLConvertible,
        method: HTTPMethod = .get,
        headers: [String: String] = [:]
    ) -> DataRequest {
        let url: URL
        do {
            url = try convertible.asURL()
        } catch {
            let placeholderURL = URL(string: "https://example.invalid")!
            let request = URLRequest(url: placeholderURL)
            let afError = (error as? AFError) ?? .underlying(error)
            return DataRequest(urlRequest: request, initialError: afError)
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        for (header, value) in headers {
            request.addValue(value, forHTTPHeaderField: header)
        }

        return DataRequest(urlRequest: request)
    }
}
