import { test as base } from "@playwright/test";

export { expect } from "@playwright/test";

// Block third-party requests (reCAPTCHA, Google Maps) so `networkidle`
// and screenshots never depend on external services.
export const test = base.extend({
  page: async ({ page, baseURL }, runTest) => {
    const origin = new URL(baseURL).origin;
    await page.route("**/*", (route) =>
      route.request().url().startsWith(origin) ? route.continue() : route.abort()
    );
    await runTest(page);
  },
});
