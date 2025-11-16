import sqlite3
import os

# Path to your database
DB_PATH = os.path.join(os.path.dirname(__file__), "database.db")

conn = sqlite3.connect(DB_PATH)
cursor = conn.cursor()

# Count rows in Internships table
cursor.execute("SELECT COUNT(*) FROM Internships;")
count = cursor.fetchone()[0]

print("Number of internships:", count)

conn.close()
