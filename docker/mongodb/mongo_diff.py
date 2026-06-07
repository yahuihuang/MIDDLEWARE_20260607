import json
import os
import csv
from datetime import datetime

BEFORE_DIR = r"D:\MyWork\docker\mongodb\backup\before"
AFTER_DIR  = r"D:\MyWork\docker\mongodb\backup\after"
REPORT_DIR = r"D:\MyWork\docker\mongodb\backup\diff_report"

COLLECTION_KEYS = {
    "users": "userId",
    "accounts": "account",
    "stocks": "stockNo",
    "orders": "orderNo",
    "trades": "tradeNo",
}

IGNORE_FIELDS = ["_id", "createTime", "updateTime"]

os.makedirs(REPORT_DIR, exist_ok=True)

def load_json(path):
    if not os.path.exists(path):
        return []
    with open(path, "r", encoding="utf-8") as f:
        return json.load(f)

def normalize_doc(doc):
    doc = dict(doc)
    for field in IGNORE_FIELDS:
        doc.pop(field, None)
    return doc

def to_map(data, key):
    result = {}
    for doc in data:
        doc = normalize_doc(doc)
        if key in doc:
            result[str(doc[key])] = doc
    return result

def compare_collection(collection, key):
    before_file = os.path.join(BEFORE_DIR, f"{collection}.json")
    after_file = os.path.join(AFTER_DIR, f"{collection}.json")

    before_data = load_json(before_file)
    after_data = load_json(after_file)

    before_map = to_map(before_data, key)
    after_map = to_map(after_data, key)

    all_keys = sorted(set(before_map.keys()) | set(after_map.keys()))
    rows = []

    for k in all_keys:
        before_doc = before_map.get(k)
        after_doc = after_map.get(k)

        if before_doc is None:
            rows.append({
                "collection": collection,
                "key": k,
                "diff_type": "新增",
                "field": "",
                "before": "",
                "after": json.dumps(after_doc, ensure_ascii=False)
            })

        elif after_doc is None:
            rows.append({
                "collection": collection,
                "key": k,
                "diff_type": "刪除",
                "field": "",
                "before": json.dumps(before_doc, ensure_ascii=False),
                "after": ""
            })

        else:
            fields = sorted(set(before_doc.keys()) | set(after_doc.keys()))
            for field in fields:
                before_value = before_doc.get(field)
                after_value = after_doc.get(field)

                if before_value != after_value:
                    rows.append({
                        "collection": collection,
                        "key": k,
                        "diff_type": "修改",
                        "field": field,
                        "before": json.dumps(before_value, ensure_ascii=False),
                        "after": json.dumps(after_value, ensure_ascii=False)
                    })

    return rows

def main():
    all_rows = []

    for collection, key in COLLECTION_KEYS.items():
        all_rows.extend(compare_collection(collection, key))

    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    report_file = os.path.join(REPORT_DIR, f"mongo_diff_report_{timestamp}.csv")

    with open(report_file, "w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(
            f,
            fieldnames=["collection", "key", "diff_type", "field", "before", "after"]
        )
        writer.writeheader()
        writer.writerows(all_rows)

    print(f"Diff report generated: {report_file}")
    print(f"Total diff count: {len(all_rows)}")

if __name__ == "__main__":
    main()