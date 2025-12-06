import json
import re
import os

# Get the directory where this script is located (Homigo root)
BASE_DIR = os.path.dirname(os.path.abspath(__file__))

def fix_users():
    file_path = os.path.join(BASE_DIR, 'firebase', 'seed-data', 'users-consolidated.json')
    if not os.path.exists(file_path):
        print(f"File not found: {file_path}")
        return

    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Replace pravatar URLs with placehold.co
    # Pattern: https://i.pravatar.cc/150?img=91
    new_content = re.sub(r'https://i\.pravatar\.cc/150\?img=\d+', 'https://placehold.co/150', content)
    
    # Also replace any other pravatar links if they exist without query params or different format
    new_content = re.sub(r'https://i\.pravatar\.cc/\d+', 'https://placehold.co/150', new_content)

    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(new_content)
    print(f"Updated {file_path}")

def fix_chats():
    file_path = os.path.join(BASE_DIR, 'firebase', 'seed-data', 'chats.json')
    if not os.path.exists(file_path):
        print(f"File not found: {file_path}")
        return

    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Replace randomuser.me URLs
    new_content = content.replace('https://randomuser.me/api/portraits/men/1.jpg', 'https://placehold.co/150')

    with open(file_path, 'w', encoding='utf-8') as f:
        f.write(new_content)
    print(f"Updated {file_path}")

if __name__ == "__main__":
    fix_users()
    fix_chats()
