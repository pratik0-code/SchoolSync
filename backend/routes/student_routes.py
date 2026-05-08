from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from database import get_db
from models import Student
from schemas import StudentCreate, StudentUpdate, StudentOut
from passlib.context import CryptContext
from auth import get_current_user_from_token

router = APIRouter()
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

def recalculate_roll_numbers(db: Session, class_name: str):
    # Fetch all students in the class, sorted alphabetically (case-insensitive)
    from sqlalchemy import func
    students_in_class = db.query(Student).filter(Student.class_name == class_name).order_by(func.lower(Student.name)).all()
    
    for index, student in enumerate(students_in_class):
        student.roll_no = str(index + 1)
    
    db.commit()

@router.get("/", response_model=List[StudentOut])
def get_all_students(db: Session = Depends(get_db)):
    from sqlalchemy import func
    return db.query(Student).order_by(Student.class_name, func.lower(Student.name)).all()

@router.get("/{student_id}", response_model=StudentOut)
def get_student(student_id: int, db: Session = Depends(get_db)):
    student = db.query(Student).filter(Student.id == student_id).first()
    if not student:
        raise HTTPException(status_code=404, detail="Student not found")
    return student

@router.post("/", response_model=StudentOut)
def create_student(data: StudentCreate, db: Session = Depends(get_db),
                   current_user: dict = Depends(get_current_user_from_token)):
    existing = db.query(Student).filter(Student.username == data.username).first()
    if existing:
        raise HTTPException(status_code=400, detail="Username already exists")
    
    # Get admin_id from the JWT token if the caller is an admin
    from models import Admin
    admin_id = None
    username = current_user.get("sub")
    if username:
        admin = db.query(Admin).filter(Admin.username == username).first()
        if admin:
            admin_id = admin.id
    
    hashed = pwd_context.hash(data.password)
    student = Student(
        username=data.username,
        name=data.name,
        class_name=data.class_name,
        roll_no=data.roll_no,
        email=data.email,
        phone=data.phone,
        password=hashed,
        admin_id=admin_id,
    )
    db.add(student)
    db.commit()
    
    # Recalculate roll numbers for the class
    recalculate_roll_numbers(db, student.class_name)
    db.refresh(student)
    
    return student

@router.put("/{student_id}", response_model=StudentOut)
def update_student(student_id: int, data: StudentUpdate, db: Session = Depends(get_db)):
    student = db.query(Student).filter(Student.id == student_id).first()
    if not student:
        raise HTTPException(status_code=404, detail="Student not found")
    old_class = student.class_name
    
    if data.name is not None:
        student.name = data.name
    if data.class_name is not None:
        student.class_name = data.class_name
    if data.email is not None:
        student.email = data.email
    if data.phone is not None:
        student.phone = data.phone
        
    db.commit()
    
    # Recalculate roll numbers if name or class changed
    if data.name is not None or data.class_name is not None:
        recalculate_roll_numbers(db, student.class_name)
        if data.class_name is not None and old_class != data.class_name:
            recalculate_roll_numbers(db, old_class)
            
    db.refresh(student)
    return student

@router.delete("/{student_id}")
def delete_student(student_id: int, db: Session = Depends(get_db)):
    student = db.query(Student).filter(Student.id == student_id).first()
    if not student:
        raise HTTPException(status_code=404, detail="Student not found")
    class_name = student.class_name
    db.delete(student)
    db.commit()
    
    recalculate_roll_numbers(db, class_name)
    
    return {"message": "Student deleted successfully"}
