import NetworkingKit
import SwiftUI

public struct PostListView: View {
    @StateObject private var viewModel: PostListViewModel

    public init(viewModel: PostListViewModel = PostListViewModel()) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            content
                .navigationTitle("Latest Posts")
        }
        .onAppear(perform: viewModel.load)
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            ProgressView("Loading...")
                .progressViewStyle(.circular)
        } else if let errorDescription = viewModel.errorDescription {
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.largeTitle)
                Text(errorDescription)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button("Retry", action: viewModel.load)
                    .buttonStyle(.borderedProminent)
            }
            .padding()
        } else if viewModel.posts.isEmpty {
            ContentUnavailableView(
                "No posts yet",
                systemImage: "doc.text",
                description: Text("Pull to refresh to try again.")
            )
        } else {
            List(viewModel.posts) { post in
                PostRow(post: post)
            }
            .listStyle(.plain)
            .refreshable { viewModel.load() }
        }
    }
}

private struct PostRow: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(post.title)
                .font(.headline)
            Text(post.body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    PostListView()
}
