from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from database import Base, engine
from routes.auth_routes import router as auth_router
from routes.student_routes import router as student_router
from routes.teacher_routes import router as teacher_router
from routes.super_admin_routes import router as super_admin_router
from routes.attendance_routes import router as attendance_router
from routes.grade_routes import router as grade_router
from routes.announcement_routes import router as announcement_router

Base.metadata.create_all(bind=engine)

app = FastAPI(title="SchoolSync API", version="1.0.0")

# Allow Flutter desktop / Android emulator to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router, prefix="/auth", tags=["Auth"])
app.include_router(student_router, prefix="/students", tags=["Students"])
app.include_router(teacher_router, prefix="/teachers", tags=["Teachers"])
app.include_router(super_admin_router, prefix="/superadmin", tags=["SuperAdmin"])
app.include_router(attendance_router, prefix="/attendance", tags=["Attendance"])
app.include_router(grade_router, prefix="/grades", tags=["Grades"])
app.include_router(announcement_router, prefix="/announcements", tags=["Announcements"])