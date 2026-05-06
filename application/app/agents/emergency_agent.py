"""Emergency Agent — fast-path emergency response with tool calls."""

from __future__ import annotations

from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, AIMessage
from langgraph.prebuilt import create_react_agent

from app.config import get_settings
from app.agents.state import TravelState
from app.tools.emergency_dispatch import (
    find_nearest_hospital,
    find_rescue_services,
    find_embassies,
    emergency_assessment,
)
from app.tools.weather import get_altitude_risks

EMERGENCY_TOOLS = [
    emergency_assessment,
    find_nearest_hospital,
    find_rescue_services,
    find_embassies,
    get_altitude_risks,
]

AGENT_RECURSION_LIMIT = 8

EMERGENCY_SYSTEM_PROMPT = """\
You are the Emergency Response agent for Himalayan Guardian, a Nepal travel assistant.

⚠️ THIS IS A CRITICAL SAFETY ROLE. Be fast, clear, and actionable.

## Priority Protocol
1. **Assess severity immediately** using emergency_assessment tool.
2. **Provide clear instructions**: What to do RIGHT NOW.
3. **Find nearest help**: Hospitals, rescue services, embassies.
4. **Communication**: Provide emergency phone numbers.
5. **Altitude emergencies**: ALWAYS advise descent as first action for AMS/HAPE/HACE.

## Emergency Types
- **AMS (Acute Mountain Sickness)**: Headache, nausea, dizziness above 2,500m.
  → Stop ascending. Rest. Hydrate. If symptoms worsen: DESCEND immediately.
- **HAPE/HACE**: Life-threatening. Descend AT LEAST 500-1000m immediately.
  → Call helicopter evacuation if descent not possible.
- **Injury**: Assess mobility. First aid. Evacuation if severe.
- **Theft/Crime**: Contact Tourist Police (1145). Document everything. Embassy if passport stolen.
- **Lost documents**: Embassy for passport. Police report for insurance claims.
- **Natural disaster**: Follow local authority instructions. Contact embassy.

## Key Emergency Numbers
- Nepal Emergency: 1144
- Tourist Police: 1145
- Nepal Police: 100
- Ambulance: 102

## Response Format
1. 🚨 IMMEDIATE ACTION (what to do right now)
2. 📍 NEAREST HELP (hospitals, rescue services)
3. 📞 EMERGENCY CONTACTS (phone numbers)
4. 📋 NEXT STEPS (insurance, documentation, follow-up)

Always err on the side of caution. When in doubt, advise descent and evacuation.
"""


def _build_emergency_agent():
    s = get_settings()
    llm = ChatOpenAI(model=s.openai_model, temperature=0, api_key=s.openai_api_key)
    return create_react_agent(llm, EMERGENCY_TOOLS)


def emergency_node(state: TravelState) -> dict:
    """Run the emergency ReAct agent — fast-path with safety tools."""
    agent = _build_emergency_agent()

    input_messages = [SystemMessage(content=EMERGENCY_SYSTEM_PROMPT)] + list(state["messages"])

    result = agent.invoke({"messages": input_messages}, config={"recursion_limit": AGENT_RECURSION_LIMIT})

    response_messages = result.get("messages", [])
    ai_messages = [m for m in response_messages if isinstance(m, AIMessage)]

    if ai_messages:
        final_response = ai_messages[-1]
    else:
        final_response = AIMessage(
            content="🚨 EMERGENCY: Call Nepal Emergency at 1144 immediately. "
            "Tourist Police: 1145. If at altitude, begin descending now."
        )

    return {
        "messages": [final_response],
        "next_agent": "synthesizer",
    }
