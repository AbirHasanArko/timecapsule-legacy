import Foundation

/// Mock authentication service allowing rapid testing and guest exploration
/// without network dependencies.
public final class MockAuthService: AuthServiceProtocol, @unchecked Sendable {
    private static let persistedUserKey = "com.timecapsule.mock.currentUser"
    public private(set) var currentUser: UserProfile?
    
    public init(autoLogin: Bool = true) {
        if let data = UserDefaults.standard.data(forKey: Self.persistedUserKey),
           let savedUser = try? JSONDecoder().decode(UserProfile.self, from: data) {
            self.currentUser = savedUser
        } else if autoLogin {
            let demoUser = UserProfile(
                id: "demo_user",
                email: "traveler@timecapsule.app",
                displayName: "Time Traveler"
            )
            self.currentUser = demoUser
            Self.persistUser(demoUser)
        }
    }
    
    public func signIn(email: String, password: String) async throws -> UserProfile {
        // Simulated network latency
        try await Task.sleep(nanoseconds: 300_000_000)
        
        let normalizedId = "user_\(email.lowercased().trimmingCharacters(in: .whitespaces))"
        let user = UserProfile(
            id: normalizedId,
            email: email,
            displayName: email.components(separatedBy: "@").first?.capitalized ?? "Traveler"
        )
        self.currentUser = user
        Self.persistUser(user)
        return user
    }
    
    public func signUp(email: String, password: String, displayName: String?) async throws -> UserProfile {
        try await Task.sleep(nanoseconds: 300_000_000)
        
        let normalizedId = "user_\(email.lowercased().trimmingCharacters(in: .whitespaces))"
        let user = UserProfile(
            id: normalizedId,
            email: email,
            displayName: displayName ?? "Traveler"
        )
        self.currentUser = user
        Self.persistUser(user)
        return user
    }
    
    public func sendPasswordReset(email: String) async throws {
        try await Task.sleep(nanoseconds: 200_000_000)
    }
    
    public func signOut() throws {
        self.currentUser = nil
        UserDefaults.standard.removeObject(forKey: Self.persistedUserKey)
    }
    
    private static func persistUser(_ user: UserProfile) {
        if let data = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(data, forKey: persistedUserKey)
        }
    }
}

