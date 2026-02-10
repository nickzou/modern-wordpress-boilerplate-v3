<?php
/**
 * Override core/heading block with Tailwind classes via Blade template.
 *
 * V3 fix: Fallback to original $block_content when regex parsing fails.
 * V3 fix: Classes defined only in Blade template (no duplication).
 */

add_filter('render_block', function (string $block_content, array $block): string {
    if ($block['blockName'] !== 'core/heading') {
        return $block_content;
    }

    $level = $block['attrs']['level'] ?? 2;

    // Extract heading content
    preg_match('/<h\d[^>]*>(.*?)<\/h\d>/s', $block_content, $matches);
    $content = $matches[1] ?? null;

    // Fallback to original content if parsing fails
    if ($content === null) {
        return $block_content;
    }

    return blade_string('components.default-blocks.heading', [
        'level' => $level,
        'content' => $content,
    ]);
}, 10, 2);
