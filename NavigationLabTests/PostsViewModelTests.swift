//
//  PostsViewModelTests.swift
//  NavigationLabTests
//
//  Created by M Yunus on 11/08/26.
//

import Testing
@testable import NavigationLab

// ============================================================================
// PostsViewModelTests — Unit tests untuk PostsViewModel.
//
// ~ Analog TypeScript (Jest):
//   describe('PostsViewModel', () => {
//     it('should load posts successfully', async () => { ... })
//     it('should handle error', async () => { ... })
//   })
//
// Framework: Swift Testing (baru, iOS 16+).
// Lebih modern dari XCTest — syntax lebih clean.
//
// PATTERN: Given / When / Then
//   - Given: setup kondisi awal (mock, data)
//   - When: panggil method yang di-test
//   - Then: assert hasil sesuai ekspektasi
//
// KENAPA BISA DI-TEST TANPA NETWORK?
//   Karena ViewModel terima PostsRepositoryProtocol (abstraksi).
//   Di test kita inject MockPostsRepository → data fake, tanpa API call.
//   Ini BUKTI bahwa architecture Level 1 (Protocol + DI) membuat kode testable.
// ============================================================================

@Suite("PostsViewModel Tests")
struct PostsViewModelTests {

    // =========================================================================
    // Test: loadPosts berhasil → state = .loaded
    //
    // ~ Analog Jest:
    //   it('should set state to loaded with posts', async () => {
    //     const mock = new MockPostsRepository()
    //     const vm = new PostsViewModel(mock)
    //     await vm.loadPosts()
    //     expect(vm.state).toEqual({ type: 'loaded', posts: mock.mockPosts })
    //   })
    // =========================================================================
    @Test("loadPosts success → state becomes .loaded with posts")
    @MainActor
    func loadPostsSuccess() async {
        // GIVEN: ViewModel dengan MockRepository (default: shouldFail = false)
        let mock = MockPostsRepository()
        let viewModel = PostsViewModel(repository: mock)

        // WHEN: panggil loadPosts
        await viewModel.loadPosts()

        // THEN: state harus .loaded dengan data dari mock
        if case .loaded(let posts) = viewModel.state {
            #expect(posts.count == 3)                    // mock punya 3 posts
            #expect(posts[0].title == "Mock Post 1")    // data sesuai mock
            #expect(mock.fetchAllCallCount == 1)         // dipanggil tepat 1x
        } else {
            Issue.record("Expected .loaded state, got \(viewModel.state)")
        }
    }

    // =========================================================================
    // Test: loadPosts gagal → state = .error
    //
    // ~ Analog Jest:
    //   it('should set state to error on failure', async () => {
    //     const mock = new MockPostsRepository()
    //     mock.shouldFail = true
    //     const vm = new PostsViewModel(mock)
    //     await vm.loadPosts()
    //     expect(vm.state.type).toBe('error')
    //   })
    // =========================================================================
    @Test("loadPosts failure → state becomes .error")
    @MainActor
    func loadPostsFailure() async {
        // GIVEN: MockRepository yang dikonfigurasi untuk GAGAL
        let mock = MockPostsRepository()
        mock.shouldFail = true
        mock.errorMessage = "Network timeout"
        let viewModel = PostsViewModel(repository: mock)

        // WHEN: panggil loadPosts
        await viewModel.loadPosts()

        // THEN: state harus .error dengan pesan
        if case .error(let message) = viewModel.state {
            #expect(message.contains("Network timeout"))
            #expect(mock.fetchAllCallCount == 1)
        } else {
            Issue.record("Expected .error state, got \(viewModel.state)")
        }
    }

    // =========================================================================
    // Test: state awal = .idle
    //
    // ~ Analog Jest:
    //   it('should start with idle state', () => {
    //     const vm = new PostsViewModel(mock)
    //     expect(vm.state.type).toBe('idle')
    //   })
    // =========================================================================
    @Test("initial state is .idle")
    @MainActor
    func initialState() {
        // GIVEN + WHEN: buat ViewModel baru
        let mock = MockPostsRepository()
        let viewModel = PostsViewModel(repository: mock)

        // THEN: state awal harus .idle
        if case .idle = viewModel.state {
            // OK ✅
        } else {
            Issue.record("Expected .idle state, got \(viewModel.state)")
        }

        // Mock belum dipanggil
        #expect(mock.fetchAllCallCount == 0)
    }

    // =========================================================================
    // Test: loadPost by ID berhasil
    // =========================================================================
    @Test("loadPost by ID returns correct post")
    @MainActor
    func loadPostById() async throws {
        // GIVEN
        let mock = MockPostsRepository()
        let viewModel = PostsViewModel(repository: mock)

        // WHEN
        let post = try await viewModel.loadPost(id: 2)

        // THEN
        #expect(post.id == 2)
        #expect(post.title == "Mock Post 2")
        #expect(mock.fetchByIdCallCount == 1)
        #expect(mock.lastFetchedId == 2)
    }

    // =========================================================================
    // Test: custom mock data
    // Demonstrasi bahwa mock bisa dikonfigurasi per-test.
    // =========================================================================
    @Test("custom mock data works")
    @MainActor
    func customMockData() async {
        // GIVEN: mock dengan data custom
        let mock = MockPostsRepository()
        mock.mockPosts = [
            Post(id: 99, userId: 5, title: "Custom", body: "Custom body")
        ]
        let viewModel = PostsViewModel(repository: mock)

        // WHEN
        await viewModel.loadPosts()

        // THEN
        if case .loaded(let posts) = viewModel.state {
            #expect(posts.count == 1)
            #expect(posts[0].id == 99)
            #expect(posts[0].title == "Custom")
        } else {
            Issue.record("Expected .loaded state")
        }
    }
}
