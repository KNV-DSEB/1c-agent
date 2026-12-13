"""In ra N UUID mới (mặc định 1). Dùng: python scripts/tools/new_uuid.py 5"""
import sys
import uuid

n = int(sys.argv[1]) if len(sys.argv) > 1 else 1
for _ in range(n):
    print(uuid.uuid4())
