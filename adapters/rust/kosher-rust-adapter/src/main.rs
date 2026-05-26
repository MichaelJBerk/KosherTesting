use std::env;
use std::collections::HashMap;
use chrono::NaiveDate;
use chrono_tz::Tz;
use zmanim_calculator::prelude::*;
use zmanim_calculator::presets::*;

fn main() {
    let args: Vec<String> = env::args().collect();
    if args.len() < 7 {
        eprintln!("Usage: {} <lat> <lon> <elev> <tz> <date> <method1,method2,...>", args[0]);
        std::process::exit(1);
    }

    let lat: f64 = args[1].parse().unwrap_or(0.0);
    let lon: f64 = args[2].parse().unwrap_or(0.0);
    let elev: f64 = args[3].parse().unwrap_or(0.0);
    let tz_str = &args[4];
    let date_str = &args[5];
    let methods_str = &args[6];

    let tz: Tz = match tz_str.parse() {
        Ok(t) => t,
        Err(_) => {
            eprintln!("Error: Invalid timezone {}", tz_str);
            std::process::exit(1);
        }
    };

    let date = match NaiveDate::parse_from_str(date_str, "%Y-%m-%d") {
        Ok(d) => d,
        Err(_) => {
            eprintln!("Error: Invalid date {}", date_str);
            std::process::exit(1);
        }
    };

    let location = match Location::new(lat, lon, elev, Some(tz)) {
        Ok(l) => l,
        Err(e) => {
            eprintln!("Error creating location: {:?}", e);
            std::process::exit(1);
        }
    };
    let config = CalculatorConfig::default();
    let mut calculator = match ZmanimCalculator::new(location, date, config) {
        Ok(c) => c,
        Err(e) => {
            eprintln!("Error initializing calculator: {:?}", e);
            std::process::exit(1);
        }
    };

    let mut map: HashMap<&str, Box<dyn Fn(&mut ZmanimCalculator<Tz>) -> Result<String, ZmanimError>>> = HashMap::new();

    macro_rules! add_preset {
        ($name:expr, $preset:expr) => {
            map.insert($name, Box::new(|calc| {
                match calc.calculate(&$preset) {
                    Ok(dt) => Ok(dt.format("%Y-%m-%dT%H:%M:%SZ").to_string()),
                    Err(_) => Ok("null".to_string()),
                }
            }));
        };
    }

    add_preset!("getAlos120", ALOS_120_MINUTES);
    add_preset!("getAlos120Zmanis", ALOS_120_ZMANIS);
    add_preset!("getAlos16Point1Degrees", ALOS_16_POINT_1_DEGREES);
    add_preset!("getAlos18Degrees", ALOS_18_DEGREES);
    add_preset!("getAlos19Degrees", ALOS_19_DEGREES);
    add_preset!("getAlos19Point8Degrees", ALOS_19_POINT_8_DEGREES);
    add_preset!("getAlos26Degrees", ALOS_26_DEGREES);
    add_preset!("getAlos60", ALOS_60_MINUTES);
    add_preset!("getAlos72Zmanis", ALOS_72_ZMANIS);
    add_preset!("getAlos90", ALOS_90_MINUTES);
    add_preset!("getAlos90Zmanis", ALOS_90_ZMANIS);
    add_preset!("getAlos96", ALOS_96_MINUTES);
    add_preset!("getAlos96Zmanis", ALOS_96_ZMANIS);
    add_preset!("getAlosBaalHatanya", ALOS_BAAL_HATANYA);
    add_preset!("getAlosHashachar", ALOS_16_POINT_1_DEGREES);
    add_preset!("getChatzos", CHATZOS_ASTRONOMICAL);
    add_preset!("getMinchaGedola", MINCHA_GEDOLA_SUNRISE_SUNSET);
    add_preset!("getMinchaKetana", MINCHA_KETANA_SUNRISE_SUNSET);
    add_preset!("getPlagHamincha", PLAG_HAMINCHA_SUNRISE_SUNSET);
    add_preset!("getSofZmanAchilasChametzGRA", SOF_ZMAN_ACHILAS_CHAMETZ_GRA);
    add_preset!("getSofZmanBiurChametzGRA", SOF_ZMAN_BIUR_CHAMETZ_GRA);
    add_preset!("getSofZmanAchilasChametzBaalHatanya", SOF_ZMAN_ACHILAS_CHAMETZ_BAAL_HATANYA);
    add_preset!("getSofZmanBiurChametzBaalHatanya", SOF_ZMAN_BIUR_CHAMETZ_BAAL_HATANYA);
    add_preset!("getSofZmanShmaGRA", SOF_ZMAN_SHMA_GRA);
    add_preset!("getSofZmanShmaMGA", SOF_ZMAN_SHMA_MGA);
    add_preset!("getSofZmanTfilaGRA", SOF_ZMAN_TFILA_GRA);
    add_preset!("getSofZmanTfilaMGA", SOF_ZMAN_TFILA_MGA);
    add_preset!("getSunrise", SUNRISE);
    add_preset!("getSunset", SUNSET);
    add_preset!("getTzais", TZAIS_DEGREES_8_POINT_5);
    add_preset!("getTzais60", TZAIS_MINUTES_60);
    add_preset!("getTzais72", TZAIS_MINUTES_72);
    add_preset!("getTzais72Zmanis", TZAIS_72_ZMANIS);
    add_preset!("getTzais90", TZAIS_MINUTES_90);
    add_preset!("getTzais90Zmanis", TZAIS_90_ZMANIS);
    add_preset!("getTzais96", TZAIS_MINUTES_96);
    add_preset!("getTzais96Zmanis", TZAIS_96_ZMANIS);
    add_preset!("getTzais120", TZAIS_MINUTES_120);
    add_preset!("getTzais120Zmanis", TZAIS_120_ZMANIS);
    add_preset!("getTzais16Point1Degrees", TZAIS_16_POINT_1_DEGREES);
    add_preset!("getTzais18Degrees", TZAIS_18_DEGREES);
    add_preset!("getTzais19Point8Degrees", TZAIS_19_POINT_8_DEGREES);
    add_preset!("getTzais26Degrees", TZAIS_26_DEGREES);
    add_preset!("getTzaisBaalHatanya", TZAIS_BAAL_HATANYA);
    add_preset!("getTzaisAteretTorah", TZAIS_ATERET_TORAH);
    
    map.insert("getShaahZmanisGra", Box::new(|calc| {
        let sunrise = calc.calculate(&SUNRISE);
        let sunset = calc.calculate(&SUNSET);
        match (sunrise, sunset) {
            (Ok(r), Ok(s)) => Ok(((s - r).num_milliseconds() as f64 / 12.0).round().to_string()),
            _ => Ok("null".to_string()),
        }
    }));

    map.insert("getShaahZmanisMGA", Box::new(|calc| {
        let alos = calc.calculate(&ALOS_72_MINUTES);
        let tzais = calc.calculate(&TZAIS_MINUTES_72);
        match (alos, tzais) {
            (Ok(a), Ok(t)) => Ok(((t - a).num_milliseconds() as f64 / 12.0).round().to_string()),
            _ => Ok("null".to_string()),
        }
    }));

    for method in methods_str.split(',') {
        if let Some(func) = map.get(method) {
            match func(&mut calculator) {
                Ok(res) => println!("{}", res),
                Err(e) => {
                    eprintln!("Error calculating {}: {:?}", method, e);
                    println!("null");
                }
            }
        } else {
            println!("null");
        }
    }
}
