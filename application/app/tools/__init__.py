from app.tools.kg_query import kg_query, kg_query_template
from app.tools.vector_search import vector_search
from app.tools.sqlite_tool import save_trip, get_trip, get_user_trips, save_chat_message, get_chat_history
from app.tools.permit_checker import check_permits, check_permits_for_area, check_visa_requirements
from app.tools.weather import get_weather_info, get_altitude_risks
from app.tools.emergency_dispatch import (
    find_nearest_hospital,
    find_rescue_services,
    find_embassies,
    emergency_assessment,
)

ALL_TOOLS = [
    kg_query,
    kg_query_template,
    vector_search,
    save_trip,
    get_trip,
    get_user_trips,
    save_chat_message,
    get_chat_history,
    check_permits,
    check_permits_for_area,
    check_visa_requirements,
    get_weather_info,
    get_altitude_risks,
    find_nearest_hospital,
    find_rescue_services,
    find_embassies,
    emergency_assessment,
]