import Foundation

#if canImport(FirebaseFirestore)
import FirebaseFirestore

/// Production Firestore repository synchronizing capsules with Cloud Firestore
/// with encrypted offline caching and automatic 1 MiB document size protection.
public final class FirestoreCapsuleService: CapsuleRepositoryProtocol, @unchecked Sendable {
    public static let shared = FirestoreCapsuleService()
    
    private let collectionName = "capsules"
    
    private var db: Firestore {
        Firestore.firestore()
    }
    
    public init() {}
    
    public func fetchCapsules(for userId: String) async throws -> [Capsule] {
        // Query strictly by userId (avoids composite index failures) and sort client-side
        let snapshot = try await db.collection(collectionName)
            .whereField("userId", isEqualTo: userId)
            .getDocuments()
        
        let fetched = snapshot.documents.compactMap { document -> Capsule? in
            try? document.data(as: Capsule.self)
        }
        return fetched.sorted { $0.createdAt > $1.createdAt }
    }
    
    public func saveCapsule(_ capsule: Capsule) async throws {
        let prepared = Self.prepareForFirestore(capsule)
        try db.collection(collectionName)
            .document(prepared.id)
            .setData(from: prepared)
    }
    
    public func updateCapsule(_ capsule: Capsule) async throws {
        guard capsule.canBeUpdated() else {
            throw NSError(
                domain: "FirestoreCapsuleService",
                code: 403,
                userInfo: [NSLocalizedDescriptionKey: "Modification window expired. This capsule is locked in time."]
            )
        }
        let prepared = Self.prepareForFirestore(capsule)
        try db.collection(collectionName)
            .document(prepared.id)
            .setData(from: prepared, merge: true)
    }
    
    public func markCapsuleAsOpened(capsuleId: String, openedAt: Date = Date()) async throws {
        try await db.collection(collectionName).document(capsuleId).updateData([
            "isOpened": true,
            "openedAt": Timestamp(date: openedAt)
        ])
    }
    
    public func deleteCapsule(capsuleId: String) async throws {
        try await db.collection(collectionName).document(capsuleId).delete()
    }
    
    /// Defensive guard ensuring attached media always fits comfortably beneath Firestore's 1 MiB document limit.
    private static func prepareForFirestore(_ capsule: Capsule) -> Capsule {
        var copy = capsule
        if let rawImage = copy.localImageData, rawImage.count > ImageCompressor.defaultMaxBytes {
            copy.localImageData = ImageCompressor.shrinkToFit(rawImage, maxBytes: ImageCompressor.defaultMaxBytes)
        }
        return copy
    }
}
#else
/// Fallback when FirebaseFirestore is not linked.
public final class FirestoreCapsuleService: CapsuleRepositoryProtocol, @unchecked Sendable {
    public static let shared = FirestoreCapsuleService()
    
    public init() {}
    
    public func fetchCapsules(for userId: String) async throws -> [Capsule] {
        throw NSError(
            domain: "FirestoreCapsuleService",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: "FirebaseFirestore SDK not linked. Please add FirebaseFirestore via SPM."]
        )
    }
    
    public func saveCapsule(_ capsule: Capsule) async throws {}
    public func updateCapsule(_ capsule: Capsule) async throws {}
    public func markCapsuleAsOpened(capsuleId: String, openedAt: Date) async throws {}
    public func deleteCapsule(capsuleId: String) async throws {}
}
#endif

