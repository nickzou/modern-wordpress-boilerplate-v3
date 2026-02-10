import { readdirSync, existsSync, copyFileSync, mkdirSync } from 'node:fs';
import { resolve, join } from 'node:path';

export interface BlockEntry {
	name: string;
	dir: string;
	entry: string;
	hasStyle: boolean;
}

/**
 * Scan src/blocks/ for directories containing block.json files.
 * Returns an array of block entries with metadata.
 */
export function getBlockEntries(srcDir: string): BlockEntry[] {
	const blocksPath = resolve(srcDir);
	const entries: BlockEntry[] = [];

	if (!existsSync(blocksPath)) {
		return entries;
	}

	const dirs = readdirSync(blocksPath, { withFileTypes: true }).filter((d) => d.isDirectory());

	for (const dir of dirs) {
		const blockJsonPath = join(blocksPath, dir.name, 'block.json');
		const editorPath = join(blocksPath, dir.name, 'editor.tsx');
		const stylePath = join(blocksPath, dir.name, 'style.css');

		if (existsSync(blockJsonPath) && existsSync(editorPath)) {
			entries.push({
				name: dir.name,
				dir: join(blocksPath, dir.name),
				entry: editorPath,
				hasStyle: existsSync(stylePath),
			});
		}
	}

	return entries;
}

/**
 * Copy block.json and render.php from source to build output directory.
 */
export function copyBlockStaticFiles(srcDir: string, destDir: string): void {
	mkdirSync(destDir, { recursive: true });

	const filesToCopy = ['block.json', 'render.php'];

	for (const file of filesToCopy) {
		const src = join(srcDir, file);
		const dest = join(destDir, file);

		if (existsSync(src)) {
			copyFileSync(src, dest);
		}
	}
}
