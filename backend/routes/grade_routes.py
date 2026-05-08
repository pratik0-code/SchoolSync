from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import List
from database import get_db
from models import Grade, Student, Admin
from schemas import GradeCreate, GradeOut
from fastapi.responses import Response
from fpdf import FPDF
import io

router = APIRouter()

@router.post("/", response_model=GradeOut, status_code=201)
def submit_grade(data: GradeCreate, db: Session = Depends(get_db)):
    # Check if grade already exists for this student, subject, term
    existing = db.query(Grade).filter(
        Grade.student_id == data.student_id,
        Grade.subject == data.subject,
        Grade.term == data.term
    ).first()
    
    if existing:
        existing.marks = data.marks
        db.commit()
        db.refresh(existing)
        return existing
        
    grade = Grade(
        student_id=data.student_id,
        class_name=data.class_name,
        subject=data.subject,
        term=data.term,
        marks=data.marks
    )
    db.add(grade)
    db.commit()
    db.refresh(grade)
    return grade

@router.get("/class/{class_name}", response_model=List[GradeOut])
def get_class_grades(class_name: str, subject: str, term: str, db: Session = Depends(get_db)):
    return db.query(Grade).filter(
        Grade.class_name == class_name,
        Grade.subject == subject,
        Grade.term == term
    ).all()

@router.get("/student/{student_id}", response_model=List[GradeOut])
def get_student_grades(student_id: int, db: Session = Depends(get_db)):
    return db.query(Grade).filter(Grade.student_id == student_id).all()

@router.get("/student/{student_id}/report.pdf")
def generate_student_report_pdf(student_id: int, db: Session = Depends(get_db)):
    student = db.query(Student).filter(Student.id == student_id).first()
    if not student:
        raise HTTPException(status_code=404, detail="Student not found")
        
    grades = db.query(Grade).filter(Grade.student_id == student_id).all()
    
    # Try to get the school details from admin (any admin works as school info is school-wide)
    admin = db.query(Admin).first()
    school_name = admin.school_name if admin else "School"
    school_address = admin.address if admin else ""
    principal_name = admin.principal_name if admin else ""
    
    # Create PDF
    pdf = FPDF()
    pdf.add_page()
    
    # Header
    pdf.set_font("Helvetica", style="B", size=24)
    pdf.set_text_color(94, 90, 157) # Brand color
    pdf.cell(200, 16, txt=school_name.upper(), ln=True, align='C')
    
    pdf.set_font("Helvetica", size=12)
    pdf.set_text_color(100, 100, 100)
    pdf.cell(200, 8, txt="Official Examination Report", ln=True, align='C')
    if school_address:
        pdf.cell(200, 6, txt=school_address, ln=True, align='C')
    if principal_name:
        pdf.cell(200, 6, txt=f"Principal: {principal_name}", ln=True, align='C')
    pdf.ln(8)
    
    # Student Details
    pdf.set_font("Helvetica", style="B", size=14)
    pdf.set_text_color(0, 0, 0)
    pdf.cell(100, 10, txt=f"Student Name: {student.name}", ln=False)
    pdf.cell(90, 10, txt=f"Roll No: {student.roll_no}", ln=True, align='R')
    pdf.cell(100, 10, txt=f"Class: {student.class_name}", ln=False)
    pdf.ln(15)
    
    # Table Header
    pdf.set_fill_color(94, 90, 157)
    pdf.set_text_color(255, 255, 255)
    pdf.set_font("Helvetica", style="B", size=12)
    pdf.cell(60, 10, txt="Term/Exam", border=1, fill=True)
    pdf.cell(90, 10, txt="Subject", border=1, fill=True)
    pdf.cell(40, 10, txt="Marks", border=1, fill=True, ln=True)
    
    # Table Content
    pdf.set_text_color(0, 0, 0)
    pdf.set_font("Helvetica", size=11)
    
    if not grades:
        pdf.cell(190, 10, txt="No grades recorded yet.", border=1, ln=True, align='C')
    else:
        # Group and sort grades
        grades.sort(key=lambda x: (x.term, x.subject))
        for grade in grades:
            pdf.cell(60, 10, txt=grade.term, border=1)
            pdf.cell(90, 10, txt=grade.subject, border=1)
            pdf.cell(40, 10, txt=str(grade.marks), border=1, ln=True, align='C')
            
    # Footer
    pdf.ln(30)
    pdf.set_font("Helvetica", style="I", size=10)
    pdf.cell(200, 10, txt="This is an electronically generated report.", ln=True, align='C')
    
    pdf_bytes = pdf.output()
    
    return Response(
        content=bytes(pdf_bytes),
        media_type="application/pdf",
        headers={
            "Content-Disposition": f"attachment; filename={student.name.replace(' ', '_')}_ReportCard.pdf"
        }
    )
