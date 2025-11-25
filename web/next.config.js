/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  
  // Включаем standalone режим для Docker
  output: process.env.NODE_ENV === 'production' ? 'standalone' : undefined,
  
  // Экспериментальные функции для ускорения сборки
  experimental: {
    // Ускорение компиляции TypeScript
    optimizeCss: true,
  },
  
  // Конфигурация Turbopack (Next.js 16+)
  turbopack: {},
  
  // Оптимизация изображений
  images: {
    remotePatterns: [
      {
        protocol: 'https',
        hostname: 'localhost',
      },
      {
        protocol: 'https',
        hostname: '*.vercel.app',
      },
      {
        protocol: 'https',
        hostname: '*.supabase.co',
      },
    ],
    // Оптимизация размера изображений
    formats: ['image/avif', 'image/webp'],
    minimumCacheTTL: 60,
  },
  
  // Переменные окружения
  env: {
    NEXT_PUBLIC_SUPABASE_URL: process.env.NEXT_PUBLIC_SUPABASE_URL,
    NEXT_PUBLIC_SUPABASE_ANON_KEY: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
  },
  
  // Оптимизация webpack для ускорения сборки
  webpack: (config, { dev, isServer }) => {
    // Кэширование для ускорения сборки в dev режиме
    if (dev && !isServer) {
      config.cache = {
        type: 'filesystem',
        buildDependencies: {
          config: [__filename],
        },
      };
    }
    
    return config;
  },
  
  // Оптимизация компиляции
  compiler: {
    // Удаление console.log в production
    removeConsole: process.env.NODE_ENV === 'production' ? {
      exclude: ['error', 'warn'],
    } : false,
  },
}

module.exports = nextConfig
