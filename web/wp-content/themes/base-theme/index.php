<?php
/**
 * Main template file.
 *
 * This file is required by WordPress but rendering is handled by BladeOne.
 * All templates are in the views/ directory.
 */

blade('index', [
    'posts' => have_posts() ? get_posts(['post_type' => 'post', 'posts_per_page' => 10]) : [],
]);
