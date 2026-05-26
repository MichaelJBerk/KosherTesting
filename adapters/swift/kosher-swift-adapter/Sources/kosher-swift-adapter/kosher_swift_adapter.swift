import Foundation
import KosherSwift

@main
struct SwiftAdapter {
    static func main() {
        let args = ProcessInfo.processInfo.arguments
        guard args.count >= 7 else {
            print("Usage: kosher-swift-adapter <lat> <lon> <elev> <tz> <date> <method1,method2,...>")
            exit(1)
        }

        let lat = Double(args[1]) ?? 0
        let lon = Double(args[2]) ?? 0
        let elev = Double(args[3]) ?? 0
        let tzId = args[4]
        let dateStr = args[5]
        let methodNames = args[6].split(separator: ",")

        guard let tz = TimeZone(identifier: tzId) else {
            print("Error: Invalid timezone")
            exit(1)
        }

        let inputDateFormatter = DateFormatter()
        inputDateFormatter.dateFormat = "yyyy-MM-dd"
        inputDateFormatter.timeZone = tz
        guard let date = inputDateFormatter.date(from: dateStr) else {
            print("Error: Invalid date")
            exit(1)
        }

        let location = GeoLocation(lat: lat, lng: lon, timezone: tz, elevation: elev, name: "Test")
        let czc = ComplexZmanimCalendar(location: location, date: date)
        let jc = JewishCalendar(date: date)

        let getTemporalHour: (Date?, Date?) -> Double? = { start, end in
            guard let start = start, let end = end else { return nil }
            return (end.timeIntervalSince(start) * 1000.0) / 12.0
        }

        // Dynamic dispatch via dictionary of closures
        let methods: [String: () -> Any?] = [
            "sunrise": { czc.sunrise },
            "sunset": { czc.sunset },
            "chatzos": { czc.chatzos() },
            "latestShemaGra": { czc.latestShemaGra() },
            "latestShemaMga": { czc.latestShemaMga() },
            "latestTefilaGra": { czc.latestTefilaGra() },
            "latestTefilaMga": { czc.latestTefilaMga() },
            "alosHashachar": { czc.alosHashachar() },
            "tzeis": { czc.tzeis() },
            "alos60": { czc.alos60() },
            "alos72": { czc.alos72() },
            "alos72Zmanis": { czc.alos72Zmanis() },
            "alos90": { czc.alos90() },
            "alos90Zmanis": { czc.alos90Zmanis() },
            "alos96": { czc.alos96() },
            "alos96Zmanis": { czc.alos96Zmanis() },
            "alos120": { czc.alos120() },
            "alos120Zmanis": { czc.alos120Zmanis() },
            "alos16Point1Degrees": { czc.alos16Point1Degrees() },
            "alos18Degrees": { czc.alos18Degrees() },
            "alos19Degrees": { czc.alos19Degrees() },
            "alos19Point8Degrees": { czc.alos19Point8Degrees() },
            "alos26Degrees": { czc.alos26Degrees() },
            "alosBaalHatanya": { czc.alosBaalHatanya() },
            "midday": { czc.midday() },
            "minchaGedolah": { czc.calculateMinchaGedolah() },
            "minchaKetana": { czc.calculateMinchaKetana(nil, nil) },
            "plagHamincha": { czc.calculatePlagHamincha(nil, nil) },
            "tzeis60": { czc.tzeis60() },
            "tzeis72": { czc.tzeis72() },
            "tzeis72Zmanis": { czc.tzeis72Zmanis() },
            "tzeis90": { czc.tzeis90() },
            "tzeis90Zmanis": { czc.tzeis90Zmanis() },
            "tzeis96": { czc.tzeis96() },
            "tzeis96Zmanis": { czc.tzeis96Zmanis() },
            "tzeis120": { czc.tzeis120() },
            "tzeis120Zmanis": { czc.tzeis120Zmanis() },
            "tzeis16Point1Degrees": { czc.tzeis16Point1Degrees() },
            "tzeis18Degrees": { czc.tzeis18Degrees() },
            "tzeis19Point8Degrees": { czc.tzeis19Point8Degrees() },
            "tzeis26Degrees": { czc.tzeis26Degrees() },
            "tzeisBaalHatanya": { czc.tzeisBaalHatanya() },
            "tzeisAteretTorah": { czc.tzeisAteretTorah() },
            "shaahZmanisGra": { czc.shaahZmanisGra() },
            "shaahZmanisMga": { czc.shaahZmanisMga() },
            "latestAchilasChametzGra": { czc.latestAchilasChametzGRA() },
            "latestBiurChametzGra": { czc.latestBiurChametzGRA() },
            "latestAchilasChametzBaalHatanya": { czc.latestAchilasChametzBaalHatanya() },
            "latestBiurChametzBaalHatanya": { czc.latestBiurChametzBaalHatanya() },
            "shaahZmanis19Point8Degrees": { czc.shaahZmanis19Point8Degrees() },
            "shaahZmanis18Degrees": { czc.shaahZmanis18Degrees() },
            "shaahZmanis26Degrees": { czc.shaahZmanis26Degrees() },
            "shaahZmanis16Point1Degrees": { czc.shaahZmanis16Point1Degrees() },
            "shaahZmanis60Minutes": { czc.shaahZmanis60Minutes() },
            "shaahZmanis72Minutes": { czc.shaahZmanis72Minutes() },
            "shaahZmanis72MinutesZmanis": { czc.shaahZmanis72MinutesZmanis() },
            "shaahZmanis90Minutes": { czc.shaahZmanis90Minutes() },
            "shaahZmanis90MinutesZmanis": { czc.shaahZmanis90MinutesZmanis() },
            "shaahZmanis96MinutesZmanis": { czc.shaahZmanis96MinutesZmanis() },
            "shaahZmanisAteretTorah": { czc.shaahZmanisAteretTorah() },
            "shaahZmanis96Minutes": { czc.shaahZmanis96Minutes() },
            "shaahZmanis120Minutes": { czc.shaahZmanis120Minutes() },
            "shaahZmanis120MinutesZmanis": { czc.shaahZmanis120MinutesZmanis() },
            "shaahZmanisBaalHatanya": { czc.shaahZmanisBaalHatanya() },
            // "shaahZmanisAlos16Point1ToTzais3Point8": { getTemporalHour(czc.alos16Point1Degrees(), czc.getSunsetOffsetByDegrees(offset: Zenith.z3_8.rawValue)) },
            // "shaahZmanisAlos16Point1ToTzais3Point7": { getTemporalHour(czc.alos16Point1Degrees(), czc.getSunsetOffsetByDegrees(offset: Zenith.z3_7.rawValue)) },
            // "misheyakir12Point85Degrees": { czc.getSunriseOffsetByDegrees(offset: 90 + 12.85) },
            "misheyakir11Point5Degrees": { czc.misheyakir11Point5Degrees() },
            "misheyakir11Degrees": { czc.misheyakir11Degrees() },
            "misheyakir10Point2Degrees": { czc.misheyakir10Point2Degrees() },
            "misheyakir7Point65Degrees": { czc.misheyakir7Point65Degrees() },
            "misheyakir9Point5Degrees": { czc.misheyakir9Point5Degrees() },
            "beinHashmashosRT13Point24Degrees": { czc.beinHashmashosRT13Point24Degrees() },
            "beinHashmashosRT58Point5Minutes": { czc.beinHashmashosRT58Point5Minutes() },
            "beinHashmashosRT13Point5MinutesBefore7Point083Degrees": { czc.beinHashmashosRT13Point5MinutesBefore7Point083Degrees() },
            "beinHashmashosRT2Stars": { czc.beinHashmashosRT2Stars() },
            "beinHashmashosYereim18Minutes": { czc.beinHashmashosYereim18Minutes() },
            "beinHashmashosYereim3Point5Degrees": { czc.beinHashmashosYereim3Point5Degrees() },
            "beinHashmashosYereim16Point875Minutes": { czc.beinHashmashosYereim16Point875Minutes() },
            "beinHashmashosYereim2Point8Degrees": { czc.beinHashmashosYereim2Point8Degrees() },
            "beinHashmashosYereim13Point5Minutes": { czc.beinHashmashosYereim13Point5Minutes() },
            "beinHashmashosYereim2Point1Degrees": { czc.beinHashmashosYereim2Point1Degrees() },
            "tzeisGeonim3Point7Degrees": { czc.tzeisGeonim3Point7Degrees() },
            "tzeisGeonim3Point8Degrees": { czc.tzeisGeonim3Point8Degrees() },
            "tzeisGeonim5Point95Degrees": { czc.tzeisGeonim5Point95Degrees() },
            "tzeisGeonim4Point61Degrees": { czc.tzeisGeonim4Point61Degrees() },
            "tzeisGeonim4Point37Degrees": { czc.tzeisGeonim4Point37Degrees() },
            "tzeisGeonim5Point88Degrees": { czc.tzeisGeonim5Point88Degrees() },
            "tzeisGeonim4Point8Degrees": { czc.tzeisGeonim4Point8Degrees() },
            "tzeisGeonim6Point45Degrees": { czc.tzeisGeonim6Point45Degrees() },
            "tzeisGeonim7Point083Degrees": { czc.tzeisGeonim7Point083Degrees() },
            "tzeisGeonim7Point67Degrees": { czc.tzeisGeonim7Point67Degrees() },
            "tzeisGeonim9Point3Degrees": { czc.tzeisGeonim9Point3Degrees() },
            "tzeisGeonim9Point75Degrees": { czc.tzeisGeonim9Point75Degrees() },
            "zmanMolad": { jc.moladDate?.gregDate },
            "tchilasZmanKidushLevana3Days": { jc.earliestKiddushLevana3Days },
            "tchilasZmanKidushLevana7Days": { jc.earliestKiddushLevana7Days },
            "sofZmanKidushLevana15Days": { jc.latestKiddushLevana15Days },
            "sofZmanKidushLevanaBetweenMoldos": { jc.latestZmanKidushLevanaBetweenMoldos },
            "latestShemaMGA19Point8Degrees": { czc.latestShemaMGA19Point8Degrees() },
            "latestShemaMGA16Point1Degrees": { czc.latestShemaMGA16Point1Degrees() },
            "latestShemaMGA18Degrees": { czc.latestShemaMGA18Degrees() },
            "latestShemaMGA72MinutesZmanis": { czc.latestShemaMGA72MinutesZmanis() },
            "latestShemaMGA90Minutes": { czc.latestShemaMGA90Minutes() },
            "latestShemaMGA90MinutesZmanis": { czc.latestShemaMGA90MinutesZmanis() },
            "latestShemaMGA96Minutes": { czc.latestShemaMGA96Minutes() },
            "latestShemaMGA96MinutesZmanis": { czc.latestShemaMGA96MinutesZmanis() },
            "latestShemaMGA120Minutes": { czc.latestShemaMGA120Minutes() },
            "latestShemaAteretTorah": { czc.latestShemaAteretTorah() },
            "latestShemaBaalHatanya": { czc.latestShemaBaalHatanya() },
            "latestShema3HoursBeforeChatzos": { czc.latestShema3HoursBeforeChatzos() },
            "latestShemaAlos16Point1ToSunset": { czc.latestShemaAlos16Point1ToSunset() },
            "latestShemaAlos16Point1ToTzeisGeonim7Point083Degrees": { czc.latestShemaAlos16Point1ToTzeisGeonim7Point083Degrees() },
            "latestTefilaMGA19Point8Degrees": { czc.latestTefilaMGA19Point8Degrees() },
            "latestTefilaMGA16Point1Degrees": { czc.latestTefilaMGA16Point1Degrees() },
            "latestTefilaMGA18Degrees": { czc.latestTefilaMGA18Degrees() },
            "latestTefilaMGA72MinutesZmanis": { czc.latestTefilaMGA72MinutesZmanis() },
            "latestTefilaMGA90Minutes": { czc.latestTefilaMGA90Minutes() },
            "latestTefilaMGA90MinutesZmanis": { czc.latestTefilaMGA90MinutesZmanis() },
            "latestTefilaMGA96Minutes": { czc.latestTefilaMGA96Minutes() },
            "latestTefilaMGA96MinutesZmanis": { czc.latestTefilaMGA96MinutesZmanis() },
            "latestTefilaMGA120Minutes": { czc.latestTefilaMGA120Minutes() },
            "latestTefilahAteretTorah": { czc.latestTefilahAteretTorah() },
            "latestTefilaBaalHatanya": { czc.latestTefilaBaalHatanya() },
            "latestTefila2HoursBeforeChatzos": { czc.latestTefila2HoursBeforeChatzos() }
        ]

        for methodNameSub in methodNames {
            let methodName = String(methodNameSub)
            guard let closure = methods[methodName] else {
                print("Error: Unknown method \(methodName)")
                exit(1)
            }

            let result = closure()

            if let dateResult = result as? Date {
                let isoFormatter = ISO8601DateFormatter()
                isoFormatter.formatOptions = [.withInternetDateTime]
                isoFormatter.timeZone = TimeZone(secondsFromGMT: 0)
                print(isoFormatter.string(from: dateResult))
            } else if let doubleResult = result as? Double {
                print(doubleResult)
            } else if result == nil {
                print("null")
            } else {
                print("\(result!)")
            }
        }
    }
}
