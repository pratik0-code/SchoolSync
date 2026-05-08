from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from database import get_db
from schemas import TeacherCreate, TeacherUpdate, TeacherOut, TeacherAssignmentCreate, TeacherAssignmentOut
from passlib.context import CryptContext
from models import Teacher, TeacherAssignment
from auth import get_current_user_from_token

router = APIRouter()
pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")

@router.get("/", response_model=List[TeacherOut])
def get_all_teachers(db: Session = Depends(get_db)):
    return db.query(Teacher).all()

@router.get("/{teacher_id}", response_model=TeacherOut)
def get_teacher(teacher_id: int, db: Session = Depends(get_db)):
    teacher = db.query(Teacher).filter(Teacher.id == teacher_id).first()
    if not teacher:
        raise HTTPException(status_code=404, detail="Teacher not found")
    return teacher

@router.post("/", response_model=TeacherOut)
def create_teacher(data: TeacherCreate, db: Session = Depends(get_db),
                   current_user: dict = Depends(get_current_user_from_token)):
    existing = db.query(Teacher).filter(Teacher.username == data.username).first()
    if existing:
        raise HTTPException(status_code=400, detail="Username already exists")
    
    # Get admin_id from the JWT token
    from models import Admin
    admin_id = None
    username = current_user.get("sub")
    if username:
        admin = db.query(Admin).filter(Admin.username == username).first()
        if admin:
            admin_id = admin.id
    
    hashed = pwd_context.hash(data.password)
    teacher = Teacher(
        username=data.username,
        name=data.name,
        subject=data.subject,
        assigned_classes=data.assigned_classes,
        phone=data.phone,
        password=hashed,
        admin_id=admin_id,
    )
    db.add(teacher)
    db.commit()
    db.refresh(teacher)
    return teacher

@router.put("/{teacher_id}", response_model=TeacherOut)
def update_teacher(teacher_id: int, data: TeacherUpdate, db: Session = Depends(get_db)):
    teacher = db.query(Teacher).filter(Teacher.id == teacher_id).first()
    if not teacher:
        raise HTTPException(status_code=404, detail="Teacher not found")
    if data.name is not None:
        teacher.name = data.name
    if data.subject is not None:
        teacher.subject = data.subject
    if data.assigned_classes is not None:
        teacher.assigned_classes = data.assigned_classes
    if data.phone is not None:
        teacher.phone = data.phone
    db.commit()
    db.refresh(teacher)
    return teacher

@router.delete("/{teacher_id}")
def delete_teacher(teacher_id: int, db: Session = Depends(get_db)):
    teacher = db.query(Teacher).filter(Teacher.id == teacher_id).first()
    if not teacher:
        raise HTTPException(status_code=404, detail="Teacher not found")
    db.delete(teacher)
    db.commit()
    return {"message": "Teacher deleted successfully"}

# ── Teacher Assignments ────────────────────────────────────────────────
@router.post("/{teacher_id}/assignments", response_model=TeacherAssignmentOut)
def assign_class_to_teacher(teacher_id: int, data: TeacherAssignmentCreate, db: Session = Depends(get_db)):
    teacher = db.query(Teacher).filter(Teacher.id == teacher_id).first()
    if not teacher:
        raise HTTPException(status_code=404, detail="Teacher not found")
    
    existing = db.query(TeacherAssignment).filter(
        TeacherAssignment.teacher_id == teacher_id,
        TeacherAssignment.class_name == data.class_name
    ).first()
    if existing:
        raise HTTPException(status_code=400, detail="Class already assigned to this teacher")
    
    assignment = TeacherAssignment(teacher_id=teacher_id, class_name=data.class_name)
    db.add(assignment)
    db.commit()
    db.refresh(assignment)
    return assignment

@router.get("/{teacher_id}/assignments")
def get_teacher_assignments(teacher_id: int, db: Session = Depends(get_db)):
    teacher = db.query(Teacher).filter(Teacher.id == teacher_id).first()
    if not teacher or not teacher.assigned_classes:
        return []
    
    # "Class 9, Class 10 A" -> ["Class 9", "Class 10 A"]
    classes = [c.strip() for c in teacher.assigned_classes.split(',') if c.strip()]
    return [{"id": i, "teacher_id": teacher_id, "class_name": c} for i, c in enumerate(classes)]
