<?php
/**
 * BladeOne template engine setup.
 *
 * Provides blade() and blade_string() helper functions for rendering Blade templates.
 * Custom directives: @wphead, @wpfooter, @wpbodyopen, @content, @pagination, @asset, @svg
 */

use eftec\bladeone\BladeOne;

function get_blade_instance(): BladeOne
{
    static $blade = null;

    if ($blade !== null) {
        return $blade;
    }

    $theme_dir = get_template_directory();
    $views = "$theme_dir/views";
    $cache = "$theme_dir/cache";

    if (!file_exists($cache)) {
        mkdir($cache, 0755, true);
    }

    // BladeOne mode: 0=fast, 1=forced, 5=debug
    $mode = (defined('WP_DEBUG') && WP_DEBUG) ? 5 : 0;

    $blade = new BladeOne($views, $cache, $mode);

    // WordPress hook directives
    $blade->directive('wphead', function () {
        return '<?php wp_head(); ?>';
    });

    $blade->directive('wpfooter', function () {
        return '<?php wp_footer(); ?>';
    });

    $blade->directive('wpbodyopen', function () {
        return '<?php if (function_exists("wp_body_open")) { wp_body_open(); } ?>';
    });

    $blade->directive('content', function () {
        return '<?php the_content(); ?>';
    });

    $blade->directive('pagination', function () {
        return "<?php
            echo '<div class=\"flex items-center justify-center lg:justify-end\">';
            echo get_the_posts_pagination([
                'type' => 'plain',
                'prev_text' => 'Prev',
                'next_text' => 'Next',
            ]);
            echo '</div>';
        ?>";
    });

    $blade->directive('asset', function ($name) {
        return "<?php echo get_template_directory_uri() . '/' . $name; ?>";
    });

    $blade->directive('svg', function ($name) {
        return "<?php echo file_get_contents(get_template_directory() . '/' . $name); ?>";
    });

    return $blade;
}

/**
 * Render a Blade template with global WordPress data merged in.
 */
function blade(string $template, array $data = []): void
{
    $globals = [
        'language_attributes' => get_language_attributes(),
        'charset' => get_bloginfo('charset'),
        'site_name' => get_bloginfo('name'),
        'site_description' => get_bloginfo('description'),
        'site_url' => get_bloginfo('url'),
        'template_directory_uri' => get_template_directory_uri(),
        'home_url' => home_url('/'),
        'menus' => (object) [
            'primary_navigation' => wp_get_nav_menu_items('primary-navigation'),
        ],
        'body_class' => implode(' ', get_body_class()),
        'copyright_year' => date('Y'),
    ];

    $merged = array_merge($globals, $data);

    try {
        echo get_blade_instance()->run($template, $merged);
    } catch (Exception $e) {
        if (defined('WP_DEBUG') && WP_DEBUG) {
            echo 'Template error: ' . esc_html($e->getMessage());
        }
    }
}

/**
 * Return a rendered Blade template as a string (for use in filters).
 */
function blade_string(string $template, array $data = []): string
{
    $globals = [
        'language_attributes' => get_language_attributes(),
        'charset' => get_bloginfo('charset'),
        'site_name' => get_bloginfo('name'),
        'site_description' => get_bloginfo('description'),
        'site_url' => get_bloginfo('url'),
        'template_directory_uri' => get_template_directory_uri(),
        'home_url' => home_url('/'),
        'body_class' => implode(' ', get_body_class()),
        'copyright_year' => date('Y'),
    ];

    $merged = array_merge($globals, $data);

    try {
        return get_blade_instance()->run($template, $merged);
    } catch (Exception $e) {
        if (defined('WP_DEBUG') && WP_DEBUG) {
            return 'Template error: ' . esc_html($e->getMessage());
        }
        return '';
    }
}
