import urllib.request
import json

data = json.dumps({"username": "superadmin", "password": "superadmin123"}).encode('utf-8')
req = urllib.request.Request("http://127.0.0.1:8000/auth/login", data=data, headers={'Content-Type': 'application/json'})

try:
    with urllib.request.urlopen(req) as response:
        print(response.read().decode('utf-8'))
except urllib.error.HTTPError as e:
    print(f"HTTPError: {e.code} - {e.read().decode('utf-8')}")
except Exception as e:
    print(f"Error: {e}")
