import Link from 'next/link'

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <div className="flex min-h-screen">
      {/* Sidebar */}
      <aside className="w-64 bg-gray-900 text-white p-6">
        <div className="mb-8">
          <h2 className="text-2xl font-bold">Дропшиппинг</h2>
          <p className="text-sm text-gray-400">Панель управления</p>
        </div>

        <nav className="space-y-2">
          <Link
            href="/dashboard"
            className="block px-4 py-2 rounded hover:bg-gray-800 transition-colors"
          >
            📊 Дашборд
          </Link>
          <Link
            href="/dashboard/products"
            className="block px-4 py-2 rounded hover:bg-gray-800 transition-colors"
          >
            🛍️ Товары
          </Link>
          <Link
            href="/dashboard/orders"
            className="block px-4 py-2 rounded hover:bg-gray-800 transition-colors"
          >
            📦 Заказы
          </Link>
          <Link
            href="/dashboard/agents"
            className="block px-4 py-2 rounded hover:bg-gray-800 transition-colors"
          >
            🤖 AI Агенты
          </Link>
          <Link
            href="/dashboard/analytics"
            className="block px-4 py-2 rounded hover:bg-gray-800 transition-colors"
          >
            📈 Аналитика
          </Link>
          <Link
            href="/dashboard/settings"
            className="block px-4 py-2 rounded hover:bg-gray-800 transition-colors"
          >
            ⚙️ Настройки
          </Link>
        </nav>
      </aside>

      {/* Main Content */}
      <main className="flex-1 p-8 bg-gray-50">
        {children}
      </main>
    </div>
  )
}
