import type { NextConfig } from "next";
import pkg from "./package.json";

// Statik dışa aktarım: `next build` → out/ (nginx ve Capacitor APK için).
// Dinamik segment kullanılmaz; maç sayfası /mac/?id=123 biçiminde sorgu parametresi okur.
const nextConfig: NextConfig = {
  output: "export",
  trailingSlash: true,
  images: { unoptimized: true },
  reactStrictMode: true,
  poweredByHeader: false,
  env: {
    NEXT_PUBLIC_APP_VERSION: pkg.version,
  },
  turbopack: {
    root: __dirname,
  },
};

export default nextConfig;
