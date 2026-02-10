/**
 * Example interactive island — Search Widget.
 *
 * Each island bundles its own React instance.
 * It mounts onto a specific DOM element and doesn't interfere with Alpine.js.
 *
 * Usage in PHP/Blade:
 *   <div id="search-widget" data-props='<?= json_encode(['placeholder' => 'Search...']) ?>'></div>
 *
 * Add as a Vite entry in vite.config.ts:
 *   'js/islands/search-widget': 'src/js/islands/search-widget.tsx',
 */

import { createRoot } from 'react-dom/client';
import { useState } from 'react';

interface SearchWidgetProps {
	placeholder?: string;
}

function SearchWidget({ placeholder = 'Search...' }: SearchWidgetProps) {
	const [query, setQuery] = useState('');
	const [results, setResults] = useState<string[]>([]);
	const [loading, setLoading] = useState(false);

	async function handleSearch(value: string) {
		setQuery(value);

		if (value.length < 3) {
			setResults([]);
			return;
		}

		setLoading(true);

		try {
			const response = await fetch(`/wp-json/wp/v2/search?search=${encodeURIComponent(value)}`);
			const data = await response.json();
			setResults(data.map((item: { title: string }) => item.title));
		} catch {
			setResults([]);
		} finally {
			setLoading(false);
		}
	}

	return (
		<div className="search-widget">
			<input
				type="text"
				value={query}
				onChange={(e) => handleSearch(e.target.value)}
				placeholder={placeholder}
				className="w-full rounded border border-gray-300 px-4 py-2"
			/>
			{loading && <p className="mt-2 text-sm text-gray-500">Searching...</p>}
			{results.length > 0 && (
				<ul className="mt-2 rounded border border-gray-200 bg-white">
					{results.map((result, i) => (
						<li key={i} className="border-b border-gray-100 px-4 py-2 last:border-0">
							{result}
						</li>
					))}
				</ul>
			)}
		</div>
	);
}

// Hydrate the island
const el = document.getElementById('search-widget');
if (el) {
	const props = JSON.parse(el.dataset.props || '{}');
	createRoot(el).render(<SearchWidget {...props} />);
}
