<header class="border-b border-gray-200 bg-white" x-data>
    <div class="mx-auto flex max-w-6xl items-center justify-between px-4 py-4">
        <a href="{{ $home_url }}" class="text-xl font-bold">{{ $site_name }}</a>

        {{-- Mobile menu button --}}
        <button
            @click="$store.mobile.open = !$store.mobile.open"
            class="flex h-10 w-10 items-center justify-center lg:hidden"
            aria-label="Toggle menu"
        >
            <div class="relative h-5 w-5">
                <span
                    class="absolute block h-0.5 w-5 bg-gray-800 transition-all duration-200"
                    :class="$store.mobile.open ? 'rotate-45 translate-y-2' : 'translate-y-0.5'"
                ></span>
                <span
                    class="absolute top-2 block h-0.5 w-5 bg-gray-800 transition-all duration-200"
                    :class="$store.mobile.open ? 'opacity-0' : 'opacity-100'"
                ></span>
                <span
                    class="absolute block h-0.5 w-5 bg-gray-800 transition-all duration-200"
                    :class="$store.mobile.open ? '-rotate-45 translate-y-2' : 'translate-y-3.5'"
                ></span>
            </div>
        </button>

        {{-- Desktop nav --}}
        @if ($menus->primary_navigation)
            <nav class="hidden lg:block">
                <ul class="flex gap-6">
                    @foreach ($menus->primary_navigation as $item)
                        <li>
                            <a href="{{ $item->url }}" class="text-gray-700 hover:text-black transition-colors">
                                {{ $item->title }}
                            </a>
                        </li>
                    @endforeach
                </ul>
            </nav>
        @endif
    </div>

    {{-- Mobile nav --}}
    @if ($menus->primary_navigation)
        <nav x-show="$store.mobile.open" x-cloak class="border-t border-gray-200 lg:hidden">
            <ul class="px-4 py-2">
                @foreach ($menus->primary_navigation as $item)
                    <li>
                        <a href="{{ $item->url }}" class="block py-2 text-gray-700 hover:text-black">
                            {{ $item->title }}
                        </a>
                    </li>
                @endforeach
            </ul>
        </nav>
    @endif
</header>
