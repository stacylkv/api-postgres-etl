"""
Configuration loaded from environment variables.
Copy .env.example to .env and fill in values before running.
"""
import os


DB_HOST = os.environ.get("DB_HOST", "localhost")
DB_PORT = int(os.environ.get("DB_PORT", 5433))
DB_NAME = os.environ.get("DB_NAME", "etl_db")
DB_USER = os.environ.get("DB_USER", "etl_user")
DB_PASSWORD = os.environ.get("DB_PASSWORD", "")

API_BASE_URL = os.environ.get("API_BASE_URL", "https://dummyjson.com")
API_TIMEOUT = int(os.environ.get("API_TIMEOUT", 10))
API_PAGE_SIZE = int(os.environ.get("API_PAGE_SIZE", 30))
