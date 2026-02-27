import { defineConfig } from 'vite';
import tailwindcss from '@tailwindcss/vite';
import { resolve } from 'node:path';
import { writeFileSync, unlinkSync, readFileSync, readdirSync, existsSync } from 'node:fs';

const themeDir = 'web/wp-content/themes/testtheme';

export default defineConfig({
	plugins: [
		tailwindcss(),
		{
			// Clean old hashed build artifacts before each build
			name: 'vite-plugin-clean-build',
			apply: 'build',
			buildStart() {
				for (const dir of ['css', 'js']) {
					const fullDir = resolve(themeDir, dir);
					if (!existsSync(fullDir)) continue;
					for (const file of readdirSync(fullDir)) {
						// Only remove files with a hash pattern (name-XXXXXXXX.ext)
						if (/-[a-zA-Z0-9_-]{8,}\.\w+$/.test(file)) {
							unlinkSync(resolve(fullDir, file));
						}
					}
				}
			},
		},
		{
			// Write a "hot" file when dev server starts, remove on close
			name: 'vite-plugin-wp-hot-file',
			configureServer(server) {
				const hotFile = resolve(themeDir, 'hot');

				server.httpServer?.once('listening', () => {
					const address = server.httpServer?.address();
					const protocol = server.config.server.https ? 'https' : 'http';
					const host = typeof address === 'object' && address ? address.address : 'localhost';
					const port = typeof address === 'object' && address ? address.port : 5174;

					// Use DDEV URL if available, otherwise localhost
					const origin = process.env.DDEV_PRIMARY_URL
						? `${process.env.DDEV_PRIMARY_URL}:${port}`
						: `${protocol}://${host === '::' || host === '0.0.0.0' ? 'localhost' : host}:${port}`;

					writeFileSync(hotFile, origin);
				});

				server.httpServer?.once('close', () => {
					try {
						unlinkSync(hotFile);
					} catch {
						// File may already be removed
					}
				});
			},
		},
		{
			// Rewrite absolute font URLs in built CSS to be relative
			name: 'vite-plugin-relative-font-urls',
			apply: 'build',
			enforce: 'post',
			closeBundle() {
				const cssDir = resolve(themeDir, 'css');
				if (!existsSync(cssDir)) return;
				const cssFiles = readdirSync(cssDir)
					.filter((f) => f.endsWith('.css'))
					.map((f) => resolve(cssDir, f));
				for (const cssFile of cssFiles) {
					try {
						let content = readFileSync(cssFile, 'utf-8');
						// Rewrite url(/fonts/...) to url(../fonts/...)
						const updated = content.replace(
							/url\(\/fonts\//g,
							'url(../fonts/',
						);
						if (updated !== content) {
							writeFileSync(cssFile, updated);
						}
					} catch {
						// File may not exist
					}
				}
			},
		},
	],
	build: {
		outDir: themeDir,
		emptyOutDir: false,
		manifest: true,
		rollupOptions: {
			input: {
				'js/app': 'src/js/app.ts',
				'css/frontend': 'src/css/frontend.css',
				'css/admin': 'src/css/admin.css',
				'css/custom': 'src/css/custom/styles.css',
			},
			output: {
				entryFileNames: '[name]-[hash].js',
				chunkFileNames: 'js/chunks/[name]-[hash].js',
				assetFileNames: (assetInfo) => {
					if (assetInfo.names?.[0]?.match(/\.(?:woff2?|ttf|otf|eot)$/)) {
						return 'fonts/[name][extname]';
					}
					return '[name]-[hash][extname]';
				},
			},
		},
	},
	server: {
		host: '0.0.0.0',
		port: 5174,
		strictPort: true,
		cors: true,
		origin: process.env.DDEV_PRIMARY_URL
			? `${process.env.DDEV_PRIMARY_URL}:5174`
			: 'http://localhost:5174',
	},
});
