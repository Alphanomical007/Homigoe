#!/usr/bin/env python3
import os
import re

def replace_in_file(file_path, replacements):
    """Replace multiple patterns in a file"""
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            content = f.read()
        
        original_content = content
        for old_pattern, new_pattern in replacements:
            if old_pattern in content:
                content = content.replace(old_pattern, new_pattern)
        
        if content != original_content:
            with open(file_path, 'w', encoding='utf-8') as f:
                f.write(content)
            print(f"Updated {file_path}")
            return True
    except Exception as e:
        print(f"Error processing {file_path}: {e}")
    return False

def find_dart_files(directory):
    """Find all .dart files in directory"""
    dart_files = []
    for root, dirs, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                dart_files.append(os.path.join(root, file))
    return dart_files

def main():
    provider_app_path = r"C:\Users\anike\OneDrive\Desktop\Superongo\Homigo\Homigo\apps\provider_app"
    
    # Common replacements
    replacements = [
        # Replace withOpacity with withValues
        ('.withOpacity(0.1)', '.withValues(alpha: 0.1)'),
        ('.withOpacity(0.2)', '.withValues(alpha: 0.2)'),
        ('.withOpacity(0.3)', '.withValues(alpha: 0.3)'),
        ('.withOpacity(0.4)', '.withValues(alpha: 0.4)'),
        ('.withOpacity(0.5)', '.withValues(alpha: 0.5)'),
        ('.withOpacity(0.6)', '.withValues(alpha: 0.6)'),
        ('.withOpacity(0.7)', '.withValues(alpha: 0.7)'),
        ('.withOpacity(0.8)', '.withValues(alpha: 0.8)'),
        ('.withOpacity(0.9)', '.withValues(alpha: 0.9)'),
        ('.withOpacity(0.05)', '.withValues(alpha: 0.05)'),
        ('.withOpacity(0.15)', '.withValues(alpha: 0.15)'),
        ('.withOpacity(0.25)', '.withValues(alpha: 0.25)'),
        ('.withOpacity(0.35)', '.withValues(alpha: 0.35)'),
        ('.withOpacity(0.45)', '.withValues(alpha: 0.45)'),
        ('.withOpacity(0.55)', '.withValues(alpha: 0.55)'),
        ('.withOpacity(0.65)', '.withValues(alpha: 0.65)'),
        ('.withOpacity(0.75)', '.withValues(alpha: 0.75)'),
        ('.withOpacity(0.85)', '.withValues(alpha: 0.85)'),
        ('.withOpacity(0.95)', '.withValues(alpha: 0.95)'),
        # Replace print with debugPrint
        ('print(', 'debugPrint('),
    ]
    
    dart_files = find_dart_files(provider_app_path)
    print(f"Found {len(dart_files)} Dart files")
    
    updated_files = []
    for file_path in dart_files:
        if replace_in_file(file_path, replacements):
            updated_files.append(file_path)
    
    print(f"\nUpdated {len(updated_files)} files:")
    for file in updated_files:
        print(f"  {os.path.relpath(file, provider_app_path)}")
    
    # Add flutter/foundation import where debugPrint is used
    for file_path in updated_files:
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
            
            if 'debugPrint(' in content and 'package:flutter/foundation.dart' not in content:
                # Find the first import line and add foundation import
                lines = content.split('\n')
                import_added = False
                for i, line in enumerate(lines):
                    if line.strip().startswith('import ') and not import_added:
                        # Add foundation import after first import
                        lines.insert(i + 1, "import 'package:flutter/foundation.dart';")
                        import_added = True
                        break
                
                if import_added:
                    with open(file_path, 'w', encoding='utf-8') as f:
                        f.write('\n'.join(lines))
                    print(f"Added foundation import to {os.path.relpath(file_path, provider_app_path)}")
        except Exception as e:
            print(f"Error adding import to {file_path}: {e}")

if __name__ == "__main__":
    main()