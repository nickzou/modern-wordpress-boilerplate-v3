<?php
/**
 * Override core/list block with Tailwind classes via Blade template.
 *
 * V3 fix: Fallback to original $block_content when regex parsing fails.
 */

add_filter('render_block', function (string $block_content, array $block): string {
    if ($block['blockName'] !== 'core/list') {
        return $block_content;
    }

    $is_ordered = !empty($block['attrs']['ordered']);

    // Extract list items
    $tag = $is_ordered ? 'ol' : 'ul';
    preg_match("/<{$tag}[^>]*>(.*?)<\/{$tag}>/s", $block_content, $matches);
    $list_content = $matches[1] ?? null;

    if ($list_content === null) {
        return $block_content;
    }

    preg_match_all('/<li[^>]*>(.*?)<\/li>/s', $list_content, $item_matches);
    $items = $item_matches[1] ?? [];

    if (empty($items)) {
        return $block_content;
    }

    return blade_string('components.default-blocks.list', [
        'is_ordered' => $is_ordered,
        'items' => $items,
    ]);
}, 10, 2);
