//
//  KeychainServiceTests.swift
//  NavigationLabTests
//
//  Created by M Yunus on 11/08/26.
//

import Testing
@testable import NavigationLab

// ============================================================================
// KeychainServiceTests — Unit tests untuk KeychainService.
//
// ~ Analog TypeScript (Jest):
//   describe('KeychainService', () => {
//     afterEach(() => { cleanup() })
//     it('should save and load value', () => { ... })
//     it('should delete value', () => { ... })
//   })
//
// CATATAN: Keychain test berjalan di SIMULATOR (bukan unit test murni).
// Keychain hanya tersedia di device/simulator — bukan di CLI test runner.
// Ini berlaku juga di RN (SecureStore hanya bisa di-test di device).
//
// Test key menggunakan prefix "test_" agar tidak mengganggu data production.
// Setiap test membersihkan data setelah selesai (cleanup).
// ============================================================================

@Suite("KeychainService Tests")
struct KeychainServiceTests {

    // Key khusus untuk testing — jangan pakai key production.
    private let testKey = "test_keychain_\(UUID().uuidString)"

    // =========================================================================
    // Test: save dan load kembali
    //
    // ~ Analog Jest:
    //   it('should save and retrieve value', async () => {
    //     await SecureStore.setItemAsync('key', 'secret')
    //     const result = await SecureStore.getItemAsync('key')
    //     expect(result).toBe('secret')
    //   })
    // =========================================================================
    @Test("save and load returns same value")
    func saveAndLoad() {
        // GIVEN
        let value = "my_secret_token_123"

        // WHEN: save
        let saveResult = KeychainService.save(value, forKey: testKey)

        // THEN: save berhasil
        #expect(saveResult == true)

        // WHEN: load
        let loaded = KeychainService.load(forKey: testKey)

        // THEN: value sama
        #expect(loaded == value)

        // CLEANUP
        KeychainService.delete(forKey: testKey)
    }

    // =========================================================================
    // Test: load key yang tidak ada → nil
    //
    // ~ Analog Jest:
    //   it('should return null for non-existent key', async () => {
    //     const result = await SecureStore.getItemAsync('nonexistent')
    //     expect(result).toBeNull()
    //   })
    // =========================================================================
    @Test("load non-existent key returns nil")
    func loadNonExistent() {
        let result = KeychainService.load(forKey: "non_existent_key_\(UUID().uuidString)")
        #expect(result == nil)
    }

    // =========================================================================
    // Test: delete menghapus value
    // =========================================================================
    @Test("delete removes value")
    func deleteValue() {
        // GIVEN: save dulu
        KeychainService.save("to_delete", forKey: testKey)

        // WHEN: delete
        let deleteResult = KeychainService.delete(forKey: testKey)

        // THEN
        #expect(deleteResult == true)
        #expect(KeychainService.load(forKey: testKey) == nil)
    }

    // =========================================================================
    // Test: exists returns true/false correctly
    // =========================================================================
    @Test("exists returns correct boolean")
    func existsCheck() {
        // GIVEN: key belum ada
        let uniqueKey = "exists_test_\(UUID().uuidString)"
        #expect(KeychainService.exists(forKey: uniqueKey) == false)

        // WHEN: save
        KeychainService.save("value", forKey: uniqueKey)

        // THEN: exists = true
        #expect(KeychainService.exists(forKey: uniqueKey) == true)

        // CLEANUP
        KeychainService.delete(forKey: uniqueKey)

        // THEN: exists = false again
        #expect(KeychainService.exists(forKey: uniqueKey) == false)
    }

    // =========================================================================
    // Test: overwrite (save ke key yang sudah ada)
    // =========================================================================
    @Test("save overwrites existing value")
    func overwrite() {
        // GIVEN: save value pertama
        KeychainService.save("first_value", forKey: testKey)

        // WHEN: save value kedua ke key SAMA
        KeychainService.save("second_value", forKey: testKey)

        // THEN: load = value kedua (bukan pertama)
        let loaded = KeychainService.load(forKey: testKey)
        #expect(loaded == "second_value")

        // CLEANUP
        KeychainService.delete(forKey: testKey)
    }

    // =========================================================================
    // Test: empty string bisa disimpan
    // =========================================================================
    @Test("save empty string works")
    func saveEmptyString() {
        // GIVEN + WHEN
        let result = KeychainService.save("", forKey: testKey)

        // THEN
        #expect(result == true)
        #expect(KeychainService.load(forKey: testKey) == "")

        // CLEANUP
        KeychainService.delete(forKey: testKey)
    }
}
