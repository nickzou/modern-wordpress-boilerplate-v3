import type { Plugin } from 'vite';

/**
 * WordPress package → window global mapping.
 *
 * Uses the same logic as @wordpress/dependency-extraction-webpack-plugin
 * but implemented directly to avoid pulling in webpack dependencies at runtime.
 */

const WP_EXTERNALS: Record<string, string | string[]> = {
	// React
	react: 'React',
	'react-dom': 'ReactDOM',
	'react-dom/client': 'ReactDOM',
	'react/jsx-runtime': 'ReactJSXRuntime',

	// jQuery / Lodash
	jquery: 'jQuery',
	lodash: 'lodash',
	'lodash-es': 'lodash',

	// WordPress packages
	'@wordpress/a11y': ['wp', 'a11y'],
	'@wordpress/api-fetch': ['wp', 'apiFetch'],
	'@wordpress/block-editor': ['wp', 'blockEditor'],
	'@wordpress/blocks': ['wp', 'blocks'],
	'@wordpress/blob': ['wp', 'blob'],
	'@wordpress/components': ['wp', 'components'],
	'@wordpress/compose': ['wp', 'compose'],
	'@wordpress/core-data': ['wp', 'coreData'],
	'@wordpress/data': ['wp', 'data'],
	'@wordpress/date': ['wp', 'date'],
	'@wordpress/deprecated': ['wp', 'deprecated'],
	'@wordpress/dom': ['wp', 'dom'],
	'@wordpress/dom-ready': ['wp', 'domReady'],
	'@wordpress/element': ['wp', 'element'],
	'@wordpress/hooks': ['wp', 'hooks'],
	'@wordpress/html-entities': ['wp', 'htmlEntities'],
	'@wordpress/i18n': ['wp', 'i18n'],
	'@wordpress/is-shallow-equal': ['wp', 'isShallowEqual'],
	'@wordpress/keycodes': ['wp', 'keycodes'],
	'@wordpress/notices': ['wp', 'notices'],
	'@wordpress/plugins': ['wp', 'plugins'],
	'@wordpress/preferences': ['wp', 'preferences'],
	'@wordpress/primitives': ['wp', 'primitives'],
	'@wordpress/rich-text': ['wp', 'richText'],
	'@wordpress/server-side-render': ['wp', 'serverSideRender'],
	'@wordpress/url': ['wp', 'url'],
	'@wordpress/viewport': ['wp', 'viewport'],
	'@wordpress/wordcount': ['wp', 'wordcount'],
};

/**
 * Packages that should NOT be externalized even though they're @wordpress/*.
 * These are build-time only and don't exist as window globals.
 */
const BUNDLED_PACKAGES = new Set(['@wordpress/icons', '@wordpress/interface']);

/**
 * Convert a package name to its WordPress script handle.
 * e.g. '@wordpress/block-editor' → 'wp-block-editor'
 *      'react' → 'react'
 *      'react-dom' → 'react-dom'
 */
export function packageToHandle(pkg: string): string {
	if (pkg.startsWith('@wordpress/')) {
		return `wp-${pkg.slice('@wordpress/'.length)}`;
	}
	// react, react-dom, jquery, lodash etc.
	return pkg;
}

/**
 * Resolve a package name to its window global string.
 * Returns undefined if the package should be bundled.
 */
export function resolveGlobal(id: string): string | undefined {
	if (BUNDLED_PACKAGES.has(id)) {
		return undefined;
	}

	const global = WP_EXTERNALS[id];
	if (!global) {
		return undefined;
	}

	if (Array.isArray(global)) {
		return global.join('.');
	}
	return global;
}

/**
 * Get all externalized package IDs.
 */
export function getExternalIds(): string[] {
	return Object.keys(WP_EXTERNALS);
}

/**
 * Vite/Rollup plugin that externalizes WordPress packages.
 */
export function wpExternals(): Plugin {
	return {
		name: 'vite-plugin-wp-externals',
		enforce: 'pre',

		config() {
			return {
				build: {
					rollupOptions: {
						external(id: string) {
							// Don't externalize bundled packages
							if (BUNDLED_PACKAGES.has(id)) {
								return false;
							}
							return id in WP_EXTERNALS;
						},
						output: {
							globals(id: string) {
								const global = WP_EXTERNALS[id];
								if (Array.isArray(global)) {
									return global.join('.');
								}
								return global ?? id;
							},
						},
					},
				},
			};
		},
	};
}
