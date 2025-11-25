// Простой HTTP сервер для локальной разработки Supabase Edge Functions
// Используется в Docker контейнере для запуска функций локально
// 
// Примечание: В production функции развертываются через Supabase Cloud.
// Этот сервер только для локальной разработки и тестирования.

// Импортируем и запускаем ai-router функцию
// Функция уже содержит serve() в конце файла, поэтому просто импортируем
import "./ai-router/index.ts"

console.log(`🚀 Supabase Edge Functions server starting...`)
console.log(`📡 AI Router will be available at: http://localhost:54321/functions/v1/ai-router`)
console.log(`💡 Note: In production, functions are deployed via Supabase Cloud`)

