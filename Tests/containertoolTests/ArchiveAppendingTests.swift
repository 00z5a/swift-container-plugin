//===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftContainerPlugin open source project
//
// Copyright (c) 2026 Apple Inc. and the SwiftContainerPlugin project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftContainerPlugin project authors
//
// SPDX-License-Identifier: Apache-2.0
//
//===----------------------------------------------------------------------===//

import class Foundation.FileManager
import struct Foundation.URL
import struct Foundation.UUID
import Tar
import Testing

@testable import containertool

struct ArchiveAppendingTests {
    // Archive members must carry the file's own name, not the percent-encoded form used in URLs
    @Test(arguments: ["a b.txt", "a#b%c.txt", "\u{6c49}.txt"])
    func testResourceNamesAreNotPercentEncoded(name: String) throws {
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try "hello".write(to: root.appending(path: name), atomically: true, encoding: .utf8)

        let archive = try Archive().appendingRecursively(atPath: root.path(percentEncoded: false)).bytes

        let expected = Array("/\(name)".utf8)
        #expect(Array(archive[0..<expected.count]) == expected)
        #expect(archive[expected.count] == 0)
    }

    @Test func testDestinationNameIsNotPercentEncoded() throws {
        let root = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let file = root.appending(path: "source.txt")
        try "hello".write(to: file, atomically: true, encoding: .utf8)

        let archive = try Archive().appendingFile(at: file, to: URL(filePath: "/dest dir/a b.txt")).bytes

        let text = String(decoding: archive, as: UTF8.self)
        #expect(text.contains("/dest dir/a b.txt"))
        #expect(!text.contains("%20"))
    }
}
