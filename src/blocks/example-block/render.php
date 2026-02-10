<?php
/**
 * Server-side render template for the Example Block.
 *
 * @var array    $attributes Block attributes.
 * @var string   $content    Block inner content.
 * @var WP_Block $block      Block instance.
 */

$heading = $attributes['heading'] ?? '';
$text = $attributes['content'] ?? '';
?>

<div <?php echo get_block_wrapper_attributes(['class' => 'p-6 border border-gray-200 rounded-lg']); ?>>
    <?php if ($heading) : ?>
        <h3 class="text-xl font-bold mb-2"><?php echo wp_kses_post($heading); ?></h3>
    <?php endif; ?>
    <?php if ($text) : ?>
        <p class="text-base text-gray-600"><?php echo wp_kses_post($text); ?></p>
    <?php endif; ?>
</div>
