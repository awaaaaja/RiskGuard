import os, urllib.request, json

PAT = os.environ.get("SUPABASE_ACCESS_TOKEN", "")

# Check what projects the token can access
url = "https://api.supabase.com/v1/projects"
req = urllib.request.Request(url, headers={"Authorization": f"Bearer {PAT}"})
try:
    resp = urllib.request.urlopen(req, timeout=15)
    projects = json.loads(resp.read())
    for p in projects:
        print(f"{p['id']} - {p['name']} - org: {p['organization_id']}")
except urllib.error.HTTPError as e:
    print(f"HTTP {e.code}: {e.read().decode()}")
except Exception as e:
    print(f"Error: {e}")
