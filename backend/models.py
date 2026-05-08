from database import Base
from sqlalchemy import Column, Integer, String

class SuperAdmin(Base):
    __tablename__ = "super_admins"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True)
    name = Column(String)
    password = Column(String)
    role = Column(String, default="super_admin")

class Admin(Base):
    __tablename__ = "admins"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True)
    name = Column(String)
    school_name = Column(String)
    address = Column(String, default="")
    principal_name = Column(String, default="")
    password = Column(String)
    role = Column(String, default="admin")

class Teacher(Base):
    __tablename__ = "teachers"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True)
    name = Column(String)
    subject = Column(String)
    assigned_classes = Column(String, default="")
    phone = Column(String, default="")
    password = Column(String)
    role = Column(String, default="teacher")
    admin_id = Column(Integer, nullable=True)

class Student(Base):
    __tablename__ = "students"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String, unique=True)
    name = Column(String)
    class_name = Column(String)
    roll_no = Column(String, default="")
    email = Column(String, default="")
    phone = Column(String, default="")
    password = Column(String)
    role = Column(String, default="student")
    admin_id = Column(Integer, nullable=True)

class TeacherAssignment(Base):
    __tablename__ = "teacher_assignments"
    id = Column(Integer, primary_key=True, index=True)
    teacher_id = Column(Integer, index=True)
    class_name = Column(String)

class Attendance(Base):
    __tablename__ = "attendance"
    id = Column(Integer, primary_key=True, index=True)
    date = Column(String, index=True)  # YYYY-MM-DD
    student_id = Column(Integer, index=True)
    class_name = Column(String)
    status = Column(String)  # "Present" or "Absent"

class Grade(Base):
    __tablename__ = "grades"
    id = Column(Integer, primary_key=True, index=True)
    student_id = Column(Integer, index=True)
    class_name = Column(String)
    subject = Column(String)
    term = Column(String)
    marks = Column(String)

class Announcement(Base):
    __tablename__ = "announcements"
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String)
    content = Column(String)
    admin_id = Column(Integer, index=True)
    created_at = Column(String)  # ISO date string
    # target_type: 'all' | 'students' | 'teachers' | 'student' | 'teacher'
    target_type = Column(String, default="all")
    target_id = Column(Integer, nullable=True)  # specific user id when target_type is 'student'/'teacher'