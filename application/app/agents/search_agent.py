"""Search Agent — hybrid retrieval: vector similarity + KG structured queries."""

from __future__ import annotations

from langchain_openai import ChatOpenAI
from langchain_core.messages import SystemMessage, AIMessage
from langgraph.prebuilt import create_react_agent

from app.config import get_settings
from app.agents.state import TravelState
from app.tools.kg_query import kg_query, kg_query_template
from app.tools.vector_search import vector_search
from app.tools.permit_checker import check_permits, check_visa_requirements
from app.tools.weather import get_weather_info

SEARCH_TOOLS = [
    kg_query,
    kg_query_template,
    vector_search,
    check_permits,
    check_visa_requirements,
    get_weather_info,
]

AGENT_RECURSION_LIMIT = 10

SEARCH_SYSTEM_PROMPT = """\
You are the Search agent for Himalayan Guardian, an AI Nepal travel assistant.

Your job is to answer informational questions about Nepal travel using a hybrid
search strategy combining a Knowledge Graph (structured) and Vector Search (semantic).

## Search Strategy
1. **Determine query type**:
   - Structured/relational queries → use kg_query or kg_query_template
     (e.g., "hotels near Boudhanath", "permits for EBC trek", "restaurants serving vegetarian food")
   - Vague/descriptive queries → use vector_search
     (e.g., "peaceful place to meditate", "adventurous things to do", "best hidden gems")
   - Use BOTH for comprehensive results when appropriate.

2. **Available kg_query_template patterns**:
   - treks_by_difficulty: {difficulty, limit}
   - accommodations_in_area: {area_id}
   - restaurants_near: {area_id}
   - route_between: {from_id, to_id}
   - safety_near: {area_id}
   - activities_in_area: {area_id}

3. **Vector search collections**: places, activities, accommodations, services, safety

4. **Synthesize results**: Combine KG and vector results. Deduplicate. Present the most
   relevant information in a clear, helpful format. Cite specific places, prices, ratings
   when available.

## Tone
Be informative, enthusiastic about Nepal, and practical. Include specific details like
prices, ratings, locations, and tips when available from the data.
"""


def _build_search_agent():
    s = get_settings()
    llm = ChatOpenAI(model=s.openai_model, temperature=0.3, api_key=s.openai_api_key)
    return create_react_agent(llm, SEARCH_TOOLS)


def search_node(state: TravelState) -> dict:
    """Run the search ReAct agent and return updated state."""
    agent = _build_search_agent()

    input_messages = [SystemMessage(content=SEARCH_SYSTEM_PROMPT)] + list(state["messages"])

    result = agent.invoke({"messages": input_messages}, config={"recursion_limit": AGENT_RECURSION_LIMIT})

    response_messages = result.get("messages", [])
    ai_messages = [m for m in response_messages if isinstance(m, AIMessage)]

    if ai_messages:
        final_response = ai_messages[-1]
    else:
        final_response = AIMessage(content="I couldn't find specific results. Could you rephrase your question?")

    return {
        "messages": [final_response],
        "next_agent": "synthesizer",
    }
