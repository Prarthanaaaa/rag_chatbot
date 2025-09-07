import os
import sys
from db import test_connection
import ollama

def check_python():
    print(f"Python version: {sys.version}")
    return True

def check_database():
    return test_connection()

def check_ollama():
    try:
        models = ollama.list()
        print("✅ Ollama connection successful!")
        print(f"Available models: {[m['name'] for m in models['models']]}")
        return True
    except Exception as e:
        print(f"❌ Ollama connection failed: {e}")
        return False

def check_data_folder():
    if os.path.exists('data') and os.path.isdir('data'):
        files = [f for f in os.listdir('data') if f.endswith(('.txt', '.md'))]
        if files:
            print(f"✅ Data folder found with {len(files)} files: {files}")
            return True
        else:
            print("⚠️  Data folder exists but no .txt/.md files found")
            return False
    else:
        print("❌ Data folder not found")
        return False

def main():
    print("🔧 Checking RAG Chatbot Setup...\n")
    
    checks = [
        ("Python", check_python),
        ("Database", check_database),
        ("Ollama", check_ollama),
        ("Data Folder", check_data_folder)
    ]
    
    results = []
    for name, check_func in checks:
        print(f"Checking {name}...")
        result = check_func()
        results.append(result)
        print()
    
    if all(results):
        print("🎉 All checks passed! You're ready to run the chatbot.")
    else:
        print("❌ Some checks failed. Please fix the issues above.")

if __name__ == "__main__":
    main()