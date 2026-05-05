import datetime as dt
from sqlalchemy import Column, String, Text, DateTime, Float, Integer, ForeignKey, create_engine
from sqlalchemy.orm import DeclarativeBase, relationship, sessionmaker

from app.config import get_settings


class Base(DeclarativeBase):
    pass


class User(Base):
    __tablename__ = "users"

    id = Column(String, primary_key=True)
    name = Column(String, nullable=True)
    created_at = Column(DateTime, default=dt.datetime.utcnow)

    chats = relationship("ChatHistory", back_populates="user")
    trips = relationship("Trip", back_populates="user")


class ChatHistory(Base):
    __tablename__ = "chat_history"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    role = Column(String, nullable=False)  # "user" | "assistant" | "system"
    content = Column(Text, nullable=False)
    created_at = Column(DateTime, default=dt.datetime.utcnow)

    user = relationship("User", back_populates="chats")


class Trip(Base):
    __tablename__ = "trips"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(String, ForeignKey("users.id"), nullable=False)
    title = Column(String, nullable=False)
    summary = Column(Text, nullable=True)
    itinerary_json = Column(Text, nullable=True)  # JSON blob
    status = Column(String, default="draft")  # draft | confirmed | completed
    created_at = Column(DateTime, default=dt.datetime.utcnow)
    updated_at = Column(DateTime, default=dt.datetime.utcnow, onupdate=dt.datetime.utcnow)

    user = relationship("User", back_populates="trips")
    feedback = relationship("Feedback", back_populates="trip")


class Feedback(Base):
    __tablename__ = "feedback"

    id = Column(Integer, primary_key=True, autoincrement=True)
    trip_id = Column(Integer, ForeignKey("trips.id"), nullable=False)
    rating = Column(Float, nullable=True)
    comment = Column(Text, nullable=True)
    created_at = Column(DateTime, default=dt.datetime.utcnow)

    trip = relationship("Trip", back_populates="feedback")


# --- engine & session factory ---

_engine = None
_SessionLocal = None


def get_engine():
    global _engine
    if _engine is None:
        s = get_settings()
        # Resolve relative sqlite:/// paths against this file's location so the
        # DB ends up in application/data/ regardless of the process CWD.
        if s.sqlite_url.startswith("sqlite:///"):
            from pathlib import Path
            raw = s.sqlite_url.replace("sqlite:///", "")
            db_path = Path(raw) if Path(raw).is_absolute() else (
                Path(__file__).parent.parent.parent / raw.lstrip("./")
            )
            db_path.parent.mkdir(parents=True, exist_ok=True)
            _engine = create_engine(f"sqlite:///{db_path}", echo=False)
        else:
            _engine = create_engine(s.sqlite_url, echo=False)
        # Create tables on first engine creation (idempotent)
        Base.metadata.create_all(bind=_engine)
    return _engine


def get_session():
    global _SessionLocal
    if _SessionLocal is None:
        _SessionLocal = sessionmaker(bind=get_engine())
    return _SessionLocal()


def init_db():
    """Create all tables if they don't exist."""
    Base.metadata.create_all(bind=get_engine())
