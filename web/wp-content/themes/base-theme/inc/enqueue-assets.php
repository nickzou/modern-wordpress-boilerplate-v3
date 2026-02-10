<?php
/**
 * Asset enqueuing with Vite manifest support.
 *
 * In development: loads assets from Vite dev server (HMR).
 * In production: loads from built manifest.json.
 */

/**
 * Check if Vite dev server is running.
 */
function is_vite_dev(): bool
{
    return defined('WP_DEBUG') && WP_DEBUG
        && file_exists(get_template_directory() . '/hot');
}

/**
 * Get the Vite dev server URL from the hot file.
 */
function get_vite_dev_url(): string
{
    return trim(file_get_contents(get_template_directory() . '/hot'));
}

/**
 * Read the Vite manifest and return the built file path for an entry.
 */
function vite_asset(string $entry): string
{
    static $manifest = null;

    if ($manifest === null) {
        $manifest_path = get_template_directory() . '/.vite/manifest.json';
        if (file_exists($manifest_path)) {
            $manifest = json_decode(file_get_contents($manifest_path), true);
        } else {
            $manifest = [];
        }
    }

    if (isset($manifest[$entry]['file'])) {
        return get_template_directory_uri() . '/' . $manifest[$entry]['file'];
    }

    return '';
}

/**
 * Enqueue frontend assets.
 */
function enqueue_theme_assets(): void
{
    if (is_vite_dev()) {
        $dev_url = get_vite_dev_url();

        // Vite client for HMR
        wp_enqueue_script('vite-client', $dev_url . '/@vite/client', [], null);

        // Frontend CSS (Tailwind)
        wp_enqueue_style('frontend-css', $dev_url . '/src/css/frontend.css', [], null);

        // Custom CSS
        wp_enqueue_style('custom-css', $dev_url . '/src/css/custom/styles.css', [], null);

        // Alpine.js app
        wp_enqueue_script('app', $dev_url . '/src/js/app.ts', [], null);

        // Set module type for Vite scripts
        add_filter('script_loader_tag', function ($tag, $handle) {
            if (in_array($handle, ['vite-client', 'app'])) {
                return str_replace('<script ', '<script type="module" ', $tag);
            }
            return $tag;
        }, 10, 2);
    } else {
        // Production: load from manifest
        $theme_dir = get_template_directory();
        $theme_uri = get_template_directory_uri();

        // Frontend CSS
        $frontend_css = vite_asset('src/css/frontend.css');
        if ($frontend_css) {
            wp_enqueue_style('frontend-css', $frontend_css, [], null);
        }

        // Custom CSS
        $custom_css = vite_asset('src/css/custom/styles.css');
        if ($custom_css) {
            wp_enqueue_style('custom-css', $custom_css, ['frontend-css'], null);
        }

        // Alpine.js app
        $app_js = vite_asset('src/js/app.ts');
        if ($app_js) {
            wp_enqueue_script('app', $app_js, [], null, true);
        }
    }
}
add_action('wp_enqueue_scripts', 'enqueue_theme_assets');

/**
 * Enqueue block editor assets (admin Tailwind with tw: prefix).
 */
function enqueue_block_editor_assets(): void
{
    if (is_vite_dev()) {
        $dev_url = get_vite_dev_url();
        wp_enqueue_style('admin-css', $dev_url . '/src/css/admin.css', [], null);
    } else {
        $admin_css = vite_asset('src/css/admin.css');
        if ($admin_css) {
            wp_enqueue_style('admin-css', $admin_css, [], null);
        }
    }
}
add_action('enqueue_block_editor_assets', 'enqueue_block_editor_assets');
