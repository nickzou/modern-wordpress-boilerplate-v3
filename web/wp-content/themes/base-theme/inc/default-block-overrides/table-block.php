<?php
/**
 * Override core/table block with Tailwind classes via Blade template.
 *
 * V3 fix: Fallback to original $block_content when parsing fails.
 */

add_filter('render_block', function (string $block_content, array $block): string {
    if ($block['blockName'] !== 'core/table') {
        return $block_content;
    }

    // Extract thead
    preg_match('/<thead[^>]*>(.*?)<\/thead>/s', $block_content, $thead_matches);
    $thead_content = $thead_matches[1] ?? '';

    // Extract header rows and cells
    $header_cells = [];
    if ($thead_content) {
        preg_match_all('/<tr[^>]*>(.*?)<\/tr>/s', $thead_content, $thead_row_matches);
        foreach (($thead_row_matches[1] ?? []) as $row) {
            preg_match_all('/<th[^>]*>(.*?)<\/th>/s', $row, $th_matches);
            $header_cells[] = $th_matches[1] ?? [];
        }
    }

    // Extract tbody
    preg_match('/<tbody[^>]*>(.*?)<\/tbody>/s', $block_content, $tbody_matches);
    $tbody_content = $tbody_matches[1] ?? '';

    if (!$tbody_content && empty($header_cells)) {
        return $block_content;
    }

    // Extract body rows and cells
    $body_cells = [];
    if ($tbody_content) {
        preg_match_all('/<tr[^>]*>(.*?)<\/tr>/s', $tbody_content, $tbody_row_matches);
        foreach (($tbody_row_matches[1] ?? []) as $row) {
            preg_match_all('/<td[^>]*>(.*?)<\/td>/s', $row, $td_matches);
            $body_cells[] = $td_matches[1] ?? [];
        }
    }

    $has_fixed_layout = !empty($block['attrs']['hasFixedLayout']);

    return blade_string('components.default-blocks.table', [
        'header_cells' => $header_cells,
        'body_cells' => $body_cells,
        'has_fixed_layout' => $has_fixed_layout,
    ]);
}, 10, 2);
