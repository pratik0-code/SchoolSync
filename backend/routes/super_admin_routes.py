from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from database import get_db
from models import Admin
from schemas import AdminCreate, AdminOut, AdminUpdate
from passlib.context import CryptContext

router = APIRouter()
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

@router.post("/admins", response_model=AdminOut, status_code=201)
def create_admin(admin: AdminCreate, db: Session = Depends(get_db)):
    db_admin = db.query(Admin).filter(Admin.username == admin.username).first()
    if db_admin:
        raise HTTPException(status_code=400, detail="Username already registered")
    
    hashed_password = pwd_context.hash(admin.password)
    new_admin = Admin(
        username=admin.username,
        name=admin.name,
        school_name=admin.school_name,
        address=admin.address or "",
        principal_name=admin.principal_name or "",
        password=hashed_password,
        role="admin"
    )
    db.add(new_admin)
    db.commit()
    db.refresh(new_admin)
    return new_admin

@router.get("/admins", response_model=List[AdminOut])
def read_admins(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    admins = db.query(Admin).offset(skip).limit(limit).all()
    return admins

@router.delete("/admins/{admin_id}")
def delete_admin(admin_id: int, db: Session = Depends(get_db)):
    db_admin = db.query(Admin).filter(Admin.id == admin_id).first()
    if not db_admin:
        raise HTTPException(status_code=404, detail="Admin not found")
    
    from models import Teacher, Student, TeacherAssignment, Attendance, Grade
    
    # Get all teachers belonging to this admin
    teachers = db.query(Teacher).filter(Teacher.admin_id == admin_id).all()
    for teacher in teachers:
        # Delete their class assignments
        db.query(TeacherAssignment).filter(TeacherAssignment.teacher_id == teacher.id).delete()
        db.delete(teacher)
    
    # Get all students belonging to this admin
    students = db.query(Student).filter(Student.admin_id == admin_id).all()
    for student in students:
        # Delete their attendance records
        db.query(Attendance).filter(Attendance.student_id == student.id).delete()
        # Delete their grades
        db.query(Grade).filter(Grade.student_id == student.id).delete()
        db.delete(student)
    
    # Finally delete the admin
    db.delete(db_admin)
    db.commit()
    
    return {"message": f"Admin and all related data (teachers, students, attendance, grades) deleted successfully"}
