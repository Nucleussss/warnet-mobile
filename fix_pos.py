with open('lib/screens/pos_screen.dart', 'r') as f:
    lines = f.readlines()

# Extract lines 394 to 586 (0-indexed 393 to 586)
class_lines = lines[394:587]

# Remove them from the middle
del lines[394:587]

# Append them to the end
lines.extend(['\n'] + class_lines)

with open('lib/screens/pos_screen.dart', 'w') as f:
    f.writelines(lines)
