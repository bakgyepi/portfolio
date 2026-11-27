# test_graph.py
from graph.builder import build_graph

graph = build_graph()

result = graph.invoke({
    "query": "친구한테 질투가 나서 미치겠어요. 괴로워요. 어떻게 해야 할까요?",
    "history": []
})

print("📖 답변:", result["answer"])
print("🔍 출처:", [doc["source"] for doc in result.get("docs", [])])