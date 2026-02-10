@php
    $classes = 'flex flex-col gap-6 mb-6 md:flex-row md:flex-wrap';

    if ($alignment === 'center') {
        $classes .= ' justify-center';
    } elseif ($alignment === 'right') {
        $classes .= ' justify-end';
    }

    if ($alignment === 'full' || $alignment === 'wide') {
        $classes .= ' w-full';
    }

    if ($vertical_alignment === 'center') {
        $classes .= ' items-center';
    } elseif ($vertical_alignment === 'bottom') {
        $classes .= ' items-end';
    } else {
        $classes .= ' items-start';
    }
@endphp

<div class="{{ $classes }}">
    {!! $content !!}
</div>
