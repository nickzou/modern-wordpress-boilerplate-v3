@php
    $classes = 'text-base leading-[1.65] mb-4 text-black [&_a]:text-gray-400 [&_a]:duration-200 [&_a]:ease-in-out [&_a]:hover:text-gray-600';

    if ($alignment === 'center') {
        $classes .= ' text-center';
    } elseif ($alignment === 'right') {
        $classes .= ' text-right';
    }
@endphp

<p class="{{ $classes }}">{!! $content !!}</p>
