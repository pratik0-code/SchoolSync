from pydantic import BaseModel
from typing import Optional

class LoginSchema(BaseModel):
    username: str
    password: str

# ── Admin ──────────────────────────────────────────
class AdminCreate(BaseModel):
    username: str
    name: str
    school_name: str
    address: Optional[str] = ""
    principal_name: Optional[str] = ""
    password: str

class AdminUpdate(BaseModel):
    name: Optional[str] = None
    school_name: Optional[str] = None
    address: Optional[str] = None
    principal_name: Optional[str] = None

class AdminOut(BaseModel):
    id: int
    username: str
    name: str
    school_name: str
    address: str
    principal_name: str
    role: str

    class Config:
        from_attributes = True

# ── Teacher ──────────────────────────────────────────
class TeacherCreate(BaseModel):
    username: str
    name: str
    subject: str
    assigned_classes: Optional[str] = ""
    phone: Optional[str] = ""
    password: str

class TeacherUpdate(BaseModel):
    name: Optional[str] = None
    subject: Optional[str] = None
    assigned_classes: Optional[str] = None
    phone: Optional[str] = None

class TeacherOut(BaseModel):
    id: int
    username: str
    name: str
    subject: str
    assigned_classes: str
    phone: str
    role: str

    class Config:
        from_attributes = True

# ── Student ───────────────────────────────────────────
class StudentCreate(BaseModel):
    username: str
    name: str
    class_name: str
    roll_no: Optional[str] = ""
    email: Optional[str] = ""
    phone: Optional[str] = ""
    password: str

class StudentUpdate(BaseModel):
    name: Optional[str] = None
    class_name: Optional[str] = None
    roll_no: Optional[str] = None
    email: Optional[str] = None
    phone: Optional[str] = None

class StudentOut(BaseModel):
    id: int
    username: str
    name: str
    class_name: str
    roll_no: str
    email: str
    phone: str
    role: str

    class Config:
        from_attributes = True

# ── Teacher Assignment ───────────────────────────────────────
class TeacherAssignmentCreate(BaseModel):
    teacher_id: int
    class_name: str

class TeacherAssignmentOut(BaseModel):
    id: int
    teacher_id: int
    class_name: str

    class Config:
        from_attributes = True

# ── Attendance ───────────────────────────────────────────────
class AttendanceCreate(BaseModel):
    date: str
    student_id: int
    class_name: str
    status: str

class AttendanceOut(BaseModel):
    id: int
    date: str
    student_id: int
    class_name: str
    status: str

    class Config:
        from_attributes = True

# ── Grade ────────────────────────────────────────────────────
class GradeCreate(BaseModel):
    student_id: int
    class_name: str
    subject: str
    term: str
    marks: str

class GradeOut(BaseModel):
    id: int
    student_id: int
    class_name: str
    subject: str
    term: str
    marks: str

    class Config:
        from_attributes = True