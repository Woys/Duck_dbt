# Self-Healing Pipeline Example

This example demonstrates how to use `dbt-mcp` with `pydantic-ai` to create a self-healing pipeline.
The script runs `dbt test`, identifies failures, and uses an AI agent to suggest fixes.

## Prerequisites

- Python 3.10+
- dbt installed and configured
- A Google Cloud Project with Gemini API enabled (or OpenAI)
- `GEMINI_API_KEY` (or `OPENAI_API_KEY`) environment variable set.
  - Note: The script defaults to `google:gemini-1.5-flash`. If you want to use OpenAI, change the model name in `main.py`.

## Setup

1. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```

2. Set your API key:
   ```bash
   export GEMINI_API_KEY=your_api_key
   ```

3. Ensure you are in a dbt project directory (or set `DBT_PROJECT_DIR`).

## Usage

Run the script:

```bash
python main.py
```

The script will:
1. Run `dbt test`.
2. Analyze any failures found in `target/run_results.json`.
3. Use the AI agent to investigate the model and test definitions via `dbt-mcp`.
4. Suggest a fix for the failure.
