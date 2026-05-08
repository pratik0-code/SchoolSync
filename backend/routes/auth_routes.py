from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from database import get_db
from models import SuperAdmin, Admin, Teacher, Student
from schemas import LoginSchema
from auth import verify_password, create_access_token

router = APIRouter()

@router.post("/login")
def login(data: LoginSchema, db: Session = Depends(get_db)):
    # 0. Check super_admins
    user = db.query(SuperAdmin).filter(SuperAdmin.username == data.username).first()
    if user:
        if not verify_password(data.password, user.password):
            raise HTTPException(status_code=401, detail="Incorrect password")
        token = create_access_token({"sub": user.username, "role": user.role})
        return {"access_token": token, "token_type": "bearer", "role": user.role, "name": user.name, "id": user.id}

    # 1. Check admins
    user = db.query(Admin).filter(Admin.username == data.username).first()
    if user:
        if not verify_password(data.password, user.password):
            raise HTTPException(status_code=401, detail="Incorrect password")
        token = create_access_token({"sub": user.username, "role": user.role})
        return {"access_token": token, "token_type": "bearer", "role": user.role, "name": user.name, "id": user.id,
                "school_name": user.school_name, "address": user.address, "principal_name": user.principal_name}

    # 2. Check teachers
    user = db.query(Teacher).filter(Teacher.username == data.username).first()
    if user:
        if not verify_password(data.password, user.password):
            raise HTTPException(status_code=401, detail="Incorrect password")
        token = create_access_token({"sub": user.username, "role": user.role})
        # Get school info from admin
        admin = db.query(Admin).filter(Admin.id == user.admin_id).first() if user.admin_id else None
        return {"access_token": token, "token_type": "bearer", "role": user.role, "name": user.name,
                "subject": user.subject, "id": user.id,
                "school_name": admin.school_name if admin else "",
                "address": admin.address if admin else "",
                "principal_name": admin.principal_name if admin else ""}

    # 3. Check students
    user = db.query(Student).filter(Student.username == data.username).first()
    if user:
        if not verify_password(data.password, user.password):
            raise HTTPException(status_code=401, detail="Incorrect password")
        token = create_access_token({"sub": user.username, "role": user.role})
        # Get school info from admin
        admin = db.query(Admin).filter(Admin.id == user.admin_id).first() if user.admin_id else None
        return {"access_token": token, "token_type": "bearer", "role": user.role, "name": user.name,
                "class_name": user.class_name, "id": user.id,
                "school_name": admin.school_name if admin else "",
                "address": admin.address if admin else "",
                "principal_name": admin.principal_name if admin else ""}

    raise HTTPException(status_code=404, detail="User not found")