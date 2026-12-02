"""
Endpoints REST para Catálogo de Categorías de Incidentes y Vistas Estadísticas de Vigía (RF-23).
"""
from typing import List
from fastapi import APIRouter, Depends, status
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.dependencies.auth import get_current_active_user
from app.models.user import User
from app.models.incident_category import IncidentCategory

router = APIRouter(tags=["Categorías y Estadísticas"])


@router.get(
    "/api/categories",
    status_code=status.HTTP_200_OK,
    summary="Listar categorías de incidentes configuradas",
    description="Devuelve el catálogo de incident_categories activas con sus umbrales y severidad.",
)
def list_incident_categories(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
) -> List[dict]:
    categories = (
        db.query(IncidentCategory)
        .filter(IncidentCategory.is_active.is_(True), IncidentCategory.deleted_at.is_(None))
        .order_by(IncidentCategory.id.asc())
        .all()
    )
    return [
        {
            "id": c.id,
            "code": c.code,
            "name": c.name,
            "severity_level": c.severity_level.value,
            "confidence_threshold": float(c.confidence_threshold),
            "persistence_ms": c.persistence_ms,
        }
        for c in categories
    ]


@router.get(
    "/api/stats/by-hour",
    status_code=status.HTTP_200_OK,
    summary="Estadísticas por franja horaria (v_incidents_by_hour)",
    description="Consulta la vista v_incidents_by_hour en PostgreSQL (excluye incidentes system_test).",
)
def get_stats_by_hour(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    rows = db.execute(text("SELECT hour_of_day, total_incidents FROM v_incidents_by_hour;")).fetchall()
    return [{"hour_of_day": r[0], "total_incidents": r[1]} for r in rows]


@router.get(
    "/api/stats/by-category",
    status_code=status.HTTP_200_OK,
    summary="Estadísticas por categoría (v_incidents_by_category)",
    description="Consulta la vista v_incidents_by_category en PostgreSQL (excluye incidentes system_test).",
)
def get_stats_by_category(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    rows = db.execute(
        text("SELECT category_id, category_code, category_name, severity_level, total_incidents FROM v_incidents_by_category;")
    ).fetchall()
    return [
        {
            "category_id": r[0],
            "category_code": r[1],
            "category_name": r[2],
            "severity_level": r[3],
            "total_incidents": r[4],
        }
        for r in rows
    ]


@router.get(
    "/api/stats/false-alarms",
    status_code=status.HTTP_200_OK,
    summary="Porcentaje de falsas alarmas (v_false_alarm_percentage)",
    description="Consulta la vista v_false_alarm_percentage en PostgreSQL.",
)
def get_stats_false_alarms(
    current_user: User = Depends(get_current_active_user),
    db: Session = Depends(get_db),
):
    row = db.execute(
        text("SELECT confirmed_count, false_positive_count, total_evaluated, false_alarm_percentage FROM v_false_alarm_percentage;")
    ).fetchone()
    if not row:
        return {"confirmed_count": 0, "false_positive_count": 0, "total_evaluated": 0, "false_alarm_percentage": 0.0}
    return {
        "confirmed_count": row[0],
        "false_positive_count": row[1],
        "total_evaluated": row[2],
        "false_alarm_percentage": float(row[3]),
    }
