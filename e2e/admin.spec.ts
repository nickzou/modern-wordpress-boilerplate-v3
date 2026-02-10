import { test, expect } from '@playwright/test';

test.describe('WordPress admin', () => {
	test('login page loads', async ({ page }) => {
		await page.goto('/wp-login.php');
		await expect(page.locator('#loginform')).toBeVisible();
	});

	test('can log in', async ({ page }) => {
		await page.goto('/wp-login.php');
		await page.fill('#user_login', process.env.WP_ADMIN_USER || 'admin');
		await page.fill('#user_pass', process.env.WP_ADMIN_PASS || 'password');
		await page.click('#wp-submit');
		await expect(page).toHaveURL(/wp-admin/);
	});
});
