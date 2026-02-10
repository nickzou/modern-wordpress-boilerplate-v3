<?php
/**
 * Register all custom Gutenberg blocks.
 *
 * Auto-discovers blocks from the theme's blocks/ directory.
 * Each block directory must contain a block.json file.
 */

add_action('init', function () {
    $blocks_dir = get_template_directory() . '/blocks';

    if (!is_dir($blocks_dir)) {
        return;
    }

    foreach (glob($blocks_dir . '/*/block.json') as $block_json) {
        register_block_type(dirname($block_json));
    }
});
