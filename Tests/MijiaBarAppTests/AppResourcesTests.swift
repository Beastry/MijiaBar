import Foundation
import Testing
@testable import MijiaBarApp

@Suite struct AppResourcesTests {
    @Test func petFeederBadgesAreBundledAtNativeSize() throws {
        var images: [Data] = []
        for state in ["on", "off"] {
            let url = try #require(AppResources.url("badge-pet-feeder-" + state, "png", subdirectory: "House")
                ?? AppResources.url("badge-pet-feeder-" + state, "png"))
            let data = try Data(contentsOf: url)
            #expect(data.count >= 24)
            #expect(Array(data.prefix(8)) == [137, 80, 78, 71, 13, 10, 26, 10])
            #expect(Array(data.dropFirst(16).prefix(8)) == [0, 0, 0, 12, 0, 0, 0, 12])
            images.append(data)
            for other in ["water-dispenser", "kitchen", "microwave", "oven", "gateway"] {
                let otherURL = try #require(AppResources.url("badge-" + other + "-" + state, "png", subdirectory: "House")
                    ?? AppResources.url("badge-" + other + "-" + state, "png"))
                #expect(data != (try Data(contentsOf: otherURL)))
            }
        }
        #expect(images[0] != images[1])
    }

    @Test func missingResourceReturnsNil() {
        #expect(AppResources.url("nonexistent-\(UUID().uuidString)", "png") == nil)
    }

    @Test func microwaveBadgesAreBundledAtNativeSize() throws {
        var images: [Data] = []
        for state in ["on", "off"] {
            let url = try #require(AppResources.url("badge-microwave-" + state, "png", subdirectory: "House")
                ?? AppResources.url("badge-microwave-" + state, "png"))
            let data = try Data(contentsOf: url)
            #expect(data.count >= 24)
            #expect(Array(data.prefix(8)) == [137, 80, 78, 71, 13, 10, 26, 10])
            #expect(Array(data.dropFirst(16).prefix(8)) == [0, 0, 0, 12, 0, 0, 0, 12])
            images.append(data)
            for other in ["oven", "kitchen", "fridge"] {
                let otherURL = try #require(AppResources.url("badge-" + other + "-" + state, "png", subdirectory: "House")
                    ?? AppResources.url("badge-" + other + "-" + state, "png"))
                #expect(data != (try Data(contentsOf: otherURL)))
            }
        }
        #expect(images[0] != images[1])
    }

    @Test func wirelessSwitchBadgesAreBundledAtNativeSize() throws {
        var images: [Data] = []
        for state in ["on", "off"] {
            let url = try #require(AppResources.url("badge-wireless-switch-" + state, "png", subdirectory: "House")
                ?? AppResources.url("badge-wireless-switch-" + state, "png"))
            let data = try Data(contentsOf: url)
            #expect(data.count >= 24)
            #expect(Array(data.prefix(8)) == [137, 80, 78, 71, 13, 10, 26, 10])
            #expect(Array(data.dropFirst(16).prefix(8)) == [0, 0, 0, 12, 0, 0, 0, 12])
            images.append(data)
        }
        #expect(images[0] != images[1])
    }

    @Test func irRemoteBadgesAreBundledAtNativeSize() throws {
        var images: [Data] = []
        for state in ["on", "off"] {
            let url = try #require(AppResources.url("badge-ir-remote-" + state, "png", subdirectory: "House")
                ?? AppResources.url("badge-ir-remote-" + state, "png"))
            let data = try Data(contentsOf: url)
            #expect(data.count >= 24)
            #expect(Array(data.prefix(8)) == [137, 80, 78, 71, 13, 10, 26, 10])
            #expect(Array(data.dropFirst(16).prefix(8)) == [0, 0, 0, 12, 0, 0, 0, 12])
            images.append(data)
        }
        #expect(images[0] != images[1])
    }

    @Test func missingBundleReturnsNil() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        #expect(AppResources.findBundle(in: []) == nil)
        #expect(AppResources.findBundle(in: [directory, directory.appendingPathComponent("absent")]) == nil)
    }

    @Test func realBundleContainsHouseImages() throws {
        let bundle = try #require(AppResources.bundle)
        #expect(bundle.bundleURL.lastPathComponent == "MijiaBar_MijiaBarApp.bundle")
        #expect(AppResources.findBundle(in: [bundle.bundleURL.deletingLastPathComponent()]) != nil)
        #expect(AppResources.url("house-cutaway-day-unlit", "png", subdirectory: "House")
            ?? AppResources.url("house-cutaway-day-unlit", "png") != nil)
        #expect(AppResources.url("module-living-day-unlit", "png", subdirectory: "House/modules")
            ?? AppResources.url("module-living-day-unlit", "png", subdirectory: "modules")
            ?? AppResources.url("module-living-day-unlit", "png") != nil)
    }

    @Test func sourcesAvoidTrappingResourceAccessor() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
        let files = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var checked = 0
        for case let file as URL in files where file.pathExtension == "swift" {
            let source = try String(contentsOf: file, encoding: .utf8)
            #expect(!source.contains("Bundle.module"), "Unsafe resource accessor in \(file.path)")
            checked += 1
        }
        #expect(checked > 0)
    }

    @Test func bundleContainsPetResources() throws {
        for name in ["cat-short", "dog-short", "pet-spots"] {
            #expect(AppResources.url(name, "json", subdirectory: "House/pets") ?? AppResources.url(name, "json") != nil)
        }
        for pattern in ["solid", "tabby", "tabbyWhite", "bicolor", "calico", "colorpoint"] {
            #expect(AppResources.url("cat-short-" + pattern, "png", subdirectory: "House/pets") ?? AppResources.url("cat-short-" + pattern, "png") != nil)
            #expect(AppResources.url("dog-short-" + pattern, "png", subdirectory: "House/pets") ?? AppResources.url("dog-short-" + pattern, "png") != nil)
        }
    }

    @Test func bundleContainsDecorCatalogAndEverySprite() throws {
        let catalog = try #require(HouseModuleAssets.decorCatalog)
        let bundle = try #require(AppResources.bundle)
        let files = try #require(FileManager.default.enumerator(at: bundle.bundleURL, includingPropertiesForKeys: nil))
        let names = Set(files.compactMap { ($0 as? URL)?.lastPathComponent })
        #expect(names.contains("decor-catalog.json"))
        for item in catalog.items {
            for sprite in item.sprites.values {
                for file in sprite.files { #expect(names.contains(file), "Missing bundled decor sprite: \(file)") }
            }
        }
    }
}
