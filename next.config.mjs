/** @type {import('next').NextConfig} */
// Fully static export: every page and the baked JSON are plain files.
// No database (Neon or otherwise) is needed — the data changes only when
// the ingestion script is re-run against a new corpus snapshot.
const nextConfig = { output: 'export', trailingSlash: true };
export default nextConfig;
