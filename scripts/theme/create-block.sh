#!/bin/bash
#
# Create a new Gutenberg block scaffold.
#
# Usage:
#   npm run create:block -- my-block-name
#   npm run create:block -- my-block-name --title "My Block" --category "theme-blocks"
#
# Creates:
#   src/blocks/<name>/block.json
#   src/blocks/<name>/editor.tsx
#   src/blocks/<name>/render.php
#   src/blocks/<name>/style.css

set -euo pipefail

# Defaults
NAMESPACE="theme"
CATEGORY="theme-blocks"
TEXTDOMAIN="base-theme"
DESCRIPTION=""
ICON="smiley"
VERSION="1.0.0"
API_VERSION="3"

# First positional argument is the block name
BLOCK_NAME="${1:?Usage: create-block.sh <block-name> [--title \"Title\"] [--category \"cat\"]}"
shift

# Parse optional flags
TITLE=""
while [[ $# -gt 0 ]]; do
    case "$1" in
        --title) TITLE="$2"; shift 2 ;;
        --category) CATEGORY="$2"; shift 2 ;;
        --namespace) NAMESPACE="$2"; shift 2 ;;
        --description) DESCRIPTION="$2"; shift 2 ;;
        --icon) ICON="$2"; shift 2 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

# Generate title from block name if not provided
if [ -z "$TITLE" ]; then
    TITLE=$(echo "$BLOCK_NAME" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2)}1')
fi

# Pascal case for component name
COMPONENT_NAME=$(echo "$BLOCK_NAME" | awk -F- '{for(i=1;i<=NF;i++) printf "%s", toupper(substr($i,1,1)) substr($i,2)}')

BLOCK_DIR="src/blocks/$BLOCK_NAME"

# Check if block already exists
if [ -d "$BLOCK_DIR" ]; then
    echo "Error: Block '$BLOCK_NAME' already exists at $BLOCK_DIR"
    exit 1
fi

# Portable in-place sed (macOS requires -i '', GNU sed requires -i)
sedi() {
	if [[ "$OSTYPE" == darwin* ]]; then
		sed -i '' "$@"
	else
		sed -i "$@"
	fi
}

mkdir -p "$BLOCK_DIR"

# block.json
cat > "$BLOCK_DIR/block.json" << EOF
{
  "\$schema": "https://schemas.wp.org/trunk/block.json",
  "apiVersion": $API_VERSION,
  "name": "$NAMESPACE/$BLOCK_NAME",
  "version": "$VERSION",
  "title": "$TITLE",
  "category": "$CATEGORY",
  "description": "$DESCRIPTION",
  "supports": { "html": false },
  "textdomain": "$TEXTDOMAIN",
  "editorScript": "file:./index.js",
  "render": "file:./render.php",
  "style": "file:./style-index.css"
}
EOF

# editor.tsx
cat > "$BLOCK_DIR/editor.tsx" << EOF
import { registerBlockType } from '@wordpress/blocks';
import { useBlockProps } from '@wordpress/block-editor';

import metadata from './block.json';

registerBlockType(metadata.name, {
	edit() {
		const blockProps = useBlockProps({
			className: 'tw:p-6',
		});

		return (
			<div {...blockProps}>
				<p>$TITLE — Edit Component</p>
			</div>
		);
	},

	save() {
		return null;
	},
});
EOF

# render.php
cat > "$BLOCK_DIR/render.php" << 'PHPEOF'
<?php
/**
 * Server-side render template.
 *
 * @var array    $attributes Block attributes.
 * @var string   $content    Block inner content.
 * @var WP_Block $block      Block instance.
 */
?>

<div <?php echo get_block_wrapper_attributes(['class' => 'p-6']); ?>>
    <p>BLOCK_TITLE_PLACEHOLDER — Frontend</p>
</div>
PHPEOF

# Replace placeholder in render.php
sedi "s/BLOCK_TITLE_PLACEHOLDER/$TITLE/g" "$BLOCK_DIR/render.php"

# style.css
cat > "$BLOCK_DIR/style.css" << EOF
/**
 * $TITLE — Frontend styles.
 * Only loaded on pages where this block is used.
 */
EOF

echo "Block '$BLOCK_NAME' created at $BLOCK_DIR"
echo ""
echo "Files created:"
echo "  $BLOCK_DIR/block.json"
echo "  $BLOCK_DIR/editor.tsx"
echo "  $BLOCK_DIR/render.php"
echo "  $BLOCK_DIR/style.css"
echo ""
echo "Run 'npm run build:blocks' to compile."
