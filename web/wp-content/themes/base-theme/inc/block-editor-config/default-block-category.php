<?php
/**
 * Register custom block category for theme blocks.
 */

add_filter('block_categories_all', function (array $categories): array {
    $categories[] = [
        'slug' => 'theme-blocks',
        'title' => 'Theme Blocks',
    ];

    return $categories;
});
