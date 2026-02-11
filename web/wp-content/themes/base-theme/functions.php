<?php
/**
 * Theme functions and definitions.
 *
 * Uses a flat auto-include pattern: all PHP files in inc/ are loaded automatically.
 * Subdirectories are also included recursively.
 */

// Load translations at the correct time (WordPress 6.7+)
add_action('after_setup_theme', function () {
    load_theme_textdomain('base-theme', get_template_directory() . '/languages');
});

// Composer autoload (BladeOne)
if (file_exists(__DIR__ . '/vendor/autoload.php')) {
    require_once __DIR__ . '/vendor/autoload.php';
}

// Auto-include all PHP files in inc/ (recursive)
$incDir = new RecursiveDirectoryIterator(__DIR__ . '/inc', RecursiveDirectoryIterator::SKIP_DOTS);
$incFiles = new RecursiveIteratorIterator($incDir);
foreach ($incFiles as $file) {
    if ($file->getExtension() === 'php') {
        require_once $file->getPathname();
    }
}
