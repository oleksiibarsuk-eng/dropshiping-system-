'use client'

export default function DashboardPage() {
  return (
    <div>
      <h1 className="text-3xl font-bold mb-8">Панель управления</h1>

      {/* Stats Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <StatCard
          title="Активные листинги"
          value="24"
          change="+12%"
          positive={true}
        />
        <StatCard
          title="Заказы сегодня"
          value="8"
          change="+3"
          positive={true}
        />
        <StatCard
          title="Прибыль (сегодня)"
          value="€456"
          change="+18%"
          positive={true}
        />
        <StatCard
          title="AI Агенты"
          value="9/9"
          change="Активны"
          positive={true}
        />
      </div>

      {/* Recent Activity */}
      <div className="bg-white rounded-lg shadow p-6 mb-8">
        <h2 className="text-xl font-bold mb-4">Последняя активность</h2>
        <div className="space-y-3">
          <ActivityItem
            icon="🤖"
            text="Pricing-Agent обновил цены на 5 товарах"
            time="5 минут назад"
          />
          <ActivityItem
            icon="📦"
            text="Новый заказ: Sony A7 III"
            time="15 минут назад"
          />
          <ActivityItem
            icon="🛍️"
            text="Listing-Agent создал 3 новых листинга"
            time="1 час назад"
          />
          <ActivityItem
            icon="📊"
            text="Analytics-Agent сгенерировал отчет"
            time="2 часа назад"
          />
        </div>
      </div>

      {/* AI Agents Status */}
      <div className="bg-white rounded-lg shadow p-6">
        <h2 className="text-xl font-bold mb-4">Статус AI Агентов</h2>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
          <AgentStatus name="Planner-Agent" status="running" />
          <AgentStatus name="Sourcing-Agent" status="running" />
          <AgentStatus name="Pricing-Agent" status="running" />
          <AgentStatus name="Listing-Agent" status="idle" />
          <AgentStatus name="Ops-Agent" status="running" />
          <AgentStatus name="Analytics-Agent" status="idle" />
        </div>
      </div>
    </div>
  )
}

function StatCard({
  title,
  value,
  change,
  positive
}: {
  title: string
  value: string
  change: string
  positive: boolean
}) {
  return (
    <div className="bg-white rounded-lg shadow p-6">
      <p className="text-sm text-gray-600 mb-2">{title}</p>
      <p className="text-3xl font-bold mb-2">{value}</p>
      <p className={`text-sm ${positive ? 'text-green-600' : 'text-red-600'}`}>
        {change}
      </p>
    </div>
  )
}

function ActivityItem({
  icon,
  text,
  time
}: {
  icon: string
  text: string
  time: string
}) {
  return (
    <div className="flex items-center gap-3 p-3 hover:bg-gray-50 rounded">
      <span className="text-2xl">{icon}</span>
      <div className="flex-1">
        <p className="text-sm">{text}</p>
        <p className="text-xs text-gray-500">{time}</p>
      </div>
    </div>
  )
}

function AgentStatus({
  name,
  status
}: {
  name: string
  status: 'running' | 'idle' | 'error'
}) {
  const statusColors = {
    running: 'bg-green-100 text-green-800',
    idle: 'bg-gray-100 text-gray-800',
    error: 'bg-red-100 text-red-800',
  }

  const statusText = {
    running: '▶️ Активен',
    idle: '⏸️ Ожидание',
    error: '❌ Ошибка',
  }

  return (
    <div className="border rounded-lg p-4">
      <p className="font-medium mb-2">{name}</p>
      <span className={`text-xs px-2 py-1 rounded ${statusColors[status]}`}>
        {statusText[status]}
      </span>
    </div>
  )
}
