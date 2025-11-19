import Foundation
import NetworkingKit

public final class PostListViewModel: ObservableObject {
    @Published public private(set) var posts: [Post] = []
    @Published public private(set) var isLoading = false
    @Published public private(set) var errorDescription: String?

    private let postsAPI: PostsAPI

    public init(postsAPI: PostsAPI = JSONPlaceholderPostsAPI()) {
        self.postsAPI = postsAPI
    }

    @MainActor
    public func load() {
        guard !isLoading else { return }
        isLoading = true
        errorDescription = nil

        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let posts = try await postsAPI.fetchPosts()
                self.posts = Array(posts.prefix(10))
            } catch {
                self.errorDescription = error.localizedDescription
            }
            self.isLoading = false
        }
    }
}
