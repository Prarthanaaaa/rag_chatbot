import streamlit as st
import ollama
import os
from db import VectorDB

st.set_page_config(page_title="RAG Chatbot", page_icon="🤖")

# Configure Ollama client for Docker environment
OLLAMA_BASE_URL = os.getenv('OLLAMA_BASE_URL', 'http://localhost:11434')
ollama_client = ollama.Client(host=OLLAMA_BASE_URL)

@st.cache_resource
def get_db():
    return VectorDB()

def generate_response(query, context):
    prompt = f"""Based on the following context, please answer the question. If the answer cannot be found in the context, say so.

Context:
{context}

Question: {query}

Answer:"""
    
    try:
        response = ollama_client.generate(
            model='tinyllama',
            prompt=prompt,
            options={'temperature': 0.7}
        )
        return response['response']
    except Exception as e:
        return f"Error generating response: {str(e)}"

def main():
    st.title("🤖 RAG Chatbot")
    st.markdown("Ask questions about your documents!")
    
    db = get_db()
    
    # Sidebar
    with st.sidebar:
        st.header("Settings")
        top_k = st.slider("Number of documents to retrieve", 1, 10, 5)
        
        if st.button("Clear Chat History"):
            st.session_state.messages = []
            st.rerun()
    
    # Initialize chat history
    if "messages" not in st.session_state:
        st.session_state.messages = []
    
    # Display chat messages
    for message in st.session_state.messages:
        with st.chat_message(message["role"]):
            st.markdown(message["content"])
            if "sources" in message:
                with st.expander("View Sources"):
                    for i, source in enumerate(message["sources"]):
                        st.write(f"**Source {i+1}:** {source['metadata']['source']}")
                        st.write(f"Similarity: {source['similarity']:.3f}")
                        st.write(source["content"][:200] + "...")
                        st.divider()
    
    # Chat input
    if prompt := st.chat_input("Ask me anything about your documents..."):
        # Add user message to chat history
        st.session_state.messages.append({"role": "user", "content": prompt})
        
        # Display user message
        with st.chat_message("user"):
            st.markdown(prompt)
        
        # Generate assistant response
        with st.chat_message("assistant"):
            with st.spinner("Thinking..."):
                # Search for relevant documents
                results = db.search(prompt, top_k=top_k)
                
                if results:
                    context = "\n\n".join([doc["content"] for doc in results])
                    response = generate_response(prompt, context)
                else:
                    response = "I couldn't find relevant information in the documents to answer your question."
                    results = []
                
                st.markdown(response)
                
                # Show sources
                if results:
                    with st.expander("View Sources"):
                        for i, source in enumerate(results):
                            st.write(f"**Source {i+1}:** {source['metadata']['source']}")
                            st.write(f"Similarity: {source['similarity']:.3f}")
                            st.write(source["content"][:200] + "...")
                            st.divider()
        
        # Add assistant response to chat history
        st.session_state.messages.append({
            "role": "assistant", 
            "content": response,
            "sources": results
        })

if __name__ == "__main__":
    main()