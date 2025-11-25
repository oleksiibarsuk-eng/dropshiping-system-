#!/usr/bin/env python3
"""
Coding Agent с GPT-5.1 и OpenAI Agents SDK

Основано на примере из OpenAI Cookbook:
https://github.com/openai/openai-cookbook/blob/main/examples/Build_a_coding_agent_with_GPT-5.1.ipynb

Этот агент может:
- Создавать новые проекты с нуля
- Редактировать существующий код через apply_patch
- Выполнять shell команды
- Искать информацию в интернете
- Использовать Context7 MCP для доступа к актуальной документации
"""

import os
import asyncio
import sys
from pathlib import Path
from collections.abc import Sequence
from typing import Literal

from agents import (
    Agent,
    ShellTool,
    ShellCommandRequest,
    ShellCommandOutput,
    ShellCallOutcome,
    ShellResult,
    WebSearchTool,
    ApplyPatchTool,
)
from dotenv import load_dotenv

# Загрузка переменных окружения
load_dotenv()

# Проверка наличия API ключа
assert "OPENAI_API_KEY" in os.environ, "Пожалуйста, установите OPENAI_API_KEY в переменных окружения."


async def require_approval(commands: Sequence[str]) -> None:
    """
    Запрашивает подтверждение перед выполнением shell команд.

    Установите SHELL_AUTO_APPROVE=1 в окружении, чтобы пропустить этот запрос
    (полезно при итерациях или запуске в CI).
    """
    if os.environ.get("SHELL_AUTO_APPROVE") == "1":
        return

    print("⚠️  Требуется подтверждение выполнения shell команд:")
    for entry in commands:
        print(f"   {entry}")
    response = input("Продолжить? [y/N] ").strip().lower()
    if response not in {"y", "yes"}:
        raise RuntimeError("Выполнение shell команд отклонено пользователем.")


class ShellExecutor:
    """
    Shell executor для coding agent.

    - Выполняет все команды внутри workspace_dir
    - Захватывает stdout/stderr
    - Применяет опциональный timeout из action.timeout_ms
    - Возвращает ShellResult с ShellCommandOutput записями используя ShellCallOutcome
    """

    def __init__(self, cwd: Path):
        self.cwd = cwd

    async def __call__(self, request: ShellCommandRequest) -> ShellResult:
        action = request.data.action
        await require_approval(action.commands)

        outputs: list[ShellCommandOutput] = []

        for command in action.commands:
            proc = await asyncio.create_subprocess_shell(
                command,
                cwd=self.cwd,
                env=os.environ.copy(),
                stdout=asyncio.subprocess.PIPE,
                stderr=asyncio.subprocess.PIPE,
            )

            timed_out = False
            try:
                timeout = (action.timeout_ms or 0) / 1000 or None
                stdout_bytes, stderr_bytes = await asyncio.wait_for(
                    proc.communicate(), timeout=timeout
                )
            except asyncio.TimeoutError:
                timed_out = True
                proc.kill()
                stdout_bytes, stderr_bytes = await proc.communicate()

            stdout = stdout_bytes.decode("utf-8", errors="replace")
            stderr = stderr_bytes.decode("utf-8", errors="replace")

            outcome = ShellCallOutcome.SUCCESS
            if proc.returncode != 0:
                outcome = ShellCallOutcome.FAILURE
            if timed_out:
                outcome = ShellCallOutcome.TIMEOUT

            outputs.append(
                ShellCommandOutput(
                    command=command,
                    outcome=outcome,
                    stdout=stdout,
                    stderr=stderr,
                    exit_code=proc.returncode,
                )
            )

        return ShellResult(outputs=outputs)


async def run_coding_agent(
    prompt: str,
    workspace_dir: Path | None = None,
    model: str = "gpt-5.1",
    enable_web_search: bool = True,
    enable_shell: bool = True,
    enable_apply_patch: bool = True,
) -> str:
    """
    Запускает coding agent с заданным промптом.

    Args:
        prompt: Задача для агента (например, "Создай простое веб-приложение на React")
        workspace_dir: Директория для работы (по умолчанию создается coding-agent-workspace)
        model: Модель OpenAI для использования (по умолчанию gpt-5.1)
        enable_web_search: Включить поиск в интернете
        enable_shell: Включить выполнение shell команд
        enable_apply_patch: Включить редактирование файлов через apply_patch

    Returns:
        Финальный ответ агента
    """
    # Создание рабочей директории
    if workspace_dir is None:
        workspace_dir = Path("coding-agent-workspace").resolve()
    workspace_dir.mkdir(exist_ok=True)

    print(f"📁 Рабочая директория: {workspace_dir}")

    # Настройка инструментов
    tools = []

    if enable_shell:
        shell_executor = ShellExecutor(cwd=workspace_dir)
        shell_tool = ShellTool(executor=shell_executor)
        tools.append(shell_tool)
        print("✅ Shell tool включен")

    if enable_web_search:
        web_search_tool = WebSearchTool()
        tools.append(web_search_tool)
        print("✅ Web search tool включен")

    if enable_apply_patch:
        apply_patch_tool = ApplyPatchTool(workspace_dir=workspace_dir)
        tools.append(apply_patch_tool)
        print("✅ Apply patch tool включен")

    # Создание агента
    agent = Agent(
        model=model,
        instructions="""Ты опытный разработчик, который может создавать и редактировать код.
Используй доступные инструменты для:
- Создания новых проектов
- Редактирования существующего кода
- Поиска актуальной информации в интернете
- Выполнения команд для установки зависимостей и запуска проектов

Всегда следуй лучшим практикам разработки и создавай чистый, документированный код.""",
        tools=tools,
    )

    print(f"\n🤖 Запуск агента с моделью {model}...")
    print(f"📝 Задача: {prompt}\n")

    # Запуск агента
    response = await agent.run(prompt)

    print("\n" + "=" * 60)
    print("✅ Выполнение завершено")
    print("=" * 60)

    return response.text if hasattr(response, "text") else str(response)


async def main():
    """Главная функция для запуска из командной строки."""
    import argparse

    parser = argparse.ArgumentParser(
        description="Coding Agent с GPT-5.1 для автоматизации разработки"
    )
    parser.add_argument(
        "prompt",
        nargs="?",
        help="Задача для агента (например: 'Создай простое React приложение')",
    )
    parser.add_argument(
        "--workspace",
        type=Path,
        help="Директория для работы (по умолчанию: coding-agent-workspace)",
    )
    parser.add_argument(
        "--model",
        default="gpt-5.1",
        help="Модель OpenAI (по умолчанию: gpt-5.1)",
    )
    parser.add_argument(
        "--no-web-search",
        action="store_true",
        help="Отключить поиск в интернете",
    )
    parser.add_argument(
        "--no-shell",
        action="store_true",
        help="Отключить выполнение shell команд",
    )
    parser.add_argument(
        "--no-apply-patch",
        action="store_true",
        help="Отключить редактирование файлов",
    )

    args = parser.parse_args()

    # Если промпт не указан, запрашиваем его
    if not args.prompt:
        args.prompt = input("Введите задачу для агента: ").strip()
        if not args.prompt:
            print("❌ Промпт не может быть пустым")
            sys.exit(1)

    try:
        result = await run_coding_agent(
            prompt=args.prompt,
            workspace_dir=args.workspace,
            model=args.model,
            enable_web_search=not args.no_web_search,
            enable_shell=not args.no_shell,
            enable_apply_patch=not args.no_apply_patch,
        )
        print(f"\n📄 Результат:\n{result}")
    except KeyboardInterrupt:
        print("\n\n⚠️  Прервано пользователем")
        sys.exit(1)
    except Exception as e:
        print(f"\n❌ Ошибка: {e}")
        import traceback

        traceback.print_exc()
        sys.exit(1)


if __name__ == "__main__":
    asyncio.run(main())

