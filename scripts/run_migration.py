import json
import urllib.request
import sys
import os

PAT = os.environ.get("SUPABASE_ACCESS_TOKEN", "")
PROJECT_REF = "vlvqfgxasdzfvgmwievb"
URL = f"https://api.supabase.com/v1/projects/{PROJECT_REF}/database/query"

with open("supabase/migrations/00001_schema.sql", "r") as f:
    sql = f.read()

statements = [s.strip() for s in sql.split(";") if s.strip() and not s.strip().startswith("--")]

for i, stmt in enumerate(statements):
    payload = json.dumps({"query": stmt}).encode()
    req = urllib.request.Request(
        URL,
        data=payload,
        headers={
            "Authorization": f"Bearer {PAT}",
            "Content-Type": "application/json",
        },
        method="POST",
    )
    try:
        resp = urllib.request.urlopen(req, timeout=30)
        print(f"[{i+1}/{len(statements)}] OK ({resp.status})")
    except urllib.error.HTTPError as e:
        body = e.read().decode()
        if "already exists" in body.lower() or "duplicate" in body.lower():
            print(f"[{i+1}/{len(statements)}] SKIP (already exists): {e.code}")
        else:
            print(f"[{i+1}/{len(statements)}] ERROR {e.code}: {body[:200]}")
            sys.exit(1)
    except Exception as e:
        print(f"[{i+1}/{len(statements)}] ERROR: {e}")
        sys.exit(1)

print("\nMigration completed successfully!")
