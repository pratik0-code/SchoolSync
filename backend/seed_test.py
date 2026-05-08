import urllib.request
import json

# 1. Login as superadmin to get token (to act as admin/superadmin for seeding)
data = json.dumps({"username": "superadmin", "password": "superadmin123"}).encode('utf-8')
req = urllib.request.Request("http://127.0.0.1:8000/auth/login", data=data, headers={'Content-Type': 'application/json'})

try:
    with urllib.request.urlopen(req) as response:
        res = json.loads(response.read().decode('utf-8'))
        token = res["access_token"]
        headers = {'Content-Type': 'application/json', 'Authorization': f'Bearer {token}'}

        # 2. Add a Teacher (assigned to Class 10)
        teacher_data = json.dumps({
            "username": "test_teacher",
            "name": "Mr. Smith",
            "subject": "Math",
            "assigned_classes": "Class 10",
            "email": "smith@test.com",
            "phone": "1234567890",
            "password": "password123"
        }).encode('utf-8')
        req_t = urllib.request.Request("http://127.0.0.1:8000/teachers/", data=teacher_data, headers=headers)
        try:
            urllib.request.urlopen(req_t)
            print("Test teacher created: username 'test_teacher', password 'password123'")
        except urllib.error.HTTPError as e:
            print("Teacher might already exist:", e.read().decode())

        # 3. Add a Student (in Class 10)
        student_data = json.dumps({
            "username": "test_student",
            "name": "Alex Johnson",
            "class_name": "Class 10",
            "roll_no": "1",
            "email": "alex@test.com",
            "phone": "0987654321",
            "password": "password123"
        }).encode('utf-8')
        req_s = urllib.request.Request("http://127.0.0.1:8000/students/", data=student_data, headers=headers)
        try:
            urllib.request.urlopen(req_s)
            print("Test student created: username 'test_student', password 'password123'")
        except urllib.error.HTTPError as e:
            print("Student might already exist:", e.read().decode())

except Exception as e:
    print(f"Error: {e}")
