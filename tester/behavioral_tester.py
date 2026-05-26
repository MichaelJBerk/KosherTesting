import json
import subprocess
import argparse
import sys
import unittest
from datetime import datetime

def parse_iso(iso_str):
    if iso_str == "null":
        return None
    try:
        return datetime.fromisoformat(iso_str.replace('Z', '+00:00'))
    except Exception:
        return iso_str

class BehavioralTester(unittest.TestCase):
    args = None
    mapping = None
    scenarios = None

    @classmethod
    def setUpClass(cls):
        with open(cls.args.mapping, 'r') as f:
            mapping_list = json.load(f)
            cls.mapping = {item['id']: item[cls.args.key] for item in mapping_list}
        
        with open("test_data/scenarios.json", "r") as f:
            cls.scenarios = {s["id"]: s for s in json.load(f)["scenarios"]}

    def get_scenario(self, sid):
        s = self.scenarios[sid]
        return (
            s["location"]["latitude"],
            s["location"]["longitude"],
            s["location"]["elevation"],
            "UTC", # Behavioral tests use UTC for consistency
            s["date"]
        )

    def run_adapter(self, lat, lon, elev, tz, date, method_ids):
        # Convert ID to adapter-specific method name
        methods = [self.mapping[mid] for mid in method_ids]
        
        cmd = [
            self.args.adapter,
            str(lat),
            str(lon),
            str(elev),
            str(tz),
            str(date),
            ",".join(methods)
        ]
        try:
            result = subprocess.run(cmd, capture_output=True, text=True, check=True)
            outputs = result.stdout.strip().split('\n')
            return [parse_iso(o.strip()) for o in outputs]
        except subprocess.CalledProcessError as e:
            # Return a list of "CRASH" strings of the same length as methods to signal failure
            return ["CRASH"] * len(methods)

    def test_shaah_zmanis_from_zmanim(self):
        # Match Rust: test_shaah_zmanis_from_zmanim
        params = self.get_scenario("lakewood_nj_equinox_sea_level")
        results = self.run_adapter(*params, ["getAlos16Point1Degrees", "getTzais16Point1Degrees"])
        alos, tzais = results
        
        self.assertIsNotNone(alos)
        self.assertIsNotNone(tzais)
        
        duration = (tzais - alos).total_seconds()
        shaah_zmanis = duration / 12
        self.assertGreater(shaah_zmanis, 0)

    def test_high_latitude_sunrise_sunset_ordering(self):
        # Match Rust: test_high_latitude_sunrise_sunset_ordering
        params = self.get_scenario("reykjavik_equinox")
        results = self.run_adapter(*params, ["getAlos60", "getSunrise", "getSunset", "getTzais60"])
        alos60, sunrise, sunset, tzais60 = results
        
        self.assertLess(alos60, sunrise)
        self.assertLess(sunrise, sunset)
        self.assertLess(sunset, tzais60)

    def test_extreme_elevation_shifts_sunrise_sunset(self):
        # Match Rust: test_extreme_elevation_shifts_sunrise_sunset
        # We use a custom point for Everest as in the original test
        everest_coords = (27.9881, 86.9250)
        date = "2017-10-17"
        
        results_sea = self.run_adapter(*everest_coords, 0, "UTC", date, ["getSunrise", "getSunset"])
        results_everest = self.run_adapter(*everest_coords, 8848.0, "UTC", date, ["getSunrise", "getSunset"])
        
        sunrise_sea, sunset_sea = results_sea
        sunrise_everest, sunset_everest = results_everest
        
        self.assertLess(sunrise_everest, sunrise_sea, "Sunrise on Everest should be earlier than sea level")
        self.assertGreater(sunset_everest, sunset_sea, "Sunset on Everest should be later than sea level")

    def test_polar_day_returns_none_for_sun_times(self):
        # Match Rust: test_polar_day_returns_none_for_sun_times
        params = self.get_scenario("tromso_summer_solstice")
        results = self.run_adapter(*params, ["getSunrise", "getSunset"])
        
        for i, res in enumerate(results):
            self.assertIsNone(res, f"Event should be null during polar day, but got {res}")

    def test_polar_day_zmanim_return_none(self):
        # Match Rust: test_polar_day_zmanim_return_none
        methods = [
            "getAlos60", "getAlos72Zmanis", "getAlos90", "getAlos90Zmanis", 
            "getAlos96", "getAlos96Zmanis", "getAlos120", "getAlos120Zmanis",
            "getMinchaGedola", "getMinchaKetana", "getPlagHamincha"
        ]
        #we don't include chatzos since it actually might not be null
        params = self.get_scenario("tromso_summer_solstice")
        results = self.run_adapter(*params, methods)
        
        for i, res in enumerate(results):
            self.assertIsNone(res, f"Zman '{methods[i]}' should be null during polar day, but got {res}")

    def test_polar_day_complex_zmanim_logic(self):
        # BUG-CATCHING TEST: Specifically tests complex Zmanim during Polar Day.
        # This is expected to crash the Swift adapter until the recursion bug is fixed.
        methods = ["getSofZmanShmaGRA", "getSofZmanTfilaGRA"]
        params = self.get_scenario("tromso_summer_solstice")
        results = self.run_adapter(*params, methods)
        
        for i, res in enumerate(results):
            self.assertIsNone(res, f"Complex Zman '{methods[i]}' should be null during polar day, but got {res}")

if __name__ == "__main__":
    parser = argparse.ArgumentParser(add_help=False)
    parser.add_argument("--adapter", required=True)
    parser.add_argument("--key", required=True)
    parser.add_argument("--mapping", required=True)
    args, remaining = parser.parse_known_args()
    
    BehavioralTester.args = args
    
    # Remove our custom args from sys.argv so unittest doesn't complain
    sys.argv = [sys.argv[0]] + remaining
    unittest.main()
