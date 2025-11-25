import Link from 'next/link'

export default function Home() {
  return (
    <div className="flex min-h-screen flex-col items-center justify-center p-24">
      <main className="flex flex-col items-center gap-8">
        <h1 className="text-4xl font-bold">
          🚀 Система Дропшиппинга
        </h1>
        <p className="text-xl text-gray-600">
          Автоматизация с AI-агентами
        </p>
        <Link
          href="/dashboard"
          className="rounded-lg bg-blue-600 px-6 py-3 text-white hover:bg-blue-700 transition-colors"
        >
          Открыть панель управления
        </Link>
      </main>
    </div>
  )
}
