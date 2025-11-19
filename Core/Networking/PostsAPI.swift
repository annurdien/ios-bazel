import Alamofire
import Foundation

public protocol PostsAPI {
    func fetchPosts() async throws -> [Post]
}

public struct JSONPlaceholderPostsAPI: PostsAPI {
    private let decoder: JSONDecoder

    public init(decoder: JSONDecoder = JSONDecoder()) {
        self.decoder = decoder
    }

    public func fetchPosts() async throws -> [Post] {
        try await withCheckedThrowingContinuation { continuation in
            AF.request("https://jsonplaceholder.typicode.com/posts")
                .responseDecodable(of: [Post].self, decoder: decoder) { response in
                    switch response.result {
                    case let .success(posts):
                        continuation.resume(returning: posts)
                    case let .failure(error):
                        continuation.resume(throwing: error)
                    }
                }
        }
    }
}
