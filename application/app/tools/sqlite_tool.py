"""SQLite Tool — CRUD for user sessions, trips, and chat history."""

from __future__ import annotations

import json
import uuid
import datetime as dt

from langchain_core.tools import tool

from app.db.sqlite_models import get_session, User, ChatHistory, Trip, Feedback


@tool
def save_trip(
    user_id: str,
    title: str,
    itinerary: list[dict],
    summary: str = "",
) -> dict:
    """Save a planned trip itinerary for a user.

    Args:
        user_id: The user's ID.
        title: Trip title (e.g. "10-day EBC Trek").
        itinerary: List of day-by-day plan dicts.
        summary: Short summary of the trip.

    Returns the saved trip record.
    """
    session = get_session()
    try:
        # Ensure user exists
        user = session.query(User).filter_by(id=user_id).first()
        if not user:
            user = User(id=user_id)
            session.add(user)

        trip = Trip(
            user_id=user_id,
            title=title,
            summary=summary,
            itinerary_json=json.dumps(itinerary, default=str),
            status="draft",
        )
        session.add(trip)
        session.commit()

        return {
            "trip_id": trip.id,
            "title": trip.title,
            "status": trip.status,
            "created_at": str(trip.created_at),
        }
    finally:
        session.close()


@tool
def get_trip(trip_id: int) -> dict:
    """Retrieve a saved trip by ID."""
    session = get_session()
    try:
        trip = session.query(Trip).filter_by(id=trip_id).first()
        if not trip:
            return {"error": f"Trip {trip_id} not found"}
        return {
            "trip_id": trip.id,
            "user_id": trip.user_id,
            "title": trip.title,
            "summary": trip.summary,
            "itinerary": json.loads(trip.itinerary_json) if trip.itinerary_json else [],
            "status": trip.status,
            "created_at": str(trip.created_at),
        }
    finally:
        session.close()


@tool
def get_user_trips(user_id: str) -> list[dict]:
    """List all trips for a user."""
    session = get_session()
    try:
        trips = session.query(Trip).filter_by(user_id=user_id).order_by(Trip.created_at.desc()).all()
        return [
            {
                "trip_id": t.id,
                "title": t.title,
                "status": t.status,
                "created_at": str(t.created_at),
            }
            for t in trips
        ]
    finally:
        session.close()


@tool
def save_chat_message(user_id: str, role: str, content: str) -> dict:
    """Save a chat message to history.

    Args:
        user_id: The user's ID.
        role: One of 'user', 'assistant', 'system'.
        content: The message content.
    """
    session = get_session()
    try:
        user = session.query(User).filter_by(id=user_id).first()
        if not user:
            user = User(id=user_id)
            session.add(user)

        msg = ChatHistory(user_id=user_id, role=role, content=content)
        session.add(msg)
        session.commit()
        return {"id": msg.id, "role": role, "saved": True}
    finally:
        session.close()


@tool
def get_chat_history(user_id: str, limit: int = 20) -> list[dict]:
    """Retrieve recent chat history for a user."""
    session = get_session()
    try:
        messages = (
            session.query(ChatHistory)
            .filter_by(user_id=user_id)
            .order_by(ChatHistory.created_at.desc())
            .limit(limit)
            .all()
        )
        return [
            {"role": m.role, "content": m.content, "created_at": str(m.created_at)}
            for m in reversed(messages)
        ]
    finally:
        session.close()
