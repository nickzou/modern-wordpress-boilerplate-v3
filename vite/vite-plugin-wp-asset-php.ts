import type { Plugin, Rollup } from 'vite';
import { createHash } from 'node:crypto';
import { packageToHandle, getExternalIds } from './vite-plugin-wp-externals.js';

/**
 * Generates .asset.php files in the format WordPress expects.
 *
 * For each chunk, scans its imports, maps them to WP script handles,
 * and emits an index.asset.php file:
 *
 *   <?php return array('dependencies' => array('wp-blocks', 'wp-element'), 'version' => 'a1b2c3...');
 */
export function wpAssetPhp(): Plugin {
	const externalIds = new Set(getExternalIds());

	return {
		name: 'vite-plugin-wp-asset-php',
		apply: 'build',

		generateBundle(_options: Rollup.NormalizedOutputOptions, bundle: Rollup.OutputBundle) {
			for (const [fileName, chunk] of Object.entries(bundle)) {
				if (chunk.type !== 'chunk' || !chunk.isEntry) {
					continue;
				}

				// Collect WP dependencies from this chunk's imports
				const deps = new Set<string>();

				for (const imported of chunk.imports) {
					if (externalIds.has(imported)) {
						deps.add(packageToHandle(imported));
					}
				}

				// Also check modules used by this chunk
				for (const moduleId of Object.keys(chunk.modules)) {
					for (const ext of externalIds) {
						if (moduleId === ext || moduleId.startsWith(`${ext}/`)) {
							deps.add(packageToHandle(ext));
						}
					}
				}

				// Scan source for import statements to catch externals
				if (chunk.code) {
					for (const ext of externalIds) {
						// Check if external is referenced via its global
						const escaped = ext.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
						if (new RegExp(`["']${escaped}["']`).test(chunk.code)) {
							deps.add(packageToHandle(ext));
						}
					}
				}

				// Generate version hash from chunk content
				const hash = createHash('sha1').update(chunk.code).digest('hex').slice(0, 20);

				// Format dependencies as PHP array
				const depsArray = Array.from(deps)
					.sort()
					.map((d) => `'${d}'`)
					.join(', ');

				const phpContent = `<?php return array('dependencies' => array(${depsArray}), 'version' => '${hash}');\n`;

				// Emit the .asset.php file next to the JS file
				const assetFileName = fileName.replace(/\.js$/, '.asset.php');

				this.emitFile({
					type: 'asset',
					fileName: assetFileName,
					source: phpContent,
				});
			}
		},
	};
}
