import { defineConfig } from 'vite';
import tailwindcss from '@tailwindcss/vite';
import { resolve } from 'node:path';
import { writeFileSync, unlinkSync } from 'node:fs';

const themeDir = 'web/wp-content/themes/testtheme';

export default defineConfig({
	plugins: [
		tailwindcss(),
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
				entryFileNames: '[name].js',
				chunkFileNames: 'js/chunks/[name]-[hash].js',
				assetFileNames: '[name][extname]',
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
