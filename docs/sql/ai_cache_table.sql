-- Таблица для кэширования результатов AI запросов
-- Используется для экономии токенов и снижения стоимости API вызовов

CREATE TABLE IF NOT EXISTS ai_cache (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  cache_key TEXT NOT NULL UNIQUE,
  result JSONB NOT NULL,
  model_name TEXT,
  input_tokens INTEGER,
  output_tokens INTEGER,
  cost_usd DECIMAL(10, 6),
  expires_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);

-- Индекс для быстрого поиска по cache_key
CREATE INDEX IF NOT EXISTS idx_ai_cache_key ON ai_cache(cache_key);

-- Индекс для поиска неистекших записей
CREATE INDEX IF NOT EXISTS idx_ai_cache_expires ON ai_cache(expires_at) WHERE expires_at > NOW();

-- Индекс для поиска по модели
CREATE INDEX IF NOT EXISTS idx_ai_cache_model ON ai_cache(model_name) WHERE model_name IS NOT NULL;

-- Функция для автоматического обновления updated_at
CREATE OR REPLACE FUNCTION update_ai_cache_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Триггер для автоматического обновления updated_at
CREATE TRIGGER ai_cache_updated_at
  BEFORE UPDATE ON ai_cache
  FOR EACH ROW
  EXECUTE FUNCTION update_ai_cache_updated_at();

-- Функция для очистки истекших записей
CREATE OR REPLACE FUNCTION cleanup_expired_ai_cache()
RETURNS INTEGER AS $$
DECLARE
  deleted_count INTEGER;
BEGIN
  DELETE FROM ai_cache WHERE expires_at < NOW();
  GET DIAGNOSTICS deleted_count = ROW_COUNT;
  RETURN deleted_count;
END;
$$ LANGUAGE plpgsql;

-- Комментарии к таблице и полям
COMMENT ON TABLE ai_cache IS 'Кэш для результатов AI запросов. Используется для экономии токенов и снижения стоимости API вызовов.';
COMMENT ON COLUMN ai_cache.cache_key IS 'Уникальный ключ кэша, обычно хэш от входных данных';
COMMENT ON COLUMN ai_cache.result IS 'Результат AI запроса в формате JSON';
COMMENT ON COLUMN ai_cache.model_name IS 'Название модели, использованной для генерации результата';
COMMENT ON COLUMN ai_cache.input_tokens IS 'Количество входных токенов';
COMMENT ON COLUMN ai_cache.output_tokens IS 'Количество выходных токенов';
COMMENT ON COLUMN ai_cache.cost_usd IS 'Стоимость запроса в USD';
COMMENT ON COLUMN ai_cache.expires_at IS 'Время истечения кэша';

-- RLS политики (если используется RLS)
ALTER TABLE ai_cache ENABLE ROW LEVEL SECURITY;

-- Политика: все могут читать (для n8n workflows)
CREATE POLICY "Allow read access to ai_cache" ON ai_cache
  FOR SELECT
  USING (true);

-- Политика: все могут вставлять (для n8n workflows)
CREATE POLICY "Allow insert access to ai_cache" ON ai_cache
  FOR INSERT
  WITH CHECK (true);

-- Политика: все могут обновлять (для n8n workflows)
CREATE POLICY "Allow update access to ai_cache" ON ai_cache
  FOR UPDATE
  USING (true);

-- Политика: все могут удалять (для очистки)
CREATE POLICY "Allow delete access to ai_cache" ON ai_cache
  FOR DELETE
  USING (true);


