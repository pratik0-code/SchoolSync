from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from database import get_db
from models import Attendance
from schemas import AttendanceCreate, AttendanceOut

router = APIRouter()

@router.post("/", response_model=AttendanceOut, status_code=201)
def mark_attendance(data: AttendanceCreate, db: Session = Depends(get_db)):
    # Check if attendance already exists for this student on this date
    existing = db.query(Attendance).filter(
        Attendance.date == data.date,
        Attendance.student_id == data.student_id
    ).first()
    
    if existing:
        existing.status = data.status
        db.commit()
        db.refresh(existing)
        return existing
        
    attendance = Attendance(
        date=data.date,
        student_id=data.student_id,
        class_name=data.class_name,
        status=data.status
    )
    db.add(attendance)
    db.commit()
    db.refresh(attendance)
    return attendance

@router.get("/class/{class_name}", response_model=List[AttendanceOut])
def get_class_attendance(class_name: str, date: str, db: Session = Depends(get_db)):
    return db.query(Attendance).filter(
        Attendance.class_name == class_name,
        Attendance.date == date
    ).all()
