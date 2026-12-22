import Foundation
import Testing
@testable import MijiaCore

@Suite struct CoffeeMachineCategoryTests {
    @Test func coffeeMachineModels() {
        #expect(DeviceCategory.coffeeMachine.rawValue == "coffee-machine")
        for model in ["scishare.coffee.s1102", "scishare.coffee.s1301", "XIAOMI.COFFEE.M1", "xiaomi.coffee.m1",
                      "xiaomi.coffee.demo", "vendor.coffee-machine.demo", "vendor.coffee_machine.demo",
                      "vendor.coffeemachine.demo"] {
            #expect(DeviceCategory.guess(model) == .coffeeMachine)
            #expect(DeviceCategory.guess(model) != .kitchen)
            #expect(DeviceCategory.guess(model) != .waterDispenser)
            #expect(DeviceCategory.guess(model) != .other)
        }
        #expect(DeviceCategory.guess("chunmi.cooker.demo") == .kitchen)
        #expect(DeviceCategory.guess("xiaomi.fryer.demo") == .airFryer)
        #expect(DeviceCategory.guess("xiaomi.esteamer.demo") == .steamer)
        #expect(DeviceCategory.guess("yunmi.ysj.demo") == .waterDispenser)
    }

    @Test func earlierCategoriesKeepPriority() {
        for (prefix, category) in [("chunmi.cooker", DeviceCategory.kitchen), ("xiaomi.fryer", .airFryer),
                                   ("xiaomi.esteamer", .steamer), ("yunmi.ysj", .waterDispenser),
                                   ("vendor.kettle", .kitchen), ("vendor.printer", .printer)] {
            #expect(DeviceCategory.guess(prefix + ".demo") == category)
            #expect(DeviceCategory.guess(prefix + ".coffee.demo") == category)
        }
    }
}

@Suite struct RouterCategoryTests {
    @Test func routerModels() {
        #expect(DeviceCategory.router.rawValue == "router")
        for model in ["xiaomi.router.r3600", "xiaomi.router.ax3000", "xiaomi.router.be7000", "redmi.router.ax6",
                      "xiaomi.router.demo", "vendor.wifi-router.demo", "vendor.wifi_router.demo", "XIAOMI.MIWIFI.DEMO"] {
            #expect(DeviceCategory.guess(model) == .router)
            #expect(DeviceCategory.guess(model) != .gateway)
            #expect(DeviceCategory.guess(model) != .other)
        }
    }

    @Test func routerDoesNotStealGatewayModels() {
        for model in ["lumi.gateway.mgl03", "lumi.gateway.aqhm01", "LUMI.GATEWAY.DEMO"] {
            #expect(DeviceCategory.guess(model) == .gateway)
        }
    }
}

@Suite struct ToiletCategoryTests {
    @Test func toiletModels() {
        #expect(DeviceCategory.toilet.rawValue == "toilet")
        for model in ["xiaomi.toilet.s1", "tinymu.toiletlid.v1", "tinymu.toiletlid.v2", "viomi.toilet.v1",
                      "horow.toilet.s4", "zhimi.toilet.sa1", "babai.toilet.m1", "xiaomi.toilet.demo",
                      "vendor.smart-toilet.demo", "vendor.smart_toilet.demo", "vendor.smarttoilet.demo"] {
            #expect(DeviceCategory.guess(model) == .toilet)
            #expect(DeviceCategory.guess(model) != .waterHeater)
            #expect(DeviceCategory.guess(model) != .bathHeater)
            #expect(DeviceCategory.guess(model) != .purifier)
            #expect(DeviceCategory.guess(model) != .waterDispenser)
            #expect(DeviceCategory.guess(model) != .other)
        }
    }

    @Test func toiletDoesNotStealEarlierCategories() {
        #expect(DeviceCategory.guess("zimi.waterheater.e1") == .waterHeater)
        #expect(DeviceCategory.guess("viomi.waterheater.demo") == .waterHeater)
        #expect(DeviceCategory.guess("yeelink.bhf_light.demo") == .bathHeater)
        #expect(DeviceCategory.guess("xiaomi.waterpuri.demo") == .purifier)
        #expect(DeviceCategory.guess("yunmi.ysj.demo") == .waterDispenser)
        #expect(DeviceCategory.guess("zhimi.heater.za1") == .heater)
        #expect(DeviceCategory.guess("xiaomi.tv.toilet.demo") == .tv)
        #expect(DeviceCategory.guess("chuangmi.camera.toilet.demo") == .camera)
    }
}

@Suite struct ProjectorCategoryTests {
    @Test func projectorModels() {
        #expect(DeviceCategory.projector.rawValue == "projector")
        for model in ["fengmi.projector.m045j", "fengmi.projector.l176fcn", "xiaomi.projector.p1",
                      "mijia.projector.m055mgn", "wanbo.projector.t2max", "fengmi.projector.demo",
                      "vendor.projector-demo", "vendor.projector_demo"] {
            #expect(DeviceCategory.guess(model) == .projector)
            #expect(DeviceCategory.guess(model) != .tv)
            #expect(DeviceCategory.guess(model) != .camera)
            #expect(DeviceCategory.guess(model) != .other)
        }
    }

    @Test func projectorDoesNotStealEarlierCategories() {
        #expect(DeviceCategory.guess("xiaomi.tv.projector.demo") == .tv)
        #expect(DeviceCategory.guess("chuangmi.camera.projector.demo") == .camera)
    }
}

@Suite struct SteamerCategoryTests {
    @Test func steamerModels() {
        #expect(DeviceCategory.steamer.rawValue == "steamer")
        for model in ["xiaomi.esteamer.mes01", "XIAOMI.ESTEAMER.MES01", "xiaomi.esteamer.demo",
                      "vendor.steamer.demo", "vendor.electric-steamer.demo", "vendor.electric_steamer.demo"] {
            #expect(DeviceCategory.guess(model) == .steamer)
        }
    }

    @Test func earlierCategoriesKeepPriority() {
        for (prefix, category) in [("chunmi.cooker", DeviceCategory.kitchen), ("chunmi.oven", .oven),
                                   ("chunmi.microwaveoven", .microwave), ("xiaomi.fryer", .airFryer),
                                   ("vendor.kettle", .kitchen), ("vendor.printer", .printer)] {
            #expect(DeviceCategory.guess(prefix + ".demo") == category)
            #expect(DeviceCategory.guess(prefix + ".steamer.demo") == category)
        }
    }
}

@Suite struct AirFryerCategoryTests {
    @Test func airFryerModels() {
        for model in ["xiaomi.fryer.maf65", "xiaomi.fryer.maf16", "XIAOMI.FRYER.MAF65", "xiaomi.fryer.demo",
                      "careli.fryer.maf01", "vendor.airfryer.demo", "vendor.air_fryer.demo", "vendor.air-fryer.demo",
                      "VENDOR.AIR-FRYER.DEMO"] {
            #expect(DeviceCategory.guess(model) == .airFryer)
            #expect(DeviceCategory.guess(model) != .oven)
            #expect(DeviceCategory.guess(model) != .microwave)
            #expect(DeviceCategory.guess(model) != .kitchen)
            #expect(DeviceCategory.guess(model) != .other)
            #expect(DeviceCategory.guess(model) != .hairDryer)
        }
        #expect(DeviceCategory.airFryer.rawValue == "air-fryer")
        #expect(DeviceCategory.guess("chunmi.oven.demo") == .oven)
        #expect(DeviceCategory.guess("chunmi.microwaveoven.demo") == .microwave)
        #expect(DeviceCategory.guess("dreame.hairdryer.demo") == .hairDryer)
        #expect(DeviceCategory.guess("xiaomi.dryer.demo") == .washer)
        #expect(DeviceCategory.guess("chunmi.cooker.demo") == .kitchen)
    }

    @Test func earlierCategoriesKeepPriority() {
        for (model, category) in [("xiaomi.printer.fryer.demo", DeviceCategory.printer), ("chunmi.oven.fryer.demo", .oven),
                                  ("chunmi.microwaveoven.fryer.demo", .microwave), ("chunmi.cooker.fryer.demo", .kitchen),
                                  ("dreame.hairdryer.fryer.demo", .hairDryer), ("xiaomi.washer.fryer.demo", .washer),
                                  ("vendor.kettle.fryer.demo", .kitchen)] {
            #expect(DeviceCategory.guess(model) == category)
        }
    }
}

@Suite struct HairDryerCategoryTests {
    @Test func hairDryerModels() {
        for model in ["dreame.hairdryer.v1", "DREAME.HAIRDRYER.V1", "dreame.hairdryer.demo",
                      "vendor.hair_dryer.demo", "vendor.hair-dryer.demo", "vendor.hair.dryer.demo"] {
            #expect(DeviceCategory.guess(model) == .hairDryer)
            #expect(DeviceCategory.guess(model) != .washer)
            #expect(DeviceCategory.guess(model) != .litterBox)
            #expect(DeviceCategory.guess(model) != .petWaterer)
            #expect(DeviceCategory.guess(model) != .petFeeder)
        }
        #expect(DeviceCategory.hairDryer.rawValue == "hair-dryer")
        #expect(DeviceCategory.guess("xiaomi.dryer.demo") == .washer)
        #expect(DeviceCategory.guess("xiaomi.washer.demo") == .washer)
        #expect(DeviceCategory.guess("mmgg.litter_box.demo") == .litterBox)
        #expect(DeviceCategory.guess("mmgg.pet_waterer.s1") == .petWaterer)
        #expect(DeviceCategory.guess("mmgg.feeder.fi1") == .petFeeder)
    }
}

@Suite struct LitterBoxCategoryTests {
    @Test func litterBoxModels() {
        for model in ["mmgg.litter_box.lbc1", "MMGG.LITTER_BOX.LBC1", "mmgg.litter_box.demo", "vendor.litter-box.demo",
                      "vendor.litterbox.demo", "vendor.litter_box.demo", "vendor.litter.demo", "vendor.catlitter.demo", "vendor.petlitter.demo",
                      "vendor.litter.waterer.demo", "vendor.catlitter.pet_waterer.demo", "vendor.petlitter.pet-water.demo"] {
            #expect(DeviceCategory.guess(model) == .litterBox)
        }
        #expect(DeviceCategory.litterBox.rawValue == "litter-box")
        #expect(DeviceCategory.guess("dreame.hairdryer.v1") == .hairDryer)
        #expect(DeviceCategory.guess("dreame.hairdryer.v1") != .washer)
    }

    @Test func earlierCategoriesKeepPriority() {
        for (model, category) in [("mmgg.pet_waterer.s1", DeviceCategory.petWaterer), ("mmgg.feeder.fi1", .petFeeder),
                                  ("mmgg.feeder.litter.demo", .petFeeder), ("vendor.waterer.demo", .petWaterer),
                                  ("xiaomi.printer.litter.demo", .printer), ("lumi.curtain.litter.demo", .curtain),
                                  ("xiaomi.washer.litter.demo", .washer), ("roborock.vacuum.litter.demo", .vacuum),
                                  ("chunmi.microwaveoven.litter.demo", .microwave), ("vendor.dishwasher.litter.demo", .kitchen)] {
            #expect(DeviceCategory.guess(model) == category)
        }
    }
}

@Suite struct PetWatererCategoryTests {
    @Test func fountainModels() {
        for model in ["mmgg.pet_waterer.s1", "mmgg.pet_waterer.s4", "mmgg.pet_waterer.wi11", "xiaomi.pet_waterer.002",
                      "xiaomi.pet_waterer.70m2", "skyrc.pet_waterer.fre1", "MMGG.PET_WATERER.S1", "vendor.waterer.demo",
                      "vendor.pet_waterer.demo", "vendor.pet-waterer.demo", "vendor.pet_water.demo", "vendor.petwaterer.demo", "vendor.pet-water.demo"] {
            #expect(DeviceCategory.guess(model) == .petWaterer)
        }
        for model in ["vendor.feed.demo", "vendor.feedback.demo", "vendor.water.demo"] {
            #expect(DeviceCategory.guess(model) == .other)
        }
        #expect(DeviceCategory.petWaterer.rawValue == "pet-waterer")
    }

    @Test func earlierCategoriesKeepPriority() {
        for (model, category) in [("xiaomi.printer.waterer.demo", DeviceCategory.printer), ("lumi.curtain.waterer.demo", .curtain),
            ("xiaomi.fridge.waterer.demo", .fridge), ("xiaomi.washer.waterer.demo", .washer), ("xiaomi.waterheater.waterer.demo", .waterHeater),
            ("zhimi.airpurifier.waterer.demo", .airPurifier), ("yunmi.ysj.waterer.demo", .waterDispenser), ("cgllc.airmonitor.waterer.demo", .airMonitor),
            ("yunmai.scales.waterer.demo", .scale), ("chunmi.cooker.waterer.demo", .kitchen), ("chunmi.oven.waterer.demo", .oven),
            ("chunmi.microwaveoven.waterer.demo", .microwave), ("chuangmi.camera.waterer.demo", .camera),
            ("yunmi.waterpuri.waterer.demo", .purifier), ("xiaomi.ac.waterer.demo", .ac), ("roborock.vacuum.waterer.demo", .vacuum),
            ("deerma.humidifier.waterer.demo", .humidifier), ("yeelink.bhf_light.waterer.demo", .bathHeater), ("zhimi.heater.waterer.demo", .heater),
            ("dmaker.derh.waterer.demo", .dehumidifier), ("xiaomi.fan.waterer.demo", .fan), ("cuco.plug.waterer.demo", .plug),
            ("yeelink.light.waterer.demo", .light), ("lumi.sensor.waterer.demo", .sensor), ("xiaomi.tv.waterer.demo", .tv),
            ("xiaomi.speaker.waterer.demo", .speaker), ("yunmi.hood.waterer.demo", .hood), ("lumi.lock.waterer.demo", .lock),
            ("hyd.airer.waterer.demo", .airer), ("yeelink.clock.waterer.demo", .clock), ("xiaomi.gateway.waterer.demo", .gateway),
            ("chuangmi.remote.waterer.demo", .irRemote), ("lumi.remote.waterer.demo", .wirelessSwitch),
            ("vendor.dishwasher.waterer.demo", .kitchen), ("viomi.ihcooker.waterer.demo", .kitchen), ("vendor.juicer.waterer.demo", .kitchen),
            ("vendor.mfcp.waterer.demo", .kitchen), ("vendor.kettle.waterer.demo", .kitchen),
            ("chunmi.microwaveoven.x1", .microwave), ("vendor.microwave.demo", .microwave), ("chunmi.oven.x02", .oven),
            ("mmgg.feeder.waterer.demo", .petFeeder), ("xiaomi.feeder.pi2001", .petFeeder), ("mmgg.feeder.fi1", .petFeeder),
            ("viomi.ysj.demo", .waterDispenser), ("yunmi.ysj.demo", .waterDispenser), ("chunmi.cooker.normal1", .kitchen)] {
            #expect(DeviceCategory.guess(model) == category)
            #expect(DeviceCategory.guess(model.replacingOccurrences(of: ".waterer.", with: ".pet_waterer.")) == category)
        }
    }
}

@Suite struct PetFeederCategoryTests {
    @Test func feederModels() {
        for model in ["mmgg.feeder.fi1", "mmgg.feeder.in", "xiaomi.feeder.pi2001", "petoneer.feeder.plus", "MMGG.FEEDER.FI1",
                      "vendor.feeder.demo", "vendor.petfeeder.demo", "vendor.pet-feeder.demo", "vendor.pet_feeder.demo"] {
            #expect(DeviceCategory.guess(model) == .petFeeder)
        }
        for model in ["vendor.waterer.demo", "vendor.pet_water.demo"] {
            #expect(DeviceCategory.guess(model) == .petWaterer)
        }
        for model in ["vendor.feed.demo", "vendor.feedback.demo"] {
            #expect(DeviceCategory.guess(model) == .other)
        }
        #expect(DeviceCategory.petFeeder.rawValue == "pet-feeder")
    }

    @Test func earlierCategoriesKeepPriority() {
        for (model, category) in [("xiaomi.printer.feeder.demo", DeviceCategory.printer), ("lumi.curtain.feeder.demo", .curtain),
            ("xiaomi.fridge.feeder.demo", .fridge), ("xiaomi.washer.feeder.demo", .washer), ("xiaomi.waterheater.feeder.demo", .waterHeater),
            ("zhimi.airpurifier.feeder.demo", .airPurifier), ("yunmi.ysj.feeder.demo", .waterDispenser), ("cgllc.airmonitor.feeder.demo", .airMonitor),
            ("yunmai.scales.feeder.demo", .scale), ("chunmi.cooker.feeder.demo", .kitchen), ("chunmi.oven.feeder.demo", .oven),
            ("chunmi.microwaveoven.feeder.demo", .microwave), ("chuangmi.camera.feeder.demo", .camera),
            ("yunmi.waterpuri.feeder.demo", .purifier), ("xiaomi.ac.feeder.demo", .ac), ("roborock.vacuum.feeder.demo", .vacuum),
            ("deerma.humidifier.feeder.demo", .humidifier), ("yeelink.bhf_light.feeder.demo", .bathHeater), ("zhimi.heater.feeder.demo", .heater),
            ("dmaker.derh.feeder.demo", .dehumidifier), ("xiaomi.fan.feeder.demo", .fan), ("cuco.plug.feeder.demo", .plug),
            ("yeelink.light.feeder.demo", .light), ("lumi.sensor.feeder.demo", .sensor), ("xiaomi.tv.feeder.demo", .tv),
            ("xiaomi.speaker.feeder.demo", .speaker), ("yunmi.hood.feeder.demo", .hood), ("lumi.lock.feeder.demo", .lock),
            ("hyd.airer.feeder.demo", .airer), ("yeelink.clock.feeder.demo", .clock), ("xiaomi.gateway.feeder.demo", .gateway),
            ("chuangmi.remote.feeder.demo", .irRemote), ("lumi.remote.feeder.demo", .wirelessSwitch),
            ("vendor.dishwasher.feeder.demo", .kitchen), ("viomi.ihcooker.feeder.demo", .kitchen), ("vendor.juicer.feeder.demo", .kitchen),
            ("vendor.mfcp.feeder.demo", .kitchen), ("vendor.kettle.feeder.demo", .kitchen),
            ("chunmi.microwaveoven.x1", .microwave), ("vendor.microwave.demo", .microwave), ("chunmi.oven.x02", .oven),
            ("yunmi.ysj.demo", .waterDispenser), ("chunmi.cooker.normal1", .kitchen)] {
            #expect(DeviceCategory.guess(model) == category)
        }
    }
}

@Suite struct PropValueTests {
    @Test func parsesCommandLineLiterals() {
        #expect(PropValue.parse("true") == .bool(true))
        #expect(PropValue.parse(" FALSE ") == .bool(false))
        #expect(PropValue.parse("26") == .int(26))
        #expect(PropValue.parse("26.5") == .double(26.5))
        #expect(PropValue.parse("\"26\"") == .string("26"))
        #expect(PropValue.parse("cool") == .string("cool"))
    }

    @Test func keepsJSONBooleansApartFromNumbers() throws {
        let o = try JSONSerialization.jsonObject(with: Data(#"[true, 1, 1.5, "on", null]"#.utf8)) as! [Any]
        #expect(o.map { PropValue($0) } == [.bool(true), .int(1), .double(1.5), .string("on"), .null])
        #expect(PropValue(nil) == .null)
    }

    @Test func coercesToMIoTFormats() {
        #expect(PropValue.string("on").coerced(to: "bool") == .bool(true))
        #expect(PropValue.int(0).coerced(to: "bool") == .bool(false))
        #expect(PropValue.double(25.6).coerced(to: "uint8") == .int(26))
        #expect(PropValue.int(26).coerced(to: "float") == .double(26))
        #expect(PropValue.double(3).coerced(to: "string") == .string("3"))
        #expect(PropValue.string("abc").coerced(to: "int32") == .string("abc"))
    }

    /// 超出 Int 范围或非有限的数不能让 Int(_:) 崩溃（命令行 set … 1e30 曾经会直接退出）
    @Test func hugeAndNonFiniteNumbersDoNotTrap() {
        #expect(PropValue.parse("1e30").coerced(to: "int32") == .double(1e30))
        #expect(PropValue.double(.infinity).coerced(to: "uint8") == .double(.infinity))
        #expect(PropValue.double(.nan).description == "nan")
        #expect(PropValue.double(1e30).description.hasPrefix("1000000000000000"))
        #expect(PropValue.double(-0.0).description == "0")
        #expect(PropValue.double(2.5).description == "2.5")
    }

    @Test func describesValuesForDisplay() {
        #expect(PropValue.double(26).description == "26")
        #expect(PropValue.double(26.25).description == "26.2")
        #expect(PropValue.bool(true).description == "true")
        #expect(PropValue.null.description == "-")
    }

    @Test func survivesTheDeviceCache() throws {
        let v: [String: PropValue] = ["a": .bool(true), "b": .int(3), "c": .double(2.5), "d": .string("x"), "e": .null]
        #expect(try JSONDecoder().decode([String: PropValue].self, from: JSONEncoder().encode(v)) == v)
    }

    @Test func strictCoercionRejectsValuesItCannotRead() throws {
        // 命令行 / Agent：认不出的值要报错，不能悄悄变成 false（等于把设备关掉）
        #expect(try PropValue.string("ON").strictlyCoerced(to: "bool") == .bool(true))
        #expect(try PropValue.string("no").strictlyCoerced(to: "bool") == .bool(false))
        #expect(try PropValue.int(1).strictlyCoerced(to: "bool") == .bool(true))
        #expect(try PropValue.double(0).strictlyCoerced(to: "bool") == .bool(false))
        for bad in [PropValue.string("banana"), .int(2), .double(0.5), .null] {
            #expect(throws: MijiaError.self) { try bad.strictlyCoerced(to: "bool") }
        }
        #expect(try PropValue.string("26").strictlyCoerced(to: "uint8") == .int(26))
        #expect(try PropValue.double(25.6).strictlyCoerced(to: "int32") == .int(26))
        #expect(try PropValue.int(3).strictlyCoerced(to: "float") == .double(3))
        for bad in [PropValue.string("warm"), .null, .double(.nan)] {
            #expect(throws: MijiaError.self) { try bad.strictlyCoerced(to: "uint8") }
        }
        #expect(try PropValue.int(3).strictlyCoerced(to: "string") == .string("3"))
        #expect(throws: MijiaError.self) { try PropValue.null.strictlyCoerced(to: "string") }
    }

    @Test func floatingPointValuesReadAsBooleans() {
        // JSON 里的 1.0 / 0.0 也是开关状态（以前 double 一律读不出来，写进 bool 属性会变成 false）
        #expect(PropValue.double(1).boolValue == true)
        #expect(PropValue.double(0).boolValue == false)
        #expect(PropValue.double(1).coerced(to: "bool") == .bool(true))
    }
}

/// 精简过的空调规格，结构和 miot-spec.org 返回的一致
let acSpecJSON = #"""
{"type": "urn:miot-spec-v2:device:air-conditioner:0000A004:xiaomi-mt5:1", "description": "Air Conditioner",
 "services": [
  {"iid": 1, "type": "urn:miot-spec-v2:service:device-information:00007801:xiaomi-mt5:1", "description": "Device Information",
   "properties": [{"iid": 1, "type": "urn:miot-spec-v2:property:manufacturer:00000001:xiaomi-mt5:1", "description": "Manufacturer", "format": "string", "access": ["read"]}]},
  {"iid": 2, "type": "urn:miot-spec-v2:service:air-conditioner:00007832:xiaomi-mt5:1", "description": "Air Conditioner",
   "properties": [
    {"iid": 1, "type": "urn:miot-spec-v2:property:on:00000006:xiaomi-mt5:1", "description": "Switch Status", "format": "bool", "access": ["read", "write", "notify"]},
    {"iid": 2, "type": "urn:miot-spec-v2:property:mode:00000008:xiaomi-mt5:1", "description": "Mode", "format": "uint8", "access": ["read", "write", "notify"],
     "value-list": [{"value": 1, "description": "Cool"}, {"value": 2, "description": "Dry"}, {"value": 5, "description": "Heat"}]},
    {"iid": 4, "type": "urn:miot-spec-v2:property:target-temperature:00000021:xiaomi-mt5:1", "description": "Target Temperature", "format": "float",
     "access": ["read", "write", "notify"], "unit": "celsius", "value-range": [16, 31, 0.5]}],
   "actions": [{"iid": 1, "type": "urn:miot-spec-v2:action:toggle:00002811:xiaomi-mt5:1", "description": "Toggle", "in": []}]},
  {"iid": 3, "type": "urn:miot-spec-v2:service:fan-control:00007808:xiaomi-mt5:1", "description": "Fan Control",
   "properties": [
    {"iid": 2, "type": "urn:miot-spec-v2:property:fan-level:00000016:xiaomi-mt5:1", "description": "Fan Level", "format": "uint8", "access": ["read", "write"],
     "value-list": [{"value": 0, "description": "Auto"}, {"value": 1, "description": "Low"}, {"value": 3, "description": "High"}]},
    {"iid": 4, "type": "urn:miot-spec-v2:property:vertical-swing:00000018:xiaomi-mt5:1", "description": "Vertical Swing", "format": "bool", "access": ["read", "write"]}]},
  {"iid": 4, "type": "urn:miot-spec-v2:service:environment:0000780A:xiaomi-mt5:1", "description": "Environment",
   "properties": [{"iid": 7, "type": "urn:miot-spec-v2:property:temperature:00000020:xiaomi-mt5:1", "description": "Indoor Temperature", "format": "float", "access": ["read", "notify"]}]}
 ]}
"""#

func acSpec() throws -> DeviceSpec {
    DeviceSpec.parse(try JSONSerialization.jsonObject(with: Data(acSpecJSON.utf8)) as! [String: Any])
}

@Suite struct SpecTests {
    @Test func parsesServicesPropertiesAndActions() throws {
        let s = try acSpec()
        #expect(s.name == "air-conditioner")
        #expect(s.services.map(\.iid) == [1, 2, 3, 4])
        #expect(s.controlServices.map(\.iid) == [2, 3, 4])
        let t = try #require(s.prop(key: "2.4"))
        #expect(t.name == "target-temperature" && t.range == [16, 31, 0.5] && t.unit == "celsius")
        #expect(t.readable && t.writable && t.isNumber)
        #expect(s.prop(key: "2.2")?.options?.map(\.value) == [1, 2, 5])
        #expect(s.prop(key: "4.7")?.writable == false)
    }

    @Test func findsPropertiesAndActionsByName() throws {
        let s = try acSpec()
        #expect(s.prop(named: "fan-level")?.key == "3.2")
        #expect(s.prop(named: "manufacturer") == nil)   // 设备信息服务不算控制项
        #expect(s.mainOnProperty?.key == "2.1")
        #expect(s.action(named: "toggle")?.key == "2.1")
        #expect(s.action(key: "9.9") == nil)
    }

    @Test func survivesTheSpecCache() throws {
        let s = try acSpec()
        #expect(try JSONDecoder().decode(DeviceSpec.self, from: JSONEncoder().encode(s)) == s)
    }
}

/// 改动全局语言的测试放在一起串行执行，结束后恢复
@Suite(.serialized) struct LocalizedTests {
    func with(_ lang: AppLang, _ body: () throws -> Void) rethrows {
        let old = currentLang; currentLang = lang; defer { currentLang = old }
        try body()
    }

    @Test func picksTheLanguage() {
        with(.zhHans) { #expect(L("设备", "Device") == "设备") }
        with(.zhHant) {
            #expect(L("设备", "Device") == "裝置")                        // 人工校对的台湾用语优先
            #expect(L("温度单元测试", "x") == "溫度單元測試")              // 表里没有的自动转换
            #expect(L("温度单元测试", "x") == "溫度單元測試")              // 第二次走缓存
        }
        with(.en) { #expect(L("设备", "Device") == "Device") }
    }

    @Test func fillsPlaceholdersInOrder() {
        with(.en) {
            #expect(LF("「%@」在%@", "%@ is in %@", "Lamp", "Study") == "Lamp is in Study")
            // 参数本身带 %@（设备名可以随便起）：后面的参数不能填进它里面
            #expect(LF("「%@」在%@", "%@ is in %@", "100%@ lamp", "Study") == "100%@ lamp is in Study")
            #expect(LF("「%@」在%@", "%@ is in %@", "only one") == "only one is in %@")
        }
    }

    @Test func translatesCommonValues() {
        with(.zhHans) { #expect(trValue("Cool") == "制冷"); #expect(trValue("unknown-thing") == "unknown-thing") }
        with(.zhHant) { #expect(trValue("Dry") == "除濕"); #expect(trValue("Heat") == "暖氣") }
        with(.en) { #expect(trValue("Cool") == "Cool") }
    }

    @Test func agentSetupDocURLsUseBeastryForAllLanguages() {
        for (lang, suffix) in [(AppLang.en, ""), (.zhHans, ".zh-CN"), (.zhHant, ".zh-TW")] {
            let expected = "https://raw.githubusercontent.com/Beastry/MijiaBar/main/docs/AGENT_SETUP\(suffix).md"
            with(lang) {
                #expect(agentSetupDocURL(lang) == expected)
                #expect(agentSetupDocURL() == expected)
            }
        }
    }

    @Test func readsMIoTAirConditioner() throws {
        let s = try acSpec()
        try with(.zhHans) {
            let st = DeviceState(values: ["2.1": .bool(true), "2.2": .int(5), "2.4": .double(26.5), "3.2": .int(3), "3.4": .bool(false), "4.7": .double(24.3)],
                                 spec: s, legacy: false, source: "cloud")
            let a = try #require(ACState.make(st))
            #expect(a.power && a.powerKey == "2.1" && a.onValue == .bool(true))
            #expect(a.modeLabel == "制热" && a.isHeating && !a.isCooling)
            #expect(a.target == 26.5 && a.tempIsFloat && a.minT == 16 && a.maxT == 31 && a.step == 0.5)
            #expect(a.tempValue(26) == .double(26))
            #expect(a.fanLabel == "高" && a.fanKey == "3.2")
            #expect(a.swing == false && a.swingKey == "3.4")
            #expect(a.roomTemp == 24.3)
        }
    }

    @Test func readsLegacyACPartner() {
        with(.en) {
            let st = DeviceState(values: ["power": .string("on"), "mode": .string("cool"), "tar_temp": .int(25), "fan_level": .string("small_fan"),
                                          "ver_swing": .string("off"), "load_power": .double(812.4)], spec: nil, legacy: true, source: "lan")
            let a = ACState.make(st)!
            #expect(a.power && a.isCooling && a.modeLabel == "Cool" && a.fanLabel == "Low")
            #expect(a.tempValue(24.6) == .int(25))
            #expect(a.swing == false && a.swingOn == .string("on"))
            #expect(a.loadPower == 812.4)
        }
    }

    @Test func notAnAirConditionerWithoutTheService() throws {
        let plug = DeviceSpec(type: "urn:miot-spec-v2:device:outlet:0000A002:cuco-v3:1", description: "", services: [])
        #expect(ACState.make(DeviceState(values: [:], spec: plug, legacy: false, source: "cloud")) == nil)
        #expect(ACState.make(DeviceState(values: [:], spec: nil, legacy: false, source: "none")) == nil)
    }
}

@Suite struct DeviceTests {
    @Test func vibrationSensorModels() {
        for model in ["lumi.vibration.aq1", "lumi.vibration.agl01", "aqara.vibration.v1", "xiaomi.sensor_vibration.v1", "lumi.vibration.demo"] {
            #expect(DeviceCategory.guess(model) == .sensor)
            #expect(DeviceCategory.guess(model.uppercased()) == .sensor)
        }
        #expect(DeviceCategory.guess("xiaomi.washer.vibration.demo") == .washer)
        #expect(DeviceCategory.guess("lumi.lock.vibration.demo") == .lock)
        #expect(DeviceCategory.guess("lumi.gateway.vibration.demo") == .gateway)
        #expect(DeviceCategory.guess("aqara.unknown.v1") == .other)
    }

    @Test func guessesCategoryFromModel() {
        let cases: [(String, DeviceCategory)] = [
            ("lumi.acpartner.mcn02", .ac), ("xiaomi.aircondition.mt5", .ac), ("chuangmi.plug.m1", .plug), ("cuco.plug.v3", .plug),
            ("lumi.switch.acn11", .plug), ("lumi.ctrl_neutral1", .plug), ("lumi.ctrl_ln1.aq1", .plug),
            ("xiaomi.printer.switch.demo", .printer), ("lumi.curtain.ctrl_neutral1", .curtain), ("xiaomi.fridge.ctrl_ln1", .fridge),
            ("yeelink.light.ceiling22", .light), ("philips.light.bulb", .light), ("dmaker.fan.p5", .fan), ("zhimi.heater.za1", .heater),
            ("nwt.derh.wdh318efw1", .dehumidifier), ("lumi.sensor_magnet.v2", .sensor), ("xiaomi.tv.eanfv1", .tv), ("isa.camera.hlc7", .camera),
            ("xiaomi.wifispeaker.lx06", .speaker), ("chunmi.cooker.normal2", .kitchen), ("yunmi.waterpuri.lx5", .purifier), ("hp.printer.x1", .printer),
            ("zhimi.airpurifier.mb4", .airPurifier), ("xiaomi.airp.va2b", .airPurifier), ("zhimi.airfresh.va4", .airPurifier),
            ("roborock.vacuum.s5", .vacuum), ("ROBOROCK.s5", .vacuum),
            ("xiaomi.sweeper.demo", .vacuum), ("mijia.robot.demo", .vacuum),
            ("deerma.humidifier.jsq5", .humidifier), ("deerma.jsq.demo", .humidifier),
            ("mijia.dehumidifier.demo", .dehumidifier), ("nwt.derh.jsq", .dehumidifier),
            ("mijia.dehumidifier.jsq", .dehumidifier),
            ("yunmi.hood.w1", .hood), ("viomi.hood.v1", .hood), ("YUNMI.HOOD.DEMO", .hood),
            ("lumi.lock.acn02", .lock), ("loock.lock.t1", .lock), ("LUMI.LOCK.DEMO", .lock),
            ("hyd.airer.znlyj4", .airer), ("yeelight.airer.l1", .airer), ("HYD.AIRER.DEMO", .airer),
            ("zhimi.airpurifier.m1", .airPurifier), ("xiaomi.washer.demo", .washer), ("xiaomi.dryer.demo", .washer),
            ("xiaomi.printer.airer.demo", .printer), ("lumi.curtain.airer.demo", .curtain),
            ("xiaomi.fridge.airer.demo", .fridge), ("xiaomi.dishwasher.airer.demo", .kitchen),
            ("xiaomi.washer.airer.demo", .washer), ("xiaomi.waterheater.airer.demo", .waterHeater),
            ("zhimi.airpurifier.airer.demo", .airPurifier), ("yunmi.hood.airer.demo", .hood),
            ("lumi.lock.airer.demo", .lock), ("chuangmi.plug.airer.demo", .plug),
            ("vendor.air.demo", .other),
            ("chuangmi.ir.v2", .irRemote), ("chuangmi.remote.v2", .irRemote), ("chuangmi.remote.h102a03", .irRemote),
            ("chunmi.oven.x02", .oven), ("viomi.oven.v1", .oven), ("xiaomi.oven.m05", .oven),
            ("CHUNMI.OVEN.X02", .oven), ("chunmi.oven.demo", .oven), ("vendor.oven.demo", .oven),
            ("chunmi.cooker.normal1", .kitchen), ("viomi.ihcooker.demo", .kitchen), ("vendor.mfcp.demo", .kitchen),
            ("vendor.kettle.demo", .kitchen), ("vendor.dishwasher.demo", .kitchen), ("chunmi.cooker.oven.demo", .kitchen),
            ("chunmi.microwave.n01", .microwave), ("vendor.microwave.demo", .microwave), ("vendor.microwaveoven.demo", .microwave),
            ("vendor.microwave_oven.demo", .microwave), ("vendor.microwave.oven.demo", .microwave),
            ("chunmi.microwaveoven.x1", .microwave), ("xiaomi.microwaveoven.n1", .microwave), ("CHUNMI.MICROWAVEOVEN.DEMO", .microwave),
            ("xiaomi.printer.microwave.demo", .printer), ("lumi.curtain.microwave.demo", .curtain), ("xiaomi.fridge.microwave.demo", .fridge),
            ("xiaomi.washer.microwave.demo", .washer), ("xiaomi.waterheater.microwave.demo", .waterHeater), ("zhimi.airpurifier.microwave.demo", .airPurifier),
            ("yunmi.ysj.microwave.demo", .waterDispenser), ("cgllc.airmonitor.microwave.demo", .airMonitor), ("yunmai.scales.microwave.demo", .scale),
            ("chunmi.cooker.microwave.demo", .kitchen), ("viomi.ihcooker.microwave.demo", .kitchen), ("vendor.juicer.microwave.demo", .kitchen),
            ("vendor.mfcp.microwave.demo", .kitchen), ("vendor.kettle.microwave.demo", .kitchen), ("vendor.dishwasher.microwave.demo", .kitchen),
            ("yunmi.waterpuri.microwave.demo", .purifier), ("xiaomi.ac.microwave.demo", .ac), ("roborock.vacuum.microwave.demo", .vacuum),
            ("deerma.humidifier.microwave.demo", .humidifier), ("yeelink.bhf_light.microwave.demo", .bathHeater), ("zhimi.heater.microwave.demo", .heater),
            ("dmaker.derh.microwave.demo", .dehumidifier), ("xiaomi.fan.microwave.demo", .fan), ("cuco.plug.microwave.demo", .plug),
            ("yeelink.light.microwave.demo", .light), ("lumi.sensor.microwave.demo", .sensor), ("xiaomi.tv.microwave.demo", .tv),
            ("chuangmi.camera.microwave.demo", .camera), ("xiaomi.speaker.microwave.demo", .speaker), ("yunmi.hood.microwave.demo", .hood),
            ("lumi.lock.microwave.demo", .lock), ("hyd.airer.microwave.demo", .airer), ("yeelink.clock.microwave.demo", .clock),
            ("xiaomi.gateway.microwave.demo", .gateway), ("chuangmi.remote.microwave.demo", .irRemote), ("lumi.remote.microwave.demo", .wirelessSwitch),
            ("xiaomi.printer.oven.demo", .printer), ("lumi.curtain.oven.demo", .curtain), ("xiaomi.fridge.oven.demo", .fridge),
            ("xiaomi.washer.oven.demo", .washer), ("xiaomi.waterheater.oven.demo", .waterHeater), ("zhimi.airpurifier.oven.demo", .airPurifier),
            ("yunmi.ysj.oven.demo", .waterDispenser), ("cgllc.airmonitor.oven.demo", .airMonitor), ("yunmai.scales.oven.demo", .scale),
            ("CHUANGMI.REMOTE.V2", .irRemote), ("chuangmi.remote.demo", .irRemote), ("vendor.ir.demo", .irRemote),
            ("vendor.ir-remote.demo", .irRemote), ("vendor.ir_remote.demo", .irRemote), ("vendor.irremote.demo", .irRemote),
            ("lumi.remote.b186acn01", .wirelessSwitch), ("lumi.remote.b286acn01", .wirelessSwitch),
            ("LUMI.REMOTE.B186ACN01", .wirelessSwitch), ("lumi.remote.demo", .wirelessSwitch),
            ("lumi.switch.acn11", .plug), ("lumi.switch.demo", .plug), ("lumi.ctrl_neutral1", .plug), ("lumi.ctrl_ln1.aq1", .plug),
            ("vendor.remote.demo", .other), ("vendor.irless.demo", .other),
            ("xiaomi.printer.remote.demo", .printer), ("lumi.curtain.remote.demo", .curtain), ("lumi.gateway.remote.demo", .gateway),
            ("xiaomi.fridge.remote.demo", .fridge), ("xiaomi.dishwasher.remote.demo", .kitchen), ("xiaomi.washer.remote.demo", .washer),
            ("xiaomi.waterheater.remote.demo", .waterHeater), ("zhimi.airpurifier.remote.demo", .airPurifier),
            ("yunmi.ysj.remote.demo", .waterDispenser), ("cgllc.airmonitor.remote.demo", .airMonitor), ("yunmai.scales.remote.demo", .scale),
            ("miir.aircondition.remote.demo", .ac), ("xiaomi.vacuum.remote.demo", .vacuum), ("xiaomi.humidifier.remote.demo", .humidifier),
            ("yeelink.bhf_light.remote.demo", .bathHeater), ("xiaomi.heater.remote.demo", .heater), ("xiaomi.dehumid.remote.demo", .dehumidifier),
            ("xiaomi.fan.remote.demo", .fan), ("yeelink.light.remote.demo", .light), ("vendor.smoke.remote.demo", .sensor),
            ("vendor.tv.remote.demo", .tv), ("vendor.camera.remote.demo", .camera), ("xiaomi.speaker.remote.demo", .speaker),
            ("yunmi.hood.remote.demo", .hood), ("lumi.lock.remote.demo", .lock), ("hyd.airer.remote.demo", .airer), ("yeelink.clock.remote.demo", .clock),
            ("xiaomi.printer.lumi.remote.demo", .printer), ("lumi.remote.switch.demo", .plug), ("lumi.remote.ir.demo", .irRemote),
            ("miir.demo", .other), ("xiaomi.wifispeaker.lx06", .speaker), ("xiaomi.wifispeaker.ir.demo", .speaker),
            ("miir.aircondition.ir01", .ac), ("miir.tv.ir01", .tv), ("vendor.tv.ir.demo", .tv),
            ("xiaomi.printer.ir.demo", .printer), ("lumi.curtain.ir.demo", .curtain), ("xiaomi.fridge.ir.demo", .fridge),
            ("xiaomi.washer.ir.demo", .washer), ("xiaomi.waterheater.ir.demo", .waterHeater), ("zhimi.airpurifier.ir.demo", .airPurifier),
            ("yunmi.ysj.ir.demo", .waterDispenser), ("cgllc.airmonitor.ir.demo", .airMonitor), ("yunmai.scales.ir.demo", .scale),
            ("chuangmi.plug.remote.demo", .plug), ("lumi.gateway.ir.demo", .gateway), ("yeelink.clock.ir.demo", .clock),
            ("xiaomi.cooker.ir.demo", .kitchen), ("yunmi.hood.ir.demo", .hood), ("lumi.lock.ir.demo", .lock),
            ("hyd.airer.ir.demo", .airer), ("yeelink.bhf_light.ir.demo", .bathHeater), ("vendor.smoke.ir.demo", .sensor), ("vendor.gas.ir.demo", .sensor),
            ("yeelink.clock.bifrost", .clock), ("yeelight.clock.l1", .clock), ("YEELINK.CLOCK.DEMO", .clock),
            ("vendor.clockless.demo", .other),
            ("lumi.gateway.mgl03", .gateway), ("lumi.gateway.aqhm01", .gateway), ("LUMI.GATEWAY.DEMO", .gateway),
            ("vendor.gate.demo", .other), ("vendor.gatewayless.demo", .other),
            ("yeelink.bhf_light.v15", .bathHeater), ("opple.bhf_light.xgb26", .bathHeater), ("YEELINK.BHF_LIGHT.DEMO", .bathHeater),
            ("vendor.bhf.demo", .bathHeater), ("vendor.bath-heater.demo", .bathHeater),
            ("vendor.bath_heater.demo", .bathHeater), ("vendor.bathheater.demo", .bathHeater),
            ("vendor.bhfless.demo", .other), ("vendor.bath.demo", .other), ("vendor.bathroom.light", .light),
            ("yunmi.ysj.x1", .waterDispenser), ("viomi.ysj.v1", .waterDispenser), ("YUNMI.YSJ.DEMO", .waterDispenser),
            ("vendor.water-dispenser.demo", .waterDispenser), ("vendor.water_dispenser.demo", .waterDispenser), ("vendor.waterdispenser.demo", .waterDispenser),
            ("yunmi.waterpuri.demo", .purifier), ("vendor.water_purifier.demo", .purifier), ("vendor.wp.demo", .purifier),
            ("vendor.ysjless.demo", .other), ("vendor.ysj.waterpuri.demo", .waterDispenser),
            ("zhimi.airmonitor.v1", .airMonitor), ("cgllc.airmonitor.s1", .airMonitor), ("cgllc.airmonitor.b1", .airMonitor),
            ("CGLLC.AIRMONITOR.DEMO", .airMonitor), ("cgllc.airm.cgdn1", .airMonitor), ("cgllc.airm.cgs2", .airMonitor),
            ("vendor.air-monitor.demo", .airMonitor), ("vendor.air_monitor.demo", .airMonitor),
            ("yunmai.scales.ms103", .scale), ("yunmai.scales.ms104", .scale), ("yunmai.scales.ms107", .scale),
            ("xiaomi.scales.ms110", .scale), ("xiaomi.scale.v1", .scale), ("xiaomi.scale.v2", .scale), ("xiaomi.scale_2", .scale),
            ("YUNMAI.SCALES.DEMO", .scale), ("vendor.scale.demo", .scale), ("vendor.scales.demo", .scale),
            ("vendor.scale_2.demo", .scale), ("vendor.body-fat.demo", .scale), ("vendor.bodyfat.demo", .scale), ("vendor.body_fat.demo", .scale),
            ("vendor.scaler.demo", .other), ("vendor.upscale.demo", .other), ("vendor.scaleable.demo", .other),
            ("xiaomi.printer.scales.demo", .printer), ("lumi.curtain.scales.demo", .curtain),
            ("xiaomi.fridge.scale.demo", .fridge), ("xiaomi.refrigerator.scales.demo", .fridge),
            ("xiaomi.dishwasher.scales.demo", .kitchen), ("xiaomi.washer.scales.demo", .washer),
            ("xiaomi.dryer.scales.demo", .washer), ("xiaomi.wash.scales.demo", .washer),
            ("xiaomi.waterheater.scales.demo", .waterHeater), ("xiaomi.water_heater.scales.demo", .waterHeater), ("xiaomi.gasheater.scales.demo", .waterHeater),
            ("zhimi.airpurifier.scales.demo", .airPurifier), ("zhimi.airp.scales.demo", .airPurifier),
            ("zhimi.air_purifier.scales.demo", .airPurifier), ("zhimi.airfresh.scales.demo", .airPurifier),
            ("yunmi.ysj.scales.demo", .waterDispenser), ("vendor.water-dispenser.scale.demo", .waterDispenser),
            ("yunmi.waterpuri.scale.demo", .purifier), ("vendor.wp.scales.demo", .purifier),
            ("cgllc.airmonitor.scales.demo", .airMonitor), ("cgllc.airm.scale.demo", .airMonitor),
            ("zhimi.airpurifier.demo", .airPurifier), ("zhimi.airp.demo", .airPurifier),
            ("vendor.airmless.demo", .other), ("vendor.monitor.demo", .other),
            ("xiaomi.printer.airmonitor.demo", .printer), ("lumi.curtain.airmonitor.demo", .curtain),
            ("xiaomi.fridge.airm.demo", .fridge), ("xiaomi.washer.airm.demo", .washer),
            ("xiaomi.waterheater.airmonitor.demo", .waterHeater), ("zhimi.airpurifier.airm.demo", .airPurifier),
            ("yunmi.ysj.airm.demo", .waterDispenser),
            ("xiaomi.printer.ysj.demo", .printer), ("lumi.curtain.ysj.demo", .curtain),
            ("xiaomi.fridge.ysj.demo", .fridge), ("xiaomi.refrigerator.ysj.demo", .fridge), ("xiaomi.dishwasher.ysj.demo", .kitchen),
            ("xiaomi.washer.ysj.demo", .washer), ("xiaomi.dryer.ysj.demo", .washer), ("xiaomi.wash.ysj.demo", .washer),
            ("xiaomi.waterheater.ysj.demo", .waterHeater), ("xiaomi.water_heater.ysj.demo", .waterHeater), ("xiaomi.gasheater.ysj.demo", .waterHeater),
            ("zhimi.airpurifier.ysj.demo", .airPurifier), ("xiaomi.airp.ysj.demo", .airPurifier),
            ("xiaomi.air_purifier.ysj.demo", .airPurifier), ("zhimi.airfresh.ysj.demo", .airPurifier),
            ("yeelink.light.ceiling22", .light), ("zhimi.heater.za1", .heater),
            ("xiaomi.printer.bhf_light.demo", .printer), ("lumi.curtain.bhf_light.demo", .curtain),
            ("xiaomi.fridge.bhf_light.demo", .fridge), ("xiaomi.dishwasher.bhf_light.demo", .kitchen),
            ("xiaomi.washer.bhf_light.demo", .washer), ("xiaomi.waterheater.bhf_light.demo", .waterHeater),
            ("zhimi.airpurifier.bhf_light.demo", .airPurifier),
            ("xiaomi.printer.gateway.demo", .printer), ("lumi.curtain.gateway.demo", .curtain),
            ("xiaomi.fridge.gateway.demo", .fridge), ("xiaomi.washer.gateway.demo", .washer),
            ("xiaomi.waterheater.gateway.demo", .waterHeater), ("zhimi.airpurifier.gateway.demo", .airPurifier),
            ("yeelink.light.gateway.demo", .light), ("lumi.sensor.gateway.demo", .sensor),
            ("lumi.sensor_smoke.v1", .sensor), ("jiaoyan.smoke.t1", .sensor), ("LUMI.SENSOR_SMOKE.DEMO", .sensor),
            ("lumi.sensor_natgas.v1", .sensor), ("lumi.sensor_gas.mcn02", .sensor), ("jiaoyan.gas.t1", .sensor), ("LUMI.SENSOR_NATGAS.DEMO", .sensor),
            ("xiaomi.gasheater.gas.demo", .waterHeater), ("xiaomi.waterheater.gas.demo", .waterHeater), ("xiaomi.water_heater.gas.demo", .waterHeater),
            ("lumi.sensor_motion.demo", .sensor), ("lumi.sensor_magnet.aq2", .sensor),
            ("lumi.flood.agl02", .sensor), ("miaomiaoce.sensor_ht.t2", .sensor),
            ("xiaomi.printer.smoke.demo", .printer), ("lumi.curtain.smoke.demo", .curtain),
            ("yeelink.light.smoke.demo", .light),
        ]
        for (model, cat) in cases { #expect(DeviceCategory.guess(model) == cat, "\(model)") }
    }

    @Test func hidesOfflineAndStaleDevicesUnlessTheUserDecides() {
        let now = Date()
        let online = Device(did: "1", name: "Lamp", model: "m", lastOnline: now.addingTimeInterval(-86400))
        let offline = Device(did: "2", name: "Old", model: "m", isOnline: false)
        let stale = Device(did: "3", name: "Stale", model: "m", lastOnline: now.addingTimeInterval(-31 * 86400))
        var p = Prefs()
        #expect(!p.isHidden(online) && p.isHidden(offline) && p.isHidden(stale))
        p.devices["2"] = DevicePrefs(); p.devices["2"]?.hidden = false
        p.devices["1"] = DevicePrefs(); p.devices["1"]?.hidden = true; p.devices["1"]?.alias = "Desk lamp"
        #expect(!p.isHidden(offline) && p.isHidden(online))
        #expect(p.name(online) == "Desk lamp" && p.name(stale) == "Stale")
    }

    @Test func agentPolicyGatesWrites() {
        var p = AgentPolicy()
        #expect(p.canRead && !p.canWrite("ac"))   // 默认只读
        p.mode = .allowlist; p.allowlist = ["ac"]
        #expect(p.canWrite("ac") && !p.canWrite("lamp"))
        p.mode = .full
        #expect(p.canWrite("lamp"))
        p.mode = .disabled
        #expect(!p.canRead && !p.canWrite("ac"))
    }

    @Test func suggestsLanguagesForEachRegion() {
        #expect(AppLang.suggested(forRegion: "cn").first == .zhHans)
        #expect(AppLang.suggested(forRegion: "us").first == .en)
        #expect(AppLang.suggested(forRegion: "tw") == [.zhHant, .en, .zhHans])
        #expect(AppLang.suggested(forRegion: "hk").first == .zhHant)
        #expect(AppLang.suggested(forRegion: "ru") == [.en, .zhHans, .zhHant])
        #expect(AppLang.allCases == [.zhHans, .zhHant, .en])
    }

    @Test func migratesRemovedLanguages() {
        let d = UserDefaults(suiteName: "MijiaBarLangTest-\(UUID().uuidString)")!
        d.set("ja", forKey: "MijiaBarLang"); d.set(true, forKey: "MijiaBarLangManual")
        #expect(AppLang.saved(d) == nil)                       // 已移除的语言：回到系统 / 地区默认
        #expect(d.string(forKey: "MijiaBarLang") == nil && !d.bool(forKey: "MijiaBarLangManual"))
        d.set("zh-Hant", forKey: "MijiaBarLang")
        #expect(AppLang.saved(d) == .zhHant)
    }
}

/// 期望值由一份独立的 Python 实现算出，和 python-miio / token extractor 的算法一致
@Suite struct CloudSigningTests {
    @Test func rc4DropsTheFirst1024Bytes() {
        let key = Data("0123456789abcdef".utf8), plain = Data("hello mijia".utf8)
        let enc = MiCrypto.rc4(key: key, plain)
        #expect(enc.base64EncodedString() == "9iTS3HyRu54goHU=")
        #expect(MiCrypto.rc4(key: key, enc) == plain)
    }

    @Test func signsRequestsLikeTheMiHomeApp() {
        let sn = MiCrypto.signedNonce(ssecurity: "AAECAwQFBgcICQoLDA0ODw==", nonce: "EBESExQVFhcYGRob")
        #expect(sn == "3Cf46O4tCKK8y7Lb1sjgf/uhlBAfw0WMNN7VX3LAlxo=")
        #expect(XiaomiCloud.encSig("/v2/homeroom/gethome", [("data", #"{"fg":true}"#)], sn) == "5PM2LYJLalQOEKq/wNfDccEzmvc=")
    }

    @Test func nonceIsTwelveBytesWithAMinuteCounter() throws {
        let n = try #require(Data(base64Encoded: MiCrypto.nonce()))
        #expect(n.count == 12)
        #expect(abs(Int(n.be32(8)) - Int(Date().timeIntervalSince1970) / 60) <= 1)
    }

    @Test func regionPicksTheAPIHost() {
        #expect(XiaomiCloud.base("cn") == "https://api.io.mi.com/app")
        #expect(XiaomiCloud.base("de") == "https://de.api.io.mi.com/app")
    }
}

@Suite struct OrderingTests {
    func dev(_ id: String, _ room: String?, home: String = "h1", online: Bool = true) -> Device {
        Device(did: id, name: id, model: "x.plug.y", isOnline: online, homeId: home, homeName: "", roomName: room)
    }

    @Test func arrangeKeepsSavedOrderAppendsNewDropsRemoved() {
        #expect(Ordering.arrange(["a", "b", "c"], saved: nil) == ["a", "b", "c"])
        #expect(Ordering.arrange(["a", "b", "c", "d"], saved: ["c", "gone", "a", "c"]) == ["c", "a", "b", "d"])
    }

    @Test func movesUpDownTopAndDrops() {
        let l = ["a", "b", "c"]
        #expect(Ordering.moved(l, "b", .up) == ["b", "a", "c"])
        #expect(Ordering.moved(l, "b", .down) == ["a", "c", "b"])
        #expect(Ordering.moved(l, "c", .top) == ["c", "a", "b"])
        #expect(Ordering.moved(l, "a", .up) == l)
        #expect(Ordering.dropped(l, "a", onto: "c") == ["b", "c", "a"])
        #expect(Ordering.dropped(l, "c", onto: "a") == ["c", "a", "b"])
    }

    @Test func mergeVisibleLeavesHiddenInPlace() {
        // b 被隐藏：只在可见的 a、c、d 之间调整，b 留在原位
        #expect(Ordering.mergeVisible(full: ["a", "b", "c", "d"], visible: ["d", "a", "c"]) == ["d", "b", "a", "c"])
    }

    @Test func persistsPerHomeAndSurvivesCoding() throws {
        var p = Prefs()
        p.setOrder(home: "h1", key: nil, ["卧室", "办公室"])
        p.setOrder(home: "h1", key: "卧室", ["d2", "d1"])
        p.setOrder(home: "h2", key: nil, ["客厅"])
        let back = try JSONDecoder().decode(Prefs.self, from: JSONEncoder().encode(p))
        #expect(back == p)
        #expect(back.orderedRooms(home: "h1", ["办公室", "卧室", "厨房"]) == ["卧室", "办公室", "厨房"])
        #expect(back.orderedRooms(home: "h3", ["b", "a"]) == ["b", "a"])
        let ds = [dev("d1", "卧室"), dev("d2", "卧室"), dev("d3", "卧室")]
        #expect(back.orderedDevices(home: "h1", key: "卧室", ds).map(\.did) == ["d2", "d1", "d3"])
        // 旧版 prefs.json 没有 order 字段也能读
        let old = try JSONDecoder().decode(Prefs.self, from: Data(#"{"devices":{},"region":"cn"}"#.utf8))
        #expect(old.order == nil)
    }

    @Test func cliListFollowsRoomAndDeviceOrder() {
        var p = Prefs()
        p.setOrder(home: "h1", key: nil, ["卧室", "办公室"])
        p.setOrder(home: "h1", key: "办公室", ["o2", "o1"])
        let ds = [dev("o1", "办公室"), dev("b1", "卧室"), dev("x", nil), dev("o2", "办公室"), dev("z", "客厅", home: "h2")]
        #expect(p.sortedForList(ds) { $0.isEmpty ? "~" : $0 }.map(\.did) == ["b1", "o2", "o1", "x", "z"])
    }
}

@Suite struct GlanceTests {
    @Test func formatsCompactly() {
        #expect(Glance.text(.temperature, 25.64) == "25.6°")
        #expect(Glance.text(.acTarget, 26) == "26°")
        #expect(Glance.text(.humidity, 57.6) == "58%")
        #expect(Glance.text(.pm25, 35.2) == "PM35")
        #expect(Glance.text(.power, 36.5) == "37W")
        #expect(Glance.text(.power, 1260) == "1.3kW")
    }
    @Test func persistsDedupedAndCapped() {
        let d = UserDefaults(suiteName: "GlanceTest-\(UUID().uuidString)")!
        let a = GlanceItem(did: "1", kind: .temperature)
        Glance.save([a, a, .init(did: "1", kind: .humidity), .init(did: "2", kind: .power), .init(did: "3", kind: .pm25)], d)
        #expect(Glance.load(d) == [a, .init(did: "1", kind: .humidity), .init(did: "2", kind: .power)])
        #expect(Glance.load(UserDefaults(suiteName: "GlanceEmpty-\(UUID().uuidString)")!).isEmpty)
    }
}
@Suite struct HistoryTests {
    var cal: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Asia/Shanghai")!; return c }
    func at(_ s: String) -> Date { ISO8601DateFormatter().date(from: s)! }

    @Test func integratesEnergyAndSkipsGaps() {
        var s = Series()
        // 100 W 持续 1 小时（每 10 分钟一个读数）= 100 Wh
        for i in 0...6 { History.record(&s, 100, at: at("2026-10-14T02:00:00Z").addingTimeInterval(Double(i) * 600), energy: true, cal: cal) }
        #expect(abs((s.daily["2026-10-14"]?.wh ?? 0) - 100) < 0.001)
        // 空档 2 小时：不积分
        History.record(&s, 100, at: at("2026-10-14T05:00:00Z"), energy: true, cal: cal)
        #expect(abs((s.daily["2026-10-14"]?.wh ?? 0) - 100) < 0.001)
        #expect(s.daily["2026-10-14"]?.n == 8 && s.daily["2026-10-14"]?.max == 100)
    }

    @Test func ignoresTooFrequentSamplesAndBucketsByLocalDay() {
        var s = Series()
        #expect(History.record(&s, 20, at: at("2026-10-14T15:59:00Z"), cal: cal))       // 上海 23:59
        #expect(!History.record(&s, 21, at: at("2026-10-14T16:00:30Z"), cal: cal))      // 不到 4 分钟，忽略
        #expect(History.record(&s, 22, at: at("2026-10-14T16:05:00Z"), cal: cal))       // 上海次日 00:05
        #expect(s.daily.keys.sorted() == ["2026-10-14", "2026-10-15"])
    }

    @Test func prunesOldData() {
        var s = Series()
        History.record(&s, 1, at: at("2025-01-01T00:00:00Z"), cal: cal)
        History.record(&s, 2, at: at("2026-10-14T00:00:00Z"), cal: cal)
        #expect(s.samples.count == 1 && s.daily.count == 1)
    }

    @Test func monthlyAndLastDays() {
        let d = ["2026-09-30": 1.0, "2026-10-01": 2.0, "2026-10-02": 3.0]
        #expect(History.monthly(d) == ["2026-09": 1, "2026-10": 5])
        let days = History.lastDays(d, days: 3, now: at("2026-10-02T04:00:00Z"), cal: cal)
        #expect(days.map(\.value) == [1, 2, 3])
    }

    @Test func parsesCloudSampleFormats() {
        let r: [[String: Any]] = [["time": 1760400000, "value": "[1.5]"], ["time": "1760313600", "value": 2], ["time": 1, "value": "bad"]]
        #expect(XiaomiCloud.parseSamples(r) == [Sample(t: 1760313600, v: 2), Sample(t: 1760400000, v: 1.5)])
        #expect(XiaomiCloud.parseSamples(["result": [["time": 5, "value": "true"]]]) == [Sample(t: 5, v: 1)])
    }
}

@Suite struct SensorEventTests {
    @Test func keepsOnlyStateChanges() {
        let s = [Sample(t: 1, v: 1), Sample(t: 2, v: 1), Sample(t: 3, v: 0), Sample(t: 4, v: 0), Sample(t: 5, v: 1)]
        #expect(SensorEvents.changes(s).map(\.t) == [1, 3, 5])
        #expect(SensorEvents.changes([]).isEmpty)
    }
}

@Suite struct HouseLayoutTests {
    @Test func matchesRoomNames() {
        #expect(HouseModule.from(roomName: "客厅") == .living)
        #expect(HouseModule.from(roomName: "Living room") == .living)
        #expect(HouseModule.from(roomName: "主卧") == .bedroom)
        #expect(HouseModule.from(roomName: "书房") == .study)
        #expect(HouseModule.from(roomName: "厨房") == .kitchen)
        #expect(HouseModule.isEntryFoyer(roomName: "门口"))
        #expect(!HouseModule.isEntryFoyer(roomName: "厨房"))
    }
}

@Suite struct NotifyTests {
    @Test func detectsTransitionsButNotFirstSight() {
        let closed = NotifySnapshot(online: true, contactClosed: true, leak: false)
        #expect(NotifyRules.events(old: nil, new: closed).isEmpty)
        #expect(NotifyRules.events(old: closed, new: .init(online: true, contactClosed: false, leak: false)) == [.contactOpened])
        #expect(NotifyRules.events(old: closed, new: .init(online: true, contactClosed: true, leak: true)) == [.leakDetected])
        #expect(NotifyRules.events(old: closed, new: .init(online: false)) == [.wentOffline])
        #expect(NotifyRules.events(old: .init(online: false), new: closed) == [.cameOnline])
        #expect(NotifyRules.events(old: .init(online: true, noMotionSeconds: 600), new: .init(online: true, noMotionSeconds: 0)) == [.motion])
        #expect(NotifyRules.events(old: .init(online: true, powerOn: false), new: .init(online: true, powerOn: true)) == [.powered(true)])
        #expect(NotifyRules.events(old: closed, new: closed).isEmpty)
    }
    @Test func debouncesAndConfirmsOffline() {
        var d = NotifyDebouncer(window: 300, offlineConfirmations: 2)
        let t = Date()
        do { let r = d.shouldFire("a", .contactOpened, now: t); #expect(r) }
        do { let r = d.shouldFire("a", .contactOpened, now: t.addingTimeInterval(100)); #expect(!r) }
        do { let r = d.shouldFire("b", .contactOpened, now: t.addingTimeInterval(100)); #expect(r) }
        do { let r = d.shouldFire("a", .contactOpened, now: t.addingTimeInterval(301)); #expect(r) }
        do { let r = d.confirmOffline("a", online: false); #expect(!r) }
        do { let r = d.confirmOffline("a", online: false); #expect(r) }
        do { let r = d.confirmOffline("a", online: true); #expect(!r) }
        do { let r = d.confirmOffline("a", online: false); #expect(!r) }
    }
    @Test func settingsDefaultsAndPersistence() {
        var s = NotifySettings()
        #expect(s.isOn(.contactOpened) && s.isOn(.leak) && !s.isOn(.motion) && !s.isOn(.offline))
        s.kinds[.motion] = true; s.muted.insert("x")
        #expect(!s.allows("x", .motion) && s.allows("y", .motion))
        let d = UserDefaults(suiteName: "NotifyTest-\(UUID().uuidString)")!
        s.save(d); #expect(NotifySettings.load(d) == s)
    }
}

@Suite struct PrivateFileTests {
    @Test func writesOwnerOnlyFilesAndReplacesAtomically() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("mijiabar-private-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let f = dir.appendingPathComponent("devices.json")
        #expect(writePrivate(Data("one".utf8), to: f))
        // 已有文件权限较宽时，覆盖后也要收紧
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: f.path)
        #expect(writePrivate(Data("two".utf8), to: f))
        #expect(try String(contentsOf: f, encoding: .utf8) == "two")
        #expect((try FileManager.default.attributesOfItem(atPath: f.path)[.posixPermissions] as? NSNumber)?.intValue == 0o600)
        // 不留临时文件
        #expect(try FileManager.default.contentsOfDirectory(atPath: dir.path) == ["devices.json"])
        // 目录不存在：返回 false，不崩溃
        #expect(!writePrivate(Data(), to: dir.appendingPathComponent("missing/x.json")))
    }
}

@Suite struct SpecIndexTests {
    struct Offline: Error {}
    static let listing = Data(#"{"instances":[{"model":"a.b.c","type":"urn:new","version":2,"status":"released"}]}"#.utf8)
    func temp(_ index: [String: String]?, age: TimeInterval) throws -> URL {
        let f = FileManager.default.temporaryDirectory.appendingPathComponent("mijiabar-index-\(UUID().uuidString).json")
        if let index {
            try JSONEncoder().encode(index).write(to: f)
            try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(-age)], ofItemAtPath: f.path)
        }
        return f
    }

    @Test func recentIndexIsUsedWithoutDownloading() async throws {
        let f = try temp(["a.b.c": "urn:old"], age: 86400); defer { try? FileManager.default.removeItem(at: f) }
        let r = try await SpecStore.loadIndex(file: f) { Issue.record("should not download"); throw Offline() }
        #expect(r.index == ["a.b.c": "urn:old"] && r.fresh)
    }

    @Test func expiredIndexIsRefreshed() async throws {
        let f = try temp(["a.b.c": "urn:old"], age: 8 * 86400); defer { try? FileManager.default.removeItem(at: f) }
        let r = try await SpecStore.loadIndex(file: f) { Self.listing }
        #expect(r.index == ["a.b.c": "urn:new"] && r.fresh)
        #expect(try JSONDecoder().decode([String: String].self, from: Data(contentsOf: f)) == ["a.b.c": "urn:new"])
    }

    @Test func expiredIndexStillWorksOffline() async throws {
        // 离线、服务器故障、返回空内容：过期的索引也比没有强，但标记为不新鲜，稍后重试
        let f = try temp(["a.b.c": "urn:old"], age: 30 * 86400); defer { try? FileManager.default.removeItem(at: f) }
        let offline = try await SpecStore.loadIndex(file: f) { throw Offline() }
        #expect(offline.index == ["a.b.c": "urn:old"] && !offline.fresh)
        let empty = try await SpecStore.loadIndex(file: f) { Data(#"{"instances":[]}"#.utf8) }
        #expect(empty.index == ["a.b.c": "urn:old"] && !empty.fresh)
    }

    @Test func noIndexAndNoNetworkIsAnError() async throws {
        let f = try temp(nil, age: 0)
        await #expect(throws: Offline.self) { _ = try await SpecStore.loadIndex(file: f) { throw Offline() } }
    }
}
