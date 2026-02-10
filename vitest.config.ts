import { defineConfig } from 'vitest/config';

export default defineConfig({
	test: {
		include: ['src/**/*.test.{ts,tsx}'],
		environment: 'node',
		globals: true,
	},
	resolve: {
		alias: {
			'@blocks': './src/blocks',
			'@components': './src/components',
			'@utils': './src/utils',
		},
	},
});
