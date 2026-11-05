import xml.etree.ElementTree as ET
import sys
import os

errors = []
total = 0
for root, dirs, files in os.walk('.'):
    if '.git' in root or '.agents' in root:
        continue
    for name in files:
        if name.endswith('.xml'):
            total += 1
            file_path = os.path.join(root, name)
            try:
                ET.parse(file_path)
            except ET.ParseError as e:
                errors.append(f"ERROR in {file_path}: {e}")
            except Exception as e:
                errors.append(f"FAILED to read {file_path}: {e}")

print(f"Checked {total} files.")
if errors:
    for err in errors:
        print(err)
    sys.exit(1)
else:
    print("All XML files parsed successfully.")

