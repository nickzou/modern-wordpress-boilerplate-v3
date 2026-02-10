import { test, expect } from '@playwright/test';

test.describe('Home page', () => {
	test('loads successfully', async ({ page }) => {
		const response = await page.goto('/');
		expect(response?.status()).toBe(200);
	});

	test('has site title', async ({ page }) => {
		await page.goto('/');
		await expect(page.locator('header')).toBeVisible();
	});

	test('has footer', async ({ page }) => {
		await page.goto('/');
		await expect(page.locator('footer')).toBeVisible();
	});
});
