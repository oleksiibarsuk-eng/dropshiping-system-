-- Migration: Create AI-related tables for caching and metrics
-- Created: 2025-01-27
-- Description: Tables for AI model routing, caching, and usage tracking

-- Table for caching AI responses
CREATE TABLE IF NOT EXISTS ai_cache (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  prompt_hash TEXT UNIQUE NOT NULL,
  response TEXT NOT NULL,
  model_used TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE DEFAULT (NOW() + INTERVAL '30 days')
);

-- Indexes for ai_cache
CREATE INDEX IF NOT EXISTS idx_ai_cache_prompt_hash ON ai_cache(prompt_hash);
CREATE INDEX IF NOT EXISTS idx_ai_cache_created_at ON ai_cache(created_at);
CREATE INDEX IF NOT EXISTS idx_ai_cache_expires_at ON ai_cache(expires_at);

-- Table for tracking AI usage metrics
CREATE TABLE IF NOT EXISTS ai_usage_metrics (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  model_used TEXT NOT NULL,
  tokens_used INTEGER DEFAULT 0,
  cost DECIMAL(10, 6) DEFAULT 0,
  cached BOOLEAN DEFAULT false,
  task_type TEXT,
  workflow_name TEXT,
  execution_time_ms INTEGER,
  success BOOLEAN DEFAULT true,
  error_message TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Indexes for ai_usage_metrics
CREATE INDEX IF NOT EXISTS idx_ai_usage_metrics_created_at ON ai_usage_metrics(created_at);
CREATE INDEX IF NOT EXISTS idx_ai_usage_metrics_model ON ai_usage_metrics(model_used);
CREATE INDEX IF NOT EXISTS idx_ai_usage_metrics_task_type ON ai_usage_metrics(task_type);
CREATE INDEX IF NOT EXISTS idx_ai_usage_metrics_workflow ON ai_usage_metrics(workflow_name);

-- Function to clean expired cache entries
CREATE OR REPLACE FUNCTION clean_expired_ai_cache()
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  DELETE FROM ai_cache
  WHERE expires_at < NOW();
END;
$$;

-- Schedule automatic cleanup (runs daily)
-- Note: This requires pg_cron extension. If not available, run manually or via cron job.
-- SELECT cron.schedule('clean-ai-cache', '0 2 * * *', 'SELECT clean_expired_ai_cache()');

-- Row Level Security (RLS) policies
ALTER TABLE ai_cache ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_usage_metrics ENABLE ROW LEVEL SECURITY;

-- Policy: Service role can do everything
CREATE POLICY "Service role full access on ai_cache"
  ON ai_cache
  FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Service role full access on ai_usage_metrics"
  ON ai_usage_metrics
  FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

-- Policy: Authenticated users can read their own metrics (if needed)
CREATE POLICY "Users can read ai_usage_metrics"
  ON ai_usage_metrics
  FOR SELECT
  TO authenticated
  USING (true);

-- View for daily usage summary
CREATE OR REPLACE VIEW ai_usage_daily_summary AS
SELECT
  DATE(created_at) as date,
  model_used,
  task_type,
  COUNT(*) as request_count,
  SUM(tokens_used) as total_tokens,
  SUM(cost) as total_cost,
  SUM(CASE WHEN cached THEN 1 ELSE 0 END) as cached_count,
  AVG(execution_time_ms) as avg_execution_time_ms
FROM ai_usage_metrics
WHERE success = true
GROUP BY DATE(created_at), model_used, task_type
ORDER BY date DESC, total_cost DESC;

-- View for model cost comparison
CREATE OR REPLACE VIEW ai_model_cost_comparison AS
SELECT
  model_used,
  COUNT(*) as total_requests,
  SUM(tokens_used) as total_tokens,
  SUM(cost) as total_cost,
  AVG(cost) as avg_cost_per_request,
  SUM(CASE WHEN cached THEN 1 ELSE 0 END) as cached_requests,
  ROUND(100.0 * SUM(CASE WHEN cached THEN 1 ELSE 0 END) / COUNT(*), 2) as cache_hit_rate
FROM ai_usage_metrics
WHERE success = true
GROUP BY model_used
ORDER BY total_cost DESC;

-- Comments
COMMENT ON TABLE ai_cache IS 'Cache for AI model responses to reduce costs';
COMMENT ON TABLE ai_usage_metrics IS 'Metrics for tracking AI model usage and costs';
COMMENT ON VIEW ai_usage_daily_summary IS 'Daily summary of AI usage by model and task type';
COMMENT ON VIEW ai_model_cost_comparison IS 'Cost comparison across different AI models';

