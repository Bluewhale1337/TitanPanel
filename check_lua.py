import os
import sys
from luaparser import ast

def check_file(path):
    with open(path, 'r', encoding='utf-8', errors='ignore') as f:
        src = f.read()
    try:
        ast.parse(src)
        return True, None
    except Exception as e:
        return False, str(e)

errors = []
total = 0
for root, dirs, files in os.walk('.'):
    # skip .git and .agents
    if '.git' in root or '.agents' in root:
        continue
    for name in files:
        if name.endswith('.lua'):
            total += 1
            path = os.path.join(root, name)
            success, err = check_file(path)
            if not success:
                print(f"{path}: {err}")
                errors.append(f"{path}: {err}")

with open('lint_results.txt', 'w', encoding='utf-8') as f:
    f.write(f"Checked {total} files.\n")
    print(f"Checked {total} files.")
    if errors:
        f.write(f"Found {len(errors)} files with syntax errors:\n")
        for err in errors:
            f.write(err + "\n")
            print(err)
        sys.exit(1)
    else:
        f.write("No syntax errors found.\n")
        print("No syntax errors found.")

