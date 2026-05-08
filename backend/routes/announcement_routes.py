from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import or_, and_
from typing import List, Optional
from database import get_db
from models import Announcement, Admin, Teacher, Student
from auth import get_current_user_from_token
from datetime import datetime

router = APIRouter()

@router.get("/")
def get_announcements(admin_id: int = None, db: Session = Depends(get_db)):
    query = db.query(Announcement)
    if admin_id:
        query = query.filter(Announcement.admin_id == admin_id)
    return query.order_by(Announcement.id.desc()).all()

@router.get("/for_user")
def get_announcements_for_user(
    user_id: int,
    role: str,  # 'student' or 'teacher'
    admin_id: int = None,
    db: Session = Depends(get_db)
):
    """Get all announcements relevant to a specific user (global + role-based + personal)."""
    query = db.query(Announcement)
    
    # Filter by admin if provided
    if admin_id:
        query = query.filter(Announcement.admin_id == admin_id)
    
    # Include: 'all', role-specific ('students'/'teachers'), and personal targeting
    role_plural = f"{role}s"  # 'students' or 'teachers'
    query = query.filter(
        or_(
            Announcement.target_type == "all",
            Announcement.target_type == role_plural,
            and_(Announcement.target_type == role, Announcement.target_id == user_id)
        )
    )
    
    return query.order_by(Announcement.id.desc()).all()

@router.post("/", status_code=201)
def create_announcement(
    data: dict,
    db: Session = Depends(get_db),
    current_user: dict = Depends(get_current_user_from_token)
):
    username = current_user.get("sub")
    admin = db.query(Admin).filter(Admin.username == username).first()
    if not admin:
        raise HTTPException(status_code=403, detail="Only admins can post announcements")

    ann = Announcement(
        title=data.get("title", ""),
        content=data.get("content", ""),
        admin_id=admin.id,
        created_at=datetime.now().strftime("%Y-%m-%d %H:%M"),
        target_type=data.get("target_type", "all"),
        target_id=data.get("target_id"),
    )
    db.add(ann)
    db.commit()
    db.refresh(ann)
    return ann

@router.delete("/{ann_id}")
def delete_announcement(ann_id: int, db: Session = Depends(get_db)):
    ann = db.query(Announcement).filter(Announcement.id == ann_id).first()
    if not ann:
        raise HTTPException(status_code=404, detail="Announcement not found")
    db.delete(ann)
    db.commit()
    return {"message": "Announcement deleted"}
