from langgraph.graph import StateGraph, END
from graph.nodes import (
    topic_guard, retrieve_docs, grade_docs,
    generate, check_hallucination, filter_korean, out_of_scope
)


def build_graph():
    graph = StateGraph(dict)

    # 노드 등록
    graph.add_node("topic_guard", topic_guard)
    graph.add_node("retrieve_docs", retrieve_docs)
    graph.add_node("grade_docs", grade_docs)
    graph.add_node("generate", generate)
    graph.add_node("check_hallucination", check_hallucination)
    graph.add_node("filter_korean", filter_korean)
    graph.add_node("out_of_scope", out_of_scope)

    # 시작점
    graph.set_entry_point("topic_guard")

    # 조건 분기: 주제 관련 여부
    graph.add_conditional_edges(
        "topic_guard",
        lambda state: "retrieve" if state["is_relevant"] else "out_of_scope",
        {
            "retrieve": "retrieve_docs",
            "out_of_scope": "out_of_scope"
        }
    )

    # 검색 → 평가 → 생성
    graph.add_edge("retrieve_docs", "grade_docs")
    graph.add_edge("grade_docs", "generate")
    graph.add_edge("generate", "check_hallucination")

    # 조건 분기: 환각 여부
    graph.add_conditional_edges(
        "check_hallucination",
        lambda state: "filter" if state["is_grounded"] else "regenerate",
        {
            "filter": "filter_korean",
            "regenerate": "generate"
        }
    )

    graph.add_edge("filter_korean", END)

    graph.add_edge("out_of_scope", END)

    return graph.compile()