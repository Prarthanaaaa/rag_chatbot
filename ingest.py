import os
import glob
from db import VectorDB

def chunk_text(text, chunk_size=512, chunk_overlap=50):
    chunks = []
    start = 0
    while start < len(text):
        end = start + chunk_size
        chunk = text[start:end]
        chunks.append(chunk)
        start = end - chunk_overlap
        if start >= len(text):
            break
    return chunks

def ingest_documents():
    db = VectorDB()
    
    # Clear existing documents
    print("Clearing existing documents...")
    db.clear_collection()
    
    # Process all .txt and .md files in data folder
    data_folder = "data"
    file_patterns = [f"{data_folder}/*.txt", f"{data_folder}/*.md"]
    
    all_documents = []
    
    for pattern in file_patterns:
        files = glob.glob(pattern)
        for file_path in files:
            print(f"Processing: {file_path}")
            
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            chunks = chunk_text(content)
            
            for i, chunk in enumerate(chunks):
                document = {
                    'content': chunk,
                    'metadata': {
                        'source': file_path,
                        'chunk_id': i,
                        'total_chunks': len(chunks)
                    }
                }
                all_documents.append(document)
    
    if all_documents:
        print(f"Ingesting {len(all_documents)} document chunks...")
        db.add_documents(all_documents)
        print("✅ Documents ingested successfully!")
    else:
        print("❌ No documents found in data folder")

if __name__ == "__main__":
    ingest_documents()