"""
seed_data.py  –  Run once to populate the database with test users.
Usage: python seed_data.py
Default credentials:
  admin   / admin123
  teacher1 / teacher123
  teacher2 / teacher123
  student1 / student123
  student2 / student123
  student3 / student123
"""
from passlib.context import CryptContext
from database import Base, engine, SessionLocal
from models import Admin, Teacher, Student

Base.metadata.create_all(bind=engine)
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def hash_pw(pw: str) -> str:
    return pwd_context.hash(pw)

def seed():
    db = SessionLocal()

    # ── Admin ──────────────────────────────────────
    if not db.query(Admin).filter(Admin.username == "admin").first():
        db.add(Admin(
            username="admin",
            name="Hari Bahadur",
            school_name="SchoolSync Academy",
            password=hash_pw("admin123"),
            role="admin",
        ))
        print("✓ Admin created  (admin / admin123)")
    else:
        print("  Admin already exists – skipped")

    # ── Teachers ───────────────────────────────────
    teachers = [
        dict(username="teacher1", name="Sita KC",      subject="Mathematics", email="sita@school.np",  phone="9801000001"),
        dict(username="teacher2", name="Ram Prasad",   subject="Science",     email="ram@school.np",   phone="9801000002"),
    ]
    for t in teachers:
        if not db.query(Teacher).filter(Teacher.username == t["username"]).first():
            db.add(Teacher(**t, password=hash_pw("teacher123"), role="teacher"))
            print(f"✓ Teacher created  ({t['username']} / teacher123)")
        else:
            print(f"  Teacher {t['username']} already exists – skipped")

    # ── Students ───────────────────────────────────
    students = [
        dict(username="student1", name="Aarav Sharma", class_name="Class 8", roll_no="01", email="aarav@school.np",  phone="9800000001"),
        dict(username="student2", name="Priya Rai",    class_name="Class 10", roll_no="05", email="priya@school.np", phone="9800000002"),
        dict(username="student3", name="Bikash Thapa", class_name="Class 6",  roll_no="12", email="bikash@school.np",phone="9800000003"),
    ]
    for s in students:
        if not db.query(Student).filter(Student.username == s["username"]).first():
            db.add(Student(**s, password=hash_pw("student123"), role="student"))
            print(f"✓ Student created  ({s['username']} / student123)")
        else:
            print(f"  Student {s['username']} already exists – skipped")

    db.commit()
    db.close()
    print("\nDone! Start the backend with:  uvicorn main:app --reload")

if __name__ == "__main__":
    seed()
