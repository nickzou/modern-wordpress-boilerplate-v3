/**
 * Block build orchestrator.
 *
 * Runs sequential per-block Vite builds, each producing an IIFE bundle
 * with WordPress externals and .asset.php dependency files.
 *
 * Usage:
 *   tsx vite.blocks.config.ts           (one-time build)
 *   tsx --watch vite.blocks.config.ts   (watch mode via tsx)
 */

import { build } from 'vite';
import react from '@vitejs/plugin-react';
import { wpExternals, resolveGlobal } from './vite/vite-plugin-wp-externals.js';
import { wpAssetPhp } from './vite/vite-plugin-wp-asset-php.js';
import { getBlockEntries, copyBlockStaticFiles } from './vite/vite-plugin-wp-blocks.js';

const themeDir = 'web/wp-content/themes/base-theme';

async function buildBlocks() {
	const blocks = getBlockEntries('src/blocks');

	if (blocks.length === 0) {
		console.log('No blocks found in src/blocks/');
		return;
	}

	console.log(`Building ${blocks.length} block(s)...`);

	for (const block of blocks) {
		console.log(`  Building: ${block.name}`);

		await build({
			configFile: false,
			plugins: [react({ jsxRuntime: 'automatic' }), wpExternals(), wpAssetPhp()],
			build: {
				lib: {
					entry: block.entry,
					formats: ['iife'],
					name: block.name.replace(/-./g, (m) => m[1].toUpperCase()),
					fileName: () => 'index.js',
				},
				outDir: `${themeDir}/blocks/${block.name}`,
				emptyOutDir: true,
				cssCodeSplit: false,
				rollupOptions: {
					output: {
						globals(id: string) {
							return resolveGlobal(id) ?? id;
						},
						assetFileNames: '[name][extname]',
					},
				},
			},
			logLevel: 'warn',
		});

		// Copy block.json and render.php to output directory
		copyBlockStaticFiles(block.dir, `${themeDir}/blocks/${block.name}`);

		console.log(`  Done: ${block.name}`);
	}

	console.log('All blocks built successfully.');
}

buildBlocks().catch((err) => {
	console.error('Block build failed:', err);
	process.exit(1);
});
