<?php
/**
 * Override core/columns and core/column blocks with Tailwind classes via Blade templates.
 *
 * V3 fix: Fallback to original $block_content when parsing fails.
 * V3 fix: Classes defined only in Blade templates (no duplication).
 */

// Columns container
add_filter('render_block', function (string $block_content, array $block): string {
    if ($block['blockName'] !== 'core/columns') {
        return $block_content;
    }

    $dom = new DOMDocument();
    libxml_use_internal_errors(true);
    $dom->loadHTML('<?xml encoding="utf-8" ?>' . $block_content, LIBXML_HTML_NOIMPLIED | LIBXML_HTML_NODEFDTD);
    libxml_clear_errors();

    $xpath = new DOMXPath($dom);
    $columnsDiv = $xpath->query('//div[contains(@class, "wp-block-columns")]')->item(0);

    if (!$columnsDiv) {
        return $block_content;
    }

    $content = '';
    foreach ($columnsDiv->childNodes as $child) {
        $content .= $dom->saveHTML($child);
    }

    $alignment = $block['attrs']['align'] ?? null;
    $verticalAlignment = $block['attrs']['verticalAlignment'] ?? null;

    return blade_string('components.default-blocks.columns', [
        'content' => $content,
        'alignment' => $alignment,
        'vertical_alignment' => $verticalAlignment,
    ]);
}, 10, 2);

// Individual column
add_filter('render_block', function (string $block_content, array $block): string {
    if ($block['blockName'] !== 'core/column') {
        return $block_content;
    }

    $dom = new DOMDocument();
    libxml_use_internal_errors(true);
    $dom->loadHTML('<?xml encoding="utf-8" ?>' . $block_content, LIBXML_HTML_NOIMPLIED | LIBXML_HTML_NODEFDTD);
    libxml_clear_errors();

    $xpath = new DOMXPath($dom);
    $columnDiv = $xpath->query('//div[contains(@class, "wp-block-column")]')->item(0);

    if (!$columnDiv) {
        return $block_content;
    }

    $content = '';
    foreach ($columnDiv->childNodes as $child) {
        $content .= $dom->saveHTML($child);
    }

    $width = $block['attrs']['width'] ?? null;

    return blade_string('components.default-blocks.column', [
        'content' => $content,
        'width' => $width,
    ]);
}, 10, 2);
