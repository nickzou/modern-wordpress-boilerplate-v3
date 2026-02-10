@extends('base.base')

@section('content')
    <main class="mx-auto max-w-4xl px-4 py-8">
        <h1 class="mb-8 text-3xl font-bold">{{ $site_name }}</h1>

        @if (!empty($posts))
            @foreach ($posts as $post)
                <article class="mb-8">
                    <h2 class="mb-2 text-xl font-semibold">
                        <a href="{{ get_permalink($post) }}">{{ $post->post_title }}</a>
                    </h2>
                    <p class="text-gray-600">{{ wp_trim_words($post->post_content, 40) }}</p>
                </article>
            @endforeach
        @else
            <p>No posts found.</p>
        @endif
    </main>
@endsection
