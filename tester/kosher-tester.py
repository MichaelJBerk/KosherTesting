import json
import subprocess
import argparse
import sys
import csv
from datetime import datetime, timedelta
from concurrent.futures import ThreadPoolExecutor

def parse_iso(iso_str):
    try:
        return datetime.fromisoformat(iso_str.replace('Z', '+00:00'))
    except Exception:
        return None

def dump_single_day(scenario_id, loc, date, mapping_list, args):
    method_list = [item[args.key_a] for item in mapping_list]
    zman_ids = [item.get('id', item[args.key_a]) for item in mapping_list]
    
    val_raw = run_adapter_method(args.adapter_a, loc['latitude'], loc['longitude'], loc['elevation'], loc['timezone'], date, ",".join(method_list))
    
    rows = []
    if val_raw.startswith("ERROR"):
        print(f"  ⚠️  Warning: {scenario_id} on {date} {val_raw}")
        return rows
        
    val_list = val_raw.split('\n')
    
    if len(val_list) != len(mapping_list):
        return rows

    for i in range(len(mapping_list)):
        val = val_list[i].strip()
        zman_id = zman_ids[i]
        rows.append({
            "Scenario": scenario_id,
            "Date": date,
            "Zman": zman_id,
            "Value": val
        })
                    
    return rows

def run_adapter_method(adapter_path, lat, lon, elev, tz, date, method):
    try:
        cmd = [
            adapter_path,
            str(lat),
            str(lon),
            str(elev),
            str(tz),
            str(date),
            str(method)
        ]
        result = subprocess.run(cmd, capture_output=True, text=True, check=True)
        return result.stdout.strip()
    except subprocess.CalledProcessError as e:
        if e.returncode == 139:
            return "ERROR_SEGFAULT"
        return "ERROR_CRASH"
    except Exception:
        return "ERROR_UNKNOWN"

def test_single_day(scenario_id, loc, date, mapping_list, args):
    method_a_list = [item[args.key_a] for item in mapping_list]
    method_b_list = [item[args.key_b] for item in mapping_list]
    zman_ids = [item.get('id', item[args.key_a]) for item in mapping_list]
    
    val_a_raw = run_adapter_method(args.adapter_a, loc['latitude'], loc['longitude'], loc['elevation'], loc['timezone'], date, ",".join(method_a_list))
    val_b_raw = run_adapter_method(args.adapter_b, loc['latitude'], loc['longitude'], loc['elevation'], loc['timezone'], date, ",".join(method_b_list))
    
    day_discrepancies = []
    
    if val_a_raw.startswith("ERROR") or val_b_raw.startswith("ERROR"):
        msg_a = "CRASHED (Segmentation Fault)" if val_a_raw == "ERROR_SEGFAULT" else val_a_raw
        msg_b = "CRASHED (Segmentation Fault)" if val_b_raw == "ERROR_SEGFAULT" else val_b_raw
        err = f"[{scenario_id}] {date} execution failed (A: {msg_a}, B: {msg_b})"
        day_discrepancies.append(err)
        return day_discrepancies
        
    val_a_list = val_a_raw.split('\n')
    val_b_list = val_b_raw.split('\n')
    
    if len(val_a_list) != len(mapping_list) or len(val_b_list) != len(mapping_list):
        err = f"[{scenario_id}] {date} unexpected output length (A: {len(val_a_list)}, B: {len(val_b_list)}, Expected: {len(mapping_list)})"
        day_discrepancies.append(err)
        return day_discrepancies

    for i in range(len(mapping_list)):
        val_a = val_a_list[i].strip()
        val_b = val_b_list[i].strip()
        zman_id = zman_ids[i]
        
        if val_a == "null" or val_b == "null":
            if val_a != val_b:
                err = f"[{scenario_id}] {date} '{zman_id}' null mismatch: {val_a} vs {val_b}"
                day_discrepancies.append(err)
            continue
            
        dt_a = parse_iso(val_a)
        dt_b = parse_iso(val_b)
        
        if dt_a and dt_b:
            diff = abs((dt_a - dt_b).total_seconds())
            if diff > args.tolerance:
                err = f"[{scenario_id}] {date} '{zman_id}' differs by {diff:.3f}s: {val_a} vs {val_b}"
                day_discrepancies.append(err)
        else:
            try:
                num_a = float(val_a)
                num_b = float(val_b)
                if abs(num_a - num_b) > 1.0001:
                    err = f"[{scenario_id}] {date} '{zman_id}' value mismatch: {val_a} vs {val_b}"
                    day_discrepancies.append(err)
            except ValueError:
                if val_a != val_b:
                    err = f"[{scenario_id}] {date} '{zman_id}' text mismatch: {val_a} vs {val_b}"
                    day_discrepancies.append(err)
                    
    return day_discrepancies

def main():
    parser = argparse.ArgumentParser(description="KosherZmanim Professional Cross-Tester")
    parser.add_argument("--scenarios", required=True)
    parser.add_argument("--adapter-a", required=True)
    parser.add_argument("--key-a", required=True, help="Key in mapping.json for Adapter A")
    parser.add_argument("--adapter-b", help="Key in mapping.json for Adapter B")
    parser.add_argument("--key-b", help="Key in mapping.json for Adapter B")
    parser.add_argument("--mapping", required=True)
    parser.add_argument("--tolerance", type=float, default=1.0)
    parser.add_argument("--workers", type=int, default=8, help="Number of parallel day workers")
    parser.add_argument("--dump-only", action="store_true", help="Only run Adapter A and dump results to CSV")
    parser.add_argument("--output", help="Output CSV file for dump-only mode")
    
    args = parser.parse_args()

    if args.dump_only:
        if not args.output:
            print("Error: --output is required when using --dump-only")
            sys.exit(1)
    else:
        if not args.adapter_b or not args.key_b:
            print("Error: --adapter-b and --key-b are required unless using --dump-only")
            sys.exit(1)
    
    with open(args.scenarios, 'r') as f:
        scenarios = json.load(f)['scenarios']
        
    with open(args.mapping, 'r') as f:
        mapping_list = json.load(f)
        
    # Filter mapping list to only include methods supported by the requested adapters
    if args.dump_only:
        mapping_list = [item for item in mapping_list if args.key_a in item]
    else:
        mapping_list = [item for item in mapping_list if args.key_a in item and args.key_b in item]
            
    all_discrepancies = []
    all_rows = []
    
    for scenario in scenarios:
        sid = scenario['id']
        loc = scenario['location']
        
        # Determine date range
        start_str = scenario.get('start_date') or scenario.get('date')
        end_str = scenario.get('end_date')
        
        dates = []
        if start_str:
            start_date = datetime.strptime(start_str, "%Y-%m-%d")
            if end_str:
                end_date = datetime.strptime(end_str, "%Y-%m-%d")
                curr = start_date
                while curr <= end_date:
                    dates.append(curr.strftime("%Y-%m-%d"))
                    curr += timedelta(days=1)
            else:
                dates.append(start_str)
        
        print(f"\n--- Scenario: {sid} ({len(dates)} days) ---")
        
        with ThreadPoolExecutor(max_workers=args.workers) as executor:
            if args.dump_only:
                futures = [executor.submit(dump_single_day, sid, loc, d, mapping_list, args) for d in dates]
            else:
                futures = [executor.submit(test_single_day, sid, loc, d, mapping_list, args) for d in dates]

            for i, future in enumerate(futures):
                result = future.result()
                if args.dump_only:
                    all_rows.extend(result)
                elif result:
                    for err in result:
                        print(f"  ❌ {err}")
                    all_discrepancies.extend(result)
                
                # Simple progress indicator for long runs
                if len(dates) > 1 and (i + 1) % 10 == 0:
                    print(f"  Progress: {i+1}/{len(dates)} days completed...")

    if args.dump_only:
        with open(args.output, 'w', newline='') as f:
            writer = csv.DictWriter(f, fieldnames=["Scenario", "Date", "Zman", "Value"])
            writer.writeheader()
            writer.writerows(all_rows)
        print(f"\n✅ Results dumped to {args.output}")
        return

    print("\n================================================")
    if not all_discrepancies:
        print("✅ ALL TESTS PASSED SUCCESSFULLY!")
    else:
        print(f"❌ COMPLETED WITH {len(all_discrepancies)} DISCREPANCIES.")
        sys.exit(1)

if __name__ == "__main__":
    main()
