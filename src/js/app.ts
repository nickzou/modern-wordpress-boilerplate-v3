import type Alpine from 'alpinejs';

// Import Alpine.js (bundled, not CDN)
import AlpineJS from 'alpinejs';

declare global {
	interface Window {
		Alpine: typeof Alpine;
	}
}

// Make Alpine available globally for debugging
window.Alpine = AlpineJS;

// Stores
AlpineJS.store('mobile', { open: false });

// Components
AlpineJS.data('accordion', () => ({
	open: false,
	toggle() {
		this.open = !this.open;
	},
}));

// Start Alpine
AlpineJS.start();
