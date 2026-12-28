#!/usr/bin/env python3
"""How the app is being used, without opening the dashboard.

  tools/usage.py              today
  tools/usage.py yesterday
  tools/usage.py 7            the last 7 days, today included
  tools/usage.py --log        today, with every event listed
  tools/usage.py --setup      once: make the key and copy the SQL to run

The key reads this one report and nothing else. It lives in the macOS
Keychain, never in a file, and is never printed.
"""
import collections
import datetime
import hashlib
import json
import pathlib
import secrets
import subprocess
import sys
import urllib.error
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
SERVICE = "rok-analytics-report"
MIGRATION = ROOT / "supabase/migrations/20261219120000_analytics_report_key.sql"
RESULTS = {"win": "kazandı", "loss": "kaybetti", "draw": "berabere",
           "resigned": "terk etti"}
REASONS = {"stalemate": "pat", "material": "yetersiz taş",
           "repetition": "konum tekrarı", "fifty_moves": "50 hamle"}


def stored_key():
    found = subprocess.run(
        ["security", "find-generic-password", "-s", SERVICE, "-w"],
        capture_output=True, text=True)
    return found.stdout.strip() if found.returncode == 0 else None


def setup():
    key = stored_key()
    if key is None:
        key = secrets.token_hex(32)
        # Through stdin: an argument would show up in the process list.
        subprocess.run(
            ["security", "-i"], check=True, text=True, capture_output=True,
            input=f'add-generic-password -a rok -s {SERVICE} -w {key}\n')
        if stored_key() != key:
            sys.exit("Anahtar, Anahtar Zinciri'ne kaydedilemedi.")
    digest = hashlib.sha256(key.encode()).hexdigest()
    sql = (f"begin;\n\n{MIGRATION.read_text()}\n"
           f"insert into public.analytics_report_keys(key_hash) values ('{digest}');\n\n"
           "commit;\n")
    subprocess.run(["pbcopy"], input=sql, text=True, check=True)
    print("SQL panoya kopyalandı. Supabase > SQL Editor'a yapıştırıp Run'a bas.\n"
          "Sonra dene: tools/usage.py")


def fetch(start, end):
    key = stored_key()
    if key is None:
        sys.exit("Henüz kurulmamış. Önce: tools/usage.py --setup")
    env = json.loads((ROOT / "supabase.env.json").read_text())
    request = urllib.request.Request(
        env["SUPABASE_URL"].rstrip("/") + "/rest/v1/rpc/analytics_report",
        data=json.dumps({"p_key": key, "p_from": start.isoformat(),
                         "p_to": end.isoformat()}).encode(),
        headers={"apikey": env["SUPABASE_PUBLISHABLE_KEY"],
                 "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        body = error.read().decode(errors="replace")
        if "PGRST202" in body:
            sys.exit("Veritabanında rapor fonksiyonu yok. tools/usage.py --setup "
                     "çalıştır, panodaki SQL'i Supabase'de Run et.")
        if "report key required" in body:
            sys.exit("Veritabanı bu Mac'in anahtarını tanımıyor.")
        sys.exit(f"Supabase {error.code}: {body[:300]}")
    except urllib.error.URLError as error:
        sys.exit(f"Supabase'e ulaşılamadı: {error.reason}")


def local(stamp):
    # Postgres trims trailing zeros off the fraction, which the Python that
    # ships with macOS refuses to parse; whole seconds are enough here.
    moment = datetime.datetime.strptime(stamp[:19] + stamp[-6:], "%Y-%m-%dT%H:%M:%S%z")
    return moment.astimezone()


def result_of(data):
    """Draws carry a reason from 1.3 on; a stalemate also says who gave it."""
    text = RESULTS.get(data.get("result"), str(data.get("result")))
    if data.get("reason"):
        text += f" ({REASONS.get(data['reason'], data['reason'])}"
        text += {"player": ", oyuncu yaptı", "computer": ", bilgisayar yaptı"}.get(
            data.get("by"), "") + ")"
    return text


def describe(event):
    data = event["metadata"] or {}
    level = data.get("level") or data.get("elo")
    parts = [event["event"]]
    if level is not None:
        parts.append(str(level))
    if "result" in data:
        # The app counts both sides' moves.
        parts.append(f"{result_of(data)}, "
                     f"{(data.get('moves', 0) + 1) // 2} hamle")
    if data.get("mode") not in (None, "offline"):
        parts.append(data["mode"])
    return " · ".join(parts)


def report(data, title, log=False):
    events = data["events"]
    count = collections.Counter(e["event"] for e in events)
    print(f"{title}\n")
    print(f"Başlayan oyun {count['game_started']}, biten {count['game_finished']}, "
          f"açılış {count['app_opened']}, asistan {count['assistant_used']}, "
          f"analiz {count['analysis_used']}")
    if count["ad_shown"]:
        rewarded = sum((e["metadata"] or {}).get("kind") == "rewarded"
                       for e in events if e["event"] == "ad_shown")
        print(f"Reklam {count['ad_shown']} (maç arası {count['ad_shown'] - rewarded}, "
              f"ödüllü {rewarded}, kazanılan hak {count['ad_reward']})")
    print(f"Yeni kayıt: {', '.join(data['new_users']) or 'yok'} "
          f"(toplam {data['total_users']} hesap)")
    if data["event_count"] > len(events):
        print(f"Not: {data['event_count']} olayın son {len(events)} tanesi sayıldı.")

    people = collections.defaultdict(list)
    for event in events:
        people[event["who"]].append(event)
    before = set(data["installs_before"])
    print("\nKim ne yaptı:" if people else "\nHiç olay yok.")
    for who, theirs in sorted(people.items(), key=lambda p: p[1][-1]["at"], reverse=True):
        started = collections.Counter(
            str((e["metadata"] or {}).get("level") or (e["metadata"] or {}).get("elo"))
            for e in theirs if e["event"] == "game_started")
        results = collections.Counter(
            result_of(e["metadata"] or {})
            for e in theirs if e["event"] == "game_finished")
        if theirs[0]["member"]:
            kind = "üye"
        elif who == "guest":
            kind = "kimliksiz misafirler, 1.2 öncesi; kaç kişi olduğu bilinmez"
        else:
            kind = "eski kurulum" if who in before else "YENİ kurulum"
        versions = ", ".join(sorted({e["version"] or "?" for e in theirs}))
        print(f"- {who} ({kind}; {versions}) "
              f"{local(theirs[0]['at']):%d.%m %H:%M} - {local(theirs[-1]['at']):%d.%m %H:%M}")
        if started:
            print("    oyun: " + ", ".join(f"{k} x{n}" for k, n in started.most_common()))
        if results:
            print("    sonuç: " + ", ".join(
                f"{n} {k}" for k, n in results.most_common()))
        other = collections.Counter(
            e["event"] for e in theirs if e["event"] not in ("game_started", "game_finished"))
        if other:
            print("    diğer: " + ", ".join(f"{k} x{n}" for k, n in other.most_common()))
    if log:
        print("\nOlaylar:")
        for event in events:
            print(f"{local(event['at']):%d.%m %H:%M}  {event['who']}  {describe(event)}")


def main():
    args = sys.argv[1:]
    log = "--log" in args
    args = [a for a in args if a != "--log"]
    if args == ["--setup"]:
        return setup()
    when = args[0] if args else "today"
    if len(args) > 1 or not (when in ("today", "yesterday")
                             or when.isdigit() and int(when) > 0):
        sys.exit(__doc__)

    day = datetime.timedelta(days=1)
    midnight = datetime.datetime.now().replace(hour=0, minute=0, second=0, microsecond=0)
    start, end, title = midnight, midnight + day, "Bugün"
    if when == "yesterday":
        start, end, title = midnight - day, midnight, "Dün"
    elif when.isdigit():
        start, title = midnight - (int(when) - 1) * day, f"Son {when} gün"
    start, end = start.astimezone(), end.astimezone()
    last = min(end - datetime.timedelta(seconds=1), datetime.datetime.now().astimezone())
    report(fetch(start, end), f"{title} ({start:%d.%m %H:%M} - {last:%d.%m %H:%M})", log)


if __name__ == "__main__":
    main()
