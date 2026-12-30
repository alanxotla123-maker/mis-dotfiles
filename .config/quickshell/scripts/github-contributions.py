#!/usr/bin/env python3

import datetime
import json
import re
import sys
import time
import urllib.request
from pathlib import Path

CACHE_DIR = Path.home() / ".cache" / "quickshell"
CACHE_DIR.mkdir(parents=True, exist_ok=True)
CACHE_TTL = 1800

MONTH_NAMES = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

DAY_CELL_RE = re.compile(
    r'data-date="(\d{4}-\d{2}-\d{2})"[^>]*?'
    r'id="contribution-day-component-(\d+)-(\d+)"[^>]*?'
    r'data-level="(\d)"'
)
TOOLTIP_COUNT_RE = re.compile(
    r'for="contribution-day-component-(\d+)-(\d+)"[^>]*?>\s*'
    r'(No|[\d,]+) contribution'
)
FALLBACK_CELL_RE = re.compile(
    r'<td[^>]*data-date="(\d{4}-\d{2}-\d{2})"[^>]*data-level="(\d+)"[^>]*>'
)
TOTAL_RE = re.compile(r'js-contribution-activity-description[^>]*>\s*([\d,]+)')


def sun_day_index(date_obj):
    return (date_obj.weekday() + 1) % 7


def fetch_json(url, timeout=8):
    req = urllib.request.Request(url, headers={"User-Agent": "Quickshell-Widget/1.0"})
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def fetch_contributions_api(username, year):
    url = f"https://github-contributions-api.jogruber.de/v4/{username}?y={year}"
    try:
        data = fetch_json(url, timeout=8)
        total = data.get("total", {}).get(str(year))
        raw = data.get("contributions", [])
        if raw:
            return total, raw
    except Exception as exc:
        sys.stderr.write(f"[ERROR] API fetch failed: {exc}\n")
    return None, None


def fetch_contributions_scrape(username, year):
    url = f"https://github.com/users/{username}/contributions?from={year}-01-01&to={year}-12-31"
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            html = resp.read().decode("utf-8")

        counts = {
            (int(row), int(col)): 0 if amt == "No" else int(amt.replace(",", ""))
            for row, col, amt in TOOLTIP_COUNT_RE.findall(html)
        }
        raw = []
        cells = DAY_CELL_RE.findall(html)
        if cells:
            for date_str, row, col, lvl in cells:
                if date_str.startswith(str(year)):
                    raw.append({
                        "date": date_str,
                        "count": counts.get((int(row), int(col)), 0),
                        "level": int(lvl),
                    })
        else:
            for date_str, lvl in FALLBACK_CELL_RE.findall(html):
                if date_str.startswith(str(year)):
                    raw.append({
                        "date": date_str,
                        "count": int(lvl) * 2,
                        "level": int(lvl),
                    })

        if not raw:
            return None, None
        raw.sort(key=lambda item: item["date"])
        match = TOTAL_RE.search(html)
        total = int(match.group(1).replace(",", "")) if match else sum(x["count"] for x in raw)
        return total, raw
    except Exception as exc:
        sys.stderr.write(f"[ERROR] Scrape fallback failed: {exc}\n")
    return None, None


def build_calendar(year, raw_days):
    day_map = {item["date"]: item for item in (raw_days or [])}
    d0 = datetime.date(year, 1, 1)
    d_end = datetime.date(year, 12, 31)
    today = datetime.date.today()
    today_str = today.strftime("%Y-%m-%d")
    first_col_day = sun_day_index(d0)

    days_list = []
    month_sums = [0] * 12
    total_count = 0
    longest_streak = 0
    current_run = 0

    curr = d0
    while curr <= d_end:
        d_str = curr.strftime("%Y-%m-%d")
        item = day_map.get(d_str, {"count": 0, "level": 0})
        cnt = int(item.get("count", 0))
        lvl = int(item.get("level", 0))
        offset = (curr - d0).days
        is_future = curr > today

        if not is_future:
            total_count += cnt
            month_sums[curr.month - 1] += cnt
            if cnt > 0 or lvl > 0:
                current_run += 1
                if current_run > longest_streak:
                    longest_streak = current_run
            else:
                current_run = 0

        days_list.append({
            "date": d_str,
            "day": curr.day,
            "month": curr.month,
            "count": cnt,
            "level": 0 if is_future else lvl,
            "col": (offset + first_col_day) // 7,
            "row": sun_day_index(curr),
            "isToday": d_str == today_str,
            "isFuture": is_future,
            "label": curr.strftime("%a, %b %d, %Y"),
        })
        curr += datetime.timedelta(days=1)

    current_streak = 0
    for d_obj in reversed(days_list):
        if d_obj["isFuture"]:
            continue
        if d_obj["isToday"] and d_obj["count"] == 0 and d_obj["level"] == 0:
            continue
        if d_obj["count"] > 0 or d_obj["level"] > 0:
            current_streak += 1
        else:
            break

    months_list = []
    for m in range(1, 13):
        dm = datetime.date(year, m, 1)
        months_list.append({
            "name": dm.strftime("%b"),
            "col": ((dm - d0).days + first_col_day) // 7,
        })

    cur_month = today.month if today.year == year else 12
    total_cols = ((d_end - d0).days + first_col_day) // 7 + 1

    return {
        "days": days_list,
        "months": months_list,
        "totalCols": total_cols,
        "totalCount": total_count,
        "currentStreak": current_streak,
        "longestStreak": longest_streak,
        "currentMonthCount": month_sums[cur_month - 1],
        "currentMonthName": MONTH_NAMES[cur_month - 1].upper(),
    }


def load_contributions(username, year, force_refresh=False):
    cache_file = CACHE_DIR / f"github_{username}_{year}.json"
    if not force_refresh and cache_file.exists():
        try:
            if (time.time() - cache_file.stat().st_mtime) < CACHE_TTL:
                with cache_file.open("r", encoding="utf-8") as fh:
                    cached = json.load(fh)
                if cached.get("available") and cached.get("days"):
                    return cached
        except Exception:
            pass

    total, raw_days = fetch_contributions_api(username, year)
    if not raw_days:
        total, raw_days = fetch_contributions_scrape(username, year)

    if not raw_days:
        if cache_file.exists():
            try:
                with cache_file.open("r", encoding="utf-8") as fh:
                    return json.load(fh)
            except Exception:
                pass
        return {"available": False, "username": username, "year": year}

    cal = build_calendar(year, raw_days)
    payload = {
        "available": True,
        "year": year,
        "username": username,
        "total": total if (total is not None and total > 0) else cal["totalCount"],
        "currentStreak": cal["currentStreak"],
        "longestStreak": cal["longestStreak"],
        "currentMonthCount": cal["currentMonthCount"],
        "currentMonthName": cal["currentMonthName"],
        "totalCols": cal["totalCols"],
        "months": cal["months"],
        "days": cal["days"],
        "updatedAt": datetime.datetime.now().strftime("%H:%M"),
    }

    try:
        with cache_file.open("w", encoding="utf-8") as fh:
            json.dump(payload, fh)
    except Exception as exc:
        sys.stderr.write(f"[ERROR] Cache write failed: {exc}\n")

    return payload


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "get"
    username = sys.argv[2].strip().lstrip("@") if len(sys.argv) > 2 else ""
    if not username:
        print(json.dumps({"available": False, "reason": "user"}))
        return

    year = int(sys.argv[3]) if len(sys.argv) > 3 and sys.argv[3].isdigit() else datetime.date.today().year
    result = load_contributions(username, year, force_refresh=(cmd == "fetch"))
    print(json.dumps(result))


if __name__ == "__main__":
    main()
