<?php
/**
 * Register navigation menus.
 */

add_action('after_setup_theme', function () {
    register_nav_menus([
        'primary-navigation' => __('Primary Navigation', 'base-theme'),
    ]);
});
