@php
    $classes = $width ? 'min-w-0' : 'flex-1 min-w-0';
    $style = $width ? "flex: 0 0 {$width};" : null;
@endphp

<div class="{{ $classes }}" @if ($style) style="{{ $style }}" @endif>
    {!! $content !!}
</div>
