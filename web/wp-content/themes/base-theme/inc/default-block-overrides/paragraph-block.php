<?php
/**
 * Override core/paragraph block with Tailwind classes via Blade template.
 *
 * V3 fix: Fallback to original $block_content when regex parsing fails.
 * V3 fix: Classes defined only in Blade template (no duplication).
 */

add_filter('render_block', function (string $block_content, array $block): string {
    if ($block['blockName'] !== 'core/paragraph') {
        return $block_content;
    }

    // Extract paragraph content
    preg_match('/<p[^>]*>(.*?)<\/p>/s', $block_content, $matches);
    $content = $matches[1] ?? null;

    // Fallback to original content if parsing fails
    if ($content === null) {
        return $block_content;
    }

    $alignment = $block['attrs']['align'] ?? null;

    return blade_string('components.default-blocks.paragraph', [
        'content' => $content,
        'alignment' => $alignment,
    ]);
}, 10, 2);
