@php
    $class_map = [
        1 => 'text-[32px] font-bold leading-[1.65] mb-4 text-black',
        2 => 'text-[28px] font-bold leading-[1.65] mb-2 text-black',
        3 => 'text-2xl font-bold leading-[1.65] mb-2 text-black',
        4 => 'text-2xl font-normal leading-[1.65] mb-2 text-black',
        5 => 'text-lg font-semibold leading-[1.65] mb-2 text-black',
        6 => 'text-lg font-semibold leading-[1.65] mb-2 text-gray-600',
    ];
    $classes = $class_map[$level] ?? $class_map[2];
@endphp

<h{{ $level }} class="{{ $classes }}">{!! $content !!}</h{{ $level }}>
