import type { NextConfig } from 'next';

// Static export: `npm run build` writes plain files to out/, hostable anywhere.
// GitHub Pages serves this repo under /chit; the deploy workflow sets PAGES_BASE_PATH.
const config: NextConfig = { output: 'export', images: { unoptimized: true }, basePath: process.env.PAGES_BASE_PATH };

export default config;
