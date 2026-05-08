from passlib.context import CryptContext
from database import Base, engine, SessionLocal
from models import SuperAdmin

Base.metadata.create_all(bind=engine)

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def create_super_admin():
    db = SessionLocal()
    
    # Check if super admin already exists
    existing_super_admin = db.query(SuperAdmin).filter(SuperAdmin.username == "superadmin").first()
    if existing_super_admin:
        print("Super Admin already exists!")
        db.close()
        return

    hashed_password = pwd_context.hash("superadmin123")

    super_admin = SuperAdmin(
        username="superadmin",
        name="Super Admin",
        password=hashed_password,
        role="super_admin"
    )

    db.add(super_admin)
    db.commit()
    db.close()
    print("Super Admin created successfully!")

if __name__ == "__main__":
    create_super_admin()
