#!/bin/sh

set -e

BASE_DIR="lib/features"
WITH_GITKEEP=false

# Parse arguments (supports multi-word names with or without quotes)
RAW_NAME=""
for arg in "$@"; do
  case "$arg" in
    --gitkeep)
      WITH_GITKEEP=true
      ;;
    *)
      if [ -z "$RAW_NAME" ]; then
        RAW_NAME="$arg"
      else
        RAW_NAME="$RAW_NAME $arg"
      fi
      ;;
  esac
done

# Prompt for input if feature name is not provided via arguments
if [ -z "$RAW_NAME" ]; then
  printf "Feature name (e.g., recipe detail or recipe_detail): "
  read -r RAW_NAME
fi

# Normalize spaces/hyphens and uppercase letters into snake_case
FEATURE_NAME=$(echo "$RAW_NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[[:space:]-]+/_/g; s/^_+|_+$//g')

# Validate final snake_case format
if ! echo "$FEATURE_NAME" | grep -Eq '^[a-z][a-z0-9_]*$'; then
  echo "Error: Feature name must start with a letter and contain only letters, numbers, spaces, or underscores."
  exit 1
fi

# Ensure the script is run from the Flutter project root
if [ ! -d "$BASE_DIR" ]; then
  echo "Error: Directory '$BASE_DIR' not found. Run this script from the project root."
  exit 1
fi

FEATURE_DIR="$BASE_DIR/$FEATURE_NAME"

# Prevent overwriting if the feature already exists
if [ -d "$FEATURE_DIR" ]; then
  echo "Error: Feature '$FEATURE_NAME' already exists at '$FEATURE_DIR'."
  exit 1
fi

# Convert snake_case to PascalCase (compatible with macOS BSD awk)
PASCAL_NAME=$(echo "$FEATURE_NAME" | awk -F'_' '{
  for (i=1; i<=NF; i++) {
    printf "%s%s", toupper(substr($i,1,1)), substr($i,2)
  }
  printf "\n"
}')

# 1. Create folder structure
mkdir -p \
  "$FEATURE_DIR/data/mappers" \
  "$FEATURE_DIR/data/models" \
  "$FEATURE_DIR/data/repositories" \
  "$FEATURE_DIR/data/services" \
  "$FEATURE_DIR/domain/models" \
  "$FEATURE_DIR/domain/repositories" \
  "$FEATURE_DIR/domain/use_cases" \
  "$FEATURE_DIR/presentation/screens" \
  "$FEATURE_DIR/presentation/view_models" \
  "$FEATURE_DIR/presentation/widgets"

# 2. Create screen boilerplate file (<feature>_screen.dart)
cat <<EOF > "$FEATURE_DIR/presentation/screens/${FEATURE_NAME}_screen.dart"
import 'package:flutter/material.dart';

class ${PASCAL_NAME}Screen extends StatelessWidget {
  const ${PASCAL_NAME}Screen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('${PASCAL_NAME} Screen'),
      ),
    );
  }
}
EOF

# 3. Create barrel file presentation/screens/index.dart
cat <<EOF > "$FEATURE_DIR/presentation/screens/index.dart"
export '${FEATURE_NAME}_screen.dart';
EOF

# 4. Create empty barrel file domain/index.dart
touch "$FEATURE_DIR/domain/index.dart"

# 5. Create barrel file <feature>/index.dart
cat <<EOF > "$FEATURE_DIR/index.dart"
export 'domain/index.dart';
export 'presentation/screens/index.dart';
EOF

# 6. Register to lib/features/index.dart if not already present
ROOT_INDEX="$BASE_DIR/index.dart"
EXPORT_LINE="export '$FEATURE_NAME/index.dart';"

touch "$ROOT_INDEX"
if ! grep -Fxq "$EXPORT_LINE" "$ROOT_INDEX"; then
  echo "$EXPORT_LINE" >> "$ROOT_INDEX"
fi

# 7. Optional: add .gitkeep to empty folders so Git tracks them
if [ "$WITH_GITKEEP" = true ]; then
  find "$FEATURE_DIR" -type d -empty -exec touch {}/.gitkeep \;
fi

echo "Successfully created feature structure '$FEATURE_NAME' (${PASCAL_NAME}Screen) at $FEATURE_DIR"
echo "Don't forget to add route name and routing"