"""Exercise the real export, import and restart flow on a throwaway profile."""

import argparse
from contextlib import closing
import json
import os
from pathlib import Path
import sqlite3
import subprocess
import tempfile
import time
import uuid
import sys

sys.dont_write_bytecode = True
from schema_upgrade import populate, upgrade


def run(app, profile, mode, path, expect_failure=False, entries=0):
    probe = Path(__file__).with_name("app") / "BackupRoundTrip.qml"
    start = {"probe": probe.resolve().as_uri(), "backupMode": mode,
             "backupUrl": path.as_uri(), "expectFailure": expect_failure, "expectedEntries": entries}
    env = {**os.environ, "SCANCORE_TEST_PROFILE": profile, "SCANCORE_START": json.dumps(start),
           "QT_QPA_PLATFORM": "offscreen", "QT_QUICK_BACKEND": "software"}
    log = path.parent / "probe.log"
    env["SCANCORE_LOG_FILE"] = str(log)
    process = subprocess.run([app], env=env, timeout=120)
    if process.returncode:
        raise RuntimeError(log.read_text(encoding="utf-8", errors="replace")[-2000:])


def contents(path):
    with closing(sqlite3.connect(path)) as db:
        assert db.execute("PRAGMA quick_check").fetchone() == ("ok",)
        return db.execute("""
            SELECT s.id, s.title, s.source, s.source_url, l.category, p.percent, p.unit_key
            FROM series s JOIN library l ON l.series_id=s.id
            JOIN progress p ON p.series_id=s.id ORDER BY s.id
        """).fetchall()


def check(app, folder, size, version):
    profile = str(uuid.uuid4())
    original = folder / f"fixture-{size}.db"
    invalid = folder / f"invalid-{size}.db"
    result = folder / f"export-{size}.db"
    with closing(sqlite3.connect(original)) as db, db:
        upgrade(db, version)
        populate(db, size)
        db.execute("UPDATE downloads SET status='done'")
    with closing(sqlite3.connect(invalid)) as db, db:
        db.execute("CREATE TABLE unrelated(id INTEGER)")
    expected = contents(original)
    assert len(expected) == size
    run(app, profile, "import", invalid, expect_failure=True)
    run(app, profile, "preview", original, entries=size)
    started = time.monotonic()
    # Full restore upgrades legacy snapshots before merge is tested.
    run(app, profile, "import", original)
    run(app, profile, "export", result)
    assert contents(result) == expected
    run(app, profile, "import", result)
    run(app, profile, "export", result)
    assert contents(result) == expected
    if size == 1000:
        stale = folder / "stale.db"
        stale.write_bytes(result.read_bytes())
        with closing(sqlite3.connect(result)) as db, db:
            db.execute("DELETE FROM library WHERE series_id='0'")
            db.execute("INSERT INTO library_removed VALUES ('0', 200)")
            db.execute("UPDATE progress SET percent=.7, updated_at=200 WHERE series_id='1'")
            db.execute("INSERT INTO series_settings VALUES ('1', ?, 200)", ('{"pageMarks":[{"note":"Latest"}]}',))
            # Seed secrets to verify default export scrubs them cleanly.
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('ytm.account', ?)", (json.dumps({"v": {"cookie": "secret"}}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('sync.password', ?)", (json.dumps({"v": "dav-secret"}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('lock.pin', ?)", (json.dumps({"v": {"hash": "abc", "salt": "def"}}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('tracker.anilist', ?)", (json.dumps({"v": {"token": "ani-secret"}}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('tracker.mal', ?)", (json.dumps({"v": {"access": "mal-secret"}}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('tracker.comick', ?)", (json.dumps({"v": {"token": "cmk-secret"}}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('tracker.shikimori', ?)", (json.dumps({"v": {"access": "shk-secret"}}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('tracker.links', ?)", (json.dumps({"v": {"1": {"anilist": {"id": 42}}}}),))
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('account.token', ?)", (json.dumps({"v": "acct-secret"}),))
            servers = json.dumps([{"id": "s1", "kind": "jellyfin", "label": "Home", "url": "https://nas.example",
                                   "username": "u", "password": "pw-secret", "apiKey": "key-secret", "events": True}])
            db.execute("INSERT OR REPLACE INTO prefs VALUES ('servers', ?)", (json.dumps({"v": servers}),))
        with closing(sqlite3.connect(stale)) as db, db:
            db.execute("UPDATE progress SET percent=.9, updated_at=300 WHERE series_id='2'")
            db.execute("INSERT INTO series_settings VALUES ('1', ?, 100)", ('{"pageMarks":[{"note":"Old"}]}',))
            db.execute("INSERT INTO prefs VALUES ('test.device', ?)", ('{"v":"foreign"}',))
        run(app, profile, "import", result)
        run(app, profile, "merge", stale)
        run(app, profile, "merge", stale)
        run(app, profile, "export", result)
        with closing(sqlite3.connect(result)) as db:
            assert not db.execute("SELECT 1 FROM library WHERE series_id='0'").fetchone()
            assert not db.execute("SELECT 1 FROM prefs WHERE key='test.device'").fetchone()
            for secret_key in ("ytm.account", "sync.password", "lock.pin", "tracker.anilist",
                               "tracker.mal", "tracker.comick", "tracker.shikimori", "account.token"):
                assert not db.execute("SELECT 1 FROM prefs WHERE key=?", (secret_key,)).fetchone(), f"leaked {secret_key}"
            links_row = db.execute("SELECT value FROM prefs WHERE key='tracker.links'").fetchone()
            assert links_row and json.loads(links_row[0])["v"]["1"]["anilist"]["id"] == 42
            servers_row = db.execute("SELECT value FROM prefs WHERE key='servers'").fetchone()
            assert servers_row
            parsed_servers = json.loads(json.loads(servers_row[0])["v"])
            assert len(parsed_servers) == 1 and parsed_servers[0]["id"] == "s1"
            assert parsed_servers[0]["password"] == "" and parsed_servers[0]["apiKey"] == ""
            assert db.execute("SELECT percent FROM progress WHERE series_id='1'").fetchone() == (.7,)
            assert db.execute("SELECT percent FROM progress WHERE series_id='2'").fetchone() == (.9,)
            assert "Latest" in db.execute("SELECT value FROM series_settings WHERE series_id='1'").fetchone()[0]
    print(f"{size:,} entries, two restores and exports in {time.monotonic() - started:.2f}s", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as work:
        for size, version in ((1000, 1), (10000, 8), (50000, 13)):
            check(args.app.resolve(), Path(work), size, version)
