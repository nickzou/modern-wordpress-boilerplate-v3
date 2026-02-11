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

// Auto-include all PHP files in inc/
foreach (glob(__DIR__ . '/inc/*.php') as $file) {
    require_once $file;
}

// Auto-include subdirectories
foreach (glob(__DIR__ . '/inc/**/*.php') as $file) {
    require_once $file;
}
