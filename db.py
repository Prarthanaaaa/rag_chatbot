import os
import psycopg2
from psycopg2.extras import RealDictCursor
import numpy as np
from sentence_transformers import SentenceTransformer
from dotenv import load_dotenv
import json

load_dotenv()

class VectorDB:
    def __init__(self):
        self.db_url = os.getenv('DATABASE_URL')
        self.collection = os.getenv('COLLECTION', 'documents')
        self.embedding_model = SentenceTransformer(os.getenv('EMBEDDING_MODEL'))
        self.setup_database()
    
    def get_connection(self):
        return psycopg2.connect(self.db_url)
    
    def setup_database(self):
        with self.get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(f"""
                    CREATE TABLE IF NOT EXISTS {self.collection} (
                        id SERIAL PRIMARY KEY,
                        content TEXT,
                        metadata JSONB,
                        embedding vector(384)
                    )
                """)
                cur.execute(f"CREATE INDEX IF NOT EXISTS {self.collection}_embedding_idx ON {self.collection} USING ivfflat (embedding vector_cosine_ops)")
    
    def add_documents(self, documents):
        embeddings = self.embedding_model.encode([doc['content'] for doc in documents])
        
        with self.get_connection() as conn:
            with conn.cursor() as cur:
                for doc, embedding in zip(documents, embeddings):
                    cur.execute(f"""
                        INSERT INTO {self.collection} (content, metadata, embedding)
                        VALUES (%s, %s, %s)
                    """, (doc['content'], json.dumps(doc['metadata']), embedding.tolist()))
    
    def search(self, query, top_k=5):
        query_embedding = self.embedding_model.encode([query])[0]
        
        with self.get_connection() as conn:
            with conn.cursor(cursor_factory=RealDictCursor) as cur:
                cur.execute(f"""
                    SELECT content, metadata, 1 - (embedding <=> %s::vector) as similarity
                    FROM {self.collection}
                    ORDER BY embedding <=> %s::vector
                    LIMIT %s
                """, (query_embedding.tolist(), query_embedding.tolist(), top_k))
                return cur.fetchall()
    
    def clear_collection(self):
        with self.get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute(f"DELETE FROM {self.collection}")

def test_connection():
    try:
        db = VectorDB()
        print("✅ Database connection successful!")
        return True
    except Exception as e:
        print(f"❌ Database connection failed: {e}")
        return False